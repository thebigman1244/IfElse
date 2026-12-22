#!/bin/sh
set -eu

root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$root"
minimum=${IFELSE70_MIN_SOURCE_BYTES:-70000000000}
rules=${IFELSE70_RULES_PER_MODULE:-8192}
mkdir -p build70
if [ ! -x build70/source_audit70 ] || [ tools/source_audit70.cpp -nt build70/source_audit70 ]; then
    ${CXX:-c++} -std=c++17 -O2 -Wall -Wextra -pedantic tools/source_audit70.cpp -o build70/source_audit70.tmp.$$
    mv build70/source_audit70.tmp.$$ build70/source_audit70
fi
./build70/source_audit70 generated70/cpp "$rules" "$minimum"
test -f generated70/cpp/catalog.h
test -f generated70/cpp/shards.h
test -f generated70/cpp/shards.txt
test -f generated70/rust/smoke.rs
printf 'shard_manifest=ok\n'
