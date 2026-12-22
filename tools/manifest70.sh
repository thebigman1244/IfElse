#!/bin/sh
set -eu

root=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
cd "$root"
mkdir -p benchmarks70
output=benchmarks70/source_manifest.txt
temporary="$output.tmp.$$"
trap 'rm -f "$temporary" "$temporary.hashes"' EXIT
awk 'NF != 3 || $1 != sprintf("%02d",NR-1) || $2 != total || $3 < 1 {exit 1}
     {total += $3} END {if (NR != 64 || total != 8588) exit 1}' generated70/cpp/shards.txt
test -f generated70/cpp/module_08587.cpp || { echo "Complete Frontier source required" >&2; exit 1; }
{
    printf 'generator=tools/generate70.cpp\n'
    printf 'target_bytes=70000000000\n'
    printf 'rules_per_module=8192\n'
    printf 'branches=8\n'
    printf 'operations=1\n'
    printf 'seed=70000000000\n'
    printf 'shards=64\n'
    find generated70/cpp -name 'module_*.cpp' -exec wc -c {} + | awk '$2 ~ /module_[0-9]+\.cpp$/ {bytes += $1; files++} END {printf "module_files=%d\nmodule_bytes=%.0f\n", files, bytes; if (files != 8588 || bytes != 70002325252) exit 1}'
    cat generated70/cpp/shards.txt
    find generated70/cpp -name 'module_*.cpp' -exec shasum -a 256 {} + > "$temporary.hashes"
    test "$(wc -l < "$temporary.hashes")" -eq 8588
    sort -k2 "$temporary.hashes"
} > "$temporary"
mv "$temporary" "$output"
printf 'source_manifest=%s\n' "$output"
