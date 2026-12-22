# Building IfElse-14GB

For a prebuilt launcher and all eight libraries, use the [installer](INSTALL.md). For a source build, the reference setup used macOS ARM64, Apple Clang 17, make and 16 GB RAM. Linux and Windows remain unverified.

## Choose the source

- **Existing catalog.** Start in the extracted [Reasoning source archive](INSTALL.md#reasoning-source-archive) or a checkout containing `generated14/cpp/shards.h`. Skip generation.
- **Fresh Git checkout.** Use `make -f Makefile14 generate14` once if you want to generate the catalog locally. Git contains the Foundation modules only. The [configuration](../Makefile14) targets 14 billion bytes with seed 14,000,000,000, eight shards and 8,192 rules per module.

The [source manifest](../benchmarks14/source_manifest.txt) lists shard offsets and SHA-256 hashes for the modules. From the root of the source tree, check the published files with

```sh
grep '  generated14/cpp/module_' benchmarks14/source_manifest.txt | shasum -a 256 -c -
```

## Compile

The [builder](../tools/build14.sh) checks for 96 GiB of free space by default after generation. It compiles two modules concurrently and links batches of 32 objects. Each shard links separately.

```sh
make -f Makefile14 full
./build14/ifelse-14gb --catalog 2778 42
```

Expect `module=2778 value=42 result=8095032558978075291`. Launch `./build14/ifelse-14gb` for [interactive commands](../README_14GB.md). The loader looks in `build14/shards` or beside the executable. To move the libraries elsewhere, set `IFELSE_CATALOG_PATH` to the directory containing all eight.

Rerun the same build command to reuse completed objects after an interruption. For lower concurrency, use

```sh
IFELSE_BUILD_JOBS=1 IFELSE_CATALOG_BATCH_SIZE=8 make -f Makefile14 full
```

The [original build](../benchmarks/family_perf_14gb.txt) resumed for 3,179 seconds after a 120-second timeout. The six-second check reused the completed build.

## Verification

```sh
make -f Makefile14 test
make -f Makefile14 verify
make -f Makefile14 test-full
make -f Makefile14 bench-full
```

The first command runs compact tests. The second streams the generated catalog for a rule-body audit. The final two replace the tracked test and benchmark logs. With existing test binaries, run `tests14/run_full_tests.sh` directly to keep the logs intact.

[Verification records](../benchmarks14/README.md) · [Packaging](RELEASE14.md) · [Family benchmark](../benchmarks/FAMILY.md)
