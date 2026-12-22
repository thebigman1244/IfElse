#include <cstdlib>
#include <iostream>

#ifndef IFELSE32_FUNCTION
#define IFELSE32_FUNCTION ifelse_module_00000
#endif

extern unsigned long long IFELSE32_FUNCTION(unsigned long long x);

int main(int argc, char** argv)
{
    if (argc != 2) {
        return 2;
    }
    std::cout << IFELSE32_FUNCTION(std::strtoull(argv[1], nullptr, 10)) << '\n';
    return 0;
}
