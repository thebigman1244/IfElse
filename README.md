# IfElse-3GB

IfElse-3GB is a deterministic, rule-based model for arithmetic, knowledge lookup, and short conversational exchanges. It runs offline on the CPU. The C++ runtime selects responses from explicit rules and requires no trained weights, model downloads, or external inference services.

The **Large Conditional Model (LCM)** architecture separates response selection from catalog execution. The full runtime pairs each text reply with a reproducible numerical result from one of 2,382 compiled C++ modules. The same module can be called directly to inspect its behavior.

[Model card](MODEL_CARD.md) · [Architecture](ARCHITECTURE.md) · [Build guide](docs/BUILD.md) · [Benchmarks](benchmarks/README.md)

## Model specifications

| Property | IfElse-3GB |
|---|---|
| Execution model | Deterministic conditional logic |
| Generated source | 3,000,460,098 bytes across 2,382 modules |
| Compiled catalog | 3,559,799,376 bytes on macOS ARM64 |
| Knowledge base | 40 curated entries and 2,048 synthetic entries |
| Catalog interface | Module index and unsigned 64-bit input → unsigned 64-bit result |
| Runtime | C++17 command-line application with a local shared library |
| Tested platform | macOS on Apple silicon |
| License | [MIT](LICENSE) |

The 3 GB designation refers to the size of the generated C++ source. The compiled catalog occupies about 3.56 GB on disk. Memory use depends on which modules the process accesses.

## Model family

| Model | Status | Generated source | Distribution |
|---|---|---:|---|
| IfElse-3GB | released as v1.0.0 | 3,000,460,098 bytes | original release and committed source catalog |
| IfElse-14GB | new generation | 14,001,155,021 bytes | v2.0.0 compiled and source release assets |
| IfElse-32GB | planned | not generated | not released |
| IfElse-70GB | planned | not generated | not released |

IfElse-14GB uses a separate `generated14` catalog, `build14` build tree, and eight independently loadable shards totaling 16,611,473,584 compiled bytes. Its generated tree is distributed as compressed source release assets rather than committed as large Git blobs; the original 3 GB catalog remains in Git. See [the 14 GB guide](README_14GB.md) and [the shared family results](benchmarks/family_results.txt).

## Installation

For prebuilt macOS ARM64 binaries, check [GitHub Releases](https://github.com/thebigman1244/IfElse-3GB/releases). If you download a release archive, save its accompanying `SHA256SUMS` file in the same directory and run `shasum -a 256 -c SHA256SUMS` before extracting it. Launch `./ifelse-3gb` from the extracted directory.

### Build from source

The compact build includes the calculator, knowledge base, and conversation rules. It skips compilation of the generated catalog, making it the fastest way to try the command-line interface.

On macOS, install the Xcode Command Line Tools and run the following commands. The repository includes the full generated source, even when you build only the compact runtime.

```sh
git clone --depth 1 https://github.com/thebigman1244/IfElse-3GB.git
cd IfElse-3GB
make compact
./build/ifelse
```

For a single query, pass the operation and input directly to the executable.

```console
$ ./build/ifelse --calc '(8+4)*2'
24
$ ./build/ifelse --fact 'capital of Japan'
The capital of Japan is Tokyo.
```

### Run the full model

The reference build used Apple Clang 17 and 16 GB of RAM. Allow roughly 20 GB of free disk space for source files, intermediate objects, and the compiled library. Linux and Windows builds remain unverified.

```sh
make full
./build/ifelse-full --stats
./build/ifelse-full
```

Check for `catalog_mode=dynamic` and `catalog_modules=2382` in the statistics. On macOS, keep `libifelse_catalog.dylib` beside the executable or set `IFELSE_CATALOG_PATH` to the library file.

The build reuses completed objects and link batches. To resume with lower resource usage, run `IFELSE_BUILD_JOBS=2 IFELSE_CATALOG_BATCH_SIZE=32 make full`.

## Interactive commands

| Command | Function |
|---|---|
| `/calc (8+4)*2` | Evaluate an arithmetic expression. |
| `/fact capital of Japan` | Look up a topic in the local knowledge base. |
| `/catalog 2381 42` | Run module 2381 with input 42 in the full build. |
| `/stats` | Inspect the active catalog and knowledge entry counts. |
| `/help` | List available commands. |
| `/quit` | End the session. |

You can also enter a question or arithmetic expression directly. For the full build, the following command reproduces the reference result for the last module in the catalog.

```console
$ ./build/ifelse-full --catalog 2381 42
module=2381 value=42 result=9063905139166817947
```

## How inference works

1. **Arithmetic.** The runtime checks whether the input is a numeric expression. A recursive-descent parser evaluates valid expressions and returns the result immediately.
2. **Response selection.** For text input, the engine searches the synthetic entries first, then checks the curated keywords. If neither matches, it selects a conversational response using fixed rules.
3. **Catalog execution.** The full runtime hashes the trimmed input to select a module and derive its 64-bit input. A bounds-checked dispatcher calls that module in the local shared library.
4. **Output.** The runtime appends the module index, numerical result, and branch label to the selected reply. Even results receive the label `if` and odd results receive `else`.

The catalog result records which computation ran. It does not determine the wording of the answer or measure confidence in it.

## Performance

The [recorded full-build benchmark](benchmarks/full_results.txt) ran on macOS ARM64. Startup measurements include process launch. The warm response test runs inside a single process after the catalog has loaded.

| Measurement | Workload | Result |
|---|---|---:|
| Launcher startup | 20 launches | 1.36 ms mean |
| Time to first catalog result | 3 fresh processes | 22.57 ms mean |
| Warm response throughput | 100 repetitions of `hello` | 31,828.6 responses/s |
| Direct catalog throughput | 500 calls across 500 modules | 3,974.44 calls/s |
| Peak resident memory | Full benchmark | 728,800 KiB |
| Peak resident memory | All-module self-test | ~3.29 GiB |

The warm test repeatedly accesses one module. The direct test accesses a different module on each call, so the two rates reflect different memory access patterns. Neither test measures answer quality. See the [benchmark implementation](benchmarks/full_bench.cpp) for the exact workloads.

The sequential shared comparison uses the same accuracy cases, startup harness, response loops, and all-module self-tests for both generations. See [the family results](benchmarks/family_results.txt).

## Reproducing the results

The test suite requires Rust for its generated-code smoke test. Run these targets from the repository root.

```sh
make test
make test-full
make bench-full
```

The full self-test calls each module twice with input `42`, checks reference outputs for the first and last modules, and compares a conversational reply with a direct catalog call. The [recorded test run](benchmarks/full_test_results.txt) produced an aggregate checksum of `4395663707413328957` across all 2,382 modules.

The IfElse-14GB generation, sharded build, complete tests, and benchmarks are documented in [the 14 GB guide](README_14GB.md).

## Scope and limitations

IfElse-3GB is designed for studying deterministic routing, compiled control flow, and the cost of executing a large code catalog. Its knowledge base is fixed. The 2,048 synthetic entries exercise lookup behavior and should be treated as test data.

The engine processes each prompt independently. Substring matching can select an unrelated entry, and unfamiliar questions fall back to predefined replies. Arithmetic uses floating-point operations and may introduce rounding errors.

For implementation details, see the [architecture guide](ARCHITECTURE.md). For intended use and evaluation limits, see the [model card](MODEL_CARD.md). Citation metadata is available in [CITATION.cff](CITATION.cff).
