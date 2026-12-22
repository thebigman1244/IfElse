#include "router.h"

#include "catalog_runtime.h"

#include <algorithm>
#include <cctype>
#include <cstdint>
#include <string>

namespace ifelse70 {
namespace router {
namespace {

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

std::uint64_t hash_text(const std::string& text)
{
    std::uint64_t hash = 14695981039ULL;
    for (unsigned char character : text) {
        hash = (hash ^ character) * 1099511628211ULL;
    }
    return hash;
}

}

const char* name(Expert expert)
{
    switch (expert) {
        case Expert::conversation: return "conversation";
        case Expert::knowledge: return "knowledge";
        case Expert::mathematics: return "mathematics";
        case Expert::programming: return "programming";
        case Expert::reasoning: return "reasoning";
    }
    return "conversation";
}

Decision route(const std::string& input)
{
    const std::string text = lower(input);
    int scores[5] = {0, 0, 0, 0, 0};

    if (contains(text, "hello") || contains(text, "hi") || contains(text, "hey") ||
        contains(text, "how are you") || contains(text, "who are you") ||
        contains(text, "joke") || contains(text, "what can you do")) {
        scores[0] += 4;
    }
    if (contains(text, "capital") || contains(text, "water formula") ||
        contains(text, "speed of") || contains(text, "dna") ||
        contains(text, "photosynthesis") || contains(text, "gravity") ||
        contains(text, "prime number") || contains(text, "fact") ||
        contains(text, "chemical") || contains(text, "atomic") ||
        contains(text, "boiling") || contains(text, "freezing") ||
        contains(text, "light year") || contains(text, "ocean") ||
        contains(text, "pride") || contains(text, "mona lisa") ||
        contains(text, "world war") || contains(text, "value of pi") ||
        contains(text, "ram") || contains(text, "kernel") ||
        contains(text, "hash table") || contains(text, "big o") ||
        contains(text, "version control") || contains(text, "tls") ||
        contains(text, "dns") || contains(text, "api") ||
        contains(text, "knowledge")) {
        scores[1] += 5;
    }
    if (numeric_expression(text) || contains(text, "calc") || contains(text, "math") ||
        contains(text, "arithmetic") || contains(text, "expression") ||
        contains(text, "equation") || contains(text, "plus") ||
        contains(text, "minus") || contains(text, "multiply") ||
        contains(text, "divide")) {
        scores[2] += 6;
    }
    const bool code_request = (contains(text, "write") || contains(text, "code") ||
                               contains(text, "program") || contains(text, "debug")) &&
                              (contains(text, "function") || contains(text, "code") ||
                               contains(text, "program") || contains(text, "fault") ||
                               contains(text, "loop") || contains(text, "error") ||
                               contains(text, "pointer"));
    if (code_request || contains(text, "factorial") || contains(text, "binary search") ||
        contains(text, "reverse string") || contains(text, "compiler") ||
        contains(text, "linear search") || contains(text, "fizz") ||
        contains(text, "palindrome") || contains(text, "array sum") ||
        contains(text, "memory leak") || contains(text, "off by one") ||
        contains(text, "syntax error")) {
        scores[3] += 7;
    }
    if (contains(text, "reason") || contains(text, "how far") ||
        contains(text, "distance") || contains(text, "multi-step") ||
        contains(text, "all ") || contains(text, "premise") ||
        contains(text, "syllogism") || contains(text, "train") ||
        contains(text, "bike") || contains(text, "convert") ||
        contains(text, "kilometre") || contains(text, "kilometer") ||
        contains(text, "minute")) {
        scores[4] += 6;
    }

    int highest = 0;
    int tied = 0;
    for (int score : scores) {
        highest = std::max(highest, score);
    }
    for (int score : scores) {
        if (score == highest) {
            ++tied;
        }
    }

    Decision decision{Expert::conversation, static_cast<unsigned int>(highest), 0, 0, 0, false};
    if (highest == 0) {
        decision.expert = Expert::conversation;
    } else {
        int selected = 0;
        for (int index = 0; index < 5; ++index) {
            if (scores[index] == highest) {
                selected = index;
                break;
            }
        }
        decision.expert = static_cast<Expert>(selected);
    }

    const unsigned int modules = ifelse_catalog_module_count();
    if (modules > 0 && (highest == 0 || tied > 1)) {
        const std::uint64_t hash = hash_text(input);
        const unsigned int module = static_cast<unsigned int>(hash % modules);
        const unsigned long long value = hash ^ (hash >> 17) ^ 0x9e3779b9U;
        const unsigned long long result = ifelse_catalog(module, value);
        decision.catalog_module = module;
        decision.catalog_value = value;
        decision.catalog_result = result;
        decision.used_catalog = true;
        if (highest == 0) {
            decision.expert = static_cast<Expert>(result % 5);
        } else {
            int choice = static_cast<int>(result % static_cast<unsigned int>(tied));
            for (int index = 0; index < 5; ++index) {
                if (scores[index] == highest) {
                    if (choice == 0) {
                        decision.expert = static_cast<Expert>(index);
                        break;
                    }
                    --choice;
                }
            }
        }
    }
    return decision;
}

}
}
