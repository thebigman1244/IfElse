#!/bin/sh
set -eu

root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$root"
binary=build/startup_bench
if [ ! -f "$binary" ] || [ benchmarks/startup_bench.cpp -nt "$binary" ] || [ build/ifelse-full -nt "$binary" ]; then
    temporary="$binary.tmp.$$"
    rm -f "$temporary"
    ${CXX:-c++} -std=c++17 -O2 -g0 benchmarks/startup_bench.cpp -o "$temporary"
    mv "$temporary" "$binary"
fi
printf 'startup_bench_binary=%s\n' "$binary"
