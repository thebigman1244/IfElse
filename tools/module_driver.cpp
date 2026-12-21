#include <cstdlib>
#include <iostream>

#ifndef TEST_MODULE
#define TEST_MODULE ifelse_module_00000
#endif

unsigned long long TEST_MODULE(unsigned long long value);

int main(int argc, char** argv)
{
    if (argc != 2) {
        std::cerr << "usage: module_driver VALUE\n";
        return 2;
    }
    unsigned long long value = std::strtoull(argv[1], nullptr, 10);
    std::cout << TEST_MODULE(value) << '\n';
    return 0;
}
