#!/bin/sh
set -eu

root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$root"
binary=build32/family_startup32
if [ ! -f "$binary" ] || [ benchmarks/family_startup.cpp -nt "$binary" ]; then
    temporary="$binary.tmp.$$"
    rm -f "$temporary"
    ${CXX:-c++} -std=c++17 -O2 -g0 benchmarks/family_startup.cpp -o "$temporary"
    mv "$temporary" "$binary"
fi
printf 'family_startup_binary=%s\n' "$binary"
