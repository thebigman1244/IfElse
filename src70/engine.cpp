#include "ifelse70.h"

#include "calculator.h"
#include "catalog_runtime.h"
#include "knowledge_catalog.h"
#include "expert.h"
#include "router.h"

#include <algorithm>
#include <cerrno>
#include <cctype>
#include <cmath>
#include <cstdint>
#include <cstdlib>
#include <iomanip>
#include <sstream>
#include <vector>

extern "C" int ifelse_c_bridge(int value);

namespace ifelse70 {
namespace {

struct Knowledge {
    const char* keys;
    const char* answer;
};

const Knowledge kKnowledge[] = {
    {"capital of france|paris|france", "The capital of France is Paris."},
    {"capital of japan|tokyo|japan", "The capital of Japan is Tokyo."},
    {"capital of australia|canberra|australia", "The capital of Australia is Canberra, not Sydney."},
    {"capital of canada|ottawa|canada", "The capital of Canada is Ottawa."},
    {"capital of brazil|brasilia|brazil", "The capital of Brazil is Brasília."},
    {"capital of india|new delhi|india", "The capital of India is New Delhi."},
    {"capital of china|beijing|china", "The capital of China is Beijing."},
    {"capital of egypt|cairo|egypt", "The capital of Egypt is Cairo."},
    {"water formula|h2o|water", "Water is H2O: two hydrogen atoms and one oxygen atom."},
    {"speed of light|light speed", "The speed of light in vacuum is 299,792,458 metres per second."},
    {"moon|lunar", "The Moon is Earth's natural satellite."},
    {"sun|solar", "The Sun is a star."},
    {"earth|third planet", "Earth is the third planet from the Sun."},
    {"mars|red planet", "Mars is called the Red Planet because of iron minerals in its soil."},
    {"dna|deoxyribonucleic", "DNA stands for deoxyribonucleic acid and stores hereditary information."},
    {"photosynthesis", "Photosynthesis lets plants convert light energy into chemical energy."},
    {"gravity", "Gravity is the attraction between masses with mass."},
    {"prime number|prime", "A prime number is greater than one and has exactly two positive divisors."},
    {"fibonacci", "The Fibonacci sequence starts 0, 1, 1, 2, 3, 5; each later term is the sum of the previous two."},
    {"two plus two|2+2|2 + 2", "Two plus two is four."},
    {"one plus one|1+1|1 + 1", "One plus one is two."},
    {"zero", "Zero is a number, and also a very committed else branch."},
    {"python|snake", "IfElse-70GB contains no Python runtime. The snake has been conditionally excluded."},
    {"neural network|neural|machine learning|training", "There is no neural network here. Every decision is a local if or else."},
    {"api|internet|online", "The CLI does not call an API or the internet at runtime."},
    {"dog|canine|puppy", "A dog is a canine."},
    {"cat|feline|kitten", "A cat is a feline."},
    {"computer|cpu|processor", "A computer executes instructions."},
    {"programming|code|compiler", "A compiler translates source code into executable instructions."},
    {"rust|cargo|rustc", "Rust is a systems programming language."},
    {"c++|cpp|cplus", "C++ is a general-purpose programming language."},
    {"c language|c programming", "C is a procedural programming language."},
    {"algorithm|algorithmic", "An algorithm is a finite procedure for solving a problem."},
    {"if statement|if else|conditional", "An if statement chooses a branch; an else statement chooses what happens when the if does not."},
    {"recursion|recursive", "Recursion is when a function calls itself with a smaller problem and a clear exit."},
    {"loop|iteration", "A loop repeats instructions."},
    {"binary|bit|bits", "Binary uses digits zero and one."},
    {"hexadecimal|hex", "Hexadecimal uses sixteen digits, traditionally zero through nine and A through F."},
    {"byte|kilobyte|gigabyte", "A byte is eight bits. One gigabyte is commonly one billion bytes in decimal storage."},
    {"github|git|repository", "Git tracks changes. GitHub hosts repositories."},
    {"benchmark|benchmarking|performance", "A benchmark measures an operation."},
    {"release|github release|asset", "A release asset is a downloadable file."},
    {"budget|cost|spending", "The optional API budget guard reserves pending attempts before spending is allowed."},
    {"hello|hi|hey", "Hello. You have entered a program made mostly of decisions."},
    {"how are you|how's it going", "Functioning within expected parameter bounds."},
    {"who are you|your name|what are you", "I am IfElse-70GB, a local conditional-logic parody."},
    {"joke|funny", "Why did the if statement break up with else? It needed space to make its own decisions."},
    {"thank you|thanks", "You are welcome."},
    {"goodbye|bye|farewell", "Goodbye. The else branch will remain here."}
};

struct CodeEntry {
    const char* keys;
    const char* answer;
};

const CodeEntry kCode[] = {
    {"factorial", R"(C++ factorial:
unsigned long long factorial(unsigned int n) {
    if (n <= 1) { return 1; } else { return n * factorial(n - 1); }
})"},
    {"fibonacci", R"(C++ Fibonacci:
unsigned long long fibonacci(unsigned int n) {
    if (n < 2) { return n; } else { return fibonacci(n - 1) + fibonacci(n - 2); }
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
    {"hello world|hello", R"(C++ hello world:
#include <iostream>
int main() {
    std::cout << "Hello, world!" << std::endl;
})"},
    {"reverse string|reverse", R"(C++ reverse string:
std::string reversed(std::string value) {
    std::size_t left = 0, right = value.size();
    while (left < right && left < --right) {
        std::swap(value[left++], value[right]);
    }
    return value;
})"},
    {"sort|sorting", R"(C++ sort:
#include <algorithm>
#include <vector>
void sort_values(std::vector<int>& values) {
    std::sort(values.begin(), values.end());
})"}
};

struct ReasonEntry {
    const char* keys;
    const char* answer;
};

const ReasonEntry kReason[] = {
    {"tom is a cat|all cats are mammals", "Step 1: the hardcoded premise says all cats are mammals. Step 2: Tom is a cat. Therefore, Tom is a mammal."},
    {"fibonacci", "Step 1: start with 0 and 1. Step 2: add the previous two terms. Step 3: the sequence begins 0, 1, 1, 2, 3, 5."},
    {"binary search", "Step 1: keep a sorted range. Step 2: inspect its middle. Step 3: discard the half that cannot contain the target."},
    {"if then|syllogism", "A valid syllogism needs a true premise and a valid conclusion. If all cats are mammals and Tom is a cat, then Tom is a mammal."}
};

bool contains(const std::string& text, const std::string& needle)
{
    return !needle.empty() && text.find(needle) != std::string::npos;
}

bool starts_with(const std::string& text, const std::string& prefix)
{
    return text.size() >= prefix.size() && text.compare(0, prefix.size(), prefix) == 0;
}

bool matches(const std::string& text, const char* keys)
{
    std::string remaining(keys);
    std::size_t start = 0;
    while (start <= remaining.size()) {
        const std::size_t end = remaining.find('|', start);
        std::string key = remaining.substr(start, end == std::string::npos ? end : end - start);
        key = lower(trim(key));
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

std::vector<double> extract_numbers(const std::string& text)
{
    std::vector<double> values;
    const char* position = text.c_str();
    while (*position != '\0') {
        char* end = nullptr;
        errno = 0;
        const double value = std::strtod(position, &end);
        if (end != position && errno != ERANGE && std::isfinite(value)) {
            values.push_back(value);
            position = end;
        } else {
            ++position;
        }
    }
    return values;
}

std::string catalog_suffix(const std::string& text)
{
    const unsigned int modules = ifelse_catalog_module_count();
    if (modules == 0) {
        return {};
    }
    std::uint64_t hash = 14695981039ULL;
    for (unsigned char character : text) {
        hash = (hash ^ character) * 1099511628211ULL;
    }
    const unsigned int module = static_cast<unsigned int>(hash % modules);
    const unsigned long long value = hash ^ (hash >> 17) ^ 0x9e3779b9U;
    const unsigned long long result = ifelse_catalog(module, value);
    std::ostringstream output;
    output << " [full-catalog module=" << module << " result=" << result
           << (result % 2 == 0 ? " if]" : " else]");
    return output.str();
}

}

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

std::string Engine::calculate(const std::string& expression) const
{
    std::string error;
    const std::string result = ifelse::evaluate(trim(expression), error);
    if (!error.empty()) {
        return "error: " + error;
    }
    return result;
}

std::string Engine::fact(const std::string& topic) const
{
    const std::string text = lower(trim(topic));
    if (text.empty()) {
        return "Ask for a topic, for example: /fact capital of France";
    }
    if (std::string answer = expert::fact(text); !answer.empty()) {
        return answer;
    }
    const char* generated = ifelse_catalog_fact(text.c_str());
    if (generated != nullptr) {
        return generated;
    }
    for (const Knowledge& entry : kKnowledge) {
        if (matches(text, entry.keys)) {
            return entry.answer;
        }
    }
    return "No hardcoded fact matched that topic. The catalog remains emotionally unavailable.";
}

std::string Engine::code(const std::string& topic) const
{
    const std::string text = lower(trim(topic));
    if (text.empty()) {
        return "Ask for a code topic, for example: /code factorial";
    }
    if (std::string answer = expert::code(text); !answer.empty()) {
        return answer;
    }
    for (const CodeEntry& entry : kCode) {
        if (matches(text, entry.keys)) {
            return entry.answer;
        }
    }
    return "No hardcoded code snippet matched that topic.";
}

std::string Engine::reason(const std::string& input) const
{
    if (std::string answer = expert::reason(input); !answer.empty()) {
        return answer;
    }
    const std::string text = lower(trim(input));
    if (text.empty()) {
        return "Ask for a reasoning problem, for example: /reason a train travels 60 miles in 2 hours, how far in 5 hours";
    }
    if (numeric_expression(text)) {
        std::string error;
        const std::string result = ifelse::evaluate(text, error);
        if (!error.empty()) {
            return "error: " + error;
        }
        return "Evaluated the expression with the local calculator: " + result;
    }
    if (contains(text, "train") || contains(text, "how far")) {
        const std::vector<double> values = extract_numbers(text);
        if (values.size() >= 3) {
            if (values[1] == 0) {
                return "error: travel time cannot be zero";
            }
            const double speed = values[0] / values[1];
            const double distance = speed * values[2];
            std::ostringstream output;
            output << std::setprecision(12)
                   << "Step 1: speed = " << values[0] << " / " << values[1] << " = " << speed
                   << " miles per hour. Step 2: distance = " << speed << " * " << values[2]
                   << " = " << distance << " miles.";
            return output.str();
        }
    }
    for (const ReasonEntry& entry : kReason) {
        if (matches(text, entry.keys)) {
            return entry.answer;
        }
    }
    return "No hardcoded reasoning rule matched that problem.";
}

std::string Engine::catalog(unsigned int module, unsigned long long value) const
{
    const unsigned int modules = ifelse_catalog_module_count();
    if (modules == 0) {
        return "catalog=compact-stub";
    }
    if (module >= modules) {
        return "error: module out of range";
    }
    std::ostringstream output;
    output << "module=" << module << " value=" << value
           << " result=" << ifelse_catalog(module, value);
    return output.str();
}

bool Engine::handle_context(const std::string& input, std::string& response)
{
    const std::string text = lower(trim(input));
    const auto normalize_key = [](std::string key) {
        key = lower(trim(key));
        if (starts_with(key, "my ")) {
            key = trim(key.substr(3));
        } else if (starts_with(key, "the ")) {
            key = trim(key.substr(4));
        }
        std::replace(key.begin(), key.end(), ' ', '_');
        std::replace(key.begin(), key.end(), '-', '_');
        return key;
    };
    if (text == "forget all" || text == "clear context") {
        context_.clear();
        last_topic_.clear();
        response = "Context cleared.";
        return true;
    }
    if (starts_with(text, "remember ")) {
        const std::string statement = trim(input).substr(9);
        const std::string statement_lower = lower(statement);
        std::string key = "note";
        std::string value = statement;
        const std::size_t is = statement_lower.find(" is ");
        const std::size_t equals = statement.find('=');
        if (starts_with(statement_lower, "i like ")) {
            key = "like";
            value = statement.substr(7);
        } else if (is != std::string::npos) {
            key = statement.substr(0, is);
            value = statement.substr(is + 4);
        } else if (equals != std::string::npos) {
            key = statement.substr(0, equals);
            value = statement.substr(equals + 1);
        }
        key = normalize_key(key);
        value = trim(value);
        if (key.empty() || value.empty()) {
            response = "Cannot remember an empty key or value.";
        } else if (context_.find(key) == context_.end() && context_.size() >= 128) {
            response = "Context is full; forget a key before adding another.";
        } else {
            context_[key] = value;
            response = "Remembered " + key + ": " + value;
        }
        return true;
    }
    if (text == "what do you remember" || text == "context") {
        response = context();
        return true;
    }
    std::string recall_key;
    if (starts_with(text, "what is my ")) {
        recall_key = text.substr(11);
    } else if (starts_with(text, "what's my ")) {
        recall_key = text.substr(10);
    }
    if (!recall_key.empty()) {
        recall_key = normalize_key(recall_key);
        const auto found = context_.find(recall_key);
        if (found == context_.end()) {
            if (recall_key == "name") {
                response = "I do not remember your name.";
            } else if (recall_key == "favorite_color") {
                response = "I do not remember your favorite color.";
            } else {
                response = "I do not remember " + recall_key + ".";
            }
        } else if (recall_key == "name") {
            response = "Your name is " + found->second + ".";
        } else if (recall_key == "favorite_color") {
            response = "Your favorite color is " + found->second + ".";
        } else {
            response = "I remember " + recall_key + ": " + found->second;
        }
        return true;
    }
    if (starts_with(text, "what is ") || starts_with(text, "what's ")) {
        const std::size_t prefix = starts_with(text, "what is ") ? 8 : 7;
        recall_key = normalize_key(text.substr(prefix));
        const auto found = context_.find(recall_key);
        if (found != context_.end()) {
            response = "I remember " + recall_key + ": " + found->second;
            return true;
        }
    }
    if (starts_with(text, "forget ")) {
        const std::string key = normalize_key(trim(input).substr(7));
        if (!key.empty()) {
            context_.erase(key);
        }
        response = "Forgot context key: " + key;
        return true;
    }
    if (text == "what did you just discuss") {
        response = last_topic_.empty() ? "I have not discussed a topic yet." : "The last topic was: " + last_topic_;
        return true;
    }
    return false;
}

std::string Engine::chat(const std::string& input) const
{
    if (std::string answer = expert::conversation(input); !answer.empty()) {
        return answer;
    }
    const std::string text = lower(trim(input));
    if (contains(text, "hello") || contains(text, "hi") || contains(text, "hey")) {
        return "Hello. I am ready to branch on your behalf.";
    } else if (contains(text, "how are you")) {
        return "All systems nominal, except for the amount of source code.";
    } else if (contains(text, "who are you") || contains(text, "your name")) {
        return "IfElse-70GB. A parody model with sharded conditional libraries and a compact CLI.";
    } else if (contains(text, "joke") || contains(text, "funny")) {
        return "There are two kinds of programmers: those who use else and those who also use else.";
    } else if (contains(text, "calculate") || contains(text, "math")) {
        return "Use /calc followed by an expression, such as /calc (8+4)*2.";
    } else if (contains(text, "help")) {
        return help();
    } else {
        std::uint64_t hash = 1469598103U;
        for (unsigned char character : text) {
            hash = (hash ^ character) * 16777619U;
        }
        if (hash % 3 == 0) {
            return "If you say so. Else, I have no further information.";
        } else if (hash % 3 == 1) {
            return "That input has been routed to a highly specific conditional dead end.";
        } else {
            return "I do not know that yet, but I can absolutely make a branch about it.";
        }
    }
}

std::string Engine::respond(const std::string& input)
{
    const std::string text = trim(input);
    if (text.empty()) {
        return "Say something, calculate something, or type /help.";
    }
    std::string response;
    if (handle_context(text, response)) {
        return response;
    }

    const router::Decision decision = router::route(text);
    std::string answer;
    switch (decision.expert) {
        case router::Expert::mathematics:
            if (numeric_expression(text)) {
                std::string error;
                const std::string result = ifelse::evaluate(text, error);
                if (error.empty()) {
                    answer = "=> " + result;
                }
            }
            break;
        case router::Expert::reasoning: {
            answer = reason(text);
            if (answer.find("No hardcoded reasoning rule") != std::string::npos) {
                answer.clear();
            }
            break;
        }
        case router::Expert::programming: {
            answer = code(text);
            if (answer.find("No hardcoded code snippet") != std::string::npos) {
                answer.clear();
            }
            break;
        }
        case router::Expert::knowledge: {
            answer = fact(text);
            if (answer.find("No hardcoded fact matched") != std::string::npos) {
                answer.clear();
            }
            break;
        }
        case router::Expert::conversation:
            answer = chat(text);
            break;
    }

    if (answer.empty()) {
        answer = expert::respond(text);
    }
    if (answer.empty()) {
        answer = fact(text);
        if (answer.find("No hardcoded fact matched") != std::string::npos) {
            answer.clear();
        }
    }
    if (answer.empty()) {
        answer = reason(text);
        if (answer.find("No hardcoded reasoning rule") != std::string::npos) {
            answer.clear();
        }
    }
    if (answer.empty()) {
        answer = code(text);
        if (answer.find("No hardcoded code snippet") != std::string::npos) {
            answer.clear();
        }
    }
    if (answer.empty()) {
        answer = chat(text);
    }
    last_topic_ = text;
    return answer + catalog_suffix(text);
}

std::string Engine::context() const
{
    if (context_.empty()) {
        return "Context is empty.";
    }
    std::ostringstream output;
    for (const auto& entry : context_) {
        output << entry.first << "=" << entry.second << '\n';
    }
    return output.str();
}

std::string Engine::help() const
{
    return "Commands:\n"
           "  /calc EXPRESSION   evaluate + - * / % and parentheses\n"
           "  /fact TOPIC        search local expert knowledge\n"
           "  /code TOPIC        show a local C++ snippet or debugging guidance\n"
           "  /reason PROBLEM    apply local arithmetic or reasoning rules\n"
           "  /catalog M VALUE   execute a generated catalog module\n"
           "  /context           show in-memory remembered values\n"
           "  /stats             show local runtime information\n"
           "  /help              show this help\n"
           "  /quit              exit\n"
           "Ordinary text uses conditional conversation and the generated catalog.\n"
           "Try: remember my name is Ada; then ask: what is my name";
}

std::string Engine::stats() const
{
    std::ostringstream output;
    const unsigned int curated = sizeof(kKnowledge) / sizeof(kKnowledge[0]);
    const unsigned int generated = ifelse_catalog_fact_count();
    const unsigned int code_snippets = sizeof(kCode) / sizeof(kCode[0]);
    const unsigned int catalog_modules = ifelse_catalog_module_count();
    output << "model=IfElse-70GB\n"
           << "mode=local\n"
           << "neural_network=no\n"
           << "runtime_api_calls=0\n"
           << "knowledge_entries=" << curated + generated << '\n'
           << "curated_knowledge_entries=" << curated << '\n'
           << "generated_knowledge_entries=" << generated << '\n'
           << "expert_fact_entries=" << expert::fact_count() << '\n'
           << "code_snippets=" << code_snippets << '\n'
           << "expert_code_entries=" << expert::code_count() << '\n'
           << "context_entries=" << context_.size() << '\n'
           << "expert_modules=conversation,knowledge,mathematics,programming,reasoning,memory\n"
           << "reasoning=local-expert-rules\n"
           << "router=keyword-score+catalog-tie-break\n"
           << "catalog_role=dynamic-fallback-and-parity-dispatch\n"
           << "catalog_modules=" << catalog_modules << '\n'
           << "catalog_mode=" << ifelse_catalog_backend() << '\n'
           << "c_bridge_self_test=" << (ifelse_c_bridge(2) == 6 ? "ok" : "failed") << '\n'
           << "catalog=" << (catalog_modules == 0 ? "unavailable" : "available");
    return output.str();
}

}
