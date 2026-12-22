#!/bin/sh
set -eu

root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$root"

jobs=${IFELSE_BUILD_JOBS:-2}
batch_size=${IFELSE_CATALOG_BATCH_SIZE:-32}
min_free_kb=${IFELSE32_MIN_FREE_KB:-104857600}
min_free_ram_percent=${IFELSE32_MIN_FREE_RAM_PERCENT:-5}
case $jobs in
    ''|*[!0-9]*) echo "IFELSE_BUILD_JOBS must be a positive integer" >&2; exit 2 ;;
esac
case $batch_size in
    ''|*[!0-9]*) echo "IFELSE_CATALOG_BATCH_SIZE must be a positive integer" >&2; exit 2 ;;
esac
case $min_free_kb in
    ''|*[!0-9]*) echo "IFELSE32_MIN_FREE_KB must be a positive integer" >&2; exit 2 ;;
esac
case $min_free_ram_percent in
    ''|*[!0-9]*) echo "IFELSE32_MIN_FREE_RAM_PERCENT must be a positive integer" >&2; exit 2 ;;
esac
if [ "$jobs" -lt 1 ] || [ "$batch_size" -lt 1 ] || [ "$min_free_kb" -lt 1 ] || [ "$min_free_ram_percent" -lt 1 ]; then
    echo "build job, batch and resource values must be positive" >&2
    exit 2
fi
if [ "$jobs" -gt 4 ]; then
    jobs=4
fi

if command -v sysctl >/dev/null 2>&1; then
    ram_bytes=$(sysctl -n hw.memsize 2>/dev/null || echo 0)
    if [ "$ram_bytes" -lt 8589934592 ] && [ "$jobs" -gt 2 ]; then
        jobs=2
    fi
    if [ "$ram_bytes" -lt 4294967296 ]; then
        jobs=1
        if [ "$batch_size" -gt 8 ]; then
            batch_size=8
        fi
    fi
fi

resources_ok()
{
    available=$(df -k . | awk 'NR == 2 {print $4}')
    [ "$available" -ge "$min_free_kb" ] || return 1
    if [ -r /proc/meminfo ]; then
        available_ram=$(awk '/MemAvailable/ {print $2}' /proc/meminfo)
        total_ram=$(awk '/MemTotal/ {print $2}' /proc/meminfo)
        [ -n "$available_ram" ] && [ -n "$total_ram" ] || return 0
        [ "$available_ram" -ge $((total_ram * min_free_ram_percent / 100)) ] || return 1
    elif command -v memory_pressure >/dev/null 2>&1; then
        free_percent=$(memory_pressure 2>/dev/null | awk '/System-wide memory free percentage/ {value=$NF; gsub(/%/, "", value); print value; exit}')
        if [ -n "$free_percent" ]; then
            [ "$free_percent" -ge "$min_free_ram_percent" ] || return 1
        fi
    fi
    return 0
}

if ! resources_ok; then
    echo "insufficient free disk or memory for the Expert build" >&2
    exit 1
fi

: "${CXX:=c++}"
: "${LD:=ld}"
export CXX LD

for object in build32/main32.o build32/engine32.o build32/expert32.o build32/calculator32.o \
              build32/knowledge32.o build32/c_bridge32.o build32/catalog_dynamic32.o; do
    if [ ! -f "$object" ]; then
        echo "missing $object; run make -f Makefile32 full first" >&2
        exit 1
    fi
done

test -f generated32/cpp/shards.h || { echo "generated32 catalog missing; run make -f Makefile32 generate32" >&2; exit 1; }
test -f generated32/cpp/shards.txt || { echo "shard ranges missing" >&2; exit 1; }
mkdir -p build32/catalog/objects build32/catalog/batches build32/shards
rm -f build32/catalog/STOP build32/catalog/DONE
touch build32/catalog/progress.log
find generated32/cpp -name 'module_*.cpp' -print | sort > build32/catalog/modules.list.new
mv build32/catalog/modules.list.new build32/catalog/modules.list
if [ ! -s build32/catalog/modules.list ]; then
    echo "no generated catalog modules found" >&2
    exit 1
fi
module_count=$(wc -l < build32/catalog/modules.list | tr -d ' ')
manifest_count=$(sed -n 's/.*ifelse32_module_count = \([0-9][0-9]*\)U.*/\1/p' generated32/cpp/shards.h)
if [ "$module_count" != "$manifest_count" ]; then
    echo "module count does not match shard manifest" >&2
    exit 1
