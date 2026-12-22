# Building IfElse-32GB

[Install a prebuilt copy](INSTALL.md) · [Compact build](INSTALL.md#compact-build) · [Expert model card](../MODEL_CARD_32GB.md)

The reference machine was an Apple silicon Mac with 16 GB RAM. Use a C++17 compiler, a C compiler, a linker and make. To try the text rules alone, choose the compact build. The full build compiles 6,352 translation units for the catalog.

## Choose the source

- **Existing catalog.** If `generated32/cpp/shards.h` and the modules are present, skip generation. The [full source archive](INSTALL.md#expert-source-archive) includes them.
- **Git checkout without the catalog.** Only for a fresh tree, run `make -f Makefile32 generate32`. The [configuration](../Makefile32) uses seed 32,000,000,000, 8,192 rules per module and eight arms per rule. The published modules occupy 32,002,640,048 bytes.

## Compile

The [builder](../tools/build32.sh) checks for **100 GiB free** after generation and continues to check as objects and libraries accumulate. Leave room above that reserve for intermediates and 37.97 GB of libraries. Its default free-memory threshold is 5% where the host reports it. These are build guards. The [installer](INSTALL.md) uses separate limits.

```sh
make -f Makefile32 full
./build32/ifelse-32gb --catalog 6351 42
```

Expect `module=6351 value=42 result=4027025897891310203`. Keep all sixteen libraries in `build32/shards` or next to the launcher. For another layout set `IFELSE_CATALOG_PATH` to their directory.

The builder defaults to two jobs and 32-object batches. Check progress with `tools/build32_status.sh`. Resume interrupted work with the same make target. Completed objects are reusable while present. A directory of finished libraries alone can run the model without retaining those objects.

For less parallel work, use `IFELSE_BUILD_JOBS=1 IFELSE_CATALOG_BATCH_SIZE=8 make -f Makefile32 full`. The guard settings are `IFELSE32_MIN_FREE_KB` and `IFELSE32_MIN_FREE_RAM_PERCENT`.

## Verify and package

With existing test executables run `tests32/run_full_tests.sh` directly. This preserves archived logs. The [family protocol](../benchmarks/FAMILY32.md) explains how to save a comparison in a separate directory.

For a development build, the following targets run tests, audit source, write a manifest and collect timings. Use a disposable working copy. Several targets replace tracked logs or invoke the full build.

```sh
make -f Makefile32 test
make -f Makefile32 verify
make -f Makefile32 manifest32
make -f Makefile32 test-full
make -f Makefile32 bench-full
```

To reproduce the packaging layout, use `make -f Makefile32 package` with **all three** generated trees available and a fresh `dist32` path. The [packager](../tools/package32_release.sh) retains reconstructed archives in `.work` alongside split copies. Allow space for both. Check local builds against their own lists. See [release verification](RELEASE32.md).
