# IfElse-14GB v2.0.0

### The second Large Conditional Model release

IfElse-14GB is a fully offline, deterministic conditional-logic parody with zero neural parameters, zero training, and zero runtime API calls. The original IfElse-3GB source catalog and v1.0.0 release remain unchanged.

## Specifications

- 14,001,155,021 bytes of generated C++ source
- 2,779 generated source modules
- 16,611,473,584 bytes of compiled shard libraries
- Eight independently loadable catalog shards
- Zero neural network parameters
- Zero training
- Zero runtime API calls
- Local arithmetic, curated knowledge, C++ snippets, rule-based reasoning, and in-memory context
- 10/10 shared accuracy cases, including 2/2 reasoning cases
- 9,382.26 warm responses per second and 1,505.22 µs average launcher startup in the shared family run, measured
- macOS ARM64 tested

## Install

Download all compiled parts and checksum files, then reconstruct the archive:

```sh
cat ifelse-14gb-v2.0.0-macos-arm64.tar.gz.part_* > ifelse-14gb-v2.0.0-macos-arm64.tar.gz
shasum -a 256 -c SHA256SUMS
tar -xzf ifelse-14gb-v2.0.0-macos-arm64.tar.gz
cd ifelse-14gb-v2.0.0-macos-arm64
./ifelse-14gb
```

Keep the launcher and every `libifelse14_shard_*.dylib` file together. Source parts use `SOURCE_SHA256SUMS` and reconstruct with the corresponding `ifelse-14gb-v2.0.0-source.tar.gz.part_*` assets.

## Checksums

`SHA256SUMS` covers the compiled parts, `SOURCE_SHA256SUMS` covers the source parts, and `ARCHIVE_SHA256SUMS` covers both reconstructed archives. Verify the parts before reconstruction and compare the reconstructed hashes with `ARCHIVE_SHA256SUMS`.

## Verification

The release includes the source audit, complete all-module self-test, standalone first/last-module known-answer checks, compact regression tests, and shared family benchmarks. The source audit passed with 22,765,568 unique rule bodies, zero duplicates, and no comment or blank-line padding. The complete self-test passed all 2,779 modules with deterministic checksum `14422299745491494156` and peak RSS `2.01715e+06 KiB`. Actual results are recorded in the release's `RESULTS.txt` and `FAMILY_RESULTS.txt` files and in the repository benchmark logs. No planned model is claimed to exist.

## Platform support

macOS ARM64 is tested. Linux and Windows are untested.

## Notes

The catalog is compiled code distributed in separately loadable shards, not a download-on-demand service. The loader keeps one shard resident at a time. The first build invocation was terminated by a 120-second harness timeout; the successful resumed invocation took 3,179 seconds, for 3,299 seconds of combined active invocation time. An uninterrupted full-build time was not measured. Response figures and compilation timings are measurement-specific; see the included results rather than treating estimates as benchmarks.

License: MIT.
