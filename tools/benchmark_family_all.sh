#!/bin/sh
set -eu

if [ "$#" -gt 1 ]; then
    echo "usage: tools/benchmark_family_all.sh [new-results-directory]" >&2
    exit 2
fi
if [ "$#" -eq 1 ]; then
    mkdir -- "$1"
    results=$(CDPATH='' cd -- "$1" && pwd -P)
else
    results=benchmarks
fi
unset IFELSE_CATALOG_PATH
root=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
cd "$root"

accuracy_for()
{
    bin=$1
    model=$2
    output=$3
    total=0
    passed=0
    failed=0
    unsupported=0
    reasoning_total=0
    reasoning_passed=0
    code_total=0
    code_passed=0
    context_ok=0

    check()
    {
        category=$1
        expected=$2
        shift 2
        total=$((total + 1))
        last_ok=0
        last_unsupported=0
        if actual=$("$bin" "$@" 2>&1); then
            status=0
        else
            status=$?
        fi
        case $actual in
            *"$expected"*)
                passed=$((passed + 1))
                last_ok=1
                ;;
            *)
                case $actual in
                    *"No hardcoded"*|*"Unknown command"*|*"usage:"*) last_unsupported=1 ;;
                    *) if [ "$status" -ne 0 ]; then last_unsupported=1; fi ;;
                esac
                if [ "$last_unsupported" -eq 1 ]; then
                    unsupported=$((unsupported + 1))
                else
                    failed=$((failed + 1))
                fi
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
    check knowledge 'The capital of Italy is Rome.' --fact 'capital of Italy'
    check conversation 'Hello' hello
    check catalog 'module=0 value=42 result=' --catalog 0 42
    check stats 'neural_network=no' --stats
    check code 'unsigned long long factorial' --code factorial
    check reasoning '150 miles' --reason 'a train travels 60 miles in 2 hours, how far in 5 hours'
    check reasoning '164.5 miles' --reason 'In 2 hours a bike covers 47 miles. How far in 7 hours?'
    check reasoning 'Mira is a mammal' --reason 'All cats are mammals. Mira is a cat.'
    check reasoning 'Lin is a vop' --reason 'All feps are vops. Lin is a fep.'
    check reasoning '150 miles' --reason 'In two hours a bike covers sixty miles. How far in five hours?'
    check code 'pointer validity' --code 'segmentation fault'

    if context_output=$(printf 'remember my name is Ada\nwhat is my name\nremember my pet is Milo\nwhat is my pet\n/quit\n' | "$bin" 2>&1); then
        status=0
    else
        status=$?
    fi
    total=$((total + 1))
    case $context_output in
        *'Your name is Ada'*'I remember pet: Milo'*)
            passed=$((passed + 1))
            context_ok=1
            ;;
        *)
            if [ "$status" -ne 0 ]; then
                unsupported=$((unsupported + 1))
            else
                failed=$((failed + 1))
            fi
            ;;
    esac

    percent=$(awk -v passed="$passed" -v total="$total" 'BEGIN {printf "%.2f", passed * 100 / total}')
    {
        printf 'model=%s\n' "$model"
        printf 'accuracy_cases=%s\naccuracy_passed=%s\naccuracy_failed=%s\naccuracy_unsupported=%s\naccuracy_percent=%s\n' \
            "$total" "$passed" "$failed" "$unsupported" "$percent"
        printf 'reasoning_cases=%s\nreasoning_passed=%s\n' "$reasoning_total" "$reasoning_passed"
        printf 'code_cases=%s\ncode_passed=%s\n' "$code_total" "$code_passed"
        printf 'context_retention=%s\n' "$context_ok"
    } > "$output"
}

library3=build/libifelse_catalog.so
if [ "$(uname -s)" = "Darwin" ]; then
    library3=build/libifelse_catalog.dylib
fi

