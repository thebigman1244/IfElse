#!/bin/sh
set -eu

root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$root"
binary=build70/family_bench70
dynamic=build70/catalog_dynamic70.o
if [ ! -f "$dynamic" ] || [ ! -d build70/shards ]; then
    echo "missing dynamic runtime or shard directory; run make -f Makefile70 full first" >&2
    exit 1
fi
dl_libs=
if [ "$(uname -s)" != "Darwin" ]; then
    dl_libs=-ldl
fi
if [ ! -f "$binary" ] || [ benchmarks/family_bench.cpp -nt "$binary" ] || \
   [ include70/ifelse70.h -nt "$binary" ] || [ "$dynamic" -nt "$binary" ] || \
   [ build70/engine70.o -nt "$binary" ] || [ build70/expert70.o -nt "$binary" ] || \
   [ build70/router70.o -nt "$binary" ] || [ build70/calculator70.o -nt "$binary" ] || [ build70/knowledge70.o -nt "$binary" ] || \
   [ build70/c_bridge70.o -nt "$binary" ]; then
    temporary="$binary.tmp.$$"
    rm -f "$temporary"
    ${CXX:-c++} -std=c++17 -O2 -g0 -DIFELSE70 -Iinclude70 -Isrc70 -Isrc -Iinclude -Igenerated70/cpp \
        benchmarks/family_bench.cpp build70/engine70.o build70/expert70.o build70/router70.o \
        build70/calculator70.o build70/knowledge70.o build70/c_bridge70.o "$dynamic" $dl_libs -o "$temporary"
    mv "$temporary" "$binary"
fi
printf 'family_bench_binary=%s\n' "$binary"
