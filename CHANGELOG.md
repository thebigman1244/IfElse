# Changelog

## Since v4.0.0

- Pinned both Frontier archives in the installer, added module verification and kept interrupted builds available for recovery.
- Corrected the [manifest](benchmarks70/source_manifest.txt) generator name and shard count without changing any module hashes. The [release guide](docs/RELEASE70.md) explains the two historical fields.
- Repeated the four-model checks and added [capital lookups](benchmarks70/lookup.json) and [80 measured sessions](benchmarks/evaluation/locality-v4.json).

## [v4.0.0 · IfElse-70GB](RELEASE_NOTES_v4.0.0.md) · 2026-12-22

- Added the IfElse-70GB Frontier generator, 64-shard lazy catalog, keyword/catalog router, expanded fact and programming tables, target-aware rate reasoning, unit conversion, irregular-plural syllogisms and context clearing. The [release](benchmarks70/README.md) includes a compact launcher and deterministic source generator.

## Between v3.0.0 and v4.0.0

- Repeated the [32-case evaluation](benchmarks/evaluation/README.md), [command order test](benchmarks/evaluation/LOCALITY.md) and [release comparison](benchmarks/FAMILY32.md) on the three full launchers. The benchmark runner now accepts a separate output directory.
- Updated the model cards, diagrams and [scaling analysis](docs/SCALING.md). Offline installation now checks only the additional space needed to extract the model.

## [v3.0.0 · IfElse-32GB](RELEASE_NOTES_v3.0.0.md) · 2026-12-22

Expert added 6,352 modules in 16 shards, time-first word problems, single-premise rules, more fact lookups, debugging prompts and keyed session recall. The release ships 27 macOS parts and 35 source parts. The installer accepts `expert`, `32gb` and `IfElse-32GB`.

## Between v2.0.0 and v3.0.0

- Renamed the repository to IfElse. The model names, release archives and tags are unchanged.
- Added [32 behavioral cases](benchmarks/evaluation/README.md), [ten rounds of command order measurements](benchmarks/evaluation/LOCALITY.md) and machine-readable results.
- Added `foundation`, `reasoning` and `--list` to the installer. Both numeric selectors still work.
- Added a [verified macOS installer](install.sh) for both published binaries and a [sparse checkout](docs/INSTALL.md#compact-build) for compact builds.
- Changed both packagers to refuse an existing output directory so reruns preserve earlier builds.
- Published a shared [leaderboard](benchmarks/README.md), [scaling analysis](docs/SCALING.md), [dispatch walkthrough](ARCHITECTURE.md) and [roadmap](docs/ROADMAP.md).
- Aligned the model cards, release pages and build guides with archived measurements. Original release binaries, source parts and tags remain unchanged.

## [v2.0.0 · IfElse-14GB](RELEASE_NOTES_v2.0.0.md) · 2026-12-22

Reasoning added eight independently loadable shards, a 2,779-module catalog, rule-based explanations, C++ snippets and in-process memory. The generation introduced shard-aware builds, a source audit, split archives and a shared comparison with Foundation.

## [v1.0.0 · IfElse-3GB](RELEASE_NOTES_v1.0.0.md) · 2026-12-21

Foundation introduced the calculator, keyword lookup, conditional conversation and direct dispatch into 2,382 committed C++ modules. It shipped a resumable build, full-catalog self-test and macOS ARM64 launcher with one shared library.
