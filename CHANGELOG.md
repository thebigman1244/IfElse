# Changelog

## v1.0.0 — 2026-12-21

The first Large Conditional Model release.

- Added 3,000,460,098 bytes of generated C++ across 2,382 modules.
- Added the complete 3,559,799,376-byte compiled catalog library.
- Added a small dynamic launcher with executable-relative library resolution.
- Connected every ordinary chatbot response to the complete catalog.
- Added direct `/catalog MODULE VALUE` access to every generated module.
- Added 2,048 generated hardcoded parody Q/A entries, bringing knowledge coverage to 2,088 entries.
- Added resumable four-worker module builds and 64-object link batches.
- Added complete all-module determinism, known-answer, and chatbot/catalog agreement tests.
- Added measured startup, response, catalog throughput, memory, and artifact-size benchmarks.
- Added macOS ARM64 release packaging and verification.
- Added MIT licensing, model card, architecture documentation, and citation metadata.

### Verified limits

- Zero neural network parameters.
- Zero training.
- Zero runtime API calls.
- Fully offline execution.
- macOS ARM64 tested; Linux and Windows untested.
