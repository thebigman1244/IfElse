#if !defined(__APPLE__) && !defined(_GNU_SOURCE)
#define _GNU_SOURCE
#endif

#include "catalog_runtime.h"
#include "shards.h"

#include <dlfcn.h>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <string>
#include <sys/stat.h>
#include <vector>

namespace {

using CatalogFunction = unsigned long long (*)(unsigned int, unsigned long long);

void* current_handle = nullptr;
CatalogFunction current_function = nullptr;
unsigned int current_shard = 0xffffffffU;
unsigned int failed_shard = 0xffffffffU;
const int library_anchor = 0;

std::string shard_file_name(unsigned int shard)
{
    char buffer[128];
#if defined(__APPLE__)
    std::snprintf(buffer, sizeof(buffer), "libifelse70_shard_%02u.dylib", shard);
#else
    std::snprintf(buffer, sizeof(buffer), "libifelse70_shard_%02u.so", shard);
#endif
    return buffer;
}

std::string shard_symbol(unsigned int shard)
{
    char buffer[128];
    std::snprintf(buffer, sizeof(buffer), "ifelse70_shard_%02u", shard);
    return buffer;
}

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

bool is_directory(const std::string& path)
{
    struct stat information {};
    return stat(path.c_str(), &information) == 0 && S_ISDIR(information.st_mode);
}

void unload_current()
{
    if (current_handle != nullptr) {
        dlclose(current_handle);
    }
    current_handle = nullptr;
    current_function = nullptr;
    current_shard = 0xffffffffU;
}

bool load_shard(unsigned int shard)
{
    if (current_handle != nullptr && current_shard == shard) {
        return true;
    }
    if (failed_shard == shard) {
        return false;
    }
    unload_current();

    const std::string file_name = shard_file_name(shard);
    std::vector<std::string> candidates;
    const char* override_path = std::getenv("IFELSE_CATALOG_PATH");
    if (override_path != nullptr && *override_path != '\0') {
        const std::string override(override_path);
        if (is_directory(override)) {
            candidates.push_back(override + "/" + file_name);
        } else if (shard == 0) {
            candidates.push_back(override);
        }
    }
    const std::string directory = library_directory();
    if (!directory.empty()) {
        candidates.push_back(directory + file_name);
        candidates.push_back(directory + "shards/" + file_name);
    }
    candidates.push_back("build70/shards/" + file_name);
    candidates.push_back(file_name);

    for (const std::string& candidate : candidates) {
        void* handle = dlopen(candidate.c_str(), RTLD_LAZY | RTLD_LOCAL);
        if (handle == nullptr) {
            continue;
        }
        void* symbol = dlsym(handle, shard_symbol(shard).c_str());
        if (symbol == nullptr) {
            dlclose(handle);
            continue;
        }
        CatalogFunction function = nullptr;
        static_assert(sizeof(function) == sizeof(symbol), "function pointer size mismatch");
        std::memcpy(&function, &symbol, sizeof(function));
        current_handle = handle;
        current_function = function;
        current_shard = shard;
        failed_shard = 0xffffffffU;
        return true;
    }

    failed_shard = shard;
    const char* error = dlerror();
    std::fprintf(stderr, "ifelse70 shard %u unavailable: %s\n", shard,
                 error == nullptr ? "load failed" : error);
    return false;
}

}

const char* ifelse_catalog_backend()
{
    return failed_shard == 0xffffffffU ? "dynamic-shards" : "unavailable";
}

unsigned int ifelse_catalog_module_count()
{
    return ifelse70_module_count;
}

unsigned long long ifelse_catalog(unsigned int module, unsigned long long value)
{
    if (module >= ifelse70_module_count) {
        return 0;
    }
    unsigned int shard = 0;
    while (shard + 1 < ifelse70_shard_count && module >= ifelse70_shard_offsets[shard + 1]) {
        ++shard;
    }
    if (!load_shard(shard)) {
        return 0;
    }
    return current_function(module - ifelse70_shard_offsets[shard], value);
}
