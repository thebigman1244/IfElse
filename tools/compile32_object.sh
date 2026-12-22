#!/bin/sh
set -eu

root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$root"
source_file=$1
name=${source_file##*/}
object="build32/catalog/objects/${name%.cpp}.o"
mkdir -p build32/catalog/objects

if [ -f build32/catalog/STOP ]; then
    exit 75
fi
if [ -f "$object" ] && [ ! "$source_file" -nt "$object" ]; then
    exit 0
fi

min_free_kb=${IFELSE32_MIN_FREE_KB:-104857600}
min_free_ram_percent=${IFELSE32_MIN_FREE_RAM_PERCENT:-5}
available_kb=$(df -k . | awk 'NR == 2 {print $4}')
resource_failure=
if [ "$available_kb" -lt "$min_free_kb" ]; then
    resource_failure="free disk ${available_kb} KiB is below ${min_free_kb} KiB"
fi
if [ -z "$resource_failure" ] && [ -r /proc/meminfo ]; then
    ram_available_kb=$(awk '/MemAvailable/ {print $2}' /proc/meminfo)
    ram_total_kb=$(awk '/MemTotal/ {print $2}' /proc/meminfo)
    if [ -n "$ram_available_kb" ] && [ -n "$ram_total_kb" ] && \
       [ "$ram_available_kb" -lt $((ram_total_kb * min_free_ram_percent / 100)) ]; then
        resource_failure="available memory ${ram_available_kb} KiB is critically low"
    fi
elif [ -z "$resource_failure" ] && command -v memory_pressure >/dev/null 2>&1; then
    ram_free_percent=$(memory_pressure 2>/dev/null | awk '/System-wide memory free percentage/ {value=$NF; gsub(/%/, "", value); print value; exit}')
    if [ -n "$ram_free_percent" ] && [ "$ram_free_percent" -lt "$min_free_ram_percent" ]; then
        resource_failure="free memory ${ram_free_percent}% is critically low"
    fi
fi
if [ -n "$resource_failure" ]; then
    : > build32/catalog/STOP
    printf 'compile stopped: %s\n' "$resource_failure" >&2
    exit 75
fi

temporary="$object.tmp.$$"
rm -f "$temporary"
trap 'rm -f "$temporary"' 0 1 2 15
if ! ${CXX:-c++} ${CATALOG_CXXFLAGS:--std=c++17 -O0 -g0 -fPIC -fno-exceptions -fno-rtti} \
    -c "$source_file" -o "$temporary"; then
    : > build32/catalog/STOP
    exit 1
fi
mv "$temporary" "$object"
trap - 0 1 2 15
printf '%s\n' "$name" >> build32/catalog/progress.log
