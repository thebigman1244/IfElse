#include "smoke.h"

#include <iostream>

int main()
{
    unsigned long long first = ifelse_smoke(42);
    unsigned long long second = ifelse_smoke(42);
    if (first != second) {
        return 1;
    }
    std::cout << "catalog_smoke=ok value=" << first << '\n';
    return 0;
}
