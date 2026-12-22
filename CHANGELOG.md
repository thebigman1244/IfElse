# Changelog

## v2.0.0 — 2026-12-22

The second Large Conditional Model generation.

- Added 14,001,155,021 bytes of generated C++ across 2,779 modules in `generated14`.
- Added 16,611,473,584 bytes of compiled catalog data across eight independently loadable shards.
- Added local arithmetic, curated knowledge, C++ snippets, rule-based reasoning, and in-memory context retention.
- Added resumable two-worker module builds, 32-object batches, bounded one-shard runtime loading, and disk safeguards.
- Passed the complete source audit: 22,765,568 unique rule bodies, zero duplicates, and no comment or blank-line padding.
- Passed known-answer, compact regression, chatbot integration, and complete 2,779-module self-tests.
- Added identical family accuracy and performance tests in `benchmarks/family_results.txt`.
- Measured 10/10 shared accuracy cases for IfElse-14GB and 6/10 for IfElse-3GB.
- Measured 9,382.26 warm responses/s and 1,505.22 µs average launcher startup for IfElse-14GB.
- Preserved the original 3 GB source catalog, build artifacts, v1.0.0 release, and Git history.

### Verified limits

- macOS ARM64 tested; Linux and Windows untested.
- The first 14 GB build invocation hit a 120-second timeout. The resumed invocation took 3,179 seconds; combined active invocation time was 3,299 seconds. An uninterrupted full-build time was not measured.
- IfElse-32GB and IfElse-70GB are planned and have not been generated or released.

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
