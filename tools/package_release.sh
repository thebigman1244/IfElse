#!/bin/sh
set -eu

root=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
out=${1:-"$root/dist"}
version=v1.0.0
name="ifelse-3gb-${version}-macos-arm64"
archive="$out/${name}.tar.gz"

if [ ! -x "$root/build/ifelse-full" ] || [ ! -f "$root/build/libifelse_catalog.dylib" ]; then
    echo "full launcher or catalog library missing; run make full first" >&2
    exit 1
fi
if [ ! -f "$root/benchmarks/full_results.txt" ]; then
    echo "full benchmark results missing; run make bench-full first" >&2
    exit 1
fi

# Never clear an existing release or an arbitrary caller-supplied directory.
mkdir -p "$(dirname -- "$out")"
mkdir -- "$out" || {
    echo "Choose a new output directory for this build: $out" >&2
    exit 1
}
mkdir -p "$out/.stage/$name"
stage="$out/.stage/$name"
cp "$root/build/ifelse-full" "$stage/ifelse-3gb"
cp "$root/build/libifelse_catalog.dylib" "$stage/libifelse_catalog.dylib"
cp "$root/LICENSE" "$root/MODEL_CARD.md" "$stage/"
chmod +x "$stage/ifelse-3gb"

cat > "$stage/README.txt" <<'EOF'
IfElse-3GB v1.0.0 · Large Conditional Model
macOS ARM64 compiled model

Launch:
  ./ifelse-3gb

Keep ifelse-3gb and libifelse_catalog.dylib in this directory.
The launcher resolves the library locally and makes zero runtime API calls.

Verify the extracted files:
  shasum -a 256 -c SHA256SUMS

Platform support:
  macOS ARM64: tested
  Linux, Windows: untested

Source:
  https://github.com/thebigman1244/IfElse-3GB

License: MIT
EOF

(
    cd "$stage"
    shasum -a 256 ifelse-3gb libifelse_catalog.dylib LICENSE MODEL_CARD.md README.txt > SHA256SUMS
)

tar -czf "$archive" -C "$out/.stage" "$name"
rm -rf "$out/.stage"

archive_bytes=$(wc -c < "$archive" | tr -d '[:space:]')
if [ "$archive_bytes" -ge 2147483648 ]; then
    echo "release archive exceeds GitHub's 2 GiB asset limit" >&2
    exit 1
fi

(
    cd "$out"
    shasum -a 256 "${name}.tar.gz" > SHA256SUMS
)

printf 'release_assets=2\nrelease_bytes=%s\narchive_bytes=%s\nasset_limit_bytes=2147483648\n' \
    "$((archive_bytes + $(wc -c < "$out/SHA256SUMS" | tr -d '[:space:]')))" "$archive_bytes"
