# IfElse-14GB · Reasoning

**Model card** · [v2.0.0](https://github.com/thebigman1244/IfElse/releases/tag/v2.0.0) · [MIT](LICENSE) · [Installation](docs/INSTALL.md) · [Worked examples](README_14GB.md)

Reasoning adds a handful of explicit problem-solving rules, C++ snippet retrieval and session memory. Its second architectural change is independent of those capabilities. The loader divides the compiled catalog across eight libraries so it can switch between them during execution.

## Specification

| Property | Released configuration |
|---|---|
| Platform | macOS on Apple silicon |
| Runtime | Offline C++17 CLI with a C bridge |
| Generated C++ | 14,001,155,021 bytes in 2,779 modules |
| Module geometry | 8,192 rules per module, eight arms per rule |
| Compiled catalog | 16,611,473,584 bytes across eight shard libraries |
| Launcher | `ifelse-14gb` |
| Lookup | 49 curated entries and 2,048 synthetic entries |
| Code | Six stored C++ snippets |
| Session state | Four named value slots and a separate last topic |

The [engine](src14/engine.cpp) implements each new skill. The [generator configuration](Makefile14) uses seed 14,000,000,000. The generated catalog ships in the source parts attached to v2.0.0. Its numeric outputs have no influence on the wording of replies. There are no trained parameters, training corpus or runtime API calls.

## Reference checks

From the extracted directory, exercise the first and last shards.

```console
$ ./ifelse-14gb --catalog 0 42
module=0 value=42 result=9352074353943845371
$ ./ifelse-14gb --catalog 2778 42
module=2778 value=42 result=8095032558978075291
```

The [source audit](benchmarks14/source_audit.txt) found 22,765,568 unique rule bodies. The [full test](benchmarks14/full_test_results.txt) recorded checksum `14422299745491494156` across all 2,779 modules. The [three-model run](benchmarks/family_results_all.txt) measured 6,859.97 warm replies/s for repeated `hello` and approximately 1.92 GiB peak resident memory during the separate all-module test.

Reasoning passed **8 of 15** [current release checks](benchmarks/FAMILY32.md) and **10 of 10** original [family checks](benchmarks/FAMILY.md). The four additional original passes over [Foundation](MODEL_CARD.md) correspond to two reasoning examples, a factorial snippet and one name-recall exchange. The suite contains no held-out test of generalization.

## Behavioral evaluation

In the [32-case run](benchmarks/evaluation/README.md), Reasoning matched the four stored facts, six arithmetic results and three parser errors. It passed all four memory sessions. It solved four of four rate problems with distance first and zero of four with time first. It repeated the stored conclusion about Tom for three different subjects and failed all three new relations.

In the [command order test](benchmarks/evaluation/LOCALITY.md), alternating requests between modules 0 and 2,778 caused 127 shard switches. The median 128-command session took 78.91 ms, compared with 15.16 ms for grouped requests.

## Limits and appropriate use

Use Reasoning to study dynamic loading, explicit routing and finite conversational state. The rate rule assumes miles and hours in a fixed order. Other explanations and snippets come from static tables. The program neither compiles nor tests the snippets it returns. Substring matches can be unrelated to the question. Arithmetic uses floating point.

Remembered values last for one process and can appear verbatim in terminal output. Use sample data. Keep all eight libraries together and verify checksums before use. Linux and Windows builds remain unverified.

[Architecture](ARCHITECTURE.md) · [Build from source](docs/BUILD14.md) · [Scaling analysis](docs/SCALING.md)
