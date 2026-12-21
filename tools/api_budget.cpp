#include <cerrno>
#include <cmath>
#include <cstdlib>
#include <cstring>
#include <fcntl.h>
#include <iomanip>
#include <iostream>
#include <sstream>
#include <stdexcept>
#include <string>
#include <sys/file.h>
#include <sys/stat.h>
#include <unistd.h>
#include <vector>

namespace {

struct Record {
    std::string id;
    unsigned long long attempt = 0;
    bool committed = false;
    unsigned long long input = 0;
    unsigned long long output = 0;
    long double cost = 0;
};

struct Prices {
    long double input = 0;
    long double output = 0;
    bool set = false;
};

std::string environment(const char* name, const std::string& fallback = {})
{
    const char* value = std::getenv(name);
    return value == nullptr ? fallback : std::string(value);
}

long double decimal(const std::string& text, const std::string& label)
{
    if (text.empty()) {
        throw std::runtime_error("missing " + label);
    }
    char* end = nullptr;
    errno = 0;
    long double value = std::strtold(text.c_str(), &end);
    if (end == text.c_str() || *end != '\0' || errno == ERANGE || !std::isfinite(value) || value < 0) {
        throw std::runtime_error("invalid " + label);
    }
    return value;
}

unsigned long long integer(const std::string& text, const std::string& label)
{
    if (text.empty() || text[0] == '-') {
        throw std::runtime_error("invalid " + label);
    }
    std::size_t consumed = 0;
    unsigned long long value = 0;
    try {
        value = std::stoull(text, &consumed);
    } catch (...) {
        throw std::runtime_error("invalid " + label);
    }
    if (consumed != text.size()) {
        throw std::runtime_error("invalid " + label);
    }
    return value;
}

Prices prices()
{
    std::string input = environment("IFELSE_API_INPUT_PRICE_PER_MILLION");
    std::string output = environment("IFELSE_API_OUTPUT_PRICE_PER_MILLION");
    if (input.empty() && output.empty()) {
        return {};
    }
    if (input.empty() || output.empty()) {
        throw std::runtime_error("both input and output prices are required");
    }
    return {decimal(input, "input price"), decimal(output, "output price"), true};
}

long double price_or_zero(const Prices& prices, bool input)
{
    if (!prices.set) {
        throw std::runtime_error("set IFELSE_API_INPUT_PRICE_PER_MILLION and IFELSE_API_OUTPUT_PRICE_PER_MILLION");
    }
    return input ? prices.input : prices.output;
}

long double cost(unsigned long long input, unsigned long long output, const Prices& prices)
{
    return (static_cast<long double>(input) * price_or_zero(prices, true) +
            static_cast<long double>(output) * price_or_zero(prices, false)) / 1000000.0L;
}

long double budget(const char* name, long double fallback)
{
    std::string value = environment(name);
    return value.empty() ? fallback : decimal(value, name);
}

bool above_target_allowed()
{
    return environment("IFELSE_API_ALLOW_ABOVE_TARGET") == "1";
}

std::vector<std::string> split(const std::string& line)
{
    std::vector<std::string> fields;
    std::size_t start = 0;
    while (true) {
        std::size_t end = line.find('\t', start);
        fields.push_back(line.substr(start, end == std::string::npos ? end : end - start));
        if (end == std::string::npos) {
            break;
        }
        start = end + 1;
    }
    return fields;
}

class LedgerFile {
public:
    LedgerFile(const std::string& path, bool exclusive)
    {
        descriptor_ = open(path.c_str(), O_RDWR | O_CREAT, 0600);
        if (descriptor_ < 0) {
            throw std::runtime_error("cannot open ledger: " + std::string(std::strerror(errno)));
        }
        if (flock(descriptor_, exclusive ? LOCK_EX : LOCK_SH) != 0) {
            close(descriptor_);
            descriptor_ = -1;
            throw std::runtime_error("cannot lock ledger");
        }
    }

    ~LedgerFile()
    {
        if (descriptor_ >= 0) {
            close(descriptor_);
        }
    }

