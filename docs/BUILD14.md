# IfElse-14GB build, launch, and installation

## Tested platform

The full build and tests were run on macOS ARM64 with Apple Clang 17 and 16 GB RAM. Linux and Windows are **untested**. The scripts use POSIX shell tools and a C/C++ toolchain; no Python or external inference service is required. `Makefile14` sets the optional API budget guard to a $1 hard cap and $0.50 target.

## Generate

```sh
make -f Makefile14 generate14
```

This writes `generated14` using the settings in `Makefile14`: a 14,000,000,000-byte target, 8,192 rules per module, eight branches, one operation per branch, seed 14,000,000,000, and eight shards. The generator does not touch `generated/cpp`, the 3 GB source catalog, or the 3 GB build.

## Build

```sh
IFELSE_BUILD_JOBS=2 IFELSE_CATALOG_BATCH_SIZE=32 make -f Makefile14 full
```

The build compiles module objects with at most four workers (two by default), reuses completed objects, links 32-object batches per shard, and links shard libraries sequentially. Temporary outputs are renamed only after success. If an invocation is interrupted, rerun the same command; completed objects and batches are reused. The loader uses one resident shard at a time.

Resource controls:

```sh
IFELSE_BUILD_JOBS=1 IFELSE_CATALOG_BATCH_SIZE=8 make -f Makefile14 full
IFELSE14_MIN_FREE_KB=209715200 make -f Makefile14 full
```

`IFELSE14_MIN_FREE_KB` defaults to 100,663,296 KiB. The build checks free disk before starting and reduces workers/batch size on machines with less RAM. It does not delete generated source. Original build results are preserved in `build14/build_results.txt`; later resume checks are written to `build14/last_build_results.txt`, and invocation timing is recorded separately.

## Test and benchmark

```sh
make -f Makefile14 test
make -f Makefile14 test-full
make -f Makefile14 bench-full
make -f Makefile14 verify
make -f Makefile14 api-status14
```

The compact test uses `build14/ifelse-14gb-compact`. The full test uses `build14/ifelse-14gb` and `build14/shards`. Set `IFELSE_CATALOG_PATH` to the shard directory if the launcher is moved. The full self-test executes every module twice and checks chatbot/catalog agreement.

## Run

```sh
./build14/ifelse-14gb --version
./build14/ifelse-14gb --calc '2+3*4'
./build14/ifelse-14gb --fact 'capital of France'
./build14/ifelse-14gb --code factorial
./build14/ifelse-14gb --reason 'a train travels 60 miles in 2 hours, how far in 5 hours'
./build14/ifelse-14gb --catalog 0 42
```

For an interactive session, try `remember my name is Ada`, then `what is my name`, then `what do you remember`.

## Package

After the full tests and benchmarks pass:

```sh
make -f Makefile14 package
```

The packager writes `dist14` with compiled and source archives split into 512 MiB parts, `SHA256SUMS`, `SOURCE_SHA256SUMS`, and `ARCHIVE_SHA256SUMS`. It refuses assets at or above GitHub's 2 GiB per-asset limit and requires 50 GiB free by default (`IFELSE14_PACKAGE_MIN_FREE_KB` can override that safeguard). The original v1.0.0 release is not changed.

Reconstruct the compiled archive before extraction:

```sh
cat ifelse-14gb-v2.0.0-macos-arm64.tar.gz.part_* > ifelse-14gb-v2.0.0-macos-arm64.tar.gz
shasum -a 256 -c SHA256SUMS
tar -xzf ifelse-14gb-v2.0.0-macos-arm64.tar.gz
cd ifelse-14gb-v2.0.0-macos-arm64
./ifelse-14gb
```

Use `SOURCE_SHA256SUMS` when verifying the source parts. Keep the launcher and all `libifelse14_shard_*.dylib` files together.
