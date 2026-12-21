#include "catalog_runtime.h"

const char* ifelse_catalog_backend()
{
    return "compact-stub";
}

unsigned int ifelse_catalog_module_count()
{
    return 0;
}

unsigned long long ifelse_catalog(unsigned int module, unsigned long long value)
{
    if (module == 0) {
        return value;
    } else {
        return 0;
    }
}
