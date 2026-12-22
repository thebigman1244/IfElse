#ifndef IFELSE32_EXPERT_H
#define IFELSE32_EXPERT_H

#include <string>

namespace ifelse32 {
namespace expert {

std::string respond(const std::string& input);
std::string reason(const std::string& input);
std::string fact(const std::string& topic);
std::string code(const std::string& topic);
std::string conversation(const std::string& input);

}
}

#endif
