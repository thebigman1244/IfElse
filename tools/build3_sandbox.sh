#!/bin/sh
set -eu

root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
if [ "$#" -ne 1 ]; then
    echo "usage: tools/build3_sandbox.sh NEW_SANDBOX_DIRECTORY" >&2
    exit 2
fi
sandbox=$1
if [ -e "$sandbox" ]; then
    echo "sandbox already exists; refusing to overwrite: $sandbox" >&2
    exit 1
fi
available_kb=$(df -k "$root" | awk 'NR == 2 {print $4}')
if [ "$available_kb" -lt 52428800 ]; then
    echo "insufficient free disk for the 3 GB build sandbox" >&2
    exit 1
fi
mkdir -p "$sandbox"
ln -s "$root/generated" "$sandbox/generated"
ln -s "$root/src" "$sandbox/src"
ln -s "$root/include" "$sandbox/include"
cp "$root/Makefile" "$sandbox/Makefile"
cp -R "$root/tools" "$sandbox/tools"
cp -R "$root/tests" "$sandbox/tests"
cp -R "$root/benchmarks" "$sandbox/benchmarks"
cd "$sandbox"
start_epoch=$(date +%s)
make full
end_epoch=$(date +%s)
elapsed=$((end_epoch - start_epoch))
printf 'full_build_elapsed_seconds=%s\nfull_build_start_epoch=%s\nfull_build_end_epoch=%s\n' \
    "$elapsed" "$start_epoch" "$end_epoch" > build/compilation_timing.txt
printf 'sandbox=%s\ncompilation_time_seconds=%s\n' "$sandbox" "$elapsed"
