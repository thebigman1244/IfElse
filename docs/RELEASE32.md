# Expert Edition release verification

The v3.0.0 release uses the same split-archive convention as Reasoning: separate macOS ARM64 binary and full-source parts, with `SHA256SUMS`, `SOURCE_SHA256SUMS`, and `ARCHIVE_SHA256SUMS`.

To verify a complete downloaded asset directory on Apple silicon:

```sh
tools/verify32_release_assets.sh /absolute/path/to/assets
```

The verifier checks every part and reconstructed archive, inspects the source file list, extracts the compiled model, and exercises the first module of every shard. Set `IFELSE32_SELFTEST` to an optional full-catalog self-test binary for broader runtime verification.

To reconstruct either archive manually, concatenate its parts in lexical order. Never mix parts from different builds. The installer performs the binary archive check and known-answer tests before moving the model into place.

The packager refuses to overwrite an existing output directory. If the installer is updated after the binary archive is built, run `tools/package32_source.sh dist32` to refresh only the source archive and its checksums; the binary archive remains unchanged. Keep the checksum lists with the release assets.
