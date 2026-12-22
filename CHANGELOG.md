# Changelog

## Repository updates since v2.0.0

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
