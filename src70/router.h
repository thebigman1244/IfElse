#ifndef IFELSE70_ROUTER_H
#define IFELSE70_ROUTER_H

#include <cstddef>
#include <string>

namespace ifelse70 {
namespace router {

enum class Expert {
    conversation = 0,
    knowledge = 1,
    mathematics = 2,
    programming = 3,
    reasoning = 4
};

struct Decision {
    Expert expert;
    unsigned int score;
    unsigned int catalog_module;
    unsigned long long catalog_value;
    unsigned long long catalog_result;
    bool used_catalog;
};

Decision route(const std::string& input);
const char* name(Expert expert);

}
}

#endif
