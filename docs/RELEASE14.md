# Reasoning release verification

[Published files](https://github.com/thebigman1244/IfElse-3GB/releases/tag/v2.0.0) · [Installation](INSTALL.md) · [Build](BUILD14.md)

## Published assets

| Files | Count | Integrity record |
|---|---:|---|
| Compiled macOS parts, aa through al | 12 | `SHA256SUMS` |
| Generated source parts, aa through aj | 10 | `SOURCE_SHA256SUMS` |
| Reconstructed archives | 2 local files | `ARCHIVE_SHA256SUMS` |

The release has 25 uploaded files including the three checksum lists. GitHub also offers automatic source snapshots. Those omit `generated14`.

To verify an existing download, collect all 25 files in one folder. Run the following from a checkout on Apple silicon.

```sh
tools/verify14_release_assets.sh /absolute/path/to/assets
```

The [verifier](../tools/verify14_release_assets.sh) checks part and archive hashes, inspects the source file list, extracts the compiled model in temporary storage and exercises the launcher. For a binary-only check use `bash install.sh 14gb /absolute/path/to/assets`. The installer tests every shard using the [published release](../RELEASE_NOTES_v2.0.0.md).

## Packaging a local build

Use a separate working tree. Run the [build and verification steps](BUILD14.md) and examine the resulting logs. Regenerate the manifest only for a new catalog. The [family benchmark](../benchmarks/FAMILY.md) needs both full builds and writes tracked logs.

`make -f Makefile14 package` runs the source audit and writes the manifest before invoking the [packager](../tools/package14_release.sh). It requires 50 GiB free by default, writes into `dist14/` and splits archives into parts of at most 512 MiB. To package verified artifacts separately, supply a new absolute directory to `tools/package14_release.sh`. Retain the checksums with each build. Never mix parts from different runs.

See [release verification](RELEASE.md) for versioning and Foundation preservation checks.
