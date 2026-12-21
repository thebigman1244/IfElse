#ifndef IFELSE_CATALOG_RUNTIME_H
#define IFELSE_CATALOG_RUNTIME_H

#ifdef __cplusplus
extern "C" {
#endif

const char* ifelse_catalog_backend();
unsigned int ifelse_catalog_module_count();
unsigned long long ifelse_catalog(unsigned int module, unsigned long long value);

#ifdef __cplusplus
}
#endif

#endif