    std::string read()
    {
        if (lseek(descriptor_, 0, SEEK_SET) < 0) {
            throw std::runtime_error("cannot seek ledger");
        }
        std::string contents;
        char buffer[4096];
        while (true) {
            ssize_t count = ::read(descriptor_, buffer, sizeof(buffer));
            if (count < 0) {
                if (errno == EINTR) {
                    continue;
                }
                throw std::runtime_error("cannot read ledger");
            }
            if (count == 0) {
                break;
            }
            contents.append(buffer, static_cast<std::size_t>(count));
        }
        return contents;
    }

    void write(const std::string& contents)
    {
        if (lseek(descriptor_, 0, SEEK_SET) < 0 || ftruncate(descriptor_, 0) != 0) {
            throw std::runtime_error("cannot truncate ledger");
        }
        std::size_t position = 0;
        while (position < contents.size()) {
            ssize_t count = ::write(descriptor_, contents.data() + position, contents.size() - position);
            if (count < 0) {
                if (errno == EINTR) {
                    continue;
                }
                throw std::runtime_error("cannot write ledger");
            }
            position += static_cast<std::size_t>(count);
        }
    }

private:
    int descriptor_ = -1;
};

std::vector<Record> read_records(LedgerFile& file)
{
    std::vector<Record> records;
    std::istringstream input(file.read());
    std::string line;
    while (std::getline(input, line)) {
        if (line.empty()) {
            continue;
        }
        std::vector<std::string> fields = split(line);
        if (fields.size() != 6) {
            throw std::runtime_error("malformed ledger record");
        }
        Record record;
        record.id = fields[0];
        record.attempt = integer(fields[1], "attempt");
        if (fields[2] == "pending") {
            record.committed = false;
        } else if (fields[2] == "committed") {
            record.committed = true;
        } else {
            throw std::runtime_error("malformed ledger status");
        }
        record.input = integer(fields[3], "input tokens");
        record.output = integer(fields[4], "output tokens");
        record.cost = decimal(fields[5], "ledger cost");
        records.push_back(record);
    }
    return records;
}

std::string write_records(const std::vector<Record>& records)
{
    std::ostringstream output;
    output << std::fixed << std::setprecision(12);
    for (const Record& record : records) {
        output << record.id << '\t' << record.attempt << '\t'
               << (record.committed ? "committed" : "pending") << '\t'
               << record.input << '\t' << record.output << '\t' << record.cost << '\n';
    }
    return output.str();
}

long double total(const std::vector<Record>& records, bool committed)
{
    long double result = 0;
    for (const Record& record : records) {
        if (record.committed == committed) {
            result += record.cost;
        }
    }
    return result;
}

void check_projection(long double projected, long double hard_budget, long double target)
{
    const long double epsilon = 0.000000001L;
    if (projected > hard_budget + epsilon) {
        throw std::runtime_error("request would exceed the hard API budget");
    }
    if (!above_target_allowed() && projected > target + epsilon) {
        throw std::runtime_error("request would exceed the API target budget");
    }
}

bool same_attempt(const Record& record, const std::string& id, unsigned long long attempt)
{
    return record.id == id && record.attempt == attempt;
}

void validate_id(const std::string& id)
{
    if (id.empty() || id.find('\t') != std::string::npos || id.find('\n') != std::string::npos) {
        throw std::runtime_error("invalid request id");
    }
}

std::string money(long double value)
{
    std::ostringstream output;
    output << std::fixed << std::setprecision(6) << value;
    return output.str();
}

void usage()
{
    std::cout << "api_budget status\n"
              << "api_budget reserve REQUEST_ID ATTEMPT INPUT_TOKENS OUTPUT_TOKENS\n"
              << "api_budget commit REQUEST_ID ATTEMPT INPUT_TOKENS OUTPUT_TOKENS\n"
              << "api_budget release REQUEST_ID ATTEMPT\n"
              << "api_budget reset\n"
              << "Each retry uses a new ATTEMPT and must be reserved before its request.\n";
}

}

