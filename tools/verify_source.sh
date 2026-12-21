#!/bin/sh
set -eu

root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$root"
minimum=${IFELSE_MIN_SOURCE_BYTES:-3000000000}

find generated/cpp -name 'module_*.cpp' -exec wc -c {} + | awk -v minimum="$minimum" '
$2 ~ /module_[0-9]+\.cpp$/ { bytes += $1; files++ }
END {
    printf "module_files=%d\nmodule_bytes=%.0f\nminimum_bytes=%.0f\n", files, bytes, minimum
    if (files == 0 || bytes < minimum) {
        exit 1
    }
}'

if grep -R -n -E '//|/\*|\*/|^[[:space:]]*$' generated/cpp/module_*.cpp; then
    echo "generated source contains comment or blank-line padding" >&2
    exit 1
else
    status=$?
    if [ "$status" -ne 1 ]; then
        exit "$status"
    fi
fi

test -f generated/cpp/catalog.cpp
test -f generated/cpp/catalog.h
test -f generated/rust/smoke.rs
printf 'source_size_ok=true\ncomment_or_blank_padding=none\n'
