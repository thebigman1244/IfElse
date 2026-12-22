#!/bin/sh
set -eu

root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$root"
mkdir -p benchmarks70
full=build70/ifelse-70gb
benchmark=build70/family_bench70
selftest=build70/full_catalog_selftest70
startup=build70/family_startup70
export IFELSE_CATALOG_PATH=${IFELSE_CATALOG_PATH:-$root/build70/shards}

launcher_bytes=$(wc -c < "$full" | tr -d '[:space:]')
library_bytes=$(find build70/shards -name 'libifelse70_shard_*' -type f -exec wc -c {} + | awk '$2 ~ /libifelse70_shard_/ {bytes += $1} END {printf "%.0f", bytes}')
source_bytes=$(find generated70/cpp -name 'module_*.cpp' -exec wc -c {} + | awk '$2 ~ /module_[0-9]+\.cpp$/ {bytes += $1} END {printf "%.0f", bytes}')
{
    printf 'model=IfElse-70GB\n'
    printf 'launcher_binary_bytes=%s\n' "$launcher_bytes"
    printf 'compiled_library_bytes=%s\n' "$library_bytes"
    printf 'source_bytes=%s\n' "$source_bytes"
    if [ -f build70/build_invocation_timing.txt ]; then
        cat build70/build_invocation_timing.txt
    else
        printf 'compilation_time=unmeasured\n'
    fi
    if [ -f build70/build_results.txt ]; then
        cat build70/build_results.txt
    fi
    if [ -f build70/last_build_results.txt ]; then
        sed 's/^/last_/' build70/last_build_results.txt
    fi
    "$startup" "$full"
    "$benchmark"
    "$selftest"
} > benchmarks70/full_results.txt
cat benchmarks70/full_results.txt
