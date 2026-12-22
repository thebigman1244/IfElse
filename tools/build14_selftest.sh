#!/bin/sh
set -eu

root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$root"
binary=build14/full_catalog_selftest14
dynamic=build14/catalog_dynamic14.o
if [ ! -f "$dynamic" ] || [ ! -d build14/shards ]; then
    echo "missing dynamic runtime or shard directory; run make -f Makefile14 full first" >&2
    exit 1
fi
dl_libs=
if [ "$(uname -s)" != "Darwin" ]; then
    dl_libs=-ldl
fi
if [ ! -f "$binary" ] || [ tests14/full_catalog_selftest.cpp -nt "$binary" ] || \
   [ src/catalog_runtime.h -nt "$binary" ] || [ include14/ifelse14.h -nt "$binary" ] || \
   [ "$dynamic" -nt "$binary" ] || [ build14/engine14.o -nt "$binary" ] || \
   [ build14/calculator14.o -nt "$binary" ] || [ build14/knowledge14.o -nt "$binary" ] || \
   [ build14/c_bridge14.o -nt "$binary" ]; then
    temporary="$binary.tmp.$$"
    rm -f "$temporary"
    ${CXX:-c++} -std=c++17 -O0 -g0 -Iinclude14 -Isrc -Iinclude -Igenerated14/cpp \
        tests14/full_catalog_selftest.cpp build14/engine14.o build14/calculator14.o \
        build14/knowledge14.o build14/c_bridge14.o "$dynamic" $dl_libs -o "$temporary"
    mv "$temporary" "$binary"
fi
printf 'full_selftest_binary=%s\n' "$binary"
