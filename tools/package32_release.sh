#!/bin/sh
set -eu

root=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
cd "$root"
out=${1:-"$root/dist32"}
version=v3.0.0
name="ifelse-32gb-${version}-macos-arm64"
source_name="ifelse-32gb-${version}-source"
chunk_bytes=536870912
asset_limit=2147483648
package_min_free_kb=${IFELSE32_PACKAGE_MIN_FREE_KB:-52428800}

if [ ! -x build32/ifelse-32gb ] || [ ! -d build32/shards ]; then
    echo "full 32 GB launcher or shard directory missing" >&2
    exit 1
fi
if [ ! -f benchmarks32/full_test_results.txt ] || [ ! -f benchmarks32/full_results.txt ]; then
    echo "full test or benchmark results missing; run make -f Makefile32 test-full bench-full" >&2
    exit 1
fi
for required in MODEL_CARD_32GB.md README_32GB.md docs/BUILD32.md RELEASE_NOTES_v3.0.0.md \
                benchmarks32/source_manifest.txt benchmarks32/api_ledger.txt; do
    if [ ! -f "$required" ]; then
        echo "missing $required" >&2
        exit 1
    fi
done

test -s generated32/cpp/shards.txt || { echo "shard manifest missing" >&2; exit 1; }
while read -r tag offset count; do
    test -n "$tag" && test -n "$offset" && test -n "$count" || continue
    test -s "build32/shards/libifelse32_shard_$tag.dylib" || {
        echo "missing macOS shard $tag" >&2
        exit 1
    }
done < generated32/cpp/shards.txt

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
ln build32/ifelse-32gb "$stage/ifelse-32gb" 2>/dev/null || cp build32/ifelse-32gb "$stage/ifelse-32gb"
while read -r tag offset count; do
    test -n "$tag" && test -n "$offset" && test -n "$count" || continue
    library="build32/shards/libifelse32_shard_$tag.dylib"
    ln "$library" "$stage/${library##*/}" 2>/dev/null || cp "$library" "$stage/${library##*/}"
done < generated32/cpp/shards.txt
cp LICENSE "$stage/LICENSE"
cp MODEL_CARD_32GB.md "$stage/MODEL_CARD.md"
cp benchmarks32/full_results.txt "$stage/RESULTS.txt"
cp benchmarks32/full_test_results.txt "$stage/TEST_RESULTS.txt"
if [ -f benchmarks/family_results_all.txt ]; then
    cp benchmarks/family_results_all.txt "$stage/FAMILY_RESULTS.txt"
fi
cp benchmarks32/source_manifest.txt "$stage/SOURCE_MANIFEST.txt"
cp benchmarks32/api_ledger.txt "$stage/API_LEDGER.txt"
cat > "$stage/README.txt" <<'EOF'
IfElse-32GB v3.0.0 · Expert Edition · Large Conditional Model
macOS ARM64 compiled model

Launch:
  ./ifelse-32gb

Keep ifelse-32gb and all libifelse32_shard_*.dylib files in this directory.
The launcher loads one shard at a time and makes zero runtime API calls.

Verify the extracted files:
  shasum -a 256 -c SHA256SUMS

Platform support:
  macOS ARM64: tested
  Linux, Windows: untested

Source and reproducible generator:
  The source archive is distributed as separate compressed parts.
  Reconstruct it with: cat ifelse-32gb-v3.0.0-source.tar.gz.part_* > ifelse-32gb-v3.0.0-source.tar.gz

License: MIT
EOF
(
    cd "$stage"
    shasum -a 256 ifelse-32gb libifelse32_shard_* LICENSE MODEL_CARD.md README.txt RESULTS.txt TEST_RESULTS.txt > SHA256SUMS
    if [ -f FAMILY_RESULTS.txt ]; then
        shasum -a 256 FAMILY_RESULTS.txt >> SHA256SUMS
    fi
    shasum -a 256 SOURCE_MANIFEST.txt >> SHA256SUMS
    shasum -a 256 API_LEDGER.txt >> SHA256SUMS
)
tar -czf "$work/$name.tar.gz" -C "$work" "$name"
rm -rf "$stage"

tar -czf "$work/$source_name.tar.gz" \
    generated generated14 generated32 Makefile Makefile14 Makefile32 include include14 include32 src src14 src32 \
    tests tests14 tests32 tools benchmarks benchmarks14 benchmarks32 docs \
    .gitignore .gitattributes LICENSE CITATION.cff README.md README_14GB.md README_32GB.md \
    MODEL_CARD.md MODEL_CARD_14GB.md MODEL_CARD_32GB.md ARCHITECTURE.md CHANGELOG.md install.sh \
    RELEASE_NOTES_v1.0.0.md RELEASE_NOTES_v2.0.0.md RELEASE_NOTES_v3.0.0.md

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
