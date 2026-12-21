#include <algorithm>
#include <cctype>
#include <fstream>
#include <iostream>
#include <string>
#include <vector>

namespace {

struct Entry {
    std::string keyword;
    std::string answer;
};

std::string display(std::string text)
{
    if (!text.empty()) {
        text[0] = static_cast<char>(std::toupper(static_cast<unsigned char>(text[0])));
    }
    return text;
}

}

int main()
{
    const char* subjects[] = {
        "conditional badger", "else penguin", "hexadecimal turnip", "recursive raccoon",
        "unsigned walrus", "binary bison", "modulo moose", "pointer platypus",
        "branch banana", "null narwhal", "lexical lemur", "stack salmon",
        "heap hamster", "compiler capybara", "linker lynx", "bytecode bison",
        "overflow otter", "sentinel sparrow", "template tiger", "lambda llama",
        "mutex manatee", "kernel newt", "pipeline panda", "cache cheetah",
        "parser parrot", "serializer salamander", "debugger degu", "profiler pangolin",
        "assembler armadillo", "fortran ferret", "cobol caiman", "assembly ant"
    };
    const char* predicates[] = {
        "prefers if branches", "owns a tiny compiler", "has a conditional heart",
        "keeps else in a drawer", "speaks only in branches", "counts in hexadecimal",
        "wraps every integer", "uses unsigned optimism", "has a recursive hat",
        "owns a stack of snacks", "lives in a heap", "links every friend",
        "emits bytecode", "overflows politely", "uses sentinels", "creates templates",
        "writes lambdas", "locks a mutex", "boots a kernel", "runs pipelines",
        "caches secrets", "parses everything", "serializes socks", "debugs itself",
        "profiles naps", "assembles music", "writes COBOL", "speaks assembly",
        "prefers fortran", "has no Python", "uses no API", "runs locally",
        "owns a benchmark", "ships a release", "reads source", "writes source",
        "tests itself", "has a model card", "documents architecture", "ignores whitespace",
        "avoids comments", "duplicates nothing", "branches constantly", "calculates quickly",
        "answers questions", "tells jokes", "holds conversations", "knows forty facts",
        "knows two thousand facts", "has a tiny budget", "reserves retries",
        "checks pending requests", "enforces limits", "prints checksums", "packages assets",
        "runs on consumer hardware", "dreams in if else", "has an extensive catalog",
        "is extremely overengineered", "is a revolutionary frontier model", "has a tiny else",
        "branches without fear", "ships conditional software", "is mostly if"
    };

    std::vector<Entry> entries;
    unsigned int index = 0;
    for (const char* subject : subjects) {
        for (const char* predicate : predicates) {
            Entry entry;
            entry.keyword = std::string(subject) + " " + predicate;
            entry.answer = display(subject) + " " + predicate + ". Parody response " +
                           std::to_string(index) + ".";
            entries.push_back(entry);
            ++index;
        }
    }
    std::sort(entries.begin(), entries.end(), [](const Entry& left, const Entry& right) {
        if (left.keyword.size() != right.keyword.size()) {
            return left.keyword.size() > right.keyword.size();
        }
        return left.keyword < right.keyword;
    });

    std::ofstream output("src/knowledge_catalog.cpp", std::ios::binary | std::ios::trunc);
    if (!output) {
        std::cerr << "cannot write knowledge catalog\n";
        return 1;
    }
    output << "#include <cstring>\nconst char* ifelse_catalog_fact(const char* topic) {\n";
    for (std::size_t position = 0; position < entries.size(); ++position) {
        output << (position == 0 ? "if" : "else if")
               << " (std::strstr(topic,\"" << entries[position].keyword
               << "\") != 0) { return \"" << entries[position].answer << "\"; }\n";
    }
    output << "else { return 0; }\n}\n"
           << "unsigned int ifelse_catalog_fact_count() { return "
           << entries.size() << "U; }\n";
    std::cout << "generated_knowledge_entries=" << entries.size() << '\n';
    return 0;
}
