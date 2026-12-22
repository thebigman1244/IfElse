#!/bin/sh
set -eu

root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$root"
minimum=${IFELSE32_MIN_SOURCE_BYTES:-32000000000}
rules=${IFELSE32_RULES_PER_MODULE:-8192}
mkdir -p build32
if [ ! -x build32/source_audit32 ] || [ tools/source_audit32.cpp -nt build32/source_audit32 ]; then
    ${CXX:-c++} -std=c++17 -O2 -Wall -Wextra -pedantic tools/source_audit32.cpp -o build32/source_audit32.tmp.$$
    mv build32/source_audit32.tmp.$$ build32/source_audit32
fi
./build32/source_audit32 generated32/cpp "$rules" "$minimum"
test -f generated32/cpp/catalog.h
test -f generated32/cpp/shards.h
test -f generated32/cpp/shards.txt
test -f generated32/rust/smoke.rs
printf 'shard_manifest=ok\n'