for required in build/ifelse-full build/family_startup build/family_bench3 build/full_catalog_selftest \
                build14/ifelse-14gb build14/family_startup build14/family_bench14 build14/full_catalog_selftest14 \
                build32/ifelse-32gb build32/family_startup32 build32/family_bench32 build32/full_catalog_selftest32; do
    test -x "$required" || { echo "missing benchmark executable: $required" >&2; exit 1; }
done

accuracy_for "$PWD/build/ifelse-full" IfElse-3GB "$results/family_accuracy_3gb_all.txt"
accuracy_for "$PWD/build14/ifelse-14gb" IfElse-14GB "$results/family_accuracy_14gb_all.txt"
accuracy_for "$PWD/build32/ifelse-32gb" IfElse-32GB "$results/family_accuracy_32gb_all.txt"

(
    export IFELSE_CATALOG_PATH="$PWD/$library3"
    {
        printf 'model=IfElse-3GB\n'
        printf 'launcher_binary_bytes=%s\n' "$(wc -c < build/ifelse-full | tr -d '[:space:]')"
        printf 'compiled_library_bytes=%s\n' "$(wc -c < "$library3" | tr -d '[:space:]')"
        printf 'source_bytes=%s\n' "$(find generated/cpp -name 'module_*.cpp' -exec wc -c {} + | awk '$2 ~ /module_[0-9]+\.cpp$/ {bytes += $1} END {printf "%.0f", bytes}')"
        cat benchmarks/3gb_compilation.txt
        build/family_startup build/ifelse-full
        build/family_bench3
        build/full_catalog_selftest
    } > "$results/family_perf_3gb_all.txt"
)

(
    export IFELSE_CATALOG_PATH="$PWD/build14/shards"
    {
        printf 'model=IfElse-14GB\n'
        printf 'launcher_binary_bytes=%s\n' "$(wc -c < build14/ifelse-14gb | tr -d '[:space:]')"
        printf 'compiled_library_bytes=%s\n' "$(find build14/shards -name 'libifelse14_shard_*' -type f -exec wc -c {} + | awk '$2 ~ /libifelse14_shard_/ {bytes += $1} END {printf "%.0f", bytes}')"
        printf 'source_bytes=%s\n' "$(find generated14/cpp -name 'module_*.cpp' -exec wc -c {} + | awk '$2 ~ /module_[0-9]+\.cpp$/ {bytes += $1} END {printf "%.0f", bytes}')"
        cat build14/build_invocation_timing.txt
        cat build14/build_results.txt
        build14/family_startup build14/ifelse-14gb
        build14/family_bench14
        build14/full_catalog_selftest14
    } > "$results/family_perf_14gb_all.txt"
)

(
    export IFELSE_CATALOG_PATH="$PWD/build32/shards"
    {
        printf 'model=IfElse-32GB\n'
        printf 'launcher_binary_bytes=%s\n' "$(wc -c < build32/ifelse-32gb | tr -d '[:space:]')"
        printf 'compiled_library_bytes=%s\n' "$(find build32/shards -name 'libifelse32_shard_*' -type f -exec wc -c {} + | awk '$2 ~ /libifelse32_shard_/ {bytes += $1} END {printf "%.0f", bytes}')"
        printf 'source_bytes=%s\n' "$(find generated32/cpp -name 'module_*.cpp' -exec wc -c {} + | awk '$2 ~ /module_[0-9]+\.cpp$/ {bytes += $1} END {printf "%.0f", bytes}')"
        cat build32/build_invocation_timing.txt
        cat build32/build_results.txt
        build32/family_startup32 build32/ifelse-32gb
        build32/family_bench32
        build32/full_catalog_selftest32
    } > "$results/family_perf_32gb_all.txt"
)

{
    cat "$results/family_accuracy_3gb_all.txt" "$results/family_perf_3gb_all.txt"
    cat "$results/family_accuracy_14gb_all.txt" "$results/family_perf_14gb_all.txt"
    cat "$results/family_accuracy_32gb_all.txt" "$results/family_perf_32gb_all.txt"
} > "$results/family_results_all.txt"
cat "$results/family_results_all.txt"