int main(int argc, char** argv)
{
    try {
        if (argc < 2) {
            usage();
            return 2;
        }
        std::string command = argv[1];
        if (command == "--help" || command == "-h") {
            usage();
            return 0;
        }
        std::string ledger_path = environment("IFELSE_API_LEDGER", ".ifelse_api_ledger");
        long double hard_budget = budget("IFELSE_API_BUDGET_USD", 3.0L);
        long double target = budget("IFELSE_API_TARGET_USD", 0.5L);
        if (hard_budget <= 0 || target <= 0 || target > hard_budget) {
            throw std::runtime_error("require 0 < target <= hard budget");
        }

        if (command == "reset") {
            if (argc != 2) {
                throw std::runtime_error("reset takes no arguments");
            }
            LedgerFile file(ledger_path, true);
            file.write({});
            std::cout << "ledger_reset=true\n";
            return 0;
        }

        LedgerFile file(ledger_path, command != "status");
        std::vector<Record> records = read_records(file);
        Prices current_prices;
        if (command != "status") {
            current_prices = prices();
        }
        if (command == "status") {
            if (argc != 2) {
                throw std::runtime_error("status takes no arguments");
            }
            long double committed = total(records, true);
            long double pending = total(records, false);
            std::cout << "committed_usd=" << money(committed) << '\n'
                      << "pending_estimated_usd=" << money(pending) << '\n'
                      << "total_reserved_usd=" << money(committed + pending) << '\n'
                      << "budget_usd=" << money(hard_budget) << '\n'
                      << "target_usd=" << money(target) << '\n'
                      << "remaining_usd=" << money(hard_budget - committed - pending) << '\n'
                      << "records=" << records.size() << '\n';
            return 0;
        }

        if (command == "reserve") {
            if (argc != 6) {
                throw std::runtime_error("reserve requires REQUEST_ID ATTEMPT INPUT_TOKENS OUTPUT_TOKENS");
            }
            std::string id = argv[2];
            validate_id(id);
            unsigned long long attempt = integer(argv[3], "attempt");
            unsigned long long input = integer(argv[4], "input tokens");
            unsigned long long output = integer(argv[5], "output tokens");
            for (const Record& record : records) {
                if (same_attempt(record, id, attempt)) {
                    throw std::runtime_error("attempt is already reserved");
                }
            }
            Record record{id, attempt, false, input, output, cost(input, output, current_prices)};
            check_projection(total(records, true) + total(records, false) + record.cost, hard_budget, target);
            records.push_back(record);
            file.write(write_records(records));
            std::cout << "reserved_usd=" << money(record.cost) << '\n';
            return 0;
        }

        if (command == "commit") {
            if (argc != 6) {
                throw std::runtime_error("commit requires REQUEST_ID ATTEMPT INPUT_TOKENS OUTPUT_TOKENS");
            }
            std::string id = argv[2];
            validate_id(id);
            unsigned long long attempt = integer(argv[3], "attempt");
            unsigned long long input = integer(argv[4], "input tokens");
            unsigned long long output = integer(argv[5], "output tokens");
            auto found = records.end();
            for (auto iterator = records.begin(); iterator != records.end(); ++iterator) {
                if (same_attempt(*iterator, id, attempt)) {
                    found = iterator;
                    break;
                }
            }
            if (found == records.end() || found->committed) {
                throw std::runtime_error("pending attempt not found");
            }
            Record updated{id, attempt, true, input, output, cost(input, output, current_prices)};
            long double projected = total(records, true) + total(records, false) - found->cost + updated.cost;
            check_projection(projected, hard_budget, target);
            *found = updated;
            file.write(write_records(records));
            std::cout << "committed_usd=" << money(updated.cost) << '\n';
            return 0;
        }

        if (command == "release") {
            if (argc != 4) {
                throw std::runtime_error("release requires REQUEST_ID ATTEMPT");
            }
            std::string id = argv[2];
            validate_id(id);
            unsigned long long attempt = integer(argv[3], "attempt");
            auto found = records.end();
            for (auto iterator = records.begin(); iterator != records.end(); ++iterator) {
                if (same_attempt(*iterator, id, attempt)) {
                    found = iterator;
                    break;
                }
            }
            if (found == records.end() || found->committed) {
                throw std::runtime_error("pending attempt not found");
            }
            records.erase(found);
            file.write(write_records(records));
            std::cout << "released=true\n";
            return 0;
        }

        throw std::runtime_error("unknown command: " + command);
    } catch (const std::exception& error) {
        std::cerr << "api_budget: " << error.what() << '\n';
        return 1;
    }
}
