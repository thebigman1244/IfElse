# Install IfElse

[Foundation release](https://github.com/thebigman1244/IfElse/releases/tag/v1.0.0) · [Reasoning release](https://github.com/thebigman1244/IfElse/releases/tag/v2.0.0) · [Expert release](https://github.com/thebigman1244/IfElse/releases/tag/v3.0.0) · [Frontier release](https://github.com/thebigman1244/IfElse/releases/tag/v4.0.0) · [Installer source](../install.sh)

The first three prebuilt models and the Frontier compact launcher run on **Apple silicon Macs**. Frontier's complete catalog is a local source build. The installer uses the system shell, curl, tar and shasum. Run it in a writable folder you control. It needs no administrator access and changes no shell settings.

| Selector | Download | Compiled libraries | Free · online | Free · offline |
|---|---:|---:|---:|---:|
| `foundation` | 1.35 GB · 1 archive | 3.56 GB | 6 GiB | 4 GiB |
| `reasoning` | 6.30 GB · 12 parts | 16.61 GB | 24 GiB | 17 GiB |
| `expert` | 14.40 GB · 27 parts | 37.97 GB | 56 GiB | 37 GiB |
| `frontier-compact` | 478,501 B · compact | None | 1 GiB | 1 GiB |
| `frontier` | 640,216 B · generator | 72.89 GB after build | 300 GiB | 300 GiB |

The online check includes temporary downloads. Offline figures are **additional** space after downloading the parts. The reference Mac has 16 GB RAM. The [full-sweep measurements](../benchmarks/README.md) describe process memory during a test. Minimum system RAM remains unmeasured. Linux, Intel Macs and Windows have no tested binary here.

## Automatic installation

In a new directory, download the script once. You can inspect it before running it.

```sh
curl -fL https://raw.githubusercontent.com/thebigman1244/IfElse/main/install.sh -o ifelse-install.sh
```

Run `bash ifelse-install.sh --list` to see all options. The shorter selectors `3gb`, `14gb`, `32gb`, `70gb` and the full model names also work. Use `frontier-compact` for the text-only launcher or `frontier` for the complete local catalog build.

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

Expected result for module 0 is `9352074353943845371`. Try [the reasoning walkthrough](../README_14GB.md).

**Expert** installs into `ifelse-32gb/`.

```sh
bash ifelse-install.sh expert
./ifelse-32gb/ifelse-32gb --catalog 0 42
./ifelse-32gb/ifelse-32gb
```

Expected result for module 0 is `15277269984667974139`. Try [the Expert walkthrough](../README_32GB.md). Use `/quit` to leave any model.

**Frontier compact** installs the text engine into `ifelse-70gb/`. It has no catalog and uses a default handler when no keyword matches. Try the [worked examples](../README_70GB.md).

```sh
bash ifelse-install.sh frontier-compact
./ifelse-70gb/ifelse-70gb --calc '(8+4)*2'
./ifelse-70gb/ifelse-70gb
```

**Frontier complete** builds all 8,588 modules locally. Use a **different directory** from the compact install. Both create `ifelse-70gb/`. Allow 300 GiB free and several hours with Xcode Command Line Tools installed. The installer checks the source archive, verifies every module against the published hashes and tests both endpoints before moving the build into place.

```sh
bash ifelse-install.sh frontier
./ifelse-70gb/ifelse-70gb --stats
./ifelse-70gb/ifelse-70gb
```

If compilation stops, keep the working folder printed by the installer and follow [build recovery](BUILD70.md#resume-compilation). The full installation retains source and intermediate objects.

For the earlier releases, the installer checks the ordered archive stream against a pinned SHA-256 before extraction, verifies the internal file list and tests the first and last modules. It also exercises every shard of Reasoning and Expert. These checks can take several minutes. The installer discards its own temporary downloads on exit. It leaves existing installs alone.

## Manual downloads and offline installation

Download the [installer](https://raw.githubusercontent.com/thebigman1244/IfElse/main/install.sh) as `ifelse-install.sh` and put the following release files in a separate folder named `assets`. Use a different folder for each model because all releases use the name `SHA256SUMS`.

- **Foundation** needs the [macOS archive](https://github.com/thebigman1244/IfElse/releases/download/v1.0.0/ifelse-3gb-v1.0.0-macos-arm64.tar.gz) and [SHA256SUMS](https://github.com/thebigman1244/IfElse/releases/download/v1.0.0/SHA256SUMS).
- **Reasoning** needs the 12 [macOS parts](https://github.com/thebigman1244/IfElse/releases/tag/v2.0.0) ending in `.part_aa` through `.part_al` and [SHA256SUMS](https://github.com/thebigman1244/IfElse/releases/download/v2.0.0/SHA256SUMS). Skip files with `-source` in the name.
- **Expert** needs the 27 [macOS parts](https://github.com/thebigman1244/IfElse/releases/tag/v3.0.0) ending in `.part_aa` through `.part_az` **and** `.part_ba`, plus [SHA256SUMS](https://github.com/thebigman1244/IfElse/releases/download/v3.0.0/SHA256SUMS). Skip the 35 source parts.
- **Frontier compact** needs the [macOS compact package](https://github.com/thebigman1244/IfElse/releases/download/v4.0.0/ifelse-70gb-v4.0.0-macos-arm64-compact.tar.gz) and [ARCHIVE_SHA256SUMS](https://github.com/thebigman1244/IfElse/releases/download/v4.0.0/ARCHIVE_SHA256SUMS).
- **Frontier complete** needs the [source generator](https://github.com/thebigman1244/IfElse/releases/download/v4.0.0/ifelse-70gb-v4.0.0-source-generator.tar.gz) and [ARCHIVE_SHA256SUMS](https://github.com/thebigman1244/IfElse/releases/download/v4.0.0/ARCHIVE_SHA256SUMS). Install the compiler before going offline.

For Frontier choose **one** of the following commands. The installer checks the selected archive against the list and its own pinned digest.

```sh
bash ifelse-install.sh frontier-compact ./assets
```

```sh
bash ifelse-install.sh frontier ./assets
```

For Expert, check the parts, then pass their directory to the script. Substitute `foundation` or `reasoning` for an earlier model. This mode makes no downloads. A failed part check identifies which file to fetch again.

```sh
(cd assets && shasum -a 256 -c SHA256SUMS) &&
bash ifelse-install.sh expert ./assets
```

For a script-free install, follow the manual commands in the [v1 notes](../RELEASE_NOTES_v1.0.0.md), [v2 notes](../RELEASE_NOTES_v2.0.0.md), [Expert verification guide](RELEASE32.md) or [Frontier verification guide](RELEASE70.md).

## Compact build

With Git, make and a C++17 toolchain (Xcode Command Line Tools on macOS), try all four text engines without their catalogs. This sparse checkout omits the multi-gigabyte module tree.

```sh
git clone --filter=blob:none --depth 1 --sparse https://github.com/thebigman1244/IfElse.git
cd IfElse
git sparse-checkout set include include14 include32 include70 src src14 src32 src70 tools tests tests14 tests32 tests70
make compact
make -f Makefile14 compact
make -f Makefile32 compact
make -f Makefile70 compact
./build/ifelse --calc '(8+4)*2'
./build14/ifelse-14gb-compact --reason 'Tom is a cat'
./build32/ifelse-32gb-compact --reason 'All feps are vops. Lin is a fep.'
./build70/ifelse-70gb-compact --reason 'All feps are vops. Lin is a fep.'
```

Expect `24`, an explanation that Tom is a mammal and the conclusion that Lin is a vop. Compact builds use a stub and omit numeric traces. To expand this checkout for a [full Foundation build](BUILD.md), run `git sparse-checkout disable` before compiling.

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

## Expert source archive

Download the 35 [v3 source parts](https://github.com/thebigman1244/IfElse/releases/tag/v3.0.0) ending in `.part_aa` through `.part_az` and `.part_ba` through `.part_bi`. Include [SOURCE_SHA256SUMS](https://github.com/thebigman1244/IfElse/releases/download/v3.0.0/SOURCE_SHA256SUMS) and [ARCHIVE_SHA256SUMS](https://github.com/thebigman1244/IfElse/releases/download/v3.0.0/ARCHIVE_SHA256SUMS). Work in a fresh folder. The 18.61 GB download includes the first three generated trees, about 49 GB of module source. GitHub’s automatic ZIP and tarball omit the larger two.

These commands read the parts twice to check the combined digest and extract the files without storing a second copy of the archive.

```bash
(
  set -eo pipefail
  export LC_ALL=C
  shasum -a 256 -c SOURCE_SHA256SUMS
  archive=ifelse-32gb-v3.0.0-source.tar.gz
  parts=("$archive".part_a{a..z} "$archive".part_b{a..i})
  expected=$(awk -v name="$archive" '$2 == name {print $1}' ARCHIVE_SHA256SUMS)
  digest=$(cat "${parts[@]}" | shasum -a 256)
  test "${digest%% *}" = "$expected"
  mkdir ifelse-source
  cat "${parts[@]}" | tar -xzf - -C ifelse-source
)
```

Continue inside `ifelse-source` with the [Expert build guide](BUILD32.md). Skip generation. For the latest scripts and documentation, use a current checkout and bring over only the missing catalog directories.

## Troubleshooting

- **Wrong architecture**. Check `uname -m` for `arm64`. Use a native terminal on an Apple silicon Mac.
- **Download interrupted**. Retry or use offline mode to keep individual parts. The automatic installer retries transient curl failures.
- **macOS blocks execution**. Respect local security policy. Use a source build if the distributed launcher cannot run.
- **Missing library or unexpected zero**. Run `unset IFELSE_CATALOG_PATH`, then check `shasum -a 256 -c SHA256SUMS` inside the installed folder. Restore the complete matching release if any file fails. Both sharded launchers can report a module count even when a shard is absent.
- **Move or uninstall**. Move the entire installed directory as a unit, or move just that directory to the Trash. No global executable or background process is installed.
