#include "catalog_runtime.h"

#ifdef IFELSE70
#include "ifelse70.h"
namespace engine_namespace = ifelse70;
#define IFELSE_FAMILY_NAME "ifelse-70gb"
#elif defined(IFELSE32)
#include "ifelse32.h"
namespace engine_namespace = ifelse32;
#define IFELSE_FAMILY_NAME "ifelse-32gb"
#elif defined(IFELSE14)
#include "ifelse14.h"
namespace engine_namespace = ifelse14;
#define IFELSE_FAMILY_NAME "ifelse-14gb"
#else
#include "ifelse.h"
namespace engine_namespace = ifelse;
#define IFELSE_FAMILY_NAME "ifelse-3gb"
#endif

#include <chrono>
#include <cstdint>
#include <iostream>
#include <string>
#include <sys/resource.h>

namespace {

using Clock = std::chrono::steady_clock;

double milliseconds(Clock::time_point start)
{
    return std::chrono::duration<double, std::milli>(Clock::now() - start).count();
}

double max_rss_kib()
{
    struct rusage usage {};
    if (getrusage(RUSAGE_SELF, &usage) != 0) {
        return -1;
    }
#if defined(__APPLE__)
    return static_cast<double>(usage.ru_maxrss) / 1024.0;
#else
    return static_cast<double>(usage.ru_maxrss);
#endif
}

}

int main()
{
    const unsigned int modules = ifelse_catalog_module_count();
    if (modules == 0) {
        std::cerr << "full catalog is not available\n";
        return 2;
    }
    const unsigned long long first = ifelse_catalog(0, 42);
    const unsigned long long second = ifelse_catalog(0, 42);
    if (first != second) {
        std::cerr << "catalog determinism failure\n";
        return 3;
    }

    engine_namespace::Engine engine;
    const std::string sample = engine.respond("hello");
    if (sample.find("full-catalog module=") == std::string::npos) {
        std::cerr << "chat is not connected to the full catalog\n";
        return 4;
    }

    std::uint64_t checksum = first;
    const int response_iterations = 100;
    auto start = Clock::now();
    for (int index = 0; index < response_iterations; ++index) {
        checksum += engine.respond("hello").size();
    }
    const double response_ms = milliseconds(start);

    const int catalog_iterations = 500;
    start = Clock::now();
    for (int index = 0; index < catalog_iterations; ++index) {
        checksum ^= ifelse_catalog(0, static_cast<unsigned long long>(index));
    }
    const double catalog_ms = milliseconds(start);

    std::cout << "family_benchmark=" << IFELSE_FAMILY_NAME << '\n'
              << "catalog_modules=" << modules << '\n'
              << "response_iterations=" << response_iterations << '\n'
              << "response_elapsed_ms=" << response_ms << '\n'
              << "responses_per_second=" << (response_ms > 0 ? response_iterations * 1000.0 / response_ms : 0) << '\n'
              << "catalog_iterations=" << catalog_iterations << '\n'
              << "catalog_elapsed_ms=" << catalog_ms << '\n'
              << "catalog_calls_per_second=" << (catalog_ms > 0 ? catalog_iterations * 1000.0 / catalog_ms : 0) << '\n'
              << "max_rss_kib=" << max_rss_kib() << '\n'
              << "catalog_determinism=ok\n"
              << "chat_catalog_integration=ok\n"
              << "checksum=" << checksum << '\n';
    return 0;
}
