#include <algorithm>
#include <cstdint>
#include <filesystem>
#include <fstream>
#include <iostream>
#include <stdexcept>
#include <string>
#include <utility>
#include <vector>

namespace fs = std::filesystem;

namespace {

struct RuleHash {
    std::uint64_t first;
    std::uint64_t second;
    std::uint64_t offset;
    std::uint32_t file;
    std::uint32_t length;
};

bool hash_less(const RuleHash& left, const RuleHash& right)
{
    if (left.first != right.first) {
        return left.first < right.first;
    }
    return left.second < right.second;
}

bool same_hash(const RuleHash& left, const RuleHash& right)
{
    return left.first == right.first && left.second == right.second;
}

void hash_byte(std::uint64_t& hash, unsigned char byte, std::uint64_t prime)
{
    hash ^= byte;
    hash *= prime;
}

std::pair<std::uint64_t, std::uint64_t> hash_rule(const std::string& line)
{
    std::uint64_t first = 14695981039ULL;
    std::uint64_t second = 1099511628211ULL;
    for (unsigned char byte : line) {
        hash_byte(first, byte, 1099511628211ULL);
        hash_byte(second, byte, 1000003ULL);
    }
    return {first, second};
}

bool padding_line(const std::string& line)
{
    if (line.find("//") != std::string::npos || line.find("/*") != std::string::npos ||
        line.find("*/") != std::string::npos) {
        return true;
    }
    return std::all_of(line.begin(), line.end(), [](unsigned char character) {
        return character == ' ' || character == '\t' || character == '\r';
    });
}

bool read_rule(const fs::path& path, const RuleHash& rule, std::string& value)
{
    std::ifstream input(path, std::ios::binary);
    if (!input) {
        return false;
    }
    input.seekg(static_cast<std::streamoff>(rule.offset));
    value.assign(rule.length, '\0');
    if (rule.length != 0) {
        input.read(value.data(), static_cast<std::streamsize>(rule.length));
    }
    return input.gcount() == static_cast<std::streamsize>(rule.length);
}

bool same_rule(const std::vector<fs::path>& modules, const RuleHash& left, const RuleHash& right)
{
    if (left.file >= modules.size() || right.file >= modules.size() || left.length != right.length) {
        return false;
    }
    std::string left_text;
    std::string right_text;
    return read_rule(modules[left.file], left, left_text) &&
           read_rule(modules[right.file], right, right_text) && left_text == right_text;
}

}

int main(int argc, char** argv)
{
    try {
        if (argc != 4) {
            std::cerr << "usage: source_audit32 GENERATED_CPP_DIR RULES_PER_MODULE MINIMUM_BYTES\n";
            return 2;
        }
        const fs::path directory(argv[1]);
        const std::uint64_t expected_rules = std::stoull(argv[2]);
        const std::uint64_t minimum_bytes = std::stoull(argv[3]);
        std::vector<fs::path> modules;
        for (const auto& entry : fs::directory_iterator(directory)) {
            const std::string name = entry.path().filename().string();
            if (name.rfind("module_", 0) == 0 && entry.path().extension() == ".cpp") {
                modules.push_back(entry.path());
            }
        }
        std::sort(modules.begin(), modules.end());
        if (modules.empty()) {
            throw std::runtime_error("no module files");
        }
        if (expected_rules == 0 || modules.size() > 100000000ULL / expected_rules) {
            throw std::runtime_error("unsafe rule count");
        }

        std::vector<RuleHash> hashes;
        hashes.reserve(modules.size() * expected_rules);
        std::uint64_t total_bytes = 0;
        std::uint64_t total_rules = 0;
        for (std::size_t module_index = 0; module_index < modules.size(); ++module_index) {
            const fs::path& module = modules[module_index];
            std::ifstream input(module, std::ios::binary);
            if (!input) {
                throw std::runtime_error("cannot open " + module.string());
            }
            total_bytes += fs::file_size(module);
            std::string line;
            std::uint64_t offset = 0;
            std::uint64_t module_rules = 0;
            while (std::getline(input, line)) {
                const std::uint64_t rule_offset = offset;
                offset += line.size() + 1;
                if (!line.empty() && line.back() == '\r') {
                    line.pop_back();
                }
                if (padding_line(line)) {
                    throw std::runtime_error("comment or blank-line padding in " + module.string());
                }
                std::string rule;
                std::uint64_t exact_offset = rule_offset;
                if (line.rfind("s=s^", 0) == 0) {
                    rule = line;
                } else if (module_rules == 0) {
                    const std::size_t position = line.find("s=s^");
                    if (position != std::string::npos) {
                        rule = line.substr(position);
                        exact_offset += position;
                    }
                }
                if (!rule.empty()) {
                    const auto hash = hash_rule(rule);
                    hashes.push_back({hash.first, hash.second, exact_offset,
                                      static_cast<std::uint32_t>(module_index),
                                      static_cast<std::uint32_t>(rule.size())});
                    ++module_rules;
                }
            }
            if (module_rules != expected_rules) {
                throw std::runtime_error("rule count mismatch in " + module.string());
            }
            total_rules += module_rules;
        }
        std::sort(hashes.begin(), hashes.end(), hash_less);
        std::size_t group_start = 0;
        while (group_start < hashes.size()) {
            std::size_t group_end = group_start + 1;
            while (group_end < hashes.size() && same_hash(hashes[group_start], hashes[group_end])) {
                ++group_end;
            }
            for (std::size_t left = group_start; left < group_end; ++left) {
                for (std::size_t right = left + 1; right < group_end; ++right) {
                    if (same_rule(modules, hashes[left], hashes[right])) {
                        std::cerr << "duplicate rule body detected\n";
                        return 1;
                    }
                }
            }
            group_start = group_end;
        }
        if (total_bytes < minimum_bytes) {
            std::cerr << "source byte target not reached\n";
            return 1;
        }
        std::cout << "module_files=" << modules.size() << '\n'
                  << "module_bytes=" << total_bytes << '\n'
                  << "minimum_bytes=" << minimum_bytes << '\n'
                  << "rule_bodies=" << total_rules << '\n'
                  << "unique_rule_bodies=" << hashes.size() << '\n'
                  << "duplicate_rule_bodies=0\n"
                  << "comment_or_blank_padding=none\n"
                  << "source_size_ok=true\n";
        return 0;
    } catch (const std::exception& error) {
        std::cerr << "source audit: " << error.what() << '\n';
        return 1;
    }
}
