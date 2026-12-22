#!/bin/sh
set -eu

root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$root"
mkdir -p benchmarks14
full=build14/ifelse-14gb
benchmark=build14/family_bench14
selftest=build14/full_catalog_selftest14
startup=build14/family_startup
export IFELSE_CATALOG_PATH=${IFELSE_CATALOG_PATH:-$root/build14/shards}

launcher_bytes=$(wc -c < "$full" | tr -d '[:space:]')
library_bytes=$(find build14/shards -name 'libifelse14_shard_*' -type f -exec wc -c {} + | awk '$2 ~ /libifelse14_shard_/ {bytes += $1} END {printf "%.0f", bytes}')
source_bytes=$(find generated14/cpp -name 'module_*.cpp' -exec wc -c {} + | awk '$2 ~ /module_[0-9]+\.cpp$/ {bytes += $1} END {printf "%.0f", bytes}')
{
    printf 'model=IfElse-14GB\n'
    printf 'launcher_binary_bytes=%s\n' "$launcher_bytes"
    printf 'compiled_library_bytes=%s\n' "$library_bytes"
    printf 'source_bytes=%s\n' "$source_bytes"
    if [ -f build14/build_invocation_timing.txt ]; then
        cat build14/build_invocation_timing.txt
    elif [ -f build14/full_build_timing.txt ]; then
        cat build14/full_build_timing.txt
    else
        printf 'compilation_time=unmeasured\n'
    fi
    if [ -f build14/build_results.txt ]; then
        cat build14/build_results.txt
    fi
    if [ -f build14/last_build_results.txt ]; then
        sed 's/^/last_/' build14/last_build_results.txt
    fi
    "$startup" "$full"
    "$benchmark"
    "$selftest"
} > benchmarks14/full_results.txt
cat benchmarks14/full_results.txt
