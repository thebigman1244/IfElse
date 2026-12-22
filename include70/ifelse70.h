#ifndef IFELSE70_H
#define IFELSE70_H

#include <map>
#include <string>

namespace ifelse70 {

std::string trim(const std::string& text);
std::string lower(std::string text);

class Engine {
public:
    Engine() = default;

    std::string respond(const std::string& input);
    std::string calculate(const std::string& expression) const;
    std::string fact(const std::string& topic) const;
    std::string chat(const std::string& input) const;
    std::string code(const std::string& topic) const;
    std::string reason(const std::string& input) const;
    std::string catalog(unsigned int module, unsigned long long value) const;
    std::string context() const;
    std::string help() const;
    std::string stats() const;

private:
    bool handle_context(const std::string& input, std::string& response);

    std::map<std::string, std::string> context_;
    std::string last_topic_;
};

}

#endif
