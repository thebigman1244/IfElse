#ifndef IFELSE70_EXPERT_H
#define IFELSE70_EXPERT_H

#include <string>

namespace ifelse70 {
namespace expert {

std::string respond(const std::string& input);
unsigned int fact_count();
unsigned int code_count();
std::string reason(const std::string& input);
std::string fact(const std::string& topic);
std::string code(const std::string& topic);
std::string conversation(const std::string& input);

}
}

#endif
