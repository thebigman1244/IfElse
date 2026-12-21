#!/bin/sh
set -eu

root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$root"
binary=build/full_bench
dynamic=build/catalog_dynamic.o
library=build/libifelse_catalog.so
if [ "$(uname -s)" = "Darwin" ]; then
    library=build/libifelse_catalog.dylib
fi
if [ ! -f "$dynamic" ] || [ ! -f "$library" ]; then
    echo "missing dynamic runtime or catalog library; run make full first" >&2
    exit 1
fi
dl_libs=
if [ "$(uname -s)" != "Darwin" ]; then
    dl_libs=-ldl
fi
if [ ! -f "$binary" ] || [ benchmarks/full_bench.cpp -nt "$binary" ] || [ include/ifelse.h -nt "$binary" ] || \
   [ src/catalog_runtime.h -nt "$binary" ] || [ "$dynamic" -nt "$binary" ] || \
   [ build/engine.o -nt "$binary" ] || [ build/calculator.o -nt "$binary" ] || \
   [ build/knowledge_catalog.o -nt "$binary" ] || [ build/c_bridge.o -nt "$binary" ]; then
    temporary="$binary.tmp.$$"
    rm -f "$temporary"
    ${CXX:-c++} -std=c++17 -O2 -g0 -Iinclude -Isrc \
        benchmarks/full_bench.cpp build/engine.o build/calculator.o \
        build/knowledge_catalog.o build/c_bridge.o "$dynamic" $dl_libs -o "$temporary"
    mv "$temporary" "$binary"
fi
printf 'full_bench_binary=%s\n' "$binary"
