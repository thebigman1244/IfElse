#if !defined(__APPLE__) && !defined(_GNU_SOURCE)
#define _GNU_SOURCE
#endif

#include "catalog_runtime.h"

#include <dlfcn.h>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <string>
#include <vector>

namespace {

using CountFunction = unsigned int (*)();
using CatalogFunction = unsigned long long (*)(unsigned int, unsigned long long);

void* library_handle = nullptr;
CountFunction count_function = nullptr;
CatalogFunction catalog_function = nullptr;
bool load_attempted = false;
const int library_anchor = 0;

#if defined(__APPLE__)
const char* library_name = "libifelse_catalog.dylib";
#else
const char* library_name = "libifelse_catalog.so";
#endif

std::string library_directory()
{
    Dl_info information {};
    if (dladdr(static_cast<const void*>(&library_anchor), &information) != 0 &&
        information.dli_fname != nullptr) {
        std::string path = information.dli_fname;
        const std::size_t separator = path.find_last_of("/\\");
        if (separator != std::string::npos) {
            return path.substr(0, separator + 1);
        }
    }
    return {};
}

bool load_library()
{
    if (load_attempted) {
        return library_handle != nullptr;
    }
    load_attempted = true;

    std::vector<std::string> candidates;
    const char* override_path = std::getenv("IFELSE_CATALOG_PATH");
    if (override_path != nullptr && *override_path != '\0') {
        candidates.push_back(override_path);
    }
    const std::string directory = library_directory();
    if (!directory.empty()) {
        candidates.push_back(directory + library_name);
    }
    candidates.push_back(library_name);
    candidates.push_back("build/" + std::string(library_name));

    for (const std::string& candidate : candidates) {
        library_handle = dlopen(candidate.c_str(), RTLD_LAZY | RTLD_LOCAL);
        if (library_handle != nullptr) {
            break;
        }
    }
    if (library_handle == nullptr) {
        const char* error = dlerror();
        std::fprintf(stderr, "ifelse catalog unavailable: %s\n", error == nullptr ? "load failed" : error);
        return false;
    }

    void* count_symbol = dlsym(library_handle, "ifelse_catalog_module_count");
    void* catalog_symbol = dlsym(library_handle, "ifelse_catalog");
    if (count_symbol == nullptr || catalog_symbol == nullptr) {
        std::fprintf(stderr, "ifelse catalog is missing required symbols\n");
        dlclose(library_handle);
        library_handle = nullptr;
        return false;
    }
    static_assert(sizeof(count_function) == sizeof(count_symbol), "function pointer size mismatch");
    static_assert(sizeof(catalog_function) == sizeof(catalog_symbol), "function pointer size mismatch");
    std::memcpy(&count_function, &count_symbol, sizeof(count_function));
    std::memcpy(&catalog_function, &catalog_symbol, sizeof(catalog_function));
    return true;
}

}

const char* ifelse_catalog_backend()
{
    if (library_handle != nullptr) {
        return "dynamic";
    }
    return load_attempted ? "unavailable" : "dynamic-pending";
}

unsigned int ifelse_catalog_module_count()
{
    if (!load_library()) {
        return 0;
    }
    return count_function();
}

unsigned long long ifelse_catalog(unsigned int module, unsigned long long value)
{
    if (!load_library()) {
        return 0;
    }
    return catalog_function(module, value);
}
