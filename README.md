# IfElse-3GB

### A Large Conditional Model (LCM)

**3,000,460,098 bytes. 2,382 C++ modules. Zero neural network parameters. Zero training. Zero runtime API calls.**

IfElse-3GB is a fully offline language-model parody in which every decision is made by generated conditional logic. It calculates, answers 2,088 hardcoded knowledge entries, holds short conversations, and routes ordinary replies through a complete 3.56 GB catalog of compiled if/else state machines.

It is not a transformer. It is a very large number of branches arranged with uncommon seriousness.

## Model family

| Specification | IfElse-3GB |
|---|---:|
| Architecture | Large Conditional Model |
| Generated source | 3,000,460,098 bytes |
| Source modules | 2,382 C++ modules |
| Compiled catalog | 3,559,799,376 bytes |
| Neural parameters | 0 |
| Training steps | 0 |
| Runtime API calls | 0 |
| Hardcoded knowledge entries | 2,088 |
| Warm response throughput | 31,828.6 responses/s |
| Developer-reported full build | approximately 20 minutes |
| Execution | Fully offline |
| Tested platform | macOS ARM64 |

The catalog is compiled locally. The full runtime consists of a small launcher and a catalog library loaded on demand. Every ordinary chatbot response includes a result selected from the full catalog; `/catalog MODULE VALUE` exposes every module directly.

## Why "LCM"?

Large language models scale parameters. IfElse-3GB scales branches.

The model has no learned weights, no tokenizer, no embeddings, and no GPU kernels. Its knowledge is explicit, its reasoning is deterministic, and its confidence is generally unearned. Inputs are normalized, matched against hardcoded knowledge, and otherwise routed through hashed positions in the compiled conditional catalog.

The result is a model that starts quickly, answers reproducibly, runs without a network connection, and cannot hallucinate in the conventional sense. It can still be wrong in the conventional sense.

## Installation

### macOS ARM64 release

Download the `v1.0.0` macOS ARM64 archive from the release page, verify its checksum, and extract it:

```sh
tar -xzf ifelse-3gb-v1.0.0-macos-arm64.tar.gz
cd ifelse-3gb-v1.0.0-macos-arm64
./ifelse-3gb
```

Keep `ifelse-3gb` and `libifelse_catalog.dylib` in the same directory. The launcher resolves the library relative to itself and performs no network access.

For a user-local installation:

```sh
mkdir -p "$HOME/.local/lib/ifelse-3gb"
install -m 755 ifelse-3gb "$HOME/.local/lib/ifelse-3gb/"
install -m 644 libifelse_catalog.dylib "$HOME/.local/lib/ifelse-3gb/"
export PATH="$HOME/.local/lib/ifelse-3gb:$PATH"
```

Then run `ifelse-3gb`.

### Build from source

Requirements: macOS ARM64, Apple Clang 17 or newer, `make`, Rust only for the optional smoke test, at least 16 GB RAM, and roughly 20 GB free disk. The developer-reported full build is approximately 20 minutes; timings vary by machine.

```sh
git clone https://github.com/thebigman1244/IfElse-3GB.git
cd IfElse-3GB
make full
make test-full
./build/ifelse-full
```

The full build is resumable. It compiles one module at a time with at most four workers and reuses completed objects and link batches. Lower resource usage with:

```sh
IFELSE_BUILD_JOBS=2 IFELSE_CATALOG_BATCH_SIZE=32 make full
```

See [docs/BUILD.md](docs/BUILD.md) for macOS installation, Linux and Windows instructions, and resource controls. Linux and Windows are **untested**.

## Usage

```text
/calc EXPRESSION
/fact TOPIC
/catalog MODULE VALUE
/stats
/help
/quit
```

Examples:

```text
/calc (8+4)*2
/fact capital of France
/catalog 2381 42
```

`/stats` reports `catalog_mode=dynamic`, `catalog_modules=2382`, and `runtime_api_calls=0` in the full runtime.

## Benchmarks

Final measured run on macOS ARM64, 2026-12-21. Timings vary with host load and page cache.

