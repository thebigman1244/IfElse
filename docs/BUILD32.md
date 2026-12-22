# Building IfElse-32GB

The reference build is macOS ARM64 with 16 GB RAM. The build is local and does not call an inference API.

## Generate and compile

From the repository root:

```sh
make -f Makefile32 generate32
make -f Makefile32 full
```

Generation targets 32,000,000,000 bytes with seed `32000000000`, 8,192 rules per module, eight branches, and 16 shards. The completed local generation contains 6,352 modules and 32,002,640,048 bytes of module source.

The builder defaults to two compiler jobs and 32-object link batches. Completed objects are reused after interruption. `IFELSE_BUILD_JOBS`, `IFELSE_CATALOG_BATCH_SIZE`, `IFELSE32_MIN_FREE_KB`, and `IFELSE32_MIN_FREE_RAM_PERCENT` control concurrency and resource guards. The watchdog and per-object checks stop parallel work when disk or memory becomes critically constrained. Run `tools/build32_status.sh` for metadata-only object, library, disk, and memory status.

For a lower-memory build:

```sh
IFELSE_BUILD_JOBS=1 IFELSE_CATALOG_BATCH_SIZE=8 make -f Makefile32 full
```

## Verify

```sh
make -f Makefile32 test
make -f Makefile32 verify
make -f Makefile32 manifest32
make -f Makefile32 test-full
make -f Makefile32 bench-full
tools/benchmark_family_all.sh
```

The source audit streams module contents to count bytes and rule bodies and checks for duplicate rule bodies and comment/blank padding. It does not load the catalog into an AI context.

## Package

```sh
make -f Makefile32 package
```

The packager writes a new `dist32` directory, splits binary and source archives into parts no larger than 512 MiB, and writes part and reconstructed-archive checksums. It refuses to overwrite an existing output directory.

See [release verification](RELEASE32.md) and the [API ledger](../benchmarks32/api_ledger.txt).
