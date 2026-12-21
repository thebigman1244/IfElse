#include <cstdlib>
#include <iostream>

extern "C" unsigned long long ifelse_catalog(unsigned int module, unsigned long long value);

int main(int argc, char** argv)
{
    if (argc != 3) {
        std::cerr << "usage: catalog_driver MODULE VALUE\n";
        return 2;
    }
    unsigned long module = std::strtoul(argv[1], nullptr, 10);
    unsigned long long value = std::strtoull(argv[2], nullptr, 10);
    std::cout << ifelse_catalog(static_cast<unsigned int>(module), value) << '\n';
    return 0;
}
