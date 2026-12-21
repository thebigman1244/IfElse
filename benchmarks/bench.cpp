#include "ifelse.h"
#include "smoke.h"

#include <chrono>
#include <cstdint>
#include <iomanip>
#include <iostream>
#include <string>

namespace {

using Clock = std::chrono::steady_clock;

double milliseconds(Clock::time_point start)
{
    return std::chrono::duration<double, std::milli>(Clock::now() - start).count();
}

}

int main()
{
    ifelse::Engine engine;
    std::uint64_t checksum = 0;
    const int calculation_iterations = 50000;
    const int conversation_iterations = 10000;
    const int smoke_iterations = 10000;

    auto start = Clock::now();
    for (int index = 0; index < calculation_iterations; ++index) {
        checksum += engine.calculate("2+3*4").size();
    }
    double calculation_ms = milliseconds(start);

    start = Clock::now();
    for (int index = 0; index < conversation_iterations; ++index) {
        checksum += engine.respond("hello").size();
    }
    double conversation_ms = milliseconds(start);

    start = Clock::now();
    for (int index = 0; index < smoke_iterations; ++index) {
        checksum ^= ifelse_smoke(static_cast<unsigned long long>(index));
    }
    double smoke_ms = milliseconds(start);

    std::cout << std::fixed << std::setprecision(3)
              << "benchmark=ifelse-local\n"
              << "calculation_iterations=" << calculation_iterations << '\n'
              << "calculation_elapsed_ms=" << calculation_ms << '\n'
              << "calculations_per_second=" << (calculation_iterations * 1000.0 / calculation_ms) << '\n'
              << "conversation_iterations=" << conversation_iterations << '\n'
              << "conversation_elapsed_ms=" << conversation_ms << '\n'
              << "conversations_per_second=" << (conversation_iterations * 1000.0 / conversation_ms) << '\n'
              << "generated_smoke_iterations=" << smoke_iterations << '\n'
              << "generated_smoke_elapsed_ms=" << smoke_ms << '\n'
              << "generated_smoke_calls_per_second=" << (smoke_iterations * 1000.0 / smoke_ms) << '\n'
              << "checksum=" << checksum << '\n';
    return 0;
}
