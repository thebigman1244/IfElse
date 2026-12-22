#include "ifelse14.h"

#include <cstdlib>
#include <iostream>
#include <sstream>
#include <string>

namespace {

std::string join_arguments(int argc, char** argv, int first)
{
    std::string result;
    for (int index = first; index < argc; ++index) {
        if (!result.empty()) {
            result += ' ';
        }
        result += argv[index];
    }
    return result;
}

void print_help(const ifelse14::Engine& engine)
{
    std::cout << engine.help() << '\n';
}

}

int main(int argc, char** argv)
{
    ifelse14::Engine engine;
    if (argc > 1) {
        const std::string command = argv[1];
        if (command == "--help" || command == "-h" || command == "help") {
            print_help(engine);
            return 0;
        }
        if (command == "--version" || command == "version") {
            std::cout << "IfElse-14GB 2.0.0 (local conditional parody)\n";
            return 0;
        }
        if (command == "--calc" || command == "calc") {
            std::cout << engine.calculate(join_arguments(argc, argv, 2)) << '\n';
            return 0;
        }
        if (command == "--fact" || command == "fact") {
            std::cout << engine.fact(join_arguments(argc, argv, 2)) << '\n';
            return 0;
        }
        if (command == "--code" || command == "code") {
            std::cout << engine.code(join_arguments(argc, argv, 2)) << '\n';
            return 0;
        }
        if (command == "--reason" || command == "reason") {
            std::cout << engine.reason(join_arguments(argc, argv, 2)) << '\n';
            return 0;
        }
        if (command == "--context" || command == "context") {
            std::cout << engine.context() << '\n';
            return 0;
        }
        if (command == "--stats" || command == "stats") {
            std::cout << engine.stats() << '\n';
            return 0;
        }
        if (command == "--catalog" || command == "catalog") {
            if (argc != 4) {
                std::cerr << "usage: ifelse-14gb --catalog MODULE VALUE\n";
                return 2;
            }
            const unsigned int module = static_cast<unsigned int>(std::strtoul(argv[2], nullptr, 10));
            const unsigned long long value = std::strtoull(argv[3], nullptr, 10);
            std::cout << engine.catalog(module, value) << '\n';
            return 0;
        }
        std::cout << engine.respond(join_arguments(argc, argv, 1)) << '\n';
        return 0;
    }

    std::cout << "IfElse-14GB: local conditionals, zero neural networks.\n";
    std::cout << "Type /help for commands or /quit to leave.\n";
    std::string line;
    while (true) {
        std::cout << "ifelse14> " << std::flush;
        if (!std::getline(std::cin, line)) {
            break;
        }
        if (line == "/quit" || line == "quit" || line == "exit") {
            break;
        }
        if (line == "/help" || line == "help") {
            print_help(engine);
        } else if (line.rfind("/calc ", 0) == 0) {
            std::cout << engine.calculate(line.substr(6)) << '\n';
        } else if (line.rfind("/fact ", 0) == 0) {
            std::cout << engine.respond(line.substr(6)) << '\n';
        } else if (line.rfind("/code ", 0) == 0) {
            std::cout << engine.code(line.substr(6)) << '\n';
        } else if (line.rfind("/reason ", 0) == 0) {
            std::cout << engine.reason(line.substr(8)) << '\n';
        } else if (line.rfind("/remember ", 0) == 0) {
            std::cout << engine.respond("remember " + line.substr(10)) << '\n';
        } else if (line.rfind("/forget ", 0) == 0) {
            std::cout << engine.respond("forget " + line.substr(8)) << '\n';
        } else if (line == "/context" || line == "context") {
            std::cout << engine.context() << '\n';
        } else if (line.rfind("/catalog ", 0) == 0) {
            std::istringstream input(line.substr(9));
            unsigned int module = 0;
            unsigned long long value = 0;
            if (input >> module >> value) {
                std::cout << engine.catalog(module, value) << '\n';
            } else {
                std::cout << "Usage: /catalog MODULE VALUE\n";
            }
        } else if (line == "/stats" || line == "stats") {
            std::cout << engine.stats() << '\n';
        } else if (!line.empty() && line[0] == '/') {
            std::cout << "Unknown command. Type /help.\n";
        } else {
            std::cout << engine.respond(line) << '\n';
        }
    }
    return 0;
}
