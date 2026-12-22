# <img src="docs/assets/logo.svg" width="30" height="30" align="absmiddle" alt="Branch symbol"> IfElse

IfElse is a family of Large Conditional Models (LCMs). The first release shipped with 3 GB of generated C++ built around `if` and `else`. The second shipped with 14 GB. Both run offline on a CPU without trained weights.

```console
$ ./ifelse-14gb/ifelse-14gb hello
Hello. You have entered a program made mostly of decisions.
[full-catalog module=2282 result=6801485149279537125 else]
```

The greeting comes from a [lookup table](src14/engine.cpp). To produce the number next to it, the runtime hashes `hello`, opens the seventh shared library and executes 8,192 rules in module 2,282. The result is odd, so the launcher prints `else`. You can [replay the calculation](ARCHITECTURE.md) without the greeting.

## Releases

[**IfElse-3GB**](MODEL_CARD.md) (Foundation) has a calculator, a fixed knowledge base and a single shared library. [Download v1.0.0](https://github.com/thebigman1244/IfElse-3GB/releases/tag/v1.0.0) (1.35 GB).

[**IfElse-14GB**](MODEL_CARD_14GB.md) (Reasoning) adds a few rules for solving word problems, six C++ snippets and memory for the current session. The catalog spans eight libraries. [Download v2.0.0](https://github.com/thebigman1244/IfElse-3GB/releases/tag/v2.0.0) (6.30 GB across 12 parts).

IfElse-32GB and IfElse-70GB are [planned](docs/ROADMAP.md). Neither has a release or benchmark results.

## Install on Apple silicon

The [installer](install.sh) downloads the selected release, verifies its SHA-256 and tests the installed libraries. Run it from the directory where you want to keep the model. Allow 6 GiB free for Foundation or 24 GiB for Reasoning.

```sh
curl -fL -o ifelse-install.sh \
  https://raw.githubusercontent.com/thebigman1244/IfElse-3GB/main/install.sh
bash ifelse-install.sh 3gb
./ifelse-3gb/ifelse-3gb
```

For Reasoning, use the same script.

```sh
bash ifelse-install.sh 14gb
./ifelse-14gb/ifelse-14gb
```

Type `/help` for commands and `/quit` to exit. The [installation guide](docs/INSTALL.md) covers offline installs and a [compact build](docs/INSTALL.md#compact-build) that skips the entire generated catalog.

## What changed at 14 GB?

```console
$ ./ifelse-14gb/ifelse-14gb --reason 'Tom is a cat'
Step 1: the hardcoded premise says all cats are mammals.
Step 2: Tom is a cat. Therefore, Tom is a mammal.
$ ./ifelse-14gb/ifelse-14gb --reason 'Mira is a cat'
No hardcoded reasoning rule matched that problem.
```

Tom is in the [source](src14/engine.cpp). Mira isn't. The [distance rule](README_14GB.md) handles new numbers, provided they arrive in the expected order.

The [family benchmark](benchmarks/README.md) runs the same ten commands and sessions on both full builds. Both passed the six core checks. Reasoning also passed the two reasoning examples, factorial lookup and name recall. The suite looks for specific strings in the output. Its syllogism test uses Tom.

| [Recorded run](benchmarks/family_results.txt) | Foundation | Reasoning |
|:--|--:|--:|
| Command checks passed | 6/10 | 10/10 |
| Generated C++ modules | 2,382 | 2,779 |
| Rules per module | 2,048 | 8,192 |
| Compiled libraries | 3.56 GB | 16.61 GB |
| Mean launch and exit | 1.29 ms | 1.51 ms |
| Warm `hello` replies/s | 32,846.6 | 9,382.26 |
| Calls/s to module 0 | 54,460.5 | 12,047.7 |
| Peak RSS, full catalog test | 3.29 GiB | 1.92 GiB |

The larger build used less memory in the full sweep. It closes each shard before opening the next. In the short benchmark, where almost all the code goes untouched, the smaller build used less memory. The [scaling notes](docs/SCALING.md) cover both measurements and the cost of compiling each release.

## Building from source

A regular clone includes [3,000,460,098 bytes of Foundation modules](generated/cpp). Follow the [Foundation build instructions](docs/BUILD.md) to compile them. The [Reasoning build](docs/BUILD14.md) uses a separate 14,001,155,021-byte catalog that ships in the v2.0.0 source parts. GitHub's automatic source archives omit it.

[MIT license](LICENSE) · [Citation](CITATION.cff) · [Changelog](CHANGELOG.md)
