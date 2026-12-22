# Building IfElse-3GB

Use the [binary release](INSTALL.md) if you only want to run Foundation. To work on the calculator or the text engine, the [compact build](INSTALL.md#compact-build) avoids a 3 GB source checkout.

## Full build

The reference machine ran macOS on Apple silicon with Apple Clang 17 and 16 GB RAM. Install Xcode Command Line Tools for the C++17 compiler, linker and make. The Foundation test suite also needs `rustc` for a small generated Rust fixture. Linux and Windows remain unverified.

Start from a complete checkout. If you followed the compact build guide, run `git sparse-checkout disable` first. The catalog is already in Git. There is no need to run the generator.

```sh
git clone --depth 1 https://github.com/thebigman1244/IfElse-3GB.git
cd IfElse-3GB
make verify
make full
./build/ifelse-full --catalog 2381 42
```

The last command should print `module=2381 value=42 result=9063905139166817947`. Run `./build/ifelse-full` for an interactive session. Keep `libifelse_catalog.dylib` beside the executable or set `IFELSE_CATALOG_PATH` to its absolute file path.

## Disk and compiler load

Budget roughly 20 GB of working space for the checkout, objects, link batches and library. This estimate excludes release archives. The [build script](../tools/build_catalog.sh) compiles up to four modules at a time and groups objects in batches of 64 with `ld -r`. The macOS link uses indirect calls and `-no_branch_islands` to accommodate the large image.

To match the worker and batch counts from the [timed build](../benchmarks/3gb_compilation.txt), use

```sh
IFELSE_BUILD_JOBS=2 IFELSE_CATALOG_BATCH_SIZE=32 make full
```

Rerun the same command after an interruption. Completed objects and batches are reusable. The measured build took 776 seconds while the Reasoning build was also running.

## Tests

```sh
make test
make test-full
make bench-full
```

The last two commands replace the corresponding tracked result logs. The [full test](../tests/run_full_tests.sh) checks module bounds, known answers, ordinary chat and every module at input 42. To rerun it with existing test binaries without replacing the log, invoke `tests/run_full_tests.sh` directly.

[Benchmark workloads](../benchmarks/README.md) · [Packaging](RELEASE.md) · [Reasoning build](BUILD14.md)
