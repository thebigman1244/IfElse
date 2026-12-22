# Expert release verification

[Published files](https://github.com/thebigman1244/IfElse/releases/tag/v3.0.0) · [Installation](INSTALL.md) · [Build](BUILD32.md) · [Model card](../MODEL_CARD_32GB.md)

## Published assets

| Archive | Parts | Combined bytes | Part digests |
|---|---:|---:|---|
| macOS ARM64 · aa–az, ba | 27 | 14,404,935,067 | [SHA256SUMS](https://github.com/thebigman1244/IfElse/releases/download/v3.0.0/SHA256SUMS) |
| Source · aa–az, ba–bi | 35 | 18,608,782,141 | [SOURCE_SHA256SUMS](https://github.com/thebigman1244/IfElse/releases/download/v3.0.0/SOURCE_SHA256SUMS) |

[ARCHIVE_SHA256SUMS](https://github.com/thebigman1244/IfElse/releases/download/v3.0.0/ARCHIVE_SHA256SUMS) lists the two reconstructed hashes. The release has 65 uploaded assets including all three lists. GitHub’s automatic ZIP and tarball omit `generated14` and `generated32`. For a source build follow the [source archive instructions](INSTALL.md#expert-source-archive).

## Manual binary installation

On an Apple silicon Mac, put the 27 macOS parts and `SHA256SUMS` in a fresh directory. Run the following there with Bash. Allow 37 GiB free in addition to the downloaded parts. The command checks the combined byte stream before extraction and retains the versioned folder name.

```bash
(
  set -eo pipefail
  export LC_ALL=C
  name=ifelse-32gb-v3.0.0-macos-arm64
  parts=("$name".tar.gz.part_a{a..z} "$name".tar.gz.part_ba)
  shasum -a 256 -c SHA256SUMS
  digest=$(cat "${parts[@]}" | shasum -a 256)
  test "${digest%% *}" = 5526bedc9f46076e405ee276c63bcb250cd27e3d5665fc618b9f2eecbf8475c4
  test ! -e "$name" && test ! -L "$name" || exit 1
  cat "${parts[@]}" | tar -xzf -
  cd "$name"
  shasum -a 256 -c SHA256SUMS
  unset IFELSE_CATALOG_PATH
  ./ifelse-32gb --catalog 0 42
  ./ifelse-32gb --catalog 6351 42
)
```

Compare both results with the [reference checks](../MODEL_CARD_32GB.md#reference-checks). Run `./ifelse-32gb-v3.0.0-macos-arm64/ifelse-32gb` to start a session. The [installer](../install.sh) uses the shorter folder name `ifelse-32gb` and checks a known result in every shard.

## Verify both archives

For maintainers with all 65 assets, run the [verifier](../tools/verify32_release_assets.sh) from a checkout. It needs temporary space for both reconstructed archives and the extracted runtime, about 71 GB plus overhead.

```sh
tools/verify32_release_assets.sh /absolute/path/to/assets
```

The tool checks part, archive and internal file digests, checks representative source paths and dispatches the first module of every shard. Set `IFELSE32_SELFTEST` to the absolute path of a compatible full self-test executable to visit all 6,352 modules. The [manifest](../benchmarks32/source_manifest.txt) lists every module hash for deeper source checks.

The packager uses a new output directory. While preparing an unpublished build, `tools/package32_source.sh dist32` replaces only its source archive, source parts and related checksums. Keep the original public files and tags intact.
