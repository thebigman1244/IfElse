#!/bin/sh
set -eu

root=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
cd "$root"
out=${1:-"$root/dist14"}
version=v2.0.0
name="ifelse-14gb-${version}-macos-arm64"
source_name="ifelse-14gb-${version}-source"
chunk_bytes=536870912
asset_limit=2147483648
package_min_free_kb=${IFELSE14_PACKAGE_MIN_FREE_KB:-52428800}

if [ ! -x build14/ifelse-14gb ] || [ ! -d build14/shards ]; then
    echo "full 14 GB launcher or shard directory missing" >&2
    exit 1
fi
if [ ! -f benchmarks14/full_test_results.txt ] || [ ! -f benchmarks14/full_results.txt ]; then
    echo "full test or benchmark results missing; run make -f Makefile14 test-full bench-full" >&2
    exit 1
fi
for required in MODEL_CARD_14GB.md README_14GB.md docs/BUILD14.md RELEASE_NOTES_v2.0.0.md benchmarks14/source_manifest.txt benchmarks14/api_ledger.txt; do
    if [ ! -f "$required" ]; then
        echo "missing $required" >&2
        exit 1
    fi
done

for shard in 00 01 02 03 04 05 06 07; do
    test -s "build14/shards/libifelse14_shard_$shard.dylib" || {
        echo "missing macOS shard $shard" >&2
        exit 1
    }
done
# Never clear an existing release or an arbitrary caller-supplied directory.
parent=$(dirname -- "$out")
mkdir -p "$parent"
available_kb=$(df -k "$parent" | awk 'NR == 2 {print $4}')
if [ "$available_kb" -lt "$package_min_free_kb" ]; then
    echo "insufficient free disk for packaging: ${available_kb} KiB available, ${package_min_free_kb} KiB required" >&2
    exit 1
fi
mkdir -- "$out" || {
    echo "Choose a new output directory for this build: $out" >&2
    exit 1
}
out=$(CDPATH='' cd "$out" && pwd)
work="$out/.work"
mkdir "$work"

stage="$work/$name"
mkdir -p "$stage"
ln build14/ifelse-14gb "$stage/ifelse-14gb" 2>/dev/null || cp build14/ifelse-14gb "$stage/ifelse-14gb"
for shard in 00 01 02 03 04 05 06 07; do
    library="build14/shards/libifelse14_shard_$shard.dylib"
    ln "$library" "$stage/${library##*/}" 2>/dev/null || cp "$library" "$stage/${library##*/}"
done
cp LICENSE "$stage/LICENSE"
cp MODEL_CARD_14GB.md "$stage/MODEL_CARD.md"
cp benchmarks14/full_results.txt "$stage/RESULTS.txt"
cp benchmarks14/full_test_results.txt "$stage/TEST_RESULTS.txt"
if [ -f benchmarks/family_results.txt ]; then
    cp benchmarks/family_results.txt "$stage/FAMILY_RESULTS.txt"
fi
cp benchmarks14/source_manifest.txt "$stage/SOURCE_MANIFEST.txt"
cp benchmarks14/api_ledger.txt "$stage/API_LEDGER.txt"
cat > "$stage/README.txt" <<'EOF'
IfElse-14GB v2.0.0 · Large Conditional Model
macOS ARM64 compiled model

Launch:
  ./ifelse-14gb

Keep ifelse-14gb and all libifelse14_shard_*.dylib files in this directory.
The launcher loads one shard at a time and makes zero runtime API calls.

Verify the extracted files:
  shasum -a 256 -c SHA256SUMS

Platform support:
  macOS ARM64: tested
  Linux, Windows: untested

Source and reproducible generator:
  The source archive is distributed as separate compressed parts.
  Reconstruct it with: cat ifelse-14gb-v2.0.0-source.tar.gz.part_* > ifelse-14gb-v2.0.0-source.tar.gz

License: MIT
EOF
(
    cd "$stage"
    shasum -a 256 ifelse-14gb libifelse14_shard_* LICENSE MODEL_CARD.md README.txt RESULTS.txt TEST_RESULTS.txt > SHA256SUMS
    if [ -f FAMILY_RESULTS.txt ]; then
        shasum -a 256 FAMILY_RESULTS.txt >> SHA256SUMS
    fi
    shasum -a 256 SOURCE_MANIFEST.txt >> SHA256SUMS
    shasum -a 256 API_LEDGER.txt >> SHA256SUMS
)
tar -czf "$work/$name.tar.gz" -C "$work" "$name"
rm -rf "$stage"

tar -czf "$work/$source_name.tar.gz" \
    generated14 Makefile Makefile14 include include14 src src14 tests tests14 tools benchmarks benchmarks14 docs \
    .gitignore .gitattributes LICENSE CITATION.cff README.md README_14GB.md MODEL_CARD.md MODEL_CARD_14GB.md \
    ARCHITECTURE.md CHANGELOG.md install.sh RELEASE_NOTES_v1.0.0.md RELEASE_NOTES_v2.0.0.md

split_archive()
{
    archive=$1
    prefix=$2
    split -b "$chunk_bytes" "$archive" "$out/${prefix}.part_"
}
split_archive "$work/$name.tar.gz" "$name.tar.gz"
split_archive "$work/$source_name.tar.gz" "$source_name.tar.gz"

(
    cd "$out"
    shasum -a 256 "${name}.tar.gz.part_"* > SHA256SUMS
    shasum -a 256 "${source_name}.tar.gz.part_"* > SOURCE_SHA256SUMS
)
(
    cd "$work"
    shasum -a 256 "$name.tar.gz" "$source_name.tar.gz" > "$out/ARCHIVE_SHA256SUMS"
)

asset_count=0
for asset in "$out/${name}.tar.gz.part_"* "$out/${source_name}.tar.gz.part_"*; do
    bytes=$(wc -c < "$asset" | tr -d '[:space:]')
    if [ "$bytes" -eq 0 ] || [ "$bytes" -ge "$asset_limit" ]; then
        echo "invalid release asset size: $asset ($bytes)" >&2
        exit 1
    fi
    asset_count=$((asset_count + 1))
done
(
    cd "$out"
    shasum -a 256 -c SHA256SUMS >/dev/null
    shasum -a 256 -c SOURCE_SHA256SUMS >/dev/null
)
printf 'release_assets=%s\nasset_limit_bytes=%s\nchunk_bytes=%s\ncompiled_archive=%s\nsource_archive=%s\n' \
    "$((asset_count + 3))" "$asset_limit" "$chunk_bytes" "$work/$name.tar.gz" "$work/$source_name.tar.gz"
