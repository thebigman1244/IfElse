#include "expert.h"

#include "calculator.h"

#include <algorithm>
#include <cerrno>
#include <cctype>
#include <cmath>
#include <cstdlib>
#include <iomanip>
#include <initializer_list>
#include <map>
#include <sstream>
#include <string>
#include <vector>

namespace ifelse70 {
namespace expert {
namespace {

std::string trim(const std::string& text)
{
    std::size_t first = 0;
    while (first < text.size() && std::isspace(static_cast<unsigned char>(text[first]))) {
        ++first;
    }
    std::size_t last = text.size();
    while (last > first && std::isspace(static_cast<unsigned char>(text[last - 1]))) {
        --last;
    }
    return text.substr(first, last - first);
}

std::string lower(std::string text)
{
    std::transform(text.begin(), text.end(), text.begin(), [](unsigned char character) {
        return static_cast<char>(std::tolower(character));
    });
    return text;
}

bool contains(const std::string& text, const std::string& needle)
{
    return !needle.empty() && text.find(needle) != std::string::npos;
}

bool starts_with(const std::string& text, const std::string& prefix)
{
    return text.size() >= prefix.size() && text.compare(0, prefix.size(), prefix) == 0;
}

std::string format_number(double value)
{
    if (value == 0) {
        value = 0;
    }
    std::ostringstream output;
    const double rounded = std::round(value);
    if (std::fabs(value - rounded) < 1e-9 && std::fabs(value) < 9e15) {
        output << std::fixed << std::setprecision(0) << rounded;
    } else {
        output << std::setprecision(12) << value;
    }
    return output.str();
}

struct Number {
    double value;
    std::size_t begin;
    std::size_t end;
};

std::string normalize_number_words(const std::string& input)
{
    static const std::map<std::string, int> words = {
        {"zero", 0}, {"one", 1}, {"two", 2}, {"three", 3}, {"four", 4},
        {"five", 5}, {"six", 6}, {"seven", 7}, {"eight", 8}, {"nine", 9},
        {"ten", 10}, {"eleven", 11}, {"twelve", 12}, {"thirteen", 13},
        {"fourteen", 14}, {"fifteen", 15}, {"sixteen", 16}, {"seventeen", 17},
        {"eighteen", 18}, {"nineteen", 19}, {"twenty", 20}, {"thirty", 30},
        {"forty", 40}, {"fifty", 50}, {"sixty", 60}, {"seventy", 70},
        {"eighty", 80}, {"ninety", 90}
    };
    std::string output;
    std::size_t position = 0;
    while (position < input.size()) {
        if (!std::isalpha(static_cast<unsigned char>(input[position]))) {
            output += input[position++];
            continue;
        }
        const std::size_t begin = position;
        while (position < input.size() &&
               std::isalpha(static_cast<unsigned char>(input[position]))) {
            ++position;
        }
        const std::string word = lower(input.substr(begin, position - begin));
        const auto found = words.find(word);
        if (found == words.end()) {
            output += input.substr(begin, position - begin);
            continue;
        }
        int value = found->second;
        std::size_t next = position;
        while (next < input.size() && input[next] == ' ') {
            ++next;
        }
        if (value >= 20 && value % 10 == 0 && next < input.size() &&
            std::isalpha(static_cast<unsigned char>(input[next]))) {
            const std::size_t next_begin = next;
            while (next < input.size() &&
                   std::isalpha(static_cast<unsigned char>(input[next]))) {
                ++next;
            }
            const auto ones = words.find(lower(input.substr(next_begin, next - next_begin)));
            if (ones != words.end() && ones->second >= 1 && ones->second <= 9) {
                value += ones->second;
                position = next;
            }
        }
        output += std::to_string(value);
    }
    return output;
}

std::vector<Number> extract_numbers(const std::string& text)
{
    std::vector<Number> values;
    const char* position = text.c_str();
    while (*position != '\0') {
        char* end = nullptr;
        errno = 0;
        const double value = std::strtod(position, &end);
        if (end != position && errno != ERANGE && std::isfinite(value)) {
            values.push_back({value, static_cast<std::size_t>(position - text.c_str()),
                              static_cast<std::size_t>(end - text.c_str())});
            position = end;
        } else {
            ++position;
        }
    }
    return values;
}

std::string unit_after(const std::string& text, const Number& number)
{
    std::size_t position = number.end;
    while (position < text.size() && std::isspace(static_cast<unsigned char>(text[position]))) {
        ++position;
    }
    const std::size_t begin = position;
    while (position < text.size() && std::isalpha(static_cast<unsigned char>(text[position]))) {
        ++position;
    }
    return lower(text.substr(begin, position - begin));
}

bool unit_is(const std::string& unit, std::initializer_list<const char*> choices)
{
    for (const char* choice : choices) {
        if (unit == choice) {
            return true;
        }
    }
    return false;
}

bool matches_keys(const std::string& text, const char* keys)
{
    std::string remaining(keys);
    std::size_t start = 0;
    while (start <= remaining.size()) {
        const std::size_t end = remaining.find('|', start);
        const std::string key = lower(trim(remaining.substr(start, end == std::string::npos ? end : end - start)));
        if (contains(text, key)) {
            return true;
        }
        if (end == std::string::npos) {
            break;
        }
        start = end + 1;
    }
    return false;
}

bool numeric_expression(const std::string& text)
{
    if (text.empty()) {
        return false;
    }
    return std::all_of(text.begin(), text.end(), [](unsigned char character) {
        return std::isdigit(character) || character == '+' || character == '-' ||
               character == '*' || character == '/' || character == '%' ||
               character == '(' || character == ')' || character == '.' ||
               character == ' ' || character == '\t';
    });
}

std::string travel_reason(const std::string& input)
{
    const std::string text = lower(input);
    if (!contains(text, "how far") && !contains(text, "distance")) {
        return {};
    }
    const std::string normalized = normalize_number_words(input);
    const std::vector<Number> values = extract_numbers(normalized);
    if (values.size() < 3) {
        return {};
    }

    std::vector<std::size_t> time_indices;
    std::size_t distance_index = values.size();
    std::string distance_unit = "miles";
    for (std::size_t index = 0; index < values.size(); ++index) {
        const std::string unit = unit_after(normalized, values[index]);
        if (unit_is(unit, {"hour", "hours", "hr", "hrs"})) {
            time_indices.push_back(index);
        } else if (unit_is(unit, {"mile", "miles", "km", "kilometre", "kilometres", "kilometer", "kilometers"})) {
            distance_index = index;
            if (unit_is(unit, {"km", "kilometre", "kilometres", "kilometer", "kilometers"})) {
                distance_unit = "kilometres";
            } else {
                distance_unit = "miles";
            }
        }
    }
    if (distance_index == values.size() || time_indices.size() < 2) {
        return {};
    }

    std::size_t target_index = time_indices.back();
    const std::string normalized_lower = lower(normalized);
    const std::size_t how_far = normalized_lower.find("how far");
    if (how_far != std::string::npos) {
        for (std::size_t index : time_indices) {
            if (values[index].begin > how_far) {
                target_index = index;
                break;
            }
        }
    }
    const std::size_t observed_index = target_index == time_indices.front()
                                           ? time_indices[1]
                                           : time_indices.front();
    const double distance = values[distance_index].value;
    const double time = values[observed_index].value;
    const double target_time = values[target_index].value;
    if (time == 0) {
        return "error: travel time cannot be zero";
    }
    const double speed = distance / time;
    const double result = speed * target_time;
    std::ostringstream output;
    output << "Step 1: speed = " << format_number(distance) << " / " << format_number(time)
           << " = " << format_number(speed) << " " << distance_unit << " per hour. "
           << "Step 2: distance = " << format_number(speed) << " * " << format_number(target_time)
           << " = " << format_number(result) << " " << distance_unit << ".";
    return output.str();
}

std::string conversion_reason(const std::string& input)
{
    const std::string text = lower(input);
    if (!contains(text, "convert")) {
        return {};
    }
    const std::string normalized = normalize_number_words(input);
    const std::vector<Number> values = extract_numbers(normalized);
    if (values.empty()) {
        return {};
    }
    const Number& number = values[0];
    const std::string from = unit_after(normalized, number);
    const std::string normalized_lower = lower(normalized);
    const std::size_t to = normalized_lower.find(" to ", number.end);
    if (to == std::string::npos) {
        return {};
    }
    std::size_t begin = to + 4;
    while (begin < normalized.size() && std::isspace(static_cast<unsigned char>(normalized[begin]))) {
        ++begin;
    }
    std::size_t end = begin;
    while (end < normalized.size() && std::isalpha(static_cast<unsigned char>(normalized[end]))) {
        ++end;
    }
    const std::string target = lower(normalized.substr(begin, end - begin));
    double result = 0;
    std::string target_unit;
    if (unit_is(from, {"km", "kilometre", "kilometres", "kilometer", "kilometers"}) &&
        (target == "mile" || target == "miles")) {
        result = number.value * 0.621371;
        target_unit = target;
    } else if (unit_is(from, {"mile", "miles"}) &&
               (target == "km" || target == "kilometre" || target == "kilometres" ||
                target == "kilometer" || target == "kilometers")) {
        result = number.value * 1.609344;
        target_unit = target;
    } else if (unit_is(from, {"minute", "minutes"}) &&
               (target == "hour" || target == "hours")) {
        result = number.value / 60.0;
        target_unit = target;
    } else if (unit_is(from, {"hour", "hours"}) &&
               (target == "minute" || target == "minutes")) {
        result = number.value * 60.0;
        target_unit = target;
    } else {
        return {};
    }
    std::ostringstream output;
    output << "Step 1: convert " << format_number(number.value) << " " << from << " to " << target_unit << ". "
           << "Step 2: result = " << format_number(result) << " " << target_unit << ".";
    return output.str();
}

std::string singular(std::string word)
{
    static const std::map<std::string, std::string> irregular = {
        {"mice", "mouse"}, {"children", "child"}, {"people", "person"},
        {"feet", "foot"}, {"teeth", "tooth"}, {"geese", "goose"}
    };
    const auto found = irregular.find(word);
    if (found != irregular.end()) {
        return found->second;
    }
    if (word.size() > 3 && word.compare(word.size() - 3, 3, "ies") == 0) {
        word.replace(word.size() - 3, 3, "y");
    } else if (word.size() > 1 && word.back() == 's') {
        word.pop_back();
    }
    return word;
}

bool same_subject(const std::string& category, const std::string& subject)
{
    return category == subject || singular(category) == subject || category == singular(subject);
}

std::string article_for(const std::string& word)
{
    if (word.empty()) {
        return "a";
    }
    const char first = word[0];
    return first == 'a' || first == 'e' || first == 'i' || first == 'o' || first == 'u' ? "an" : "a";
}

std::string syllogism(const std::string& input)
{
    const std::string original = trim(input);
    const std::string text = lower(original);
    const std::size_t all = text.find("all ");
    if (all != std::string::npos) {
        const std::size_t are = text.find(" are ", all + 4);
        const std::size_t period = are == std::string::npos ? std::string::npos : text.find('.', are + 5);
        if (period != std::string::npos) {
            std::size_t rest = period + 1;
            while (rest < text.size() && std::isspace(static_cast<unsigned char>(text[rest]))) {
                ++rest;
            }
            const std::size_t is = text.find(" is ", rest);
            if (is != std::string::npos) {
                const std::size_t subject_end = text.find('.', is + 4);
                const std::string category = trim(text.substr(all + 4, are - (all + 4)));
                const std::string predicate = trim(text.substr(are + 5, period - (are + 5)));
                const std::string name = trim(original.substr(rest, is - rest));
                std::string subject = trim(text.substr(is + 4, subject_end - (is + 4)));
                if (starts_with(subject, "a ")) {
                    subject = trim(subject.substr(2));
                } else if (starts_with(subject, "an ")) {
                    subject = trim(subject.substr(3));
                } else if (starts_with(subject, "the ")) {
                    subject = trim(subject.substr(4));
                }
                if (!category.empty() && !predicate.empty() && !name.empty() &&
                    same_subject(category, subject)) {
                    const std::string conclusion = singular(predicate);
                    return "Step 1: all " + category + " are " + predicate + ". Step 2: " +
                           name + " is " + article_for(subject) + " " + subject +
                           ". Therefore, " + name + " is " + article_for(conclusion) + " " + conclusion + ".";
                }
            }
        }
    }

    const std::size_t is = text.find(" is ");
    if (is != std::string::npos) {
        const std::size_t end = text.find('.', is + 4);
        const std::string name = trim(original.substr(0, is));
        std::string subject = trim(text.substr(is + 4, end - (is + 4)));
        if (starts_with(subject, "a ")) {
            subject = trim(subject.substr(2));
        } else if (starts_with(subject, "an ")) {
            subject = trim(subject.substr(3));
        }
        std::string predicate;
        if (subject == "cat" || subject == "dog") {
            predicate = "mammal";
        } else if (subject == "robin" || subject == "sparrow") {
            predicate = "bird";
        }
        if (!name.empty() && !predicate.empty()) {
            return "Step 1: a " + subject + " is a " + predicate + ". Step 2: " + name +
                   " is " + article_for(subject) + " " + subject + ". Therefore, " + name +
                   " is " + article_for(predicate) + " " + predicate + ".";
        }
    }
    return {};
}

struct Fact {
    const char* keys;
    const char* answer;
};

const Fact kFacts[] = {
    {"capital of italy", "The capital of Italy is Rome."},
    {"capital of germany", "The capital of Germany is Berlin."},
    {"capital of spain", "The capital of Spain is Madrid."},
    {"capital of greece", "The capital of Greece is Athens."},
    {"capital of portugal", "The capital of Portugal is Lisbon."},
    {"capital of norway", "The capital of Norway is Oslo."},
    {"capital of sweden", "The capital of Sweden is Stockholm."},
    {"capital of denmark", "The capital of Denmark is Copenhagen."},
    {"capital of netherlands", "The capital of the Netherlands is Amsterdam."},
    {"speed of sound", "The speed of sound in dry air at 20 degrees Celsius is about 343 metres per second."},
    {"avogadro", "Avogadro's number is approximately 6.022 × 10^23 particles per mole."},
    {"planck", "Planck's constant is approximately 6.626 × 10^-34 joule seconds."},
    {"dna", "DNA stores hereditary information in a double-helix structure."},
    {"photosynthesis", "Photosynthesis converts light energy into chemical energy in plants."},
    {"gravity", "Gravity attracts objects with mass; near Earth it gives objects weight."},
    {"http", "HTTP is a stateless application protocol for transferring hypertext resources."},
    {"tcp", "TCP provides ordered, reliable byte streams over an IP network."},
    {"udp", "UDP provides datagrams without TCP's reliability and ordering guarantees."},
    {"algorithm", "An algorithm is a finite procedure for solving a problem."},
    {"compiler", "A compiler translates source code into executable instructions."},
    {"operating system", "An operating system manages hardware, processes, files and system services."},
    {"apple silicon", "Apple silicon is Apple's family of ARM-based system-on-chip processors."},
    {"natural language processing", "Natural language processing uses computational methods to interpret human language."},
    {"machine learning", "Machine learning learns patterns from data; IfElse-70GB does not train a neural network."},
    {"capital of morocco", "The capital of Morocco is Rabat."},
    {"capital of kenya", "The capital of Kenya is Nairobi."},
    {"capital of new zealand", "The capital of New Zealand is Wellington."},
    {"capital of argentina", "The capital of Argentina is Buenos Aires."},
    {"capital of poland", "The capital of Poland is Warsaw."},
    {"capital of ireland", "The capital of Ireland is Dublin."},
    {"capital of iceland", "The capital of Iceland is Reykjavik."},
    {"capital of finland", "The capital of Finland is Helsinki."},
    {"chemical symbol for gold", "The chemical symbol for gold is Au."},
    {"chemical symbol for silver", "The chemical symbol for silver is Ag."},
    {"chemical symbol for oxygen", "The chemical symbol for oxygen is O."},
    {"chemical symbol for hydrogen", "The chemical symbol for hydrogen is H."},
    {"atomic number of carbon", "Carbon has atomic number 6."},
    {"boiling point of water", "Water boils at 100 degrees Celsius at standard atmospheric pressure."},
    {"freezing point of water", "Water freezes at 0 degrees Celsius at standard atmospheric pressure."},
    {"light year", "A light-year is the distance light travels in one year, about 9.46 trillion kilometres."},
    {"largest ocean", "The Pacific Ocean is the largest of Earth's five oceans."},
    {"who wrote pride and prejudice", "Jane Austen wrote Pride and Prejudice."},
    {"who painted the mona lisa", "Leonardo da Vinci painted the Mona Lisa."},
    {"world war ii end", "World War II ended in 1945."},
    {"value of pi", "Pi is approximately 3.14159 and is the ratio of a circle's circumference to its diameter."},
    {"euler number", "Euler's number e is approximately 2.71828."},
    {"what is a factorial", "A factorial multiplies a positive integer by all smaller positive integers; 5! = 120."},
    {"what is ram", "RAM is volatile memory used for temporarily storing data that a processor is actively using."},
    {"what is a kernel", "A kernel is the core of an operating system that manages hardware and system resources."},
    {"what is a hash table", "A hash table maps keys to values using a hash function and buckets."},
    {"what is big o", "Big-O notation describes how an algorithm's resource use grows as input size grows."},
    {"what is version control", "Version control tracks changes to files and supports branching, merging and history."},
    {"what is tls", "TLS protects data in transit by providing encryption and authentication for network connections."},
    {"what is dns", "DNS translates domain names into network addresses and related records."},
    {"what is an api", "An API is a defined interface through which software components communicate."}
};

struct CodeEntry {
    const char* keys;
    const char* answer;
};

const CodeEntry kCode[] = {
    {"reverse a string|reverse string", R"(C++ reverse string:
std::string reversed(std::string value) {
    std::size_t left = 0, right = value.size();
    while (left < right && left < --right) {
        std::swap(value[left++], value[right]);
    }
    return value;
})"},
    {"sort a list|sorting|sort values", R"(C++ sort:
#include <algorithm>
#include <vector>
void sort_values(std::vector<int>& values) {
    std::sort(values.begin(), values.end());
})"},
    {"factorial", R"(C++ factorial:
unsigned long long factorial(unsigned int n) {
    if (n <= 1) { return 1; } else { return n * factorial(n - 1); }
})"},
    {"binary search", R"(C++ binary search:
std::size_t binary_search(const std::vector<int>& values, int target) {
    std::size_t first = 0, last = values.size();
    while (first < last) {
        const std::size_t middle = first + (last - first) / 2;
        if (values[middle] == target) { return middle; }
        else if (values[middle] < target) { first = middle + 1; }
        else { last = middle; }
    }
    return values.size();
})"},
    {"linear search|linear search algorithm", R"(C++ linear search:
std::size_t linear_search(const std::vector<int>& values, int target) {
    for (std::size_t index = 0; index < values.size(); ++index) {
        if (values[index] == target) { return index; } else { continue; }
    }
    return values.size();
})"},
    {"fizz buzz|fizzbuzz", R"(C++ FizzBuzz:
for (int value = 1; value <= 15; ++value) {
    if (value % 15 == 0) { std::cout << "FizzBuzz"; }
    else if (value % 3 == 0) { std::cout << "Fizz"; }
    else if (value % 5 == 0) { std::cout << "Buzz"; }
    else { std::cout << value; }
    std::cout << '\n';
})"},
    {"palindrome|palindrome check", R"(C++ palindrome:
bool palindrome(const std::string& value) {
    std::size_t left = 0, right = value.size();
    while (left < right) {
        if (value[left++] != value[--right]) { return false; } else { continue; }
    }
    return true;
})"},
    {"array sum|sum an array", R"(C++ array sum:
int sum(const std::vector<int>& values) {
    int total = 0;
    for (int value : values) { total += value; }
    return total;
})"},
    {"fibonacci", R"(C++ Fibonacci:
unsigned long long fibonacci(unsigned int n) {
    if (n < 2) { return n; } else { return fibonacci(n - 1) + fibonacci(n - 2); }
})"},
    {"memory leak", "Check ownership, cleanup paths and smart-pointer lifetimes. A leak report should identify the allocation and the missing release."},
    {"off by one error", "Check loop bounds, inclusive versus exclusive ranges and the first and last valid indexes."},
    {"segmentation fault|segfault|null pointer", "Check pointer validity and array bounds before dereferencing. A debugger backtrace and the failing source line are the next useful evidence."},
    {"infinite loop", "Check the loop condition and every state update. Add a bounded test case that must terminate."},
    {"syntax error", "Read the compiler diagnostic from the first error, then check brackets, semicolons and declarations before later errors."}
};

}

std::string reason(const std::string& input)
{
    const std::string text = trim(input);
    if (text.empty()) {
        return {};
    }
    if (numeric_expression(text)) {
        std::string error;
        const std::string result = ifelse::evaluate(text, error);
        if (!error.empty()) {
            return "error: " + error;
        }
        return "Evaluated the expression with the local calculator: " + result;
    }
    if (std::string answer = conversion_reason(text); !answer.empty()) {
        return answer;
    }
    if (std::string answer = travel_reason(text); !answer.empty()) {
        return answer;
    }
    if (std::string answer = syllogism(text); !answer.empty()) {
        return answer;
    }
    return {};
}

unsigned int fact_count()
{
    return static_cast<unsigned int>(sizeof(kFacts) / sizeof(kFacts[0]));
}

std::string fact(const std::string& topic)
{
    const std::string text = lower(trim(topic));
    if (text.empty()) {
        return {};
    }
    for (const Fact& entry : kFacts) {
        if (matches_keys(text, entry.keys)) {
            return entry.answer;
        }
    }
    return {};
}

unsigned int code_count()
{
    return static_cast<unsigned int>(sizeof(kCode) / sizeof(kCode[0]));
}

std::string code(const std::string& topic)
{
    const std::string text = lower(trim(topic));
    if (text.empty()) {
        return {};
    }
    for (const CodeEntry& entry : kCode) {
        if (matches_keys(text, entry.keys)) {
            return entry.answer;
        }
    }
    return {};
}

std::string conversation(const std::string& input)
{
    const std::string text = lower(trim(input));
    if (contains(text, "what can you do") || contains(text, "help me")) {
        return "I can evaluate arithmetic, solve supported word problems and syllogisms, recall in-process memory, and show local C++ guidance. I do not use a neural network or runtime API.";
    }
    if (contains(text, "who are you") || contains(text, "your name")) {
        return "I am IfElse-70GB Frontier Edition, a local conditional-logic parody with handwritten expert rules.";
    }
    if (contains(text, "how are you")) {
        return "All expert modules are nominal, except for the amount of source code.";
    }
    if (contains(text, "hello") || contains(text, "hi") || contains(text, "hey")) {
        return "Hello. I am ready to branch on your behalf.";
    }
    if (contains(text, "joke") || contains(text, "funny")) {
        return "There are two kinds of programmers: those who use else and those who also use else.";
    }
    return {};
}

std::string respond(const std::string& input)
{
    const std::string text = trim(input);
    if (text.empty()) {
        return {};
    }
    if (numeric_expression(text)) {
        std::string error;
        const std::string result = ifelse::evaluate(text, error);
        if (error.empty()) {
            return "=> " + result;
        }
    }
    if (std::string answer = reason(text); !answer.empty()) {
        return answer;
    }
    const std::string lowered = lower(text);
    const bool code_request = (contains(lowered, "write") || contains(lowered, "code") ||
                               contains(lowered, "program") || contains(lowered, "debug")) &&
                              (contains(lowered, "function") || contains(lowered, "code") ||
                               contains(lowered, "program") || contains(lowered, "fault") ||
                               contains(lowered, "loop") || contains(lowered, "error"));
    if (code_request) {
        if (std::string answer = code(text); !answer.empty()) {
            return answer;
        }
    }
    if (std::string answer = fact(text); !answer.empty()) {
        return answer;
    }
    if (std::string answer = conversation(text); !answer.empty()) {
        return answer;
    }
    return {};
}

}
}