fi

initial_libraries=$(find build32/shards -name 'libifelse32_shard_*' -type f | wc -l | tr -d ' ')
initial_binary=0
if [ -x build32/ifelse-32gb ]; then
    initial_binary=1
fi
progress_before=$(wc -l < build32/catalog/progress.log | tr -d ' ')
start_epoch=$(date +%s)
printf 'catalog_jobs=%d\ncatalog_batch_size=%d\ncatalog_modules=%s\n' "$jobs" "$batch_size" "$module_count"

(
    while [ ! -f build32/catalog/DONE ]; do
        if ! resources_ok; then
            : > build32/catalog/STOP
            printf 'resource watchdog stopped the build at %s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" >> build32/catalog/resource.log
            exit 0
        fi
        sleep 15
    done
) &
watchdog=$!
cleanup()
{
    rm -f build32/catalog/DONE
    if [ -n "${watchdog:-}" ]; then
        kill "$watchdog" 2>/dev/null || true
    fi
}
trap cleanup 0 1 2 15

find generated32/cpp -name 'shard_*.cpp' -print | sort > build32/catalog/shards.list
if ! xargs -P "$jobs" -n 1 tools/compile32_object.sh < build32/catalog/shards.list; then
    : > build32/catalog/STOP
    echo "shard dispatcher compilation failed" >&2
    exit 1
fi
if ! xargs -P "$jobs" -n 1 tools/compile32_object.sh < build32/catalog/modules.list; then
    : > build32/catalog/STOP
    echo "catalog compilation failed; completed objects remain resumable" >&2
    exit 1
fi
if [ -f build32/catalog/STOP ]; then
    echo "build stopped by the resource guard" >&2
    exit 75
fi

