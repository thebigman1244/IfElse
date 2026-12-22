#!/bin/sh
set -eu

root=${IFELSE3_ROOT:-$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)}
cd "$root"
binary=build/family_bench3
dynamic=build/catalog_dynamic.o
library=build/libifelse_catalog.so
if [ "$(uname -s)" = "Darwin" ]; then
    library=build/libifelse_catalog.dylib
fi
if [ ! -f "$dynamic" ] || [ ! -f "$library" ]; then
    echo "missing 3 GB dynamic runtime or catalog; run make full first" >&2
    exit 1
fi
dl_libs=
if [ "$(uname -s)" != "Darwin" ]; then
    dl_libs=-ldl
fi
if [ ! -f "$binary" ] || [ benchmarks/family_bench.cpp -nt "$binary" ] || \
   [ include/ifelse.h -nt "$binary" ] || [ "$dynamic" -nt "$binary" ] || \
   [ build/engine.o -nt "$binary" ] || [ build/calculator.o -nt "$binary" ] || \
   [ build/knowledge_catalog.o -nt "$binary" ] || [ build/c_bridge.o -nt "$binary" ]; then
    temporary="$binary.tmp.$$"
    rm -f "$temporary"
    ${CXX:-c++} -std=c++17 -O2 -g0 -Iinclude -Isrc \
        benchmarks/family_bench.cpp build/engine.o build/calculator.o \
        build/knowledge_catalog.o build/c_bridge.o "$dynamic" $dl_libs -o "$temporary"
    mv "$temporary" "$binary"
fi
startup=build/family_startup
if [ ! -f "$startup" ] || [ benchmarks/family_startup.cpp -nt "$startup" ]; then
    temporary="$startup.tmp.$$"
    rm -f "$temporary"
    ${CXX:-c++} -std=c++17 -O2 -g0 benchmarks/family_startup.cpp -o "$temporary"
    mv "$temporary" "$startup"
fi
tools/build_full_selftest.sh
printf 'family_bench_binary=%s\nfamily_startup_binary=%s\nfull_selftest_binary=build/full_catalog_selftest\n' "$binary" "$startup"
