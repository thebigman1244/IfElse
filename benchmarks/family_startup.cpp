#include <algorithm>
#include <cerrno>
#include <chrono>
#include <fcntl.h>
#include <iostream>
#include <numeric>
#include <string>
#include <sys/wait.h>
#include <unistd.h>
#include <vector>

namespace {

using Clock = std::chrono::steady_clock;

double run_once(const std::string& executable, bool catalog)
{
    const auto start = Clock::now();
    const pid_t child = fork();
    if (child == 0) {
        const int null_output = open("/dev/null", O_WRONLY);
        if (null_output >= 0) {
            dup2(null_output, STDOUT_FILENO);
            dup2(null_output, STDERR_FILENO);
            if (null_output > STDERR_FILENO) {
                close(null_output);
            }
        }
        if (catalog) {
            execl(executable.c_str(), executable.c_str(), "--catalog", "0", "42",
                  static_cast<char*>(nullptr));
        } else {
            execl(executable.c_str(), executable.c_str(), "--version",
                  static_cast<char*>(nullptr));
        }
        _exit(127);
    }
    if (child < 0) {
        return -1;
    }

    int status = 0;
    pid_t waited = 0;
    do {
        waited = waitpid(child, &status, 0);
    } while (waited < 0 && errno == EINTR);
    const auto end = Clock::now();
    if (waited != child || !WIFEXITED(status) || WEXITSTATUS(status) != 0) {
        return -1;
    }
    return std::chrono::duration<double, std::micro>(end - start).count();
}

bool measure(const std::string& executable, bool catalog, int iterations)
{
    std::vector<double> samples;
    for (int index = 0; index < iterations; ++index) {
        const double sample = run_once(executable, catalog);
        if (sample < 0) {
            return false;
        }
        samples.push_back(sample);
    }
    std::sort(samples.begin(), samples.end());
    const double total = std::accumulate(samples.begin(), samples.end(), 0.0);
    std::cout << "startup_mode=" << (catalog ? "first_catalog_call" : "launcher") << '\n'
              << "startup_runs=" << iterations << '\n'
              << "startup_average_us=" << total / iterations << '\n'
              << "startup_min_us=" << samples.front() << '\n'
              << "startup_max_us=" << samples.back() << '\n';
    return true;
}

}

int main(int argc, char** argv)
{
    if (argc != 2) {
        std::cerr << "usage: family_startup EXECUTABLE\n";
        return 2;
    }
    if (!measure(argv[1], false, 20) || !measure(argv[1], true, 3)) {
        std::cerr << "startup benchmark failed\n";
        return 1;
    }
    return 0;
}
