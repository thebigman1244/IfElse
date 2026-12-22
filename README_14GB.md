# IfElse-14GB

### The second Large Conditional Model

IfElse-14GB is the next local, deterministic conditional-logic parody in the IfElse family. The generated catalog contains **14,001,155,021 bytes across 2,779 C++ modules**, divided into eight independently loadable shards totaling **16,611,473,584 compiled bytes**. It uses a different generator seed from IfElse-3GB; the original 3 GB source catalog is unchanged.

The runtime is C++ and C only. It has no Python runtime, neural network, learned weights, training step, network client, or runtime external inference. The large generated catalog produces synthetic branch results; those results are not factual answers.

## Model family

| Model | Status | Generated source | Distribution |
|---|---|---:|---|
| IfElse-3GB | released as v1.0.0 | 3,000,460,098 bytes | original release and committed source catalog |
| IfElse-14GB | new generation | 14,001,155,021 bytes | v2.0.0 compiled and source release assets |
| IfElse-32GB | planned | not generated | not released |
| IfElse-70GB | planned | not generated | not released |

## Local capabilities

The handwritten runtime adds deterministic local commands alongside the original parody catalog:

- `/calc EXPRESSION` evaluates arithmetic with precedence, parentheses, division, and modulo.
- `/fact TOPIC` searches curated factual entries and the existing generated parody entries.
- `/code TOPIC` returns hardcoded C++ snippets for factorial, Fibonacci, binary search, hello world, string reversal, and sorting.
- `/reason PROBLEM` evaluates arithmetic, rate/distance problems with visible steps, and a small set of hardcoded syllogisms.
- Ordinary conversation can retain in-memory values with `remember my name is Ada`, `what is my name`, `what do you remember`, and `forget name`.
- `/catalog MODULE VALUE` invokes any generated module through the sharded loader.

Context is process-local and is not persisted to disk. Reasoning is rule-based, not general artificial intelligence. `Makefile14` sets the optional API budget guard to a $1 hard cap and $0.50 target; the project ledger is included in `benchmarks14/api_ledger.txt` and can be rechecked with `make -f Makefile14 api-status14`. See `MODEL_CARD_14GB.md` for limitations.

## Build and test

Requirements are macOS ARM64, Apple Clang 17 or newer, `make`, and enough disk for source, objects, link batches, shard libraries, and release archives. The supplied build defaults to two workers and 32-object batches; lower them for a smaller machine.

```sh
make -f Makefile14 generate14
IFELSE_BUILD_JOBS=2 IFELSE_CATALOG_BATCH_SIZE=32 make -f Makefile14 full
make -f Makefile14 test-full
make -f Makefile14 bench-full
make -f Makefile14 verify
```

The generator settings are fixed in `Makefile14`: 14,000,000,000 target bytes, 8,192 rules per module, eight branches, one operation per branch, seed 14,000,000,000, and eight shards. Generation writes only `generated14`; it does not remove `generated/cpp` or the 3 GB build.

The full build compiles modules independently with resumable object files, then links each shard separately. Completed objects and batches are reused. The loader keeps only one shard resident at a time, which bounds catalog memory use during the all-module self-test. Packaging additionally requires 50 GiB free by default.

## Install the compiled release

Download every `ifelse-14gb-v2.0.0-macos-arm64.tar.gz.part_*` asset and the release checksum files. Reconstruct and extract the compiled archive:

```sh
cat ifelse-14gb-v2.0.0-macos-arm64.tar.gz.part_* > ifelse-14gb-v2.0.0-macos-arm64.tar.gz
shasum -a 256 -c SHA256SUMS
tar -xzf ifelse-14gb-v2.0.0-macos-arm64.tar.gz
cd ifelse-14gb-v2.0.0-macos-arm64
./ifelse-14gb
```

The archive contains the launcher, all eight shard libraries, license, model card, installation notes, and measured results. Keep the shard libraries beside the launcher or set `IFELSE_CATALOG_PATH` to their directory.