| Measurement | Result |
|---|---:|
| Launcher size | 328,328 bytes |
| Catalog library size | 3,559,799,376 bytes |
| Launcher startup, 20 runs | 1.36074 ms average |
| First catalog call, 3 runs | 22.5748 ms average |
| Warm chatbot responses | 100 in 3.14183 ms |
| Warm response throughput | 31,828.6 responses/s |
| Direct catalog calls | 500 in 125.804 ms |
| Full benchmark peak RSS | 728,800 KiB |
| All-module self-test peak RSS | approximately 3.29 GiB |

Detailed results are in [benchmarks/full_results.txt](benchmarks/full_results.txt). The all-module test log is in [benchmarks/full_test_results.txt](benchmarks/full_test_results.txt).

Measured figures are labeled above. Claims such as "frontier" and "breakthrough" are presentation choices.

## Architecture

```text
interactive CLI
    -> calculator / hardcoded knowledge / conditional conversation
    -> hashed catalog position
    -> dynamically loaded complete catalog
    -> bounds-checked function-pointer dispatcher
    -> one of 2,382 compiled if/else state machines
```

The catalog is generated locally into uniquely named C++ modules. Each module performs deterministic unsigned 64-bit state transitions through a chain of if/else branches. A table dispatcher calls modules indirectly so the ARM64 image can exceed normal branch distances. The launcher loads `libifelse_catalog.dylib` with `dlopen` and resolves only the dispatcher and module count.

The compact development build substitutes a catalog stub; the full build loads all 2,382 modules. No source module is replaced by a pointer to an archive.

Read [ARCHITECTURE.md](ARCHITECTURE.md) for the full design.

## Verification

- All 2,382 modules compile and execute.
- Every module is called twice through the dispatcher by the complete self-test.
- Deterministic all-module checksum: `4395663707413328957`.
- Known first and last module outputs are checked.
- A chatbot response is compared with the exact result of a direct catalog call.
- Source size verification: 3,000,460,098 bytes across 2,382 modules.
- No comments or blank lines were used to inflate the generated module source.
- A second full build reuses completed objects, batches, library, and launcher.
- Release checksums and reconstructed artifacts are verified.

## Hardware and platform support

| Platform | Status | Notes |
|---|---|---|
| macOS ARM64 | **Tested** | Apple Clang 17, 16 GB RAM, 10 cores |
| Linux x86-64/ARM64 | Untested | POSIX build scripts and shared-library path are provided |
| Windows | Untested | MSYS2 is the closest supplied path; native MSVC is untested |

The complete catalog needs several gigabytes of disk before and after compilation. The launcher itself is approximately 320 KB; the catalog library is approximately 3.56 GB.

## Release packaging

The compiled release is one archive, not a duplicate source archive. After `make test-full` and `make bench-full`, run:

```sh
make package
```

The packager produces `dist/ifelse-3gb-v1.0.0-macos-arm64.tar.gz` and a SHA-256 checksum. It refuses to proceed if the archive reaches GitHub's 2 GiB asset limit. The archive contains the launcher, complete catalog library, license, model card, and installation notes. Source lives directly in the repository.

Verify and launch a downloaded archive:

```sh
shasum -a 256 -c SHA256SUMS
tar -xzf ifelse-3gb-v1.0.0-macos-arm64.tar.gz
cd ifelse-3gb-v1.0.0-macos-arm64
./ifelse-3gb
```

## Limitations

- Knowledge is hardcoded and finite.
- The generated catalog answers are synthetic and do not constitute verified facts.
- Conversation is keyword-driven and shallow.
- Matching uses simple substring heuristics.
- Arithmetic uses floating-point numbers.
- The full build requires substantial time and disk space.
- Only macOS ARM64 has been tested.
- "Large" describes the artifact, not the reasoning.

## Model card, license, and citation

- [Model card](MODEL_CARD.md)
- [Architecture](ARCHITECTURE.md)
- [Build and installation](docs/BUILD.md)
- [Release checklist](docs/RELEASE.md)
- [Citation metadata](CITATION.cff)
- [MIT License](LICENSE)

## Repository layout

```text
generated/cpp/       2,382 committed conditional modules and dispatcher
src/                 launcher engine, calculator, dynamic catalog runtime
include/             public runtime header
tests/               compact, generated, full-catalog, and budget tests
benchmarks/          compact and full benchmark programs and recorded results
tools/               generator, resumable build, verification, packaging
docs/                build and release documentation
```

The joke scales. The branches are real.
