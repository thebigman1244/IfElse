#!/bin/sh
set -eu

root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$root"
root3=${IFELSE3_ROOT:-$root}

test -x "$root3/build/ifelse-full" || { echo "3 GB full executable missing" >&2; exit 1; }
test -x build14/ifelse-14gb || { echo "14 GB full executable missing" >&2; exit 1; }
IFELSE3_ROOT="$root3" tools/build_family_3gb.sh
tools/build14_bench.sh
tools/build14_startup.sh
test -x "$root3/build/full_catalog_selftest" || { echo "3 GB full self-test missing" >&2; exit 1; }
test -x build14/full_catalog_selftest14 || { echo "14 GB full self-test missing; run make -f Makefile14 test-full" >&2; exit 1; }

accuracy_for()
{
    bin=$1
    model=$2
    output=$3
    total=0
    passed=0
    reasoning_total=0
    reasoning_passed=0
    code_total=0
    code_passed=0
    last_ok=0

    check()
    {
        category=$1
        expected=$2
        shift 2
        total=$((total + 1))
        last_ok=0
        actual=$("$bin" "$@" 2>&1 || :)
        case $actual in
            *"$expected"*)
                passed=$((passed + 1))
                last_ok=1
                ;;
        esac
        case $category in
            reasoning)
                reasoning_total=$((reasoning_total + 1))
                reasoning_passed=$((reasoning_passed + last_ok))
                ;;
            code)
                code_total=$((code_total + 1))
                code_passed=$((code_passed + last_ok))
                ;;
        esac
    }

    check math '14' --calc '2+3*4'
    check math '24' --calc '(8+4)*2'
    check knowledge 'The capital of France is Paris.' --fact 'capital of France'
    check conversation 'Hello' hello
    check catalog 'module=0 value=42 result=' --catalog 0 42
    check stats 'neural_network=no' --stats
    check code 'unsigned long long factorial' --code factorial
    check reasoning '150 miles' --reason 'a train travels 60 miles in 2 hours, how far in 5 hours'
    check reasoning 'Tom is a mammal' --reason 'Tom is a cat'

    context_output=$(printf 'remember my name is Ada\nwhat is my name\n/quit\n' | "$bin" 2>&1 || :)
    total=$((total + 1))
    context_ok=0
    case $context_output in
        *'Your name is Ada'*)
            passed=$((passed + 1))
            context_ok=1
            ;;
    esac

    percent=$(awk -v passed="$passed" -v total="$total" 'BEGIN {printf "%.2f", passed * 100 / total}')
    {
        printf 'model=%s\n' "$model"
        printf 'accuracy_cases=%s\naccuracy_passed=%s\naccuracy_percent=%s\n' "$total" "$passed" "$percent"
        printf 'reasoning_cases=%s\nreasoning_passed=%s\n' "$reasoning_total" "$reasoning_passed"
        printf 'code_cases=%s\ncode_passed=%s\n' "$code_total" "$code_passed"
        printf 'context_retention=%s\n' "$context_ok"
    } > "$output"
}

library3=build/libifelse_catalog.so
if [ "$(uname -s)" = "Darwin" ]; then
    library3=build/libifelse_catalog.dylib
fi
(
    export IFELSE_CATALOG_PATH="$root3/$library3"
    compilation_seconds=${IFELSE3_COMPILATION_SECONDS:-}
    if [ -z "$compilation_seconds" ] && [ -f benchmarks/3gb_compilation.txt ]; then
        compilation_seconds=$(awk -F= '$1 == "compilation_time_seconds" {print $2}' benchmarks/3gb_compilation.txt)
    fi
    accuracy_for "$root3/build/ifelse-full" IfElse-3GB benchmarks/family_accuracy_3gb.txt
    {
        printf 'model=IfElse-3GB\n'
        printf 'launcher_binary_bytes=%s\n' "$(wc -c < "$root3/build/ifelse-full" | tr -d '[:space:]')"
        printf 'compiled_library_bytes=%s\n' "$(wc -c < "$root3/$library3" | tr -d '[:space:]')"
        printf 'source_bytes=%s\n' "$(find "$root3/generated/cpp" -name 'module_*.cpp' -exec wc -c {} + | awk '$2 ~ /module_[0-9]+\.cpp$/ {bytes += $1} END {printf "%.0f", bytes}')"
        if [ -n "$compilation_seconds" ]; then
            printf 'compilation_time_seconds=%s\n' "$compilation_seconds"
        else
            printf 'compilation_time=unmeasured\n'
        fi
        if [ -f benchmarks/3gb_compilation.txt ]; then
            grep -E '^(build_jobs|catalog_batch_size|host_load)=' benchmarks/3gb_compilation.txt || :
        fi
        "$root3/build/family_startup" "$root3/build/ifelse-full"
        "$root3/build/family_bench3"
        "$root3/build/full_catalog_selftest"
    } > benchmarks/family_perf_3gb.txt
)

(
    export IFELSE_CATALOG_PATH="$root/build14/shards"
    accuracy_for "$root/build14/ifelse-14gb" IfElse-14GB benchmarks/family_accuracy_14gb.txt
    {
        printf 'model=IfElse-14GB\n'
        printf 'launcher_binary_bytes=%s\n' "$(wc -c < build14/ifelse-14gb | tr -d '[:space:]')"
        printf 'compiled_library_bytes=%s\n' "$(find build14/shards -name 'libifelse14_shard_*' -type f -exec wc -c {} + | awk '$2 ~ /libifelse14_shard_/ {bytes += $1} END {printf "%.0f", bytes}')"
        printf 'source_bytes=%s\n' "$(find generated14/cpp -name 'module_*.cpp' -exec wc -c {} + | awk '$2 ~ /module_[0-9]+\.cpp$/ {bytes += $1} END {printf "%.0f", bytes}')"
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
        build14/family_startup "$root/build14/ifelse-14gb"
        build14/family_bench14
        build14/full_catalog_selftest14
    } > benchmarks/family_perf_14gb.txt
)

{
    cat benchmarks/family_accuracy_3gb.txt
    cat benchmarks/family_perf_3gb.txt
    cat benchmarks/family_accuracy_14gb.txt
    cat benchmarks/family_perf_14gb.txt
} > benchmarks/family_results.txt
cat benchmarks/family_results.txt
