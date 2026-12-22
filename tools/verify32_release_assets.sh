#!/bin/sh
set -eu
export LC_ALL=C

if [ "$#" -ne 1 ]; then
    echo "usage: tools/verify32_release_assets.sh DOWNLOADED_ASSET_DIRECTORY" >&2
    exit 2
fi
dir=$1
test -d "$dir" || { echo "asset directory missing" >&2; exit 1; }
dir=$(CDPATH='' cd -- "$dir" && pwd -P)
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
(cd "$IFELSE_CATALOG_PATH" && shasum -a 256 -c SHA256SUMS >/dev/null)
"$launcher" --stats | grep -q 'model=IfElse-32GB'
# A missing shard can still produce a successful response with result=0.
# Check the released layout independently of the packaged manifest.
shard=0
while [ "$shard" -lt 16 ]; do
    tag=$(printf '%02d' "$shard")
    module=$((shard * 397))
    grep -qx "$tag $module 397" "$IFELSE_CATALOG_PATH/SOURCE_MANIFEST.txt"
    test -s "$IFELSE_CATALOG_PATH/libifelse32_shard_$tag.dylib"
    result=$("$launcher" --catalog "$module" 42)
    echo "$result" | grep -Eq "^module=$module value=42 result=[1-9][0-9]*$" || {
        echo "shard dispatch failed at module $module" >&2
        exit 1
    }
    shard=$((shard + 1))
done
if [ -n "${IFELSE32_SELFTEST:-}" ]; then
    "$IFELSE32_SELFTEST"
fi
printf 'release_asset_verification=ok\ncompiled_archive=%s\nsource_archive=%s\n' "$name.tar.gz" "$source_name.tar.gz"
