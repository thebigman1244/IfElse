#!/bin/sh
set -eu

root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$root"
mkdir -p benchmarks14
output=benchmarks14/source_manifest.txt
temporary="$output.tmp.$$"
{
    printf 'generator=tools/generate.cpp\n'
    printf 'target_bytes=14000000000\n'
    printf 'rules_per_module=8192\n'
    printf 'branches=8\n'
    printf 'operations=1\n'
    printf 'seed=14000000000\n'
    printf 'shards=8\n'
    find generated14/cpp -name 'module_*.cpp' -exec wc -c {} + | awk '$2 ~ /module_[0-9]+\.cpp$/ {bytes += $1; files++} END {printf "module_files=%d\nmodule_bytes=%.0f\n", files, bytes; if (files == 0 || bytes < 14000000000) exit 1}'
    cat generated14/cpp/shards.txt
    find generated14/cpp -name 'module_*.cpp' -exec shasum -a 256 {} + | sort -k2
} > "$temporary"
mv "$temporary" "$output"
printf 'source_manifest=%s\n' "$output"
