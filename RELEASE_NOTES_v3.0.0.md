# IfElse-32GB Expert Edition · v3.0.0

The Expert Edition adds a 32,002,640,048-byte generated C++ catalog in 6,352 modules across 16 independently loadable shards. It preserves the offline Large Conditional Model architecture: no neural network, trained weights, Python runtime, or runtime API calls.

Handwritten expert modules add supported proportion reasoning in either word order, generalized syllogisms, additional factual lookups, programming and debugging guidance, natural-language conversation, and bounded in-process memory. The generated catalog remains a parity-dispatch workload; its size is not presented as learned knowledge.

The build produced 37,969,005,664 bytes of compiled libraries in 7,470 seconds; incremental rebuilds reused the catalog in 19–20 seconds. The full self-test passed all 6,352 modules twice with checksum `16421345474301398368`.

On the shared 15-case behavioral suite, Foundation passed 6 cases, Reasoning passed 8, and Expert Edition passed 15. Expert Edition passed all five reasoning cases, both programming cases, and the memory check. These are rule-based regression results, not a claim of general intelligence.

The release includes split macOS ARM64 binary and full-source archives, checksums, a resumable generator/build, compact and full tests, and a shared three-generation benchmark protocol. Actual measurements and limitations are recorded in the release's `RESULTS.txt`, `TEST_RESULTS.txt`, `FAMILY_RESULTS.txt`, and `SOURCE_MANIFEST.txt` files.

Foundation v1.0.0 and Reasoning v2.0.0 remain unchanged.
