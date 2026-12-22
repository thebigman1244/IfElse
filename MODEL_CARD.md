# IfElse-3GB · Foundation

**Model card** · [v1.0.0](https://github.com/thebigman1244/IfElse/releases/tag/v1.0.0) · [MIT](LICENSE) · [Installation](docs/INSTALL.md)

Foundation is the reference implementation of a Large Conditional Model. One shared library exposes the entire catalog through a single dispatcher. Use it to trace a prompt into compiled code, reproduce a module result or compare a monolithic build with [Reasoning](MODEL_CARD_14GB.md).

## Specification

| Property | Released configuration |
|---|---|
| Platform | macOS on Apple silicon |
| Runtime | Offline C++17 CLI with a C bridge |
| Generated C++ | 3,000,460,098 bytes in [2,382 modules](generated/cpp) |
| Module geometry | 2,048 rules per module, eight arms per rule |
| Compiled catalog | 3,559,799,376 bytes in `libifelse_catalog.dylib` |
| Launcher | `ifelse-3gb` |
| Lookup | 40 curated entries and 2,048 synthetic entries |
| Session state | Independent prompts |

The [engine](src/engine.cpp) evaluates arithmetic and selects fixed replies. The [generator](tools/generate.cpp) supplies the integer functions behind `--catalog`. The numeric result appears alongside ordinary text replies and has no influence on their wording. There are no trained parameters, training corpus or runtime API calls.

## Reference checks

From the extracted directory, call the first and last modules directly.

```console
$ ./ifelse-3gb --catalog 0 42
module=0 value=42 result=17780631814432537083
$ ./ifelse-3gb --catalog 2381 42
module=2381 value=42 result=9063905139166817947
```

The [full test](benchmarks/full_test_results.txt) recorded checksum `4395663707413328957` across all 2,382 modules. The [three-model run](benchmarks/family_results_all.txt) measured 32,153 warm replies/s for repeated `hello` and approximately 3.29 GiB peak resident memory during the separate all-module test.

Foundation passed **6 of 15** [current release checks](benchmarks/FAMILY32.md) and **6 of 10** original [family checks](benchmarks/FAMILY.md). The four original misses exercise snippet retrieval, two reasoning prompts and name recall, all outside the Foundation command set. The score measures coverage of those specific requests.

## Behavioral evaluation

In the [32-case run](benchmarks/evaluation/README.md), Foundation matched four stored answers, evaluated six arithmetic expressions and returned all three expected parser errors. It passed none of the four memory sessions. The evaluator marks 15 cases unsupported because the launcher lacks `--reason`.

For 128 interactive catalog commands, [median session time](benchmarks/evaluation/LOCALITY.md) was 4.95 ms with requests grouped by endpoint and 5.19 ms when alternating between modules 0 and 2,381.

## Limits and appropriate use

Use Foundation for control-flow experiments, build studies and small calculator tasks. Substring matching can return unrelated answers. The [synthetic entries](src/knowledge_catalog.cpp) exercise lookup behavior and have no factual authority. Floating-point results can round. Verify answers independently before relying on them.

Keep the library beside the launcher. A compact source build retains the text engine but reports zero catalog modules. Linux and Windows builds remain unverified.

[Architecture](ARCHITECTURE.md) · [Build from source](docs/BUILD.md) · [Scaling analysis](docs/SCALING.md)
