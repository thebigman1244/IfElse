#!/bin/sh
set -eu

root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$root"

list=build14/catalog/modules.list
test -s "$list" || { echo "module list missing" >&2; exit 1; }
first_source=$(head -1 "$list")
last_source=$(tail -1 "$list")
first_file=${first_source##*/}
last_file=${last_source##*/}
first_name=${first_file%.cpp}
last_name=${last_file%.cpp}

build_one()
{
    name=$1
    output=$2
    function_name=ifelse_$name
    temporary="$output.tmp.$$"
    rm -f "$temporary"
    ${CXX:-c++} -std=c++17 -O0 -g0 -DIFELSE14_FUNCTION="$function_name" \
        tools/module_driver14.cpp "build14/catalog/objects/$name.o" -o "$temporary"
    mv "$temporary" "$output"
}

build_one "$first_name" build14/module_first14
build_one "$last_name" build14/module_last14
first=$(./build14/module_first14 42)
last=$(./build14/module_last14 42)
printf 'first=%s\nlast=%s\nfirst_module=%s\nlast_module=%s\n' \
    "$first" "$last" "$first_name" "$last_name" > build14/known_answers.txt
printf 'known_answers=ok first_module=%s last_module=%s\n' "$first_name" "$last_name"
