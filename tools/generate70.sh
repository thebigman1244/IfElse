#!/bin/sh
set -eu

root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$root"

target=${IFELSE70_TARGET_BYTES:-70000000000}
rules=${IFELSE70_RULES:-8192}
branches=${IFELSE70_BRANCHES:-8}
operations=${IFELSE70_OPERATIONS:-1}
seed=${IFELSE70_SEED:-70000000000}
shards=${IFELSE70_SHARDS:-64}
min_free_kb=${IFELSE70_MIN_FREE_KB:-20971520}
min_free_ram_percent=${IFELSE70_MIN_FREE_RAM_PERCENT:-5}
state=build70/generation_state
mkdir -p "$state" build70
rm -f "$state/STOP"
: > "$state/progress.log"
: > build70/generation.log

if [ ! -x build70/generate ]; then
    echo "build70/generate is missing; run make -f Makefile70 build70/generate" >&2
    exit 1
fi

resources_ok()
{
    available=$(df -k . | awk 'NR == 2 {print $4}')
    [ "$available" -ge "$min_free_kb" ] || return 1
    if command -v memory_pressure >/dev/null 2>&1; then
        free_percent=$(memory_pressure 2>/dev/null | awk '/System-wide memory free percentage/ {value=$NF; gsub(/%/, "", value); print value; exit}')
        if [ -n "$free_percent" ] && [ "$free_percent" -lt "$min_free_ram_percent" ]; then
            return 1
        fi
    fi
    return 0
}

if ! resources_ok; then
    echo "insufficient resources before Frontier generation" >&2
    exit 1
fi

./build70/generate --output generated70 --target-bytes "$target" \
    --rules-per-module "$rules" --branches "$branches" --operations "$operations" \
    --seed "$seed" --shards "$shards" --symbol-prefix ifelse70 \
    > build70/generation.log 2>&1 &
pid=$!

(
    while kill -0 "$pid" 2>/dev/null; do
        if ! resources_ok; then
            : > "$state/STOP"
            printf 'generation watchdog stopped pid=%s at %s\n' "$pid" "$(date -u +%Y-%m-%dT%H:%M:%SZ)" >> "$state/resource.log"
            kill "$pid" 2>/dev/null || true
            exit 0
        fi
        free_kib=$(df -k . | awk 'NR == 2 {print $4}')
        printf '%s free_kib=%s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$free_kib" >> "$state/progress.log"
        sleep 30
    done
) &
watchdog=$!

cleanup()
{
    if [ -n "${watchdog:-}" ]; then
        kill "$watchdog" 2>/dev/null || true
        wait "$watchdog" 2>/dev/null || true
    fi
}
trap cleanup 0 1 2 15

set +e
wait "$pid"
status=$?
set -e

if [ -f "$state/STOP" ]; then
    echo "Frontier generation stopped by the resource guard; partial output retained for inspection" >&2
    exit 75
fi
if [ "$status" -ne 0 ]; then
    echo "Frontier generation failed with status $status; see build70/generation.log" >&2
    exit "$status"
fi
if ! resources_ok; then
    echo "Frontier generation finished below the resource floor; inspect before compiling" >&2
    exit 75
fi

printf 'generation=complete\n' >> build70/generation.log
printf 'generation_log=build70/generation.log\nprogress_log=%s/progress.log\n' "$state"
cat build70/generation.log
