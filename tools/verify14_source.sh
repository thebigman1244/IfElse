#!/bin/sh
set -eu

root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$root"
minimum=${IFELSE14_MIN_SOURCE_BYTES:-14000000000}
rules=${IFELSE14_RULES_PER_MODULE:-8192}
mkdir -p build14
if [ ! -x build14/source_audit14 ] || [ tools/source_audit14.cpp -nt build14/source_audit14 ]; then
    ${CXX:-c++} -std=c++17 -O2 -Wall -Wextra -pedantic tools/source_audit14.cpp -o build14/source_audit14.tmp.$$
    mv build14/source_audit14.tmp.$$ build14/source_audit14
fi
./build14/source_audit14 generated14/cpp "$rules" "$minimum"
test -f generated14/cpp/catalog.h
test -f generated14/cpp/shards.h
test -f generated14/cpp/shards.txt
test -f generated14/rust/smoke.rs
printf 'shard_manifest=ok\n'
