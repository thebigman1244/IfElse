#!/bin/sh
set -eu

if [ "$#" -ne 1 ]; then
    echo "usage: tools/verify32_release_assets.sh DOWNLOADED_ASSET_DIRECTORY" >&2
    exit 2
fi
root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$root"
dir=$1
test -d "$dir" || { echo "asset directory missing" >&2; exit 1; }
cd "$dir"
name=ifelse-32gb-v3.0.0-macos-arm64
source_name=ifelse-32gb-v3.0.0-source

shasum -a 256 -c SHA256SUMS >/dev/null
shasum -a 256 -c SOURCE_SHA256SUMS >/dev/null
work=$(mktemp -d "${TMPDIR:-/tmp}/ifelse32-release-verify.XXXXXX")
trap 'rm -rf "$work"' EXIT HUP INT TERM
cat "$name.tar.gz.part_"* > "$work/$name.tar.gz"
cat "$source_name.tar.gz.part_"* > "$work/$source_name.tar.gz"
for archive in "$name.tar.gz" "$source_name.tar.gz"; do
    expected=$(awk -v file="$archive" '$2 == file {print $1}' ARCHIVE_SHA256SUMS)
    actual=$(shasum -a 256 "$work/$archive" | awk '{print $1}')
    test -n "$expected" && test "$expected" = "$actual" || {
        echo "archive checksum mismatch: $archive" >&2
        exit 1
    }
done
tar -tzf "$work/$source_name.tar.gz" > "$work/source-files.list"
grep -q '^generated32/cpp/module_00000.cpp$' "$work/source-files.list"
grep -q '^tools/generate.cpp$' "$work/source-files.list"
mkdir "$work/extracted"
tar -xzf "$work/$name.tar.gz" -C "$work/extracted"
launcher="$work/extracted/$name/ifelse-32gb"
test -x "$launcher"
export IFELSE_CATALOG_PATH="$work/extracted/$name"
"$launcher" --stats | grep -q 'model=IfElse-32GB'
"$launcher" --catalog 0 42 | grep -q 'module=0 value=42 result='
awk '/^[0-9][0-9] [0-9]+ [0-9]+$/ {print $2}' "$work/extracted/$name/SOURCE_MANIFEST.txt" > "$work/shard-offsets.list"
while read -r module; do
    test -n "$module" || continue
    "$launcher" --catalog "$module" 42 | grep -q "module=$module value=42 result=" || {
        echo "shard known-answer failure at module $module" >&2
        exit 1
    }
done < "$work/shard-offsets.list"
if [ -n "${IFELSE32_SELFTEST:-}" ]; then
    "$IFELSE32_SELFTEST"
fi
printf 'release_asset_verification=ok\ncompiled_archive=%s\nsource_archive=%s\n' "$name.tar.gz" "$source_name.tar.gz"
