![IfElse · Large Conditional Models](docs/assets/banner.svg)

[Installation](docs/INSTALL.md) · [Releases](https://github.com/thebigman1244/IfElse/releases) · [Architecture](ARCHITECTURE.md) · [Benchmarks](benchmarks/README.md) · [Scaling laws](docs/SCALING.md)

**IfElse** is a family of four open-source Large Conditional Models (LCMs). Each runs offline on a CPU. Handwritten rules supply the words. Generated C++ turns the prompt into a 64-bit integer.

In **IfElse-70GB Frontier**, the integer gets a vote. When the [router](ARCHITECTURE.md#frontier-routing) finds no matching keyword or two handlers tie for first place, the catalog decides which handler gets the first attempt.

## Choose a model

| Model | Edition | Release |
|:--|:--|:--|
| **[IfElse-70GB](MODEL_CARD_70GB.md)** | **Frontier** | [v4.0.0 · Compact or local build](https://github.com/thebigman1244/IfElse/releases/tag/v4.0.0) |
| [IfElse-32GB](MODEL_CARD_32GB.md) | Expert | [v3.0.0 · 14.40 GB](https://github.com/thebigman1244/IfElse/releases/tag/v3.0.0) |
| [IfElse-14GB](MODEL_CARD_14GB.md) | Reasoning | [v2.0.0 · 6.30 GB](https://github.com/thebigman1244/IfElse/releases/tag/v2.0.0) |
| [IfElse-3GB](MODEL_CARD.md) | Foundation | [v1.0.0 · 1.35 GB](https://github.com/thebigman1244/IfElse/releases/tag/v1.0.0) |

Start with **Frontier compact** for [word problems, conversions, programming help and session memory](README_70GB.md). Choose **[Expert](README_32GB.md)** for the largest prebuilt catalog, **[Reasoning](README_14GB.md)** to study the first sharded loader or **Foundation** for a calculator and fixed lookup tables in the smallest full installation.

The names count decimal gigabytes of generated C++ source. The four full builds contain **20,101 modules** and no trained weights.

### Install on Apple silicon

Open Terminal in a writable directory. This downloads the [installer](install.sh), installs Frontier’s 479 KB compact package and starts a session. Allow 1 GiB free.

```sh
curl -fL -o ifelse-install.sh \
  https://raw.githubusercontent.com/thebigman1244/IfElse/main/install.sh
bash ifelse-install.sh frontier-compact
./ifelse-70gb/ifelse-70gb
```

Try `/reason How far in 7 hours if a bike covers 47 miles in 2 hours?` or type `/help`. Exit with `/quit`. Compact uses the text rules without loading the catalog.

**To run a full catalog**, download the same script and choose one row below. Use a separate working directory for each Frontier build. The full Frontier installer downloads the generator and compiles 64 libraries locally. Allow several hours and install Xcode Command Line Tools first.

| Full model | Install | Start | Free disk |
|:--|:--|:--|--:|
| Frontier | `bash ifelse-install.sh frontier` | `./ifelse-70gb/ifelse-70gb` | 300 GiB |
| Expert | `bash ifelse-install.sh expert` | `./ifelse-32gb/ifelse-32gb` | 56 GiB |
| Reasoning | `bash ifelse-install.sh reasoning` | `./ifelse-14gb/ifelse-14gb` | 24 GiB |
| Foundation | `bash ifelse-install.sh foundation` | `./ifelse-3gb/ifelse-3gb` | 6 GiB |

[Offline installation](docs/INSTALL.md#manual-downloads-and-offline-installation) · [Verify Frontier](docs/RELEASE70.md) · [Build the text engines](docs/INSTALL.md#compact-build)

## Inside a reply

The full launcher prints one line. Here it wraps just before the catalog result.

```console
$ ./ifelse-70gb/ifelse-70gb hello
Hello. I am ready to branch on your behalf.
[full-catalog module=7057 result=2846940153999434128 if]
```

![The conversation handler wins with four points. A prompt hash selects module 7,057 in shard 52.](docs/assets/architecture.svg)

For `hello` the conversation rule wins outright. Module 7,057 executes 8,192 rules to produce the number. The number is even, so the launcher prints `if`. For [`recursion`](ARCHITECTURE.md#frontier-routing), the catalog also changes which text comes back.

## Evaluation

Expert and Frontier both passed the [32 public checks](benchmarks/evaluation/README.md). One of the [five additional probes](benchmarks70/README.md) separated them.

| Question sent to `--reason` | Expert | Frontier |
|:--|--:|--:|
| In 2 hours a bike covers 47 miles. How far in 7 hours? | 164.5 miles | 164.5 miles |
| How far in 7 hours if a bike covers 47 miles in 2 hours? | 13.4285714286 miles | 164.5 miles |

Frontier looks for the first time in hours after “how far”. Move the words once more to “In 7 hours, how far does a bike go if it covers 47 miles in 2 hours?” and Frontier returns **13.4285714286 miles**.

### Runtime and scale

| Full builds | Foundation | Reasoning | Expert | Frontier |
|:--|--:|--:|--:|--:|
| Generated modules | 2,382 | 2,779 | 6,352 | 8,588 |
| Rules per module | 2,048 | 8,192 | 8,192 | 8,192 |
| Compiled catalog | 3.56 GB | 16.61 GB | 37.97 GB | 72.89 GB |
| Warm `hello` replies/s | 33,242 | 10,462 | 12,757 | 6,087 |
| Peak RSS, full sweep | 3.29 GiB | 1.92 GiB | 2.19 GiB | 1.06 GiB |

Frontier had the lowest peak resident memory during the sequential sweep and the lowest throughput in the [shared run](benchmarks70/family_results_v4.txt). The benchmark times complete replies to the same greeting. It counts no tokens.

[Benchmark leaderboard](benchmarks/README.md) · [Compilation records](benchmarks70/build_history.txt) · [Conditional scaling laws](docs/SCALING.md)

## Source

Git contains the [Foundation modules](generated/cpp). The [Reasoning](docs/INSTALL.md#reasoning-source-archive) and [Expert](docs/INSTALL.md#expert-source-archive) releases include split source archives. Frontier ships a [deterministic generator](docs/BUILD70.md) and [8,588 module hashes](benchmarks70/source_manifest.txt).

[Build Foundation](docs/BUILD.md) · [Build Reasoning](docs/BUILD14.md) · [Build Expert](docs/BUILD32.md) · [Build Frontier](docs/BUILD70.md) · [Roadmap](docs/ROADMAP.md) · [Changelog](CHANGELOG.md) · [Citation](CITATION.cff) · [MIT](LICENSE)
