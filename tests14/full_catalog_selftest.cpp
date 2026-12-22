#include "catalog_runtime.h"
#include "ifelse14.h"

#include <cstdint>
#include <iostream>
#include <string>
#include <sys/resource.h>

int main()
{
    const unsigned int modules = ifelse_catalog_module_count();
    if (modules == 0) {
        std::cerr << "full catalog is not available\n";
        return 2;
    }

    std::uint64_t checksum = 0;
    for (unsigned int module = 0; module < modules; ++module) {
        const unsigned long long first = ifelse_catalog(module, 42);
        const unsigned long long second = ifelse_catalog(module, 42);
        if (first != second || std::string(ifelse_catalog_backend()) == "unavailable") {
            std::cerr << "nondeterministic or unavailable module=" << module << '\n';
            return 1;
        }
        checksum ^= first + static_cast<std::uint64_t>(module) * 1099511628211ULL;
    }

    std::uint64_t hash = 14695981039ULL;
    for (unsigned char character : std::string("hello")) {
        hash = (hash ^ character) * 1099511628211ULL;
    }
    const unsigned int response_module = static_cast<unsigned int>(hash % modules);
    const unsigned long long response_value = hash ^ (hash >> 17) ^ 0x9e3779b9U;
    const unsigned long long response_result = ifelse_catalog(response_module, response_value);
    const std::string expected = "full-catalog module=" + std::to_string(response_module) +
                                 " result=" + std::to_string(response_result);
    ifelse14::Engine engine;
    if (engine.respond("hello").find(expected) == std::string::npos) {
        std::cerr << "chat response does not match direct catalog result\n";
        return 5;
    }

    struct rusage usage {};
    double rss_kib = -1;
    if (getrusage(RUSAGE_SELF, &usage) == 0) {
#if defined(__APPLE__)
        rss_kib = static_cast<double>(usage.ru_maxrss) / 1024.0;
#else
        rss_kib = static_cast<double>(usage.ru_maxrss);
#endif
    }
    std::cout << "full_catalog_selftest=ok modules=" << modules
              << " checksum=" << checksum << " max_rss_kib=" << rss_kib
              << " chat_catalog_integration=ok\n";
    return 0;
}
