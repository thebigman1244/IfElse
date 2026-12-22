#!/bin/sh
set -eu

root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$root"
mkdir -p benchmarks32
full=build32/ifelse-32gb
benchmark=build32/family_bench32
selftest=build32/full_catalog_selftest32
startup=build32/family_startup32
export IFELSE_CATALOG_PATH=${IFELSE_CATALOG_PATH:-$root/build32/shards}

launcher_bytes=$(wc -c < "$full" | tr -d '[:space:]')
library_bytes=$(find build32/shards -name 'libifelse32_shard_*' -type f -exec wc -c {} + | awk '$2 ~ /libifelse32_shard_/ {bytes += $1} END {printf "%.0f", bytes}')
source_bytes=$(find generated32/cpp -name 'module_*.cpp' -exec wc -c {} + | awk '$2 ~ /module_[0-9]+\.cpp$/ {bytes += $1} END {printf "%.0f", bytes}')
{
    printf 'model=IfElse-32GB\n'
    printf 'launcher_binary_bytes=%s\n' "$launcher_bytes"
    printf 'compiled_library_bytes=%s\n' "$library_bytes"
    printf 'source_bytes=%s\n' "$source_bytes"
    if [ -f build32/build_invocation_timing.txt ]; then
        cat build32/build_invocation_timing.txt
    else
        printf 'compilation_time=unmeasured\n'
    fi
    if [ -f build32/build_results.txt ]; then
        cat build32/build_results.txt
    fi
    if [ -f build32/last_build_results.txt ]; then
        sed 's/^/last_/' build32/last_build_results.txt
    fi
    "$startup" "$full"
    "$benchmark"
    "$selftest"
} > benchmarks32/full_results.txt
cat benchmarks32/full_results.txt
