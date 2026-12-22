# Frontier release verification

[Published files](https://github.com/thebigman1244/IfElse/releases/tag/v4.0.0) · [Installer](INSTALL.md) · [Build](BUILD70.md) · [Model card](../MODEL_CARD_70GB.md)

## Published assets

| Archive | Bytes | Contents |
|---|---:|---|
| [macOS ARM64 compact](https://github.com/thebigman1244/IfElse/releases/download/v4.0.0/ifelse-70gb-v4.0.0-macos-arm64-compact.tar.gz) | 478,501 | Executable, catalog stub and reference reports |
| [Source generator](https://github.com/thebigman1244/IfElse/releases/download/v4.0.0/ifelse-70gb-v4.0.0-source-generator.tar.gz) | 640,216 | Engine, generator, build tools, tests and module hashes |

The other three assets are [SHA256SUMS](https://github.com/thebigman1244/IfElse/releases/download/v4.0.0/SHA256SUMS) for compact, [SOURCE_SHA256SUMS](https://github.com/thebigman1244/IfElse/releases/download/v4.0.0/SOURCE_SHA256SUMS) for the generator and [ARCHIVE_SHA256SUMS](https://github.com/thebigman1244/IfElse/releases/download/v4.0.0/ARCHIVE_SHA256SUMS) for both.

[GitHub’s release limits](https://docs.github.com/en/repositories/releasing-projects-on-github/about-releases) apply per file. The earlier releases use split archives. Frontier distributes a generator instead. Neither the five release assets nor GitHub’s automatic snapshots contain the 70.00 GB of modules or the 72.89 GB of libraries.

## Check both downloads

In a new directory, fetch all five files. These commands only download, verify and extract the two packages.

```sh
(
  set -e
  base=https://github.com/thebigman1244/IfElse/releases/download/v4.0.0
  compact=ifelse-70gb-v4.0.0-macos-arm64-compact
  source=ifelse-70gb-v4.0.0-source-generator
  for file in "$compact.tar.gz" "$source.tar.gz" SHA256SUMS SOURCE_SHA256SUMS ARCHIVE_SHA256SUMS
  do
    curl -fL --retry 3 -o "$file" "$base/$file"
  done
  shasum -a 256 -c SHA256SUMS
  shasum -a 256 -c SOURCE_SHA256SUMS
  shasum -a 256 -c ARCHIVE_SHA256SUMS
  for name in "$compact" "$source"
  do
    test ! -e "$name" && test ! -L "$name" || exit 1
    tar -xzf "$name.tar.gz"
    (cd "$name" && shasum -a 256 -c SHA256SUMS)
  done
)
```

Compare the archive digests with the independent pins in [install.sh](../install.sh).

| Archive | SHA-256 |
|---|---|
| Compact | `ad7623c2e3a957270a87585ff0e3e320cce1f23debd0c5461a70e4f95c445857` |
| Generator | `2a4c782c3af0db73792d8b9dbf85506fe037a814d8e53de537cb9c14754dd337` |

## Run without the installer

```sh
./ifelse-70gb-v4.0.0-macos-arm64-compact/ifelse-70gb --stats
./ifelse-70gb-v4.0.0-macos-arm64-compact/ifelse-70gb
```

Compact reports `catalog_modules=0` and `catalog_mode=compact-stub`. The included benchmark reports describe the full reference build. For that configuration, enter `ifelse-70gb-v4.0.0-source-generator` and follow the [source build](BUILD70.md).

## Manifest correction

The original v4.0.0 archives and tag list `generator=tools/generate.cpp` and `shards=16` at the top of the Frontier source manifest. Those two fields came from an earlier generation. The actual [generation log](../benchmarks70/generation.log), build scripts and 64 range rows agree on `tools/generate70.cpp` and **64 shards**. The [corrected manifest](../benchmarks70/source_manifest.txt) preserves every range and all 8,588 hashes. The archive checksums still apply to the original downloads.