To reconstruct the source archive instead, download the `ifelse-14gb-v2.0.0-source.tar.gz.part_*` assets and `SOURCE_SHA256SUMS`:

```sh
cat ifelse-14gb-v2.0.0-source.tar.gz.part_* > ifelse-14gb-v2.0.0-source.tar.gz
shasum -a 256 -c SOURCE_SHA256SUMS
tar -xzf ifelse-14gb-v2.0.0-source.tar.gz
```

The source archive contains the generated catalog and the reproducible generator; it is not a second repository.

## Measured family comparison

The final performance run was sequential after both builds finished. Full output is in `benchmarks/family_results.txt`.

| Measurement | IfElse-3GB | IfElse-14GB |
|---|---:|---:|
| Shared accuracy cases | 6/10 (60%) | 10/10 (100%) |
| Reasoning / code / context | 0/2 / 0/1 / no | 2/2 / 1/1 / yes |
| Generated source / modules | 3,000,460,098 / 2,382 | 14,001,155,021 / 2,779 |
| Compiled catalog bytes | 3,559,799,376 | 16,611,473,584 |
| Launcher startup average | 1,292.39 µs | 1,505.22 µs |
| First-catalog startup average | 1,713.33 µs | 2,856.08 µs |
| Warm responses | 32,846.6/s | 9,382.26/s |
| Direct catalog calls | 54,460.5/s | 12,047.7/s |
| Benchmark peak RSS | 4,752 KiB | 7,712 KiB |
| All-module self-test peak RSS | 3.45093e+06 KiB | 2.01715e+06 KiB |
| Build time | 776 s fresh sandbox* | 3,179 s resumed; 3,299 s active total† |
| All-module checksum | 4395663707413328957 | 14422299745491494156 |

\* The fresh 3 GB build used two workers and 32-object batches while the 14 GB build was active; it is not an idle-machine timing. † The first 14 GB invocation hit a 120-second harness timeout. An uninterrupted full-build time was not measured. A later resume check reused completed artifacts in 6 seconds with `build_reused=1`.

## Verification and benchmarks

- `tools/verify14_source.sh` streams the generated source, checks the byte target, rule counts, comment/blank-line padding, and duplicate rule bodies with exact comparison for matching hash groups. The complete run passed with 22,765,568 unique rule bodies and zero duplicates; see `benchmarks14/source_audit.txt`.
- `tests14/full_catalog_selftest.cpp` executes every module twice through the dispatcher and checks chatbot/catalog agreement. The complete run passed all 2,779 modules with checksum `14422299745491494156` and peak RSS `2.01715e+06 KiB`.
- `tools/build14_known_answers.sh` builds standalone first/last-module drivers for known-answer checks.
- The exact generator settings were spot-checked by regenerating the first module and comparing it byte-for-byte with `generated14/cpp/module_00000.cpp`.
- `tools/benchmark_family.sh` runs the same accuracy cases, complete self-tests, and performance harness against both generations.
- `tools/verify14_release_assets.sh DOWNLOAD_DIR` verifies downloaded release parts, reconstructed archives, source contents, and the extracted launcher.

Actual measurements are recorded in `benchmarks/family_results.txt`, `benchmarks14/full_results.txt`, and `benchmarks14/full_test_results.txt`. No benchmark value is asserted without a corresponding local run.

## Repository layout

```text
generated/cpp/       original committed 3 GB catalog
generated14/         local 14 GB catalog; distributed as source release assets
src14/               14 GB CLI, engine, and sharded dynamic loader
include14/           14 GB public runtime header
tests14/             compact and full-catalog tests
benchmarks14/        14 GB measurements and test logs
tools/               generator, resumable build, audit, benchmarks, packager
Makefile14           independent 14 GB build entry point
```

The joke scales. The branches are real. The reasoning is still mostly hardcoded.
