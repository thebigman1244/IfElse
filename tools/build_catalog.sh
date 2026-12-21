#!/bin/sh
set -eu

root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$root"

jobs=${IFELSE_BUILD_JOBS:-4}
batch_size=${IFELSE_CATALOG_BATCH_SIZE:-64}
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

: "${CXX:=c++}"
: "${LD:=ld}"
export CXX LD

for object in build/main.o build/engine.o build/calculator.o build/knowledge_catalog.o build/c_bridge.o build/catalog_dynamic.o; do
    if [ ! -f "$object" ]; then
        echo "missing $object; run make full first" >&2
        exit 1
    fi
done

mkdir -p build/catalog/objects build/catalog/batches
find generated/cpp -name 'module_*.cpp' -print | sort > build/catalog/modules.list
if [ ! -s build/catalog/modules.list ]; then
    echo "no generated catalog modules found; run make generate first" >&2
    exit 1
fi

printf 'catalog_jobs=%d\ncatalog_batch_size=%d\n' "$jobs" "$batch_size"
if [ -f build/catalog/objects/catalog.o ] && [ generated/cpp/catalog.h -nt build/catalog/objects/catalog.o ]; then
    rm -f build/catalog/objects/catalog.o
fi
tools/compile_catalog_object.sh generated/cpp/catalog.cpp
xargs -P "$jobs" -n 1 tools/compile_catalog_object.sh < build/catalog/modules.list

object_list=build/catalog/module_objects.list
: > "$object_list"
while IFS= read -r source_file; do
    name=${source_file##*/}
    printf 'build/catalog/objects/%s.o\n' "${name%.cpp}" >> "$object_list"
done < build/catalog/modules.list

manifest=build/catalog/manifest.cksum
{
    cksum < "$object_list"
    printf 'batch_size=%s\n' "$batch_size"
} > build/catalog/manifest.new
if [ ! -f "$manifest" ] || ! cmp -s "$manifest" build/catalog/manifest.new; then
    rm -f build/catalog/batches/batchlist_* build/catalog/batches/batch_*.o \
        build/catalog/catalog-modules-all.o build/catalog/catalog-all.o
    cp build/catalog/manifest.new "$manifest"
fi
rm -f build/catalog/manifest.new
rm -f build/catalog/batches/batchlist_*
split -l "$batch_size" "$object_list" build/catalog/batches/batchlist_

for list in build/catalog/batches/batchlist_*; do
    suffix=${list##*_}
    batch="build/catalog/batches/batch_${suffix}.o"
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
done

all_inputs=build/catalog/all_inputs.list
: > "$all_inputs"
for list in build/catalog/batches/batchlist_*; do
    suffix=${list##*_}
    printf 'build/catalog/batches/batch_%s.o\n' "$suffix" >> "$all_inputs"
done

modules_all=build/catalog/catalog-modules-all.o
rebuild=0
if [ ! -f "$modules_all" ]; then
    rebuild=1
else
    while IFS= read -r input; do
        if [ "$input" -nt "$modules_all" ]; then
            rebuild=1
            break
        fi
    done < "$all_inputs"
fi
if [ "$rebuild" -eq 1 ]; then
    temporary="$modules_all.tmp.$$"
    rm -f "$temporary"
    xargs "$LD" -r -o "$temporary" < "$all_inputs"
    mv "$temporary" "$modules_all"
fi

library=build/libifelse_catalog.so
shared_flag=-shared
branch_flag=
if [ "$(uname -s)" = "Darwin" ]; then
    library=build/libifelse_catalog.dylib
    shared_flag=-dynamiclib
    branch_flag=-Wl,-no_branch_islands
fi
rebuild=0
if [ ! -f "$library" ] || [ "$modules_all" -nt "$library" ] || [ build/catalog/objects/catalog.o -nt "$library" ]; then
    rebuild=1
fi
if [ "$rebuild" -eq 1 ]; then
    temporary="$library.tmp.$$"
    rm -f "$temporary"
    "$CXX" -std=c++17 -O0 -g0 "$shared_flag" $branch_flag \
        "$modules_all" build/catalog/objects/catalog.o -o "$temporary"
    mv "$temporary" "$library"
fi

dl_libs=
if [ "$(uname -s)" != "Darwin" ]; then
    dl_libs=-ldl
fi
binary=build/ifelse-full
rebuild=0
if [ ! -f "$binary" ]; then
    rebuild=1
else
    for object in build/main.o build/engine.o build/calculator.o build/knowledge_catalog.o build/c_bridge.o build/catalog_dynamic.o; do
        if [ "$object" -nt "$binary" ]; then
            rebuild=1
            break
        fi
    done
fi
if [ "$rebuild" -eq 1 ]; then
    temporary="$binary.tmp.$$"
    rm -f "$temporary"
    "$CXX" -std=c++17 -O0 -g0 \
        build/main.o build/engine.o build/calculator.o build/knowledge_catalog.o build/c_bridge.o \
        build/catalog_dynamic.o $dl_libs -o "$temporary"
    mv "$temporary" "$binary"
fi

rm -f build/catalog/catalog-all.o
printf 'catalog_modules=%s\ncatalog_library=%s\nfull_binary=%s\n' \
    "$(wc -l < build/catalog/modules.list | tr -d ' ')" "$library" "$binary"
