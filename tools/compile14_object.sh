#!/bin/sh
set -eu

root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$root"
source_file=$1
name=${source_file##*/}
object="build14/catalog/objects/${name%.cpp}.o"

if [ -f "$object" ] && [ ! "$source_file" -nt "$object" ]; then
    exit 0
fi

mkdir -p build14/catalog/objects
temporary="$object.tmp.$$"
rm -f "$temporary"
trap 'rm -f "$temporary"' 0 1 2 15
${CXX:-c++} ${CATALOG_CXXFLAGS:--std=c++17 -O0 -g0 -fPIC -fno-exceptions -fno-rtti} \
    -c "$source_file" -o "$temporary"
mv "$temporary" "$object"
trap - 0 1 2 15
