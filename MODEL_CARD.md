# IfElse-3GB LCM Model Card

## Model details

IfElse-3GB is a deterministic, local Large Conditional Model. It has no neural network, no learned weights, no training run, and no runtime model download. The interactive front end is C++17 with a C bridge; optional generated smoke code is Rust. The complete generated catalog is compiled into a local shared library and loaded by the full launcher on demand.

## Intended use

The project is intended for demonstrations of branch-heavy programming, playful overengineering, local calculator use, and release-engineering exercises. It can answer curated questions and synthetic parody Q/A entries and execute the complete generated conditional catalog through the full interactive executable.

## Out-of-scope use

It is not a factual assistant, a safety system, a neural language model, or a replacement for a verified knowledge base. Synthetic catalog outputs must not be interpreted as real-world claims.

## Data and generation

The curated answers are handwritten in `src/engine.cpp`. Another 2,048 unique parody Q/A entries are generated locally in `src/knowledge_catalog.cpp` by `tools/generate_knowledge.cpp`. The large catalog is produced locally by `tools/generate.cpp` using deterministic constants and unsigned arithmetic. No external dataset, neural network, or API inference is used by the generated runtime.

## Full-catalog performance

These are actual measurements from `benchmarks/full_results.txt`, produced on 2026-12-21 on macOS ARM64:

| Measurement | Result |
|---|---:|
| Launcher size | 328,328 bytes (0.313 MiB) |
| Catalog library size | 3,559,799,376 bytes (3,394.889 MiB) |
| Combined launcher + library | 3,560,127,704 bytes |
| Launcher startup, 20 runs | 1,360.74 µs average |
| First catalog call, 3 runs | 22,574.8 µs average |
| Warm responses | 100 in 3.14183 ms; 31,828.6 responses/s |
| Direct catalog calls | 500 in 125.804 ms; 3,974.44 calls/s |
| Full benchmark peak RSS | 728,800 KiB |
| All-module self-test peak RSS | 3.45098 × 10^6 KiB |

Startup measurements use fork/exec and high-resolution timers. First-catalog-call measurements include process and library loading; response measurements are warm, in-process measurements. Timings vary with host load and operating-system page caching. Run `make bench-full` for fresh values.

## Verification

- Compact CLI calculation, curated and generated knowledge, conversation, interactive, and budget tests pass.
- The complete catalog build compiled all 2,382 module objects and linked the complete shared library.
- `make test-full` passes direct first/last-module accuracy checks, chatbot integration, and the compact regression suite against the full launcher.
- The full self-test executes every generated module through the dispatcher twice for determinism. Its checksum is `4395663707413328957`.
- The self-test confirms that a chatbot reply contains the exact result of a direct catalog call.
- Source verification measured 3,000,460,098 bytes across 2,382 modules, with no comment or blank-line padding matches.
- Budget tests cover pending retries, commits, releases, hard-budget refusal, and target-budget refusal.

## Limitations

The full launcher requires `libifelse_catalog.dylib` beside it on macOS, or `IFELSE_CATALOG_PATH` set to the library. The catalog library is necessarily large, and full compilation/linking is resource-intensive. Only macOS ARM64 has been tested; Linux and Windows are untested. Knowledge lookup uses simple substring matching. Arithmetic uses floating point. The project does not provide factual reliability or safety guarantees. Release `v1.0.0` provides compiled macOS ARM64 artifacts; Linux and Windows artifact coverage remains untested.
