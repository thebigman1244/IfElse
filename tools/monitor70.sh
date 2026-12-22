#!/bin/sh
set -eu
root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$root"
log=build70/resource_monitor.log
: > "$log"
minimum_free=$(df -k . | awk 'NR == 2 {print $4}')
total_kib=$(df -k . | awk 'NR == 2 {print $2}')
samples=0
while [ ! -f build70/catalog/COMPLETE ] && [ ! -f build70/catalog/STOP ]; do
    free_kib=$(df -k . | awk 'NR == 2 {print $4}')
    if [ "$free_kib" -lt "$minimum_free" ]; then minimum_free=$free_kib; fi
    free_percent=$(memory_pressure 2>/dev/null | awk '/System-wide memory free percentage/ {value=$NF; gsub(/%/, "", value); print value; exit}')
    printf '%s free_kib=%s volume_used_kib=%s memory_free_percent=%s\n' \
        "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$free_kib" "$((total_kib - free_kib))" "${free_percent:-unknown}" >> "$log"
    samples=$((samples + 1))
    sleep 30
done
{
    printf 'monitor_samples=%s\n' "$samples"
    printf 'minimum_free_kib=%s\n' "$minimum_free"
    printf 'maximum_volume_used_kib=%s\n' "$((total_kib - minimum_free))"
    printf 'monitor_complete=%s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)"
} >> "$log"
