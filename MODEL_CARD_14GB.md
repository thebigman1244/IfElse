# IfElse-14GB LCM Model Card

## Model details

IfElse-14GB is a deterministic, local Large Conditional Model and the second generation in the IfElse family. Its generated catalog contains 14,001,155,021 bytes across 2,779 C++ modules in eight independently loadable shards totaling 16,611,473,584 compiled bytes. It has no neural network, learned weights, training run, Python runtime, runtime model download, or runtime external inference.

The original IfElse-3GB catalog remains in `generated/cpp` and release v1.0.0. IfElse-14GB uses `generated14`, `build14`, and a different generator seed. IfElse-32GB and IfElse-70GB are planned names only; they have not been generated or released.

## Intended use

The project is intended for demonstrations of branch-heavy programming, playful overengineering, local calculator use, hardcoded knowledge lookup, C++ snippet display, small rule-based reasoning exercises, in-memory context retention, and release-engineering exercises.

Explicit local commands include `/calc`, `/fact`, `/code`, `/reason`, `/catalog`, `/context`, and `/stats`. Ordinary chat can remember process-local values and route replies through the generated catalog. The generated catalog outputs are synthetic and must not be interpreted as factual claims.

## Out-of-scope use

It is not a general factual assistant, a safety system, a neural language model, a general reasoning engine, or a replacement for a verified knowledge base. Context is not persistent across processes. Knowledge and reasoning rules are finite and handwritten or generated locally.

## Data and generation

Curated answers, code snippets, and reasoning rules are in `src14/engine.cpp`. The existing 2,048 generated parody Q/A entries are reused from `src/knowledge_catalog.cpp`. The large catalog is produced locally by `tools/generate.cpp` through `Makefile14`, using seed 14,000,000,000, 8,192 rules per module, eight branches, and eight shards. No external dataset, neural network, or API inference is used by the generated runtime.

The 14 GB generated tree is distributed as compressed source release assets rather than committed as large Git blobs. The reproducible generator and build scripts are included in the repository and source archive.

## Verification and measurements

The source audit checks the byte target, module/rule counts, comment and blank-line padding, and duplicate rule bodies using dual hashes plus exact byte comparison for matching hash groups. The complete audit passed with 22,765,568 unique rule bodies, zero duplicates, and no comment or blank-line padding. A local regeneration spot-check reproduced the first 14 GB module byte-for-byte. The full self-test executes every generated module twice through the dispatcher and checks chatbot/catalog agreement. It passed all 2,779 modules with checksum `14422299745491494156` and peak RSS `2.01715e+06 KiB`. Standalone first/last-module drivers provide known-answer checks.

Actual startup, response speed, memory, artifact sizes, accuracy, reasoning results, and compilation timing are recorded in:

- `benchmarks/family_results.txt`
- `benchmarks14/full_results.txt`
- `benchmarks14/full_test_results.txt`

The following values are from the final sequential family run:

| Measurement | IfElse-14GB result |
|---|---:|
| Shared accuracy | 10/10 (100%) |
| Reasoning / code / context | 2/2 / 1/1 / passed |
| Launcher startup average | 1,505.22 µs |
| First-catalog startup average | 2,856.08 µs |
| Warm responses | 9,382.26/s |
| Direct catalog calls | 12,047.7/s |
| Benchmark peak RSS | 7,712 KiB |
| All-module self-test peak RSS | 2.01715e+06 KiB |

No unmeasured benchmark value is claimed on this card. The successful resumed build invocation took 3,179 seconds; combined active invocation time was 3,299 seconds after the initial 120-second timeout, while an uninterrupted full-build time remains unmeasured. macOS ARM64 is tested; Linux and Windows remain untested.

## Limitations

The full catalog requires substantial disk space and compilation time. The loader keeps one shard resident at a time to limit memory use, but loading a shard can still take time and memory. Arithmetic uses floating-point numbers. Knowledge lookup uses substring heuristics. Reasoning is limited to hardcoded rules and simple arithmetic/rate problems. Release assets are split to respect download limits, so users must reconstruct the archives before installation.
