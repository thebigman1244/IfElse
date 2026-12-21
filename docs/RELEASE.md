# Release checklist

## Before packaging

1. Run `make test`.
2. Run `make test-full`.
3. Run `make bench-full`.
4. Run `make verify`.
5. Review `README.md`, `MODEL_CARD.md`, and `ARCHITECTURE.md` against the actual build.

The packager refuses to proceed without the full launcher, catalog library, and full benchmark results.

## Package

```sh
make package
```

The output is one compiled archive and one checksum:

- `dist/ifelse-3gb-v1.0.0-macos-arm64.tar.gz`
- `dist/SHA256SUMS`

The archive contains:

- `ifelse-3gb` launcher
- `libifelse_catalog.dylib`
- `LICENSE`
- `MODEL_CARD.md`
- Installation notes and internal checksums

The package script rejects an archive at or above GitHub's 2 GiB per-asset limit. Source is committed directly to the repository, so the release does not duplicate a source archive.

Verify the archive, extract it, and run:

```sh
shasum -a 256 -c SHA256SUMS
tar -xzf ifelse-3gb-v1.0.0-macos-arm64.tar.gz
cd ifelse-3gb-v1.0.0-macos-arm64
./ifelse-3gb
```

## Publish v1.0.0

```sh
gh release create v1.0.0 \
  dist/ifelse-3gb-v1.0.0-macos-arm64.tar.gz \
  dist/SHA256SUMS \
  --title "IfElse-3GB v1.0.0 — Large Conditional Model" \
  --notes-file RELEASE_NOTES_v1.0.0.md
```

Do not upload until the user approves.

After publication, verify with the Git tree API that all 2,382 generated modules are present and sum to 3,000,460,098 bytes. Download the release archive, validate its checksum, extract it, and run the catalog self-test.