: > build32/catalog/module_objects.list
while IFS= read -r source_file; do
    name=${source_file##*/}
    printf 'build32/catalog/objects/%s.o\n' "${name%.cpp}" >> build32/catalog/module_objects.list
done < build32/catalog/modules.list

tools/build32_known_answers.sh

while read -r tag offset count; do
    test -n "$tag" && test -n "$offset" && test -n "$count" || continue
    if [ -f build32/catalog/STOP ]; then
        exit 75
    fi
    shard_dir="build32/catalog/batches/shard_$tag"
    mkdir -p "$shard_dir"
    first=$((offset + 1))
    last=$((offset + count))
    sed -n "${first},${last}p" build32/catalog/module_objects.list > "$shard_dir/objects.list"
    {
        cksum < "$shard_dir/objects.list"
        printf 'batch_size=%s\n' "$batch_size"
    } > "$shard_dir/manifest.new"
    if [ ! -f "$shard_dir/manifest" ] || ! cmp -s "$shard_dir/manifest" "$shard_dir/manifest.new"; then
        rm -rf "$shard_dir/list_"* "$shard_dir/batch_"*.o
        cp "$shard_dir/manifest.new" "$shard_dir/manifest"
    fi
    rm -f "$shard_dir/manifest.new"
    split -l "$batch_size" "$shard_dir/objects.list" "$shard_dir/list_"

    batch_objects=
    for list in "$shard_dir"/list_*; do
        suffix=${list##*_}
        batch="$shard_dir/batch_$suffix.o"
        rebuild=0
        if [ ! -f "$batch" ]; then
            rebuild=1
        else
            while IFS= read -r object; do
                if [ "$object" -nt "$batch" ]; then
                    rebuild=1
                    break
                fi
            done < "$list"
        fi
        if [ "$rebuild" -eq 1 ]; then
            temporary="$batch.tmp.$$"
            rm -f "$temporary"
            if ! xargs "$LD" -r -o "$temporary" < "$list"; then
                rm -f "$temporary"
                : > build32/catalog/STOP
                echo "batch link failed for shard $tag" >&2
                exit 1
            fi
            mv "$temporary" "$batch"
        fi
        batch_objects="$batch_objects $batch"
    done

    extension=so
    shared_flag=-shared
    branch_flag=
    if [ "$(uname -s)" = "Darwin" ]; then
        extension=dylib
        shared_flag=-dynamiclib
        branch_flag=-Wl,-no_branch_islands
    fi
    library="build32/shards/libifelse32_shard_$tag.$extension"
    catalog_object="build32/catalog/objects/shard_$tag.o"
    rebuild=0
    if [ ! -f "$library" ] || [ "$catalog_object" -nt "$library" ]; then
        rebuild=1
    else
        for batch in $batch_objects; do
            if [ "$batch" -nt "$library" ]; then
                rebuild=1
                break
            fi
        done
    fi
    if [ "$rebuild" -eq 1 ]; then
        if ! resources_ok; then
            : > build32/catalog/STOP
            echo "resource guard stopped shard $tag link" >&2
            exit 75
        fi
        temporary="$library.tmp.$$"
        rm -f "$temporary"
        if ! "$CXX" -std=c++17 -O0 -g0 "$shared_flag" $branch_flag \
            $batch_objects "$catalog_object" -o "$temporary"; then
            rm -f "$temporary"
            : > build32/catalog/STOP
            echo "shared library link failed for shard $tag" >&2
            exit 1
        fi
        mv "$temporary" "$library"
        printf 'linked shard=%s\n' "$tag"
    fi
done < generated32/cpp/shards.txt

binary=build32/ifelse-32gb
rebuild=0
if [ ! -x "$binary" ]; then
    rebuild=1
else
    for object in build32/main32.o build32/engine32.o build32/expert32.o build32/calculator32.o \
                  build32/knowledge32.o build32/c_bridge32.o build32/catalog_dynamic32.o; do
        if [ "$object" -nt "$binary" ]; then
            rebuild=1
            break
        fi
    done
fi
if [ "$rebuild" -eq 1 ]; then
    dl_libs=
    if [ "$(uname -s)" != "Darwin" ]; then
        dl_libs=-ldl
    fi
    temporary="$binary.tmp.$$"
    rm -f "$temporary"
    if ! "$CXX" -std=c++17 -O0 -g0 \
        build32/main32.o build32/engine32.o build32/expert32.o build32/calculator32.o \
        build32/knowledge32.o build32/c_bridge32.o build32/catalog_dynamic32.o \
        $dl_libs -o "$temporary"; then
        rm -f "$temporary"
        exit 1
    fi
    mv "$temporary" "$binary"
fi

touch build32/catalog/DONE
end_epoch=$(date +%s)
elapsed=$((end_epoch - start_epoch))
progress_after=$(wc -l < build32/catalog/progress.log | tr -d ' ')
reused=0
final_libraries=$(find build32/shards -name 'libifelse32_shard_*' -type f | wc -l | tr -d ' ')
if [ "$initial_binary" -eq 1 ] && [ "$initial_libraries" -eq "$final_libraries" ] && \
   [ "$progress_after" -eq "$progress_before" ]; then
    reused=1
fi
source_bytes=$(find generated32/cpp -name 'module_*.cpp' -exec wc -c {} + | awk '$2 ~ /module_[0-9]+\.cpp$/ {bytes += $1} END {printf "%.0f", bytes}')
library_bytes=$(find build32/shards -name 'libifelse32_shard_*' -type f -exec wc -c {} + | awk '$2 ~ /libifelse32_shard_/ {bytes += $1} END {printf "%.0f", bytes}')
{
    printf 'catalog_modules=%s\n' "$module_count"
    printf 'catalog_shards=%s\n' "$final_libraries"
    printf 'source_bytes=%s\n' "$source_bytes"
    printf 'compiled_library_bytes=%s\n' "$library_bytes"
    printf 'build_elapsed_seconds=%s\n' "$elapsed"
    printf 'build_reused=%s\n' "$reused"
} > build32/last_build_results.txt
if [ ! -f build32/build_results.txt ]; then
    cp build32/last_build_results.txt build32/build_results.txt
fi
if [ ! -f build32/build_invocation_timing.txt ]; then
    printf 'build_invocation_elapsed_seconds=%s\nbuild_invocation_start_epoch=%s\nbuild_invocation_end_epoch=%s\ntiming_scope=successful_invocation_only\n' \
        "$elapsed" "$start_epoch" "$end_epoch" > build32/build_invocation_timing.txt
fi
printf 'catalog_modules=%s\nsource_bytes=%s\ncompiled_library_bytes=%s\nbuild_elapsed_seconds=%s\n' \
    "$module_count" "$source_bytes" "$library_bytes" "$elapsed"
