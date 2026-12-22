# Building IfElse-70GB

[Install compact](INSTALL.md) · [Verify downloads](RELEASE70.md) · [Model card](../MODEL_CARD_70GB.md) · [Benchmarks](../benchmarks70/README.md)

Use the [compact launcher](../README_70GB.md) to try Frontier without compiling. The full build adds catalog routing and the numeric trace. The reference machine was an Apple silicon Mac with 16 GB RAM. Install Xcode Command Line Tools for make, C++17, C and the linker.

## Choose a build path

The automatic path is `bash ifelse-install.sh frontier` from the [installation guide](INSTALL.md). It requires **300 GiB free**. It retains generated source and build intermediates. If you already have a full build, run its launcher directly. Running a make target after removing object files can trigger a lengthy rebuild.

For manual work, use a new checkout or the extracted [source generator](RELEASE70.md). The following commands assume you are in its root directory. Keep experiments separate from the release build.

## Small reproduction check

This optional check produces the first two modules with the release seed and 8,192 rules each. It changes the byte target and uses two shards. Run it in a disposable copy because the test targets write local results.

```sh
(
  set -e
  make -f Makefile70 build70/generate
  IFELSE70_TARGET_BYTES=9000000 IFELSE70_SHARDS=2 tools/generate70.sh
  sed -n '74,75p' benchmarks70/source_manifest.txt | shasum -a 256 -c -
  make -f Makefile70 test-full
)
```

Expect two matching digests and `full_tests=ok` for two modules. The first two files total 16,302,358 bytes. This checks the generation, compilation, linking and dispatch path. The full reference sweep covers 8,588 modules.

## Generate the release catalog

Use a fresh directory with 300 GiB free. The wrapper supplies the output path and seed. Never run the bare generator from the original archive without arguments. Its default path is Foundation’s `generated` directory. The current checkout requires an explicit output path.

```sh
make -f Makefile70 build70/generate && tools/generate70.sh
```

The [recorded run](../benchmarks70/generation.log) used seed `70000000000`, eight arms per rule, one state update per arm and 64-bit constants. It produced 70,002,325,252 bytes of module source. The generator writes complete modules, so the total exceeds the decimal target slightly.

Check every module against the supplied reference before compiling. The manifest contains metadata and ranges above its checksum rows. See the [two corrected fields](RELEASE70.md#manifest-correction).

```bash
(
  set -eo pipefail
  awk '$2 ~ /^generated70\/cpp\/module_[0-9]+\.cpp$/ {print; n++} END {exit n!=8588}' \
    benchmarks70/source_manifest.txt | shasum -a 256 -c - > build70/module-check.log
)
```

## Resume compilation

Start here when generation and checksum verification are complete. For an interrupted installer build, enter the exact staging directory printed on exit. If generation itself stopped, inspect `build70/generation.log` and use a fresh directory for a new attempt. Compilation can reuse completed objects. Generation starts at the beginning.

```sh
make -f Makefile70 full
./build70/ifelse-70gb --catalog 8587 42
./build70/ifelse-70gb
```

Expect `module=8587 value=42 result=14760324720400994514`. An interrupted installer can finish this way using the launcher in `build70`. Keep the adjacent `shards` directory with it. The manual build does not create the installer’s top-level shortcuts.

The builder defaults to two compiler jobs and batches of 32 objects. The final [recorded invocation](../benchmarks70/build_history.txt) used four jobs, retained 242 objects from earlier work and took 6,128 seconds. For that concurrency use `IFELSE_BUILD_JOBS=4 IFELSE_CATALOG_BATCH_SIZE=32 make -f Makefile70 full`. Keep the toolchain and compiler flags fixed when resuming.

The scripts enforce a 20 GiB free disk floor and check a 5% memory threshold where available. Source, objects, batches and libraries together occupied [267.79 GiB before cleanup](SCALING.md#compilation-and-storage). The floor must remain available while the build grows.

## Verify the full build

If the full test executable already exists, run `tests70/run_full_tests.sh`. Otherwise run `tools/build70_selftest.sh` first with the required objects present. The [reference test](../benchmarks70/full_test_results.txt) checks all modules twice at input 42 and produces checksum `12643193137440655741`.

The [source auditor](../tools/verify70_source.sh) needs all generated files. Run `tools/verify70_source.sh` to print its report without replacing the tracked audit. Run `make -f Makefile70 test` for compact tests and generator destination checks in the current checkout. The [four-generation runner](../benchmarks70/README.md) requires the repository and all four built models.
