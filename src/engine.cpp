#include "ifelse.h"

#include "calculator.h"
#include "knowledge_catalog.h"
#include "catalog_runtime.h"

#include <algorithm>
#include <cctype>
#include <sstream>

extern "C" int ifelse_c_bridge(int value);

namespace ifelse {
namespace {

struct Knowledge {
    const char* keys;
    const char* answer;
};

const Knowledge kKnowledge[] = {
    {"capital of france|paris|france", "The capital of France is Paris. The croissants have declined to comment."},
    {"capital of japan|tokyo|japan", "The capital of Japan is Tokyo."},
    {"capital of australia|canberra|australia", "The capital of Australia is Canberra, not Sydney."},
    {"water formula|h2o|water", "Water is H2O: two hydrogen atoms and one oxygen atom."},
    {"speed of light|light speed", "The speed of light in vacuum is 299,792,458 metres per second."},
    {"python|snake", "IfElse-3GB contains no Python. The snake has been conditionally excluded."},
    {"neural network|neural|machine learning|training", "There is no neural network here. Every decision is a local if or else."},
    {"api|internet|online", "The CLI does not call an API or the internet at runtime."},
    {"two plus two|2+2|2 + 2", "Two plus two is four. This is the control group."},
    {"zero", "Zero is a number, and also a very committed else branch."},
    {"one plus one|1+1|1 + 1", "One plus one is two."},
    {"moon|lunar", "The Moon is Earth's natural satellite. It is not, as far as this program knows, cheese."},
    {"sun|solar", "The Sun is a star. It is also the reason this CLI needs no solar-powered API."},
    {"earth|planet", "Earth is the third planet from the Sun."},
    {"mars|red planet", "Mars is called the Red Planet because of iron minerals in its soil."},
    {"human|person|people", "A human is a person. The conditional oracle has no opinion on lunch."},
    {"dog|canine|puppy", "A dog is a canine. A good boy or girl may be selected by else."},
    {"cat|feline|kitten", "A cat is a feline. The cat has requested a separate if branch."},
    {"computer|cpu|processor", "A computer executes instructions. This one executes conditionals with unusual confidence."},
    {"programming|code|compiler", "A compiler translates source code into executable instructions."},
    {"rust|cargo|rustc", "Rust is a systems programming language. Rustc is available for the optional smoke test."},
    {"c++|cpp|cplus", "C++ is a general-purpose programming language with a strong interest in branches."},
    {"c language|c programming", "C is a procedural programming language. The C bridge is tiny and functional."},
    {"algorithm|algorithmic", "An algorithm is a finite procedure for solving a problem."},
    {"if statement|if else|conditional", "An if statement chooses a branch; an else statement chooses what happens when the if does not."},
    {"recursion|recursive", "Recursion is when a function calls itself, usually with a smaller problem and a clear exit."},
    {"loop|iteration", "A loop repeats instructions. IfElse-3GB prefers if/else but does not reject loops."},
    {"binary|bit|bits", "Binary uses digits zero and one."},
    {"hexadecimal|hex", "Hexadecimal uses sixteen digits, traditionally zero through nine and A through F."},
    {"byte|kilobyte|gigabyte", "A byte is eight bits. One gigabyte is commonly one billion bytes in decimal storage."},
    {"github|git|repository", "Git tracks changes. GitHub hosts repositories. Neither is needed by the CLI at runtime."},
    {"benchmark|benchmarking|performance", "A benchmark measures an operation. It does not make the operation less ridiculous."},
    {"release|github release|asset", "A release asset is a downloadable file. This project caps each packaged asset at 64 MiB."},
    {"budget|cost|spending", "The optional API budget guard reserves pending attempts before spending is allowed."},
    {"hello|hi|hey", "Hello. You have entered a program made mostly of decisions."},
    {"how are you|how's it going", "Functioning within expected parameter bounds. The else branch is feeling optimistic."},
    {"who are you|your name|what are you", "I am IfElse-3GB, a local conditional-logic parody with no neural network."},
    {"joke|funny| laughter", "Why did the if statement break up with else? It needed space to make its own decisions."},
    {"thank you|thanks", "You are welcome. Please do not feed the conditionals after midnight."},
    {"goodbye|bye|farewell", "Goodbye. The else branch will remain here, as else branches do."}
};

bool contains(const std::string& text, const std::string& needle)
{
    return !needle.empty() && text.find(needle) != std::string::npos;
}

bool matches(const std::string& text, const char* keys)
{
    std::string remaining(keys);
    std::size_t start = 0;
    while (start <= remaining.size()) {
        std::size_t end = remaining.find('|', start);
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

std::string catalog_suffix(const std::string& text)
{
    const unsigned int modules = ifelse_catalog_module_count();
    if (modules == 0) {
        return {};
    }
    unsigned long long hash = 1469598103ULL;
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
    std::string result = evaluate(trim(expression), error);
    if (!error.empty()) {
        return "error: " + error;
    }
    return result;
}

std::string Engine::fact(const std::string& topic) const
{
    std::string text = lower(trim(topic));
    if (text.empty()) {
        return "Ask for a topic, for example: /fact capital of France";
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

std::string Engine::chat(const std::string& input) const
{
    std::string text = lower(trim(input));
    if (contains(text, "hello") || contains(text, "hi") || contains(text, "hey")) {
        return "Hello. I am ready to branch on your behalf.";
    } else if (contains(text, "how are you")) {
        return "All systems nominal, except for the amount of source code.";
    } else if (contains(text, "who are you") || contains(text, "your name")) {
        return "IfElse-3GB. A parody model with a compact CLI and an enormous conditional catalog.";
    } else if (contains(text, "joke") || contains(text, "funny")) {
        return "There are two kinds of programmers: those who use else and those who also use else.";
    } else if (contains(text, "calculate") || contains(text, "math")) {
        return "Use /calc followed by an expression, such as /calc (8+4)*2.";
    } else if (contains(text, "help")) {
        return help();
    } else {
        unsigned long long hash = 1469598103U;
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

std::string Engine::respond(const std::string& input) const
{
    std::string text = trim(input);
    if (text.empty()) {
        return "Say something, calculate something, or type /help.";
    }
    if (numeric_expression(text)) {
        std::string error;
        std::string result = evaluate(text, error);
        if (error.empty()) {
            return "=> " + result;
        }
    }
    std::string answer = fact(text);
    if (answer.find("No hardcoded fact matched") == std::string::npos) {
        return answer + catalog_suffix(text);
    }
    return chat(text) + catalog_suffix(text);
}

std::string Engine::help() const
{
    return "Commands:\n"
           "  /calc EXPRESSION   evaluate + - * / % and parentheses\n"
           "  /fact TOPIC        search hardcoded knowledge\n"
           "  /catalog M VALUE   execute a generated catalog module\n"
           "  /stats             show local runtime information\n"
           "  /help              show this help\n"
           "  /quit              exit\n"
           "Other text is answered by local conditional conversation.";
}

std::string Engine::stats() const
{
    std::ostringstream output;
    const unsigned int curated = sizeof(kKnowledge) / sizeof(kKnowledge[0]);
    const unsigned int generated = ifelse_catalog_fact_count();
    const unsigned int catalog_modules = ifelse_catalog_module_count();
    const char* catalog_backend = ifelse_catalog_backend();
    output << "mode=local\n"
           << "neural_network=no\n"
           << "runtime_api_calls=0\n"
           << "knowledge_entries=" << curated + generated << '\n'
           << "curated_knowledge_entries=" << curated << '\n'
           << "generated_knowledge_entries=" << generated << '\n'
           << "catalog_modules=" << catalog_modules << '\n'
           << "catalog_mode=" << catalog_backend << '\n'
           << "c_bridge_self_test=" << (ifelse_c_bridge(2) == 6 ? "ok" : "failed") << '\n'
           << "catalog=" << (catalog_modules == 0 ? "unavailable" : "linked");
    return output.str();
}

}
