#include <algorithm>
#include <chrono>
#include <cerrno>
#include <fcntl.h>
#include <iostream>
#include <numeric>
#include <vector>
#include <sys/wait.h>
#include <unistd.h>

namespace {

using Clock = std::chrono::steady_clock;

double run_once(const char* executable)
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
        execl(executable, executable, "hello", static_cast<char*>(nullptr));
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

}

int main(int argc, char** argv)
{
    if (argc != 2) {
        std::cerr << "usage: response_latency EXECUTABLE\n";
        return 2;
    }
    std::vector<double> samples;
    for (int index = 0; index < 10; ++index) {
        const double sample = run_once(argv[1]);
        if (sample < 0) {
            std::cerr << "response process failed\n";
            return 1;
        }
        samples.push_back(sample);
    }
    const double first = samples.front();
    const double total = std::accumulate(samples.begin(), samples.end(), 0.0);
    std::sort(samples.begin(), samples.end());
    std::cout << "response_latency_runs=10\n"
              << "first_response_us=" << first << '\n'
              << "response_average_us=" << total / samples.size() << '\n'
              << "response_min_us=" << samples.front() << '\n'
              << "response_max_us=" << samples.back() << '\n';
    return 0;
}
