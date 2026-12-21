# IfElse-3GB v1.0.0

### The first Large Conditional Model release

IfElse-3GB is a fully offline, deterministic AI parody with zero neural parameters, zero training, and zero runtime API calls. Every decision is conditional logic.

## Specifications

- 3,000,460,098 bytes of generated C++ source
- 2,382 committed source modules
- 3,559,799,376-byte compiled catalog
- Zero neural network parameters
- Zero training
- Zero runtime API calls
- 2,088 hardcoded knowledge entries
- 31,828.6 warm chatbot responses per second, measured
- Fully offline execution
- macOS ARM64 tested

## Install

```sh
shasum -a 256 -c SHA256SUMS
tar -xzf ifelse-3gb-v1.0.0-macos-arm64.tar.gz
cd ifelse-3gb-v1.0.0-macos-arm64
./ifelse-3gb
```

Keep the launcher and `libifelse_catalog.dylib` together. The complete source is in the repository.

## Verification

- All 2,382 modules execute twice in the full self-test.
- Deterministic all-module checksum: `4395663707413328957`.
- Known first and last module answers match.
- Chatbot output is compared with a direct dispatcher result.
- Source size and absence of comment/blank-line padding are verified.
- A second build reuses completed objects, link batches, library, and launcher.
- Release archive checksum is supplied separately.

## Platform support

macOS ARM64 is tested. Linux and Windows are untested.

## Notes

The 3.56 GB catalog is compiled code, not a download-on-demand service. The launcher loads it locally. Response figures are measured; "Large Conditional Model" is both architecture and marketing.

License: MIT.
