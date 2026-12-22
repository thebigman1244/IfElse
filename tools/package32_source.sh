#!/bin/sh
set -eu

root=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
cd "$root"
out=${1:-"$root/dist32"}
version=v3.0.0
name="ifelse-32gb-${version}-macos-arm64"
source_name="ifelse-32gb-${version}-source"
chunk_bytes=536870912
work="$out/.work"
archive="$work/$source_name.tar.gz"

test -d "$work" || { echo "binary packaging work directory missing" >&2; exit 1; }
test -f "$work/$name.tar.gz" || { echo "binary archive missing" >&2; exit 1; }
test -f "$out/ARCHIVE_SHA256SUMS" || { echo "archive checksum list missing" >&2; exit 1; }
for required in generated generated14 generated32 Makefile Makefile14 Makefile32 install.sh; do
    test -e "$required" || { echo "missing source input: $required" >&2; exit 1; }
done

rm -f "$archive"
tar -czf "$archive" \
    generated generated14 generated32 Makefile Makefile14 Makefile32 include include14 include32 src src14 src32 \
    tests tests14 tests32 tools benchmarks benchmarks14 benchmarks32 docs \
    .gitignore .gitattributes LICENSE CITATION.cff README.md README_14GB.md README_32GB.md \
    MODEL_CARD.md MODEL_CARD_14GB.md MODEL_CARD_32GB.md ARCHITECTURE.md CHANGELOG.md install.sh \
    RELEASE_NOTES_v1.0.0.md RELEASE_NOTES_v2.0.0.md RELEASE_NOTES_v3.0.0.md
rm -f "$out/${source_name}.tar.gz.part_"*
split -b "$chunk_bytes" "$archive" "$out/${source_name}.tar.gz.part_"
(
    cd "$out"
    shasum -a 256 "${source_name}.tar.gz.part_"* > SOURCE_SHA256SUMS
    shasum -a 256 -c SOURCE_SHA256SUMS >/dev/null
)
binary_hash=$(awk -v file="$name.tar.gz" '$2 == file {print $1}' "$out/ARCHIVE_SHA256SUMS")
source_hash=$(shasum -a 256 "$archive" | awk '{print $1}')
test -n "$binary_hash" && test -n "$source_hash"
printf '%s  %s\n%s  %s\n' "$binary_hash" "$name.tar.gz" "$source_hash" "$source_name.tar.gz" > "$out/ARCHIVE_SHA256SUMS.new"
mv "$out/ARCHIVE_SHA256SUMS.new" "$out/ARCHIVE_SHA256SUMS"
printf 'source_archive=%s\nsource_sha256=%s\n' "$archive" "$source_hash"
