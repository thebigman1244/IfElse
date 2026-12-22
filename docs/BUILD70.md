# Building IfElse-70GB

[Frontier model card](../MODEL_CARD_70GB.md) · [Installer](../install.sh) · [Four-generation benchmarks](../benchmarks70/README.md)

Frontier is a separate C++17 generation with a deterministic local generator. It does not use neural networks, trained weights, Python at runtime, or a runtime API. The generated catalog is split across 64 independently loadable libraries; the loader keeps one shard open at a time.

## Source configuration

The reference generation uses seed `70000000000`, 8,192 rules per module, eight arms per rule, one state operation per arm, and 64-bit constants. The completed source write contains 8,588 modules and 70,002,325,252 bytes of module source. The generator writes loose C++ files; it does not put the 70 GB catalog in Git.

Generate and compile from the repository root:

```sh
make -f Makefile70 build70/generate
tools/generate70.sh
IFELSE_BUILD_JOBS=4 IFELSE_CATALOG_BATCH_SIZE=32 make -f Makefile70 full
```

`tools/generate70.sh` and `tools/build70.sh` check free disk and memory. They write persistent logs under `build70/`, stop at the resource floor, and leave completed objects for a later invocation. The default free-disk floor is 20 GiB; override it with `IFELSE70_MIN_FREE_KB` only after checking the host. The compiler defaults to two jobs and can be raised to four on the reference 16 GB Mac.

The pre-build estimate was 280 GB of additional peak storage plus a 20 GiB reserve. The actual peak is recorded in `build70/last_build_results.txt` and the build logs after compilation.

## Verify

```sh
make -f Makefile70 test
make -f Makefile70 test-full
make -f Makefile70 verify
```

A full self-test calls every module twice and checks chat/catalog integration. It does not imply general reasoning ability. The fixed behavioral probes and performance measurements are in `benchmarks70/`.

## Distribution

GitHub source archives do not include the large generated catalog. If the complete binary distribution exceeds practical release-asset limits, the release should ship this deterministic generator, the compact launcher, checksums, and explicit reconstruction instructions instead of claiming a downloadable 70 GB source archive.
