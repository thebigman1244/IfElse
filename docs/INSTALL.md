# Install IfElse

[Foundation release](https://github.com/thebigman1244/IfElse/releases/tag/v1.0.0) · [Reasoning release](https://github.com/thebigman1244/IfElse/releases/tag/v2.0.0) · [Installer source](../install.sh)

Both prebuilt models run on **Apple silicon Macs**. The installer uses the system shell, curl, tar and shasum. Run it in a writable folder you control. It needs no administrator access and changes no shell settings.

| Selector | Download | Compiled libraries | Free space check |
|---|---:|---:|---:|
| `foundation` | 1.35 GB · 1 archive | 3.56 GB | 6 GiB |
| `reasoning` | 6.30 GB · 12 parts | 16.61 GB | 24 GiB |

The free-space checks include temporary downloads and headroom. Source parts are only for developers. Linux, Intel Macs and Windows have no tested binary here.

## Automatic installation

In a new directory, download the script once. You can inspect it before running it.

```sh
curl -fL https://raw.githubusercontent.com/thebigman1244/IfElse/main/install.sh -o ifelse-install.sh
```

Run `bash ifelse-install.sh --list` to see both options. The shorter selectors `3gb` and `14gb` and the full model names also work.

**Foundation** installs into `ifelse-3gb/`.

```sh
bash ifelse-install.sh foundation
./ifelse-3gb/ifelse-3gb --catalog 0 42
./ifelse-3gb/ifelse-3gb
```

Expected result for module 0 is `17780631814432537083`.

**Reasoning** installs into `ifelse-14gb/`.

```sh
bash ifelse-install.sh reasoning
./ifelse-14gb/ifelse-14gb --catalog 0 42
./ifelse-14gb/ifelse-14gb
```

Expected result for module 0 is `9352074353943845371`. Try [the reasoning walkthrough](../README_14GB.md). Use `/quit` to leave either program.

The installer checks the ordered archive stream against a pinned SHA-256 before extraction, verifies the internal file list and tests the first and last modules. It also exercises each Reasoning shard. These checks can take several minutes. The installer discards its own temporary downloads on exit. It leaves existing installs alone.

## Manual downloads and offline installation

Download the [installer](https://raw.githubusercontent.com/thebigman1244/IfElse/main/install.sh) as `ifelse-install.sh` and put the following release files in a separate folder named `assets`. Use a different folder for each model because both releases use the name `SHA256SUMS`.

- **Foundation** needs the [macOS archive](https://github.com/thebigman1244/IfElse/releases/download/v1.0.0/ifelse-3gb-v1.0.0-macos-arm64.tar.gz) and [SHA256SUMS](https://github.com/thebigman1244/IfElse/releases/download/v1.0.0/SHA256SUMS).
- **Reasoning** needs the 12 [macOS parts](https://github.com/thebigman1244/IfElse/releases/tag/v2.0.0) ending in `.part_aa` through `.part_al` and [SHA256SUMS](https://github.com/thebigman1244/IfElse/releases/download/v2.0.0/SHA256SUMS). Skip files with `-source` in the name.

Check the files, then pass the directory to the script. Replace `reasoning` with `foundation` for Foundation. This mode makes no downloads. A failed part check identifies which file to fetch again.

```sh
(cd assets && shasum -a 256 -c SHA256SUMS) &&
bash ifelse-install.sh reasoning ./assets
```

For a script-free install, follow the manual commands in the [v1 notes](../RELEASE_NOTES_v1.0.0.md) or [v2 notes](../RELEASE_NOTES_v2.0.0.md). The latter needs space for another 6.30 GB copy of the combined archive.

## Compact build

With Git, make and a C++17 toolchain (Xcode Command Line Tools on macOS), try both text engines without either catalog. This sparse checkout omits the multi-gigabyte module tree.

```sh
git clone --filter=blob:none --depth 1 --sparse https://github.com/thebigman1244/IfElse.git
cd IfElse
git sparse-checkout set include include14 src src14 tools tests tests14
make compact
make -f Makefile14 compact
./build/ifelse --calc '(8+4)*2'
./build14/ifelse-14gb-compact --reason 'Tom is a cat'
```

Expect `24` and a hardcoded explanation that Tom is a mammal. Compact builds use a stub and omit numeric traces. To expand this checkout for a [full Foundation build](BUILD.md), run `git sparse-checkout disable` before compiling.

## Reasoning source archive

GitHub's automatic source snapshots omit the generated 14GB catalog. For the complete v2 source, use the ten custom [source parts](https://github.com/thebigman1244/IfElse/releases/tag/v2.0.0) ending in `.part_aa` through `.part_aj`, plus `SOURCE_SHA256SUMS` and `ARCHIVE_SHA256SUMS`. Work in a new directory. The archive contains loose top-level files, so extract into its own folder.

```sh
(
  set -e
  export LC_ALL=C
  shasum -a 256 -c SOURCE_SHA256SUMS
  archive=ifelse-14gb-v2.0.0-source.tar.gz
  cat "$archive".part_a[a-j] > "$archive"
  grep '  ifelse-14gb-v2.0.0-source.tar.gz$' ARCHIVE_SHA256SUMS | shasum -a 256 -c -
  mkdir ifelse-source
  tar -xzf "$archive" -C ifelse-source
)
```

Continue in `ifelse-source` with the [Reasoning build guide](BUILD14.md). The archive already includes `generated14`. To use it with current tooling, copy just that directory into a checkout that lacks it.

## Troubleshooting

- **Wrong architecture**. Check `uname -m` for `arm64`. Use a native terminal on an Apple silicon Mac.
- **Download interrupted**. Retry or use offline mode to keep individual parts. The automatic installer retries transient curl failures.
- **macOS blocks execution**. Respect local security policy. Use a source build if the distributed launcher cannot run.
- **Missing library or unexpected zero**. Run `unset IFELSE_CATALOG_PATH`, then check `shasum -a 256 -c SHA256SUMS` inside the installed folder. Restore the complete matching release if any file fails. Reasoning can print its module count even when a shard is absent.
- **Move or uninstall**. Move the entire installed directory as a unit, or move just that directory to the Trash. No global executable or background process is installed.
