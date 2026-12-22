# IfElse-14GB release checklist

## Verify locally

```sh
make test
make -f Makefile14 test
make -f Makefile14 test-full
make -f Makefile14 bench-full
make -f Makefile14 verify
make -f Makefile14 manifest14
make -f Makefile14 api-status14
tools/benchmark_family.sh
```

Review `benchmarks/family_results.txt`, `benchmarks14/full_results.txt`, and `benchmarks14/full_test_results.txt`. Also inspect `build14/last_build_results.txt` for the resume-check result (`build_reused=1`); the original build remains in `build14/build_results.txt`. Do not publish a compact-only result or an unmeasured timing as a full-model result.

## Package

```sh
make -f Makefile14 package
```

Packaging streams and compresses the complete 14 GB source and compiled catalogs, so allow additional disk and time. The output is in `dist14`:

- `ifelse-14gb-v2.0.0-macos-arm64.tar.gz.part_*` — compiled launcher and eight shard libraries
- `ifelse-14gb-v2.0.0-source.tar.gz.part_*` — generated 14 GB source and reproducible build tools
- `SHA256SUMS` — compiled-part checksums
- `SOURCE_SHA256SUMS` — source-part checksums
- `ARCHIVE_SHA256SUMS` — hashes of the reconstructed archives

Every part is 512 MiB or smaller, below GitHub's 2 GiB per-asset limit. The original v1.0.0 assets are not replaced.

## Publish without overwriting history

Commit the source, generator, tests, documentation, and measured result files. Do not add `generated14`, `build14`, or `dist14`; they are intentionally ignored because the 14 GB catalog is distributed through release assets.

```sh
git add .gitignore .gitattributes Makefile Makefile14 README.md README_14GB.md ARCHITECTURE.md MODEL_CARD_14GB.md \
  RELEASE_NOTES_v2.0.0.md CHANGELOG.md benchmarks benchmarks14 docs include14 src14 tests14 tools
git commit -m "Add IfElse-14GB sharded model and release tooling"
git push origin main
git tag -a v2.0.0 -m "IfElse-14GB v2.0.0 — Large Conditional Model"
git push origin v2.0.0
```

Create a new release only after the tag and assets are ready:

```sh
gh release create v2.0.0 \
  dist14/ifelse-14gb-v2.0.0-macos-arm64.tar.gz.part_* \
  dist14/ifelse-14gb-v2.0.0-source.tar.gz.part_* \
  dist14/SHA256SUMS dist14/SOURCE_SHA256SUMS dist14/ARCHIVE_SHA256SUMS \
  --title "IfElse-14GB v2.0.0 — Large Conditional Model" \
  --notes-file RELEASE_NOTES_v2.0.0.md
```

Do not use `--force`, delete v1.0.0, or upload credentials.

## Verify the published release

1. Query the release and confirm every expected asset name, size, and SHA-256 digest.
2. Download all parts for one archive into an empty directory. `tools/verify14_release_assets.sh DOWNLOAD_DIR` automates the checksum, reconstruction, source-listing, and launcher smoke checks for both archives.
3. Run the corresponding checksum file and reconstruct the archive with `cat ...part_* > ...tar.gz`.
4. Compare the reconstructed archive hash with `ARCHIVE_SHA256SUMS`.
5. Extract the compiled archive and run `./ifelse-14gb --stats`, a known catalog call, and the full self-test if the shard libraries are available.
6. Confirm the Git tree still contains all 2,382 original `generated/cpp/module_*.cpp` files and their original byte total:

   ```sh
   git fetch origin main
   git ls-tree -r --long origin/main generated/cpp | awk '$5 ~ /module_[0-9]+\.cpp$/ {bytes += $4; files++} END {printf "modules=%d bytes=%.0f\n", files, bytes}'
   ```

   The expected result is `modules=2382 bytes=3000460098`. Requery the v1.0.0 release asset digest and confirm it remains `02dea22bbd8eb2ba6772dc5bc7997b750209a3866578db7faa1b4cd0580b53a7`.

Record the release URL, verification result, and any unresolved platform or packaging limitations.
