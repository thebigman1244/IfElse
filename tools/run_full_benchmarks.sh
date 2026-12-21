#!/bin/sh
set -eu

root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$root"
full=build/ifelse-full
benchmark=build/full_bench
selftest=build/full_catalog_selftest
startup=build/startup_bench
catalog_library=build/libifelse_catalog.so
if [ "$(uname -s)" = "Darwin" ]; then
    catalog_library=build/libifelse_catalog.dylib
fi
export IFELSE_CATALOG_PATH=${IFELSE_CATALOG_PATH:-$root/$catalog_library}

launcher_bytes=$(wc -c < "$full" | tr -d '[:space:]')
catalog_bytes=$(wc -c < "$catalog_library" | tr -d '[:space:]')
launcher_mib=$(awk -v bytes="$launcher_bytes" 'BEGIN { printf "%.3f", bytes / 1048576 }')
catalog_mib=$(awk -v bytes="$catalog_bytes" 'BEGIN { printf "%.3f", bytes / 1048576 }')

{
    printf 'launcher_binary_bytes=%s\nlauncher_binary_mib=%s\n' "$launcher_bytes" "$launcher_mib"
    printf 'catalog_library_bytes=%s\ncatalog_library_mib=%s\n' "$catalog_bytes" "$catalog_mib"
    printf 'combined_artifact_bytes=%s\n' "$((launcher_bytes + catalog_bytes))"
    "$startup"
    "$benchmark"
    "$selftest"
} > benchmarks/full_results.txt
cat benchmarks/full_results.txt
