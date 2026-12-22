![IfElse · Large Conditional Models](docs/assets/banner.svg)

[Installation](docs/INSTALL.md) · [Releases](https://github.com/thebigman1244/IfElse/releases) · [Architecture](ARCHITECTURE.md) · [Benchmarks](benchmarks/README.md) · [Scaling laws](docs/SCALING.md)

**IfElse** is a family of open-source Large Conditional Models (LCMs). The first three releases and the Frontier compact build run offline on a CPU. Handwritten rules select the reply. A separate catalog of generated C++ computes the integer printed beside it.

The three releases contain **11,513 compiled modules** between them and no trained weights. The sizes in their names count decimal gigabytes of generated source.

## Choose a model

| Model | Edition | Download |
|:--|:--|:--|
| [IfElse-3GB](MODEL_CARD.md) | Foundation | [v1.0.0 · 1.35 GB](https://github.com/thebigman1244/IfElse/releases/tag/v1.0.0) |
| [IfElse-14GB](MODEL_CARD_14GB.md) | Reasoning | [v2.0.0 · 6.30 GB](https://github.com/thebigman1244/IfElse/releases/tag/v2.0.0) |
| [IfElse-32GB](MODEL_CARD_32GB.md) | Expert | [v3.0.0 · 14.40 GB](https://github.com/thebigman1244/IfElse/releases/tag/v3.0.0) |
| [IfElse-70GB](MODEL_CARD_70GB.md) | Frontier | [Local build and compact archive](docs/BUILD70.md) |

**Foundation** has a calculator, a fixed knowledge base and one shared library. **Reasoning** adds [word problems, C++ snippets and session memory](README_14GB.md). **Expert** can [use a premise you supply](README_32GB.md), read numbers written in words and recall values under keys you choose.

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

**IfElse-32GB** needs 56 GiB free. The installer handles all 27 parts.

```sh
bash ifelse-install.sh expert
./ifelse-32gb/ifelse-32gb
```

**IfElse-70GB** offers a compact text-only install and a complete local source build. The complete build needs approximately 300 GiB free and several hours.

```sh
bash ifelse-install.sh frontier-compact
# or, for all 8,588 modules and 64 shards:
bash ifelse-install.sh frontier
```

The installer checks the archive and runs known-answer tests before moving the model into place. Type `/help` for commands or `/quit` to exit. To try just the text engine, use the [compact build](docs/INSTALL.md#compact-build). For existing downloads, see [offline installation](docs/INSTALL.md#manual-downloads-and-offline-installation).

## Inside a reply

The launcher prints one line. Here it wraps just before the catalog result.

```console
$ ./ifelse-32gb/ifelse-32gb hello
Hello. I am ready to branch on your behalf.
[full-catalog module=5061 result=6129220419403068229 else]
```

![For hello, a greeting rule selects the text while a prompt hash selects module 5,061 in shard 12. The launcher prints both results.](docs/assets/architecture.svg)

The greeting comes from a [text rule](src32/expert.cpp). Module 5,061 runs 8,192 rules to produce the number. The number is odd, so the launcher prints `else`. [Replay the dispatch](ARCHITECTURE.md) to get the same result without the greeting.

## Evaluation

All three models answered the four stored fact prompts correctly. The [32-case evaluation](benchmarks/evaluation/README.md) also tests what happens when the same quantities arrive in a different order.

| Question sent to `--reason` | Reasoning | Expert |
|:--|--:|--:|
| A bike covers 47 miles in 2 hours. How far in 7 hours? | 164.5 miles | 164.5 miles |
| In 2 hours a bike covers 47 miles. How far in 7 hours? | 0.297872340426 miles | 164.5 miles |

Expert solved **4/4** time-first cases, up from **0/4**. It checks whether the first number is in hours. Put the question first instead (“How far in 7 hours if a bike covers 47 miles in 2 hours?”) and Expert returns **13.4285714286 miles**. That extra probe falls outside the [scored set](benchmarks/evaluation/results-v3.json). Foundation has no `--reason` command.

### Runtime and scale

| [Shared run](benchmarks/family_results_all.txt) | Foundation | Reasoning | Expert |
|:--|--:|--:|--:|
| Generated modules | 2,382 | 2,779 | 6,352 |
| Rules per module | 2,048 | 8,192 | 8,192 |
| Compiled catalog | 3.56 GB | 16.61 GB | 37.97 GB |
| Warm `hello` replies/s | 32,153 | 6,859.97 | 11,741.2 |
| Mean launch and exit | 1.34 ms | 2.25 ms | 2.04 ms |
| Peak RSS, full sweep | 3.29 GiB | 1.92 GiB | 2.19 GiB |

Expert answered repeated greetings faster than Reasoning in this run. Starting a fresh process and calling module 0 took longer, **7.80 ms** against **3.79 ms**. In a [separate experiment](benchmarks/evaluation/LOCALITY.md), alternating between Expert’s first and last modules took 4.76 times as long as grouping the same calls.

[Benchmark leaderboard](benchmarks/README.md) · [Compilation records](benchmarks/FAMILY32.md) · [Conditional scaling laws](docs/SCALING.md)

## Source

A full clone includes the [Foundation modules](generated/cpp). The larger catalogs ship separately in [ten Reasoning source parts](docs/INSTALL.md#reasoning-source-archive) and [35 Expert source parts](docs/INSTALL.md#expert-source-archive). GitHub’s automatic source archives omit both larger catalogs.

[Build Foundation](docs/BUILD.md) · [Build Reasoning](docs/BUILD14.md) · [Build Expert](docs/BUILD32.md) · [Roadmap](docs/ROADMAP.md) · [Changelog](CHANGELOG.md) · [Citation](CITATION.cff) · [MIT](LICENSE)
