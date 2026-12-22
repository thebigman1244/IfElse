#!/bin/sh
set -eu

root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$root"
binary=build32/full_catalog_selftest32
dynamic=build32/catalog_dynamic32.o
if [ ! -f "$dynamic" ] || [ ! -d build32/shards ]; then
    echo "missing dynamic runtime or shard directory; run make -f Makefile32 full first" >&2
    exit 1
fi
dl_libs=
if [ "$(uname -s)" != "Darwin" ]; then
    dl_libs=-ldl
fi
if [ ! -f "$binary" ] || [ tests32/full_catalog_selftest.cpp -nt "$binary" ] || \
   [ src/catalog_runtime.h -nt "$binary" ] || [ include32/ifelse32.h -nt "$binary" ] || \
   [ "$dynamic" -nt "$binary" ] || [ build32/engine32.o -nt "$binary" ] || \
   [ build32/expert32.o -nt "$binary" ] || [ build32/calculator32.o -nt "$binary" ] || \
   [ build32/knowledge32.o -nt "$binary" ] || [ build32/c_bridge32.o -nt "$binary" ]; then
    temporary="$binary.tmp.$$"
    rm -f "$temporary"
    ${CXX:-c++} -std=c++17 -O0 -g0 -Iinclude32 -Isrc32 -Isrc -Iinclude -Igenerated32/cpp \
        tests32/full_catalog_selftest.cpp build32/engine32.o build32/expert32.o \
        build32/calculator32.o build32/knowledge32.o build32/c_bridge32.o "$dynamic" $dl_libs -o "$temporary"
    mv "$temporary" "$binary"
fi
printf 'full_selftest_binary=%s\n' "$binary"
