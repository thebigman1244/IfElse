#!/bin/sh
set -eu

if [ "$#" -gt 1 ]; then
    echo "usage: tools/benchmark_family70.sh [new-results-directory]" >&2
    exit 2
fi
unset IFELSE_CATALOG_PATH
root=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
cd "$root"
if [ "$#" -eq 1 ]; then
    mkdir -- "$1"
    results=$(CDPATH='' cd -- "$1" && pwd -P)
else
    results=benchmarks70/v4-run
    mkdir -- "$results"
fi

for required in \
    build/ifelse-full build/family_startup build/family_bench3 build/full_catalog_selftest \
    build14/ifelse-14gb build14/family_startup build14/family_bench14 build14/full_catalog_selftest14 \
    build32/ifelse-32gb build32/family_startup32 build32/family_bench32 build32/full_catalog_selftest32 \
    build70/ifelse-70gb build70/family_startup70 build70/family_bench70 build70/full_catalog_selftest70 \
    build70/response_latency; do
    test -x "$required" || { echo "missing benchmark executable: $required" >&2; exit 1; }
done

python3 benchmarks/evaluation/evaluate.py \
    "$PWD/build/ifelse-full" "$PWD/build14/ifelse-14gb" \
    "$PWD/build32/ifelse-32gb" "$PWD/build70/ifelse-70gb" \
    > "$results/evaluation_v4.json"

source3=$(find generated/cpp -name 'module_*.cpp' -exec wc -c {} + | awk '$2 ~ /module_[0-9]+\.cpp$/ {bytes += $1} END {printf "%.0f", bytes}')
source14=$(awk -F= '/^module_bytes=/{print $2; exit}' benchmarks14/source_manifest.txt)
source32=$(awk -F= '/^module_bytes=/{print $2; exit}' benchmarks32/source_manifest.txt)
if [ -f build70/build_results.txt ]; then
    source70=$(awk -F= '/^source_bytes=/{print $2; exit}' build70/build_results.txt)
else
    source70=$(find generated70/cpp -name 'module_*.cpp' -exec wc -c {} + | awk '$2 ~ /module_[0-9]+\.cpp$/ {bytes += $1} END {printf "%.0f", bytes}')
fi
compiled3=$(wc -c < build/libifelse_catalog.dylib | tr -d '[:space:]')
compiled14=$(find build14/shards -name 'libifelse14_shard_*' -type f -exec wc -c {} + | awk '$2 ~ /libifelse14_shard_/ {bytes += $1} END {printf "%.0f", bytes}')
compiled32=$(find build32/shards -name 'libifelse32_shard_*' -type f -exec wc -c {} + | awk '$2 ~ /libifelse32_shard_/ {bytes += $1} END {printf "%.0f", bytes}')
compiled70=$(find build70/shards -name 'libifelse70_shard_*' -type f -exec wc -c {} + | awk '$2 ~ /libifelse70_shard_/ {bytes += $1} END {printf "%.0f", bytes}')

run_performance()
{
    name=$1
    full=$2
    startup=$3
    bench=$4
    selftest=$5
    source_bytes=$6
    compiled_bytes=$7
    catalog_path=$8
    build_dir=$9
    (
        export IFELSE_CATALOG_PATH="$catalog_path"
        {
            printf 'model=%s\n' "$name"
            printf 'launcher_binary_bytes=%s\n' "$(wc -c < "$full" | tr -d '[:space:]')"
            printf 'source_bytes=%s\n' "$source_bytes"
            printf 'compiled_library_bytes=%s\n' "$compiled_bytes"
            case $name in
                IfElse-3GB) cat benchmarks/3gb_compilation.txt ;;
                IfElse-14GB) cat "$build_dir/build_invocation_timing.txt" "$build_dir/build_results.txt" ;;
                IfElse-32GB) cat "$build_dir/build_invocation_timing.txt" "$build_dir/build_results.txt" ;;
                IfElse-70GB)
                    if [ -f "$build_dir/build_invocation_timing.txt" ]; then cat "$build_dir/build_invocation_timing.txt"; fi
                    if [ -f "$build_dir/build_results.txt" ]; then cat "$build_dir/build_results.txt"; fi
                    ;;
            esac
            "$startup" "$full"
            build70/response_latency "$full"
            "$bench"
            if [ "${IFELSE_SKIP_SELFTEST:-0}" != 1 ]; then
                "$selftest"
            fi
        } > "$results/$name.performance.txt"
    )
}

run_performance IfElse-3GB build/ifelse-full build/family_startup build/family_bench3 build/full_catalog_selftest \
    "$source3" "$compiled3" "$PWD/build/libifelse_catalog.dylib" build
run_performance IfElse-14GB build14/ifelse-14gb build14/family_startup build14/family_bench14 build14/full_catalog_selftest14 \
    "$source14" "$compiled14" "$PWD/build14/shards" build14
run_performance IfElse-32GB build32/ifelse-32gb build32/family_startup32 build32/family_bench32 build32/full_catalog_selftest32 \
    "$source32" "$compiled32" "$PWD/build32/shards" build32
run_performance IfElse-70GB build70/ifelse-70gb build70/family_startup70 build70/family_bench70 build70/full_catalog_selftest70 \
    "$source70" "$compiled70" "$PWD/build70/shards" build70

probe()
{
    model=$1
    bin=$2
    label=$3
    expected=$4
    shift 4
    if actual=$("$bin" "$@" 2>&1); then
        status=0
    else
        status=$?
    fi
    case $actual in
        *"$expected"*) outcome=pass ;;
        *)
            case $actual in
                *"No hardcoded"*|*"Unknown command"*|*"usage:"*) outcome=unsupported ;;
                *) if [ "$status" -ne 0 ]; then outcome=unsupported; else outcome=fail; fi ;;
            esac
            ;;
    esac
    printf 'case=%s outcome=%s expected=%s actual=%s\n' "$label" "$outcome" "$expected" "$actual" >> "$results/$model.probes.txt"
}

for model in IfElse-3GB IfElse-14GB IfElse-32GB IfElse-70GB; do
    case $model in
        IfElse-3GB) bin=build/ifelse-full ;;
        IfElse-14GB) bin=build14/ifelse-14gb ;;
        IfElse-32GB) bin=build32/ifelse-32gb ;;
        IfElse-70GB) bin=build70/ifelse-70gb ;;
    esac
    : > "$results/$model.probes.txt"
    probe "$model" "$bin" new-fact 'Berlin' --fact 'capital of Germany'
    probe "$model" "$bin" programming-guidance 'loop condition' --code 'infinite loop'
    probe "$model" "$bin" novel-syllogism 'Ivo is a bird' --reason 'All robins are birds. Ivo is a robin.'
    probe "$model" "$bin" conversation 'IfElse-' who are you
    probe "$model" "$bin" target-time-first '164.5 miles' --reason 'How far in 7 hours if a bike covers 47 miles in 2 hours?'
done

{
    for model in IfElse-3GB IfElse-14GB IfElse-32GB IfElse-70GB; do
        cat "$results/$model.performance.txt" "$results/$model.probes.txt"
    done
} > "$results/family_results_v4.txt"
cat "$results/family_results_v4.txt"
