#!/bin/sh
set -eu

root=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
cd "$root"
out=${1:-"$root/dist70"}
version=v4.0.0
compact_name="ifelse-70gb-${version}-macos-arm64-compact"
source_name="ifelse-70gb-${version}-source-generator"
asset_limit=2147483648
package_min_free_kb=${IFELSE70_PACKAGE_MIN_FREE_KB:-52428800}

test -x build70/ifelse-70gb-compact || {
    echo "missing executable build70/ifelse-70gb-compact" >&2
    exit 1
}
for required in MODEL_CARD_70GB.md README_70GB.md \
                docs/BUILD70.md RELEASE_NOTES_v4.0.0.md benchmarks70/source_manifest.txt \
                benchmarks70/api_ledger.txt benchmarks70/full_test_results.txt benchmarks70/full_results.txt; do
    if [ ! -f "$required" ]; then
        echo "missing $required" >&2
        exit 1
    fi
done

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
out=$(CDPATH='' cd -- "$out" && pwd -P)
work="$out/.work"
mkdir "$work"
compact_stage="$work/$compact_name"
source_stage="$work/$source_name"
mkdir "$compact_stage" "$source_stage"

cp build70/ifelse-70gb-compact "$compact_stage/ifelse-70gb"
cp LICENSE "$compact_stage/LICENSE"
cp MODEL_CARD_70GB.md "$compact_stage/MODEL_CARD.md"
cp benchmarks70/full_results.txt "$compact_stage/RESULTS.txt"
cp benchmarks70/full_test_results.txt "$compact_stage/TEST_RESULTS.txt"
cp benchmarks70/source_manifest.txt "$compact_stage/SOURCE_MANIFEST.txt"
cp benchmarks70/api_ledger.txt "$compact_stage/API_LEDGER.txt"
if [ -f benchmarks70/family_results_v4.txt ]; then
    cp benchmarks70/family_results_v4.txt "$compact_stage/FAMILY_RESULTS.txt"
fi
cat > "$compact_stage/README.txt" <<'EOF'
IfElse-70GB v4.0.0 · Frontier Edition · compact macOS ARM64 launcher

This is the compact text-engine build, not the complete 70 GB catalog.
It uses the catalog stub and omits numeric catalog traces.

Launch:
  ./ifelse-70gb

The complete model is reproduced locally with the source-generator archive:
  make -f Makefile70 build70/generate
  tools/generate70.sh
  IFELSE_BUILD_JOBS=4 IFELSE_CATALOG_BATCH_SIZE=32 make -f Makefile70 full

The full catalog requires approximately 280 GB additional peak storage and
several hours of compilation. It is not included in this compact archive.
Verify the extracted files with: shasum -a 256 -c SHA256SUMS

License: MIT
EOF
(
    cd "$compact_stage"
    shasum -a 256 ifelse-70gb LICENSE MODEL_CARD.md README.txt RESULTS.txt TEST_RESULTS.txt \
        SOURCE_MANIFEST.txt API_LEDGER.txt > SHA256SUMS
    if [ -f FAMILY_RESULTS.txt ]; then
        shasum -a 256 FAMILY_RESULTS.txt >> SHA256SUMS
    fi
    shasum -a 256 -c SHA256SUMS >/dev/null
)
tar -czf "$work/$compact_name.tar.gz" -C "$work" "$compact_name"

cp Makefile Makefile70 .gitignore .gitattributes LICENSE CITATION.cff \
    README.md README_70GB.md MODEL_CARD.md MODEL_CARD_70GB.md ARCHITECTURE.md CHANGELOG.md \
    install.sh RELEASE_NOTES_v4.0.0.md "$source_stage/"
cp -R include include70 src src70 tests70 tools benchmarks70 docs "$source_stage/"
mkdir -p "$source_stage/benchmarks/evaluation"
cp benchmarks/family_bench.cpp benchmarks/family_startup.cpp benchmarks/response_latency.cpp "$source_stage/benchmarks/"
cp benchmarks/evaluation/evaluate.py "$source_stage/benchmarks/evaluation/"
cat > "$source_stage/README.txt" <<'EOF'
IfElse-70GB v4.0.0 · Frontier Edition · deterministic source generator

This archive intentionally omits generated70, generated14 and generated32.
The previous large catalogs remain recoverable from their own releases.

Build Frontier from this directory:
  make -f Makefile70 build70/generate
  tools/generate70.sh
  IFELSE_BUILD_JOBS=4 IFELSE_CATALOG_BATCH_SIZE=32 make -f Makefile70 full

The generator uses seed 70000000000 and writes 64 shard dispatchers and
8,588 module source files. Allow approximately 280 GB additional peak storage,
16 GB RAM, a C++17 compiler and several hours for a full build.

The compact launcher in the companion archive is not a substitute for the
complete catalog. No neural networks, trained weights, Python runtime or
external inference are used by the model.

License: MIT
EOF
(
    cd "$source_stage"
    find . -type f ! -name SHA256SUMS -print | sort | xargs shasum -a 256 > SHA256SUMS
    shasum -a 256 -c SHA256SUMS >/dev/null
)
tar -czf "$work/$source_name.tar.gz" -C "$work" "$source_name"

for archive in "$work/$compact_name.tar.gz" "$work/$source_name.tar.gz"; do
    bytes=$(wc -c < "$archive" | tr -d '[:space:]')
    if [ "$bytes" -eq 0 ] || [ "$bytes" -ge "$asset_limit" ]; then
        echo "archive requires splitting or is invalid: $archive ($bytes bytes)" >&2
        exit 1
    fi
done
(
    cd "$work"
    shasum -a 256 "$compact_name.tar.gz" > "$out/SHA256SUMS"
    shasum -a 256 "$source_name.tar.gz" > "$out/SOURCE_SHA256SUMS"
    shasum -a 256 "$compact_name.tar.gz" "$source_name.tar.gz" > "$out/ARCHIVE_SHA256SUMS"
)
cp "$work/$compact_name.tar.gz" "$work/$source_name.tar.gz" "$out/"
(
    cd "$out"
    shasum -a 256 -c SHA256SUMS >/dev/null
    shasum -a 256 -c SOURCE_SHA256SUMS >/dev/null
    shasum -a 256 -c ARCHIVE_SHA256SUMS >/dev/null
)
printf 'release_assets=5\nasset_limit_bytes=%s\ncompact_archive=%s\nsource_generator_archive=%s\n' \
    "$asset_limit" "$work/$compact_name.tar.gz" "$work/$source_name.tar.gz"
