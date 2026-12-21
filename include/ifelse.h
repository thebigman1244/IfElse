#ifndef IFELSE_H
#define IFELSE_H

#include <string>

namespace ifelse {

std::string trim(const std::string& text);
std::string lower(std::string text);

class Engine {
public:
    Engine() = default;

    std::string respond(const std::string& input) const;
    std::string calculate(const std::string& expression) const;
    std::string fact(const std::string& topic) const;
    std::string chat(const std::string& input) const;
    std::string catalog(unsigned int module, unsigned long long value) const;
    std::string help() const;
    std::string stats() const;
};

}

#endif
