![IfElse · Large Conditional Models](docs/assets/banner.svg)

[Installation](docs/INSTALL.md) · [Releases](https://github.com/thebigman1244/IfElse/releases) · [Architecture](ARCHITECTURE.md) · [Benchmarks](benchmarks/README.md) · [Scaling laws](docs/SCALING.md)

**IfElse** is a family of open-source Large Conditional Models (LCMs). Both releases run offline on a CPU. Handwritten rules select the reply. A separate catalog of generated C++ computes the integer printed beside it.

The two releases contain **5,161 compiled modules** between them and no trained weights. The sizes in their names count decimal gigabytes of generated source.

## Choose a model

| Model | Edition | Download |
|:--|:--|:--|
| [IfElse-3GB](MODEL_CARD.md) | Foundation | [v1.0.0 · 1.35 GB](https://github.com/thebigman1244/IfElse/releases/tag/v1.0.0) |
| [IfElse-14GB](MODEL_CARD_14GB.md) | Reasoning | [v2.0.0 · 6.30 GB](https://github.com/thebigman1244/IfElse/releases/tag/v2.0.0) |
| IfElse-32GB | [Planned](docs/ROADMAP.md) | Unreleased |
| IfElse-70GB | [Planned](docs/ROADMAP.md) | Unreleased |

**Foundation** has a calculator, a fixed knowledge base and a single shared library. Choose **Reasoning** for [word problems, C++ snippets and session memory](README_14GB.md), or to experiment with eight independently loadable libraries.

### Install on Apple silicon

Open Terminal in a writable directory. Download the [installer](install.sh) once.

```sh
curl -fL -o ifelse-install.sh \
  https://raw.githubusercontent.com/thebigman1244/IfElse/main/install.sh
```

**IfElse-3GB** needs 6 GiB free during installation.

```sh
bash ifelse-install.sh foundation
./ifelse-3gb/ifelse-3gb
```

**IfElse-14GB** needs 24 GiB free. The installer handles all 12 parts.

```sh
bash ifelse-install.sh reasoning
./ifelse-14gb/ifelse-14gb
```

The installer checks the archive and runs known-answer tests before moving the model into place. Type `/help` for commands or `/quit` to exit. To try just the text engine, use the [compact build](docs/INSTALL.md#compact-build). For existing downloads, see [offline installation](docs/INSTALL.md#manual-downloads-and-offline-installation).

## Inside a reply

The launcher prints one line. Here it wraps just before the catalog result.

```console
$ ./ifelse-14gb/ifelse-14gb hello
Hello. You have entered a program made mostly of decisions.
[full-catalog module=2282 result=6801485149279537125 else]
```

![For hello, a keyword match selects a greeting while a prompt hash selects module 2,282 in shard 06. The launcher prints both results.](docs/assets/architecture.svg)

The greeting comes from a [lookup table](src14/engine.cpp). Module 2,282 runs 8,192 rules to produce the number. The number is odd, so the launcher prints `else`. [Replay the dispatch](ARCHITECTURE.md) to get the same result without the greeting.

## Evaluation

Both models answered all four stored fact prompts correctly. For the [32-case evaluation](benchmarks/evaluation/README.md), we also changed names, reordered quantities and supplied new premises. The distinction matters even when the arithmetic stays the same.

| Question sent to IfElse-14GB | Returned distance |
|:--|--:|
| A bike covers 47 miles in 2 hours. How far in 7 hours? | 164.5 miles |
| In 2 hours a bike covers 47 miles. How far in 7 hours? | 0.297872340426 miles |

The rate rule divides the first number by the second. Reasoning solved **4/4** distance-first problems and **0/4** time-first versions of the same problems. Foundation has no `--reason` command. The [full results](benchmarks/evaluation/results.json) distinguish unsupported commands from wrong answers.

### Runtime and scale

| [Shared run](benchmarks/family_results.txt) | Foundation | Reasoning |
|:--|--:|--:|
| Generated modules | 2,382 | 2,779 |
| Rules per module | 2,048 | 8,192 |
| Compiled catalog | 3.56 GB | 16.61 GB |
| Warm `hello` replies/s | 32,846.6 | 9,382.26 |
| Mean launch and exit | 1.29 ms | 1.51 ms |
| Peak RSS, full sweep | 3.29 GiB | 1.92 GiB |

Reasoning used less resident memory in the full sweep. The loader closes one shard before opening the next. In a [separate experiment](benchmarks/evaluation/LOCALITY.md), alternating between the first and last modules took 5.25 times as long as grouping the same calls on Reasoning.

[Benchmark leaderboard](benchmarks/README.md) · [Compilation records](benchmarks/FAMILY.md) · [Conditional scaling laws](docs/SCALING.md)

## Source

A full clone includes all [3,000,460,098 bytes of Foundation modules](generated/cpp). The 14,001,155,021-byte Reasoning catalog ships in [ten source parts](docs/INSTALL.md#reasoning-source-archive). GitHub's automatic source archives omit the larger catalog.

[Build Foundation](docs/BUILD.md) · [Build Reasoning](docs/BUILD14.md) · [Roadmap](docs/ROADMAP.md) · [Changelog](CHANGELOG.md) · [Citation](CITATION.cff) · [MIT](LICENSE)
