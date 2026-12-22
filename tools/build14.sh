#!/bin/sh
set -eu

root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$root"

jobs=${IFELSE_BUILD_JOBS:-2}
batch_size=${IFELSE_CATALOG_BATCH_SIZE:-32}
min_free_kb=${IFELSE14_MIN_FREE_KB:-100663296}
case $jobs in
    ''|*[!0-9]*) echo "IFELSE_BUILD_JOBS must be a positive integer" >&2; exit 2 ;;
esac
case $batch_size in
    ''|*[!0-9]*) echo "IFELSE_CATALOG_BATCH_SIZE must be a positive integer" >&2; exit 2 ;;
esac
if [ "$jobs" -lt 1 ] || [ "$batch_size" -lt 1 ]; then
    echo "build job and batch sizes must be positive" >&2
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
available_kb=$(df -k . | awk 'NR == 2 {print $4}')
if [ "$available_kb" -lt "$min_free_kb" ]; then
    echo "insufficient free disk: ${available_kb} KiB available, ${min_free_kb} KiB required" >&2
    exit 1
fi

: "${CXX:=c++}"
: "${LD:=ld}"
export CXX LD

for object in build14/main14.o build14/engine14.o build14/calculator14.o \
              build14/knowledge14.o build14/c_bridge14.o build14/catalog_dynamic14.o; do
    if [ ! -f "$object" ]; then
        echo "missing $object; run make -f Makefile14 full first" >&2
        exit 1
    fi
done

test -f generated14/cpp/shards.h || { echo "generated14 catalog missing; run make -f Makefile14 generate14" >&2; exit 1; }
test -f generated14/cpp/shards.txt || { echo "shard ranges missing" >&2; exit 1; }
mkdir -p build14/catalog/objects build14/catalog/batches build14/shards
find generated14/cpp -name 'module_*.cpp' -print | sort > build14/catalog/modules.list.new
mv build14/catalog/modules.list.new build14/catalog/modules.list
if [ ! -s build14/catalog/modules.list ]; then
    echo "no generated catalog modules found" >&2
    exit 1
fi
module_count=$(wc -l < build14/catalog/modules.list | tr -d ' ')
manifest_count=$(sed -n 's/.*ifelse14_module_count = \([0-9][0-9]*\)U.*/\1/p' generated14/cpp/shards.h)
if [ "$module_count" != "$manifest_count" ]; then
    echo "module count does not match shard manifest" >&2
    exit 1
fi

initial_libraries=$(find build14/shards -name 'libifelse14_shard_*' -type f | wc -l | tr -d ' ')
initial_binary=0
if [ -x build14/ifelse-14gb ]; then
    initial_binary=1
fi
start_epoch=$(date +%s)

printf 'catalog_jobs=%d\ncatalog_batch_size=%d\ncatalog_modules=%s\n' "$jobs" "$batch_size" "$module_count"
find generated14/cpp -name 'shard_*.cpp' -print | sort > build14/catalog/shards.list
xargs -P "$jobs" -n 1 tools/compile14_object.sh < build14/catalog/shards.list
xargs -P "$jobs" -n 1 tools/compile14_object.sh < build14/catalog/modules.list

: > build14/catalog/module_objects.list
while IFS= read -r source_file; do
    name=${source_file##*/}
    printf 'build14/catalog/objects/%s.o\n' "${name%.cpp}" >> build14/catalog/module_objects.list
done < build14/catalog/modules.list

tools/build14_known_answers.sh

while read -r tag offset count; do
    test -n "$tag" && test -n "$offset" && test -n "$count" || continue
    shard_dir="build14/catalog/batches/shard_$tag"
    mkdir -p "$shard_dir"
    first=$((offset + 1))
    last=$((offset + count))
    sed -n "${first},${last}p" build14/catalog/module_objects.list > "$shard_dir/objects.list"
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
            xargs "$LD" -r -o "$temporary" < "$list"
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
    library="build14/shards/libifelse14_shard_$tag.$extension"
    catalog_object="build14/catalog/objects/shard_$tag.o"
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
        temporary="$library.tmp.$$"
        rm -f "$temporary"
        "$CXX" -std=c++17 -O0 -g0 "$shared_flag" $branch_flag \
            $batch_objects "$catalog_object" -o "$temporary"
        mv "$temporary" "$library"
    fi
done < generated14/cpp/shards.txt

binary=build14/ifelse-14gb
rebuild=0
if [ ! -x "$binary" ]; then
    rebuild=1
else
    for object in build14/main14.o build14/engine14.o build14/calculator14.o \
                  build14/knowledge14.o build14/c_bridge14.o build14/catalog_dynamic14.o; do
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
    "$CXX" -std=c++17 -O0 -g0 \
        build14/main14.o build14/engine14.o build14/calculator14.o \
        build14/knowledge14.o build14/c_bridge14.o build14/catalog_dynamic14.o \
        $dl_libs -o "$temporary"
    mv "$temporary" "$binary"
fi

end_epoch=$(date +%s)
elapsed=$((end_epoch - start_epoch))
reused=0
if [ "$initial_binary" -eq 1 ] && [ "$initial_libraries" -eq "$(find build14/shards -name 'libifelse14_shard_*' -type f | wc -l | tr -d ' ')" ]; then
    reused=1
fi
source_bytes=$(find generated14/cpp -name 'module_*.cpp' -exec wc -c {} + | awk '$2 ~ /module_[0-9]+\.cpp$/ {bytes += $1} END {printf "%.0f", bytes}')
library_bytes=$(find build14/shards -name 'libifelse14_shard_*' -type f -exec wc -c {} + | awk '$2 ~ /libifelse14_shard_/ {bytes += $1} END {printf "%.0f", bytes}')
{
    printf 'catalog_modules=%s\n' "$module_count"
    printf 'source_bytes=%s\n' "$source_bytes"
    printf 'compiled_library_bytes=%s\n' "$library_bytes"
    printf 'build_elapsed_seconds=%s\n' "$elapsed"
    printf 'build_reused=%s\n' "$reused"
} > build14/last_build_results.txt
if [ ! -f build14/build_results.txt ]; then
    cp build14/last_build_results.txt build14/build_results.txt
fi
if [ ! -f build14/build_invocation_timing.txt ]; then
    printf 'build_invocation_elapsed_seconds=%s\nbuild_invocation_start_epoch=%s\nbuild_invocation_end_epoch=%s\ntiming_scope=successful_invocation_only\n' \
        "$elapsed" "$start_epoch" "$end_epoch" > build14/build_invocation_timing.txt
    if [ -f build14/initial_timeout.txt ]; then
        initial_seconds=$(awk -F= '$1 == "initial_invocation_timeout_seconds" {print $2}' build14/initial_timeout.txt)
        cat build14/initial_timeout.txt >> build14/build_invocation_timing.txt
        printf 'observed_active_invocation_seconds=%s\nuninterrupted_full_build_time=unmeasured\n' \
            "$((elapsed + initial_seconds))" >> build14/build_invocation_timing.txt
    fi
fi
printf 'catalog_modules=%s\nsource_bytes=%s\ncompiled_library_bytes=%s\nbuild_elapsed_seconds=%s\n' \
    "$module_count" "$source_bytes" "$library_bytes" "$elapsed"
