# Release verification

[Foundation release](https://github.com/thebigman1244/IfElse/releases/tag/v1.0.0) · [Reasoning release](RELEASE14.md) · [Expert release](RELEASE32.md) · [Frontier release](RELEASE70.md) · [Installation](INSTALL.md)

The repository keeps Foundation source in Git and distributes Reasoning and Expert source as release assets. Frontier ships a compact launcher and a source generator. The annotated tags identify the code for each build. The installation guides and release descriptions can change independently of the original archives.

## Foundation

From a complete checkout with the [full build](BUILD.md), run `make test`, `make test-full`, `make bench-full` and `make verify` in a disposable working copy. Review changes to measurement logs before saving them. For a prebuilt checkout with current test binaries, `tests/run_full_tests.sh` leaves these logs alone.

Verify the committed source tree without printing generated code.

```sh
git ls-tree -r --long v1.0.0 generated/cpp |
  awk '$5 ~ /module_[0-9]+\.cpp$/ {bytes += $4; files++} END {printf "%d modules, %.0f bytes\n", files, bytes}'
git diff --exit-code v1.0.0 HEAD -- generated
```

Expect 2,382 modules, 3,000,460,098 bytes and an empty diff. For the [published binary](../RELEASE_NOTES_v1.0.0.md), run `bash install.sh 3gb /absolute/path/to/assets` in a clean checkout. The installer pins the original hash and tests both ends of the catalog.

## Packaging a local build

Use `make package` in a fresh build tree. The [packager](../tools/package_release.sh) writes one macOS archive and its SHA-256 file to `dist/`. For another output location, pass a new absolute directory to `tools/package_release.sh` after verification. A rebuilt archive can differ from the published file, including when only the bundled model card changed. Verify local builds against their own checksums.

For a new release, assign its own version in the launcher and packaging scripts. Record compiler settings, platform and benchmark conditions. Validate the extracted launcher, compare checksums and test the public URLs. Keep historical tags, binaries and installer pins intact.
