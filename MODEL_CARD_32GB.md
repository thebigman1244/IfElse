# IfElse-32GB · Expert

**Model card** · [v3.0.0](https://github.com/thebigman1244/IfElse/releases/tag/v3.0.0) · [MIT](LICENSE) · [Installation](docs/INSTALL.md) · [Worked examples](README_32GB.md)

Expert Edition adds rules for reading time before distance, matching a named subject to a supplied premise and recalling arbitrary keys within a session. The [handwritten rules](src32/expert.cpp) also run in the compact build. The 32 GB of generated C++ computes the integer alongside a full reply.

## Specification

| Property | Released configuration |
|---|---|
| Platform | macOS on Apple silicon |
| Runtime | Offline C++17 CLI with a C bridge |
| Generated C++ | 32,002,640,048 bytes in 6,352 modules |
| Module geometry | 8,192 rules per module, eight arms per rule |
| Compiled catalog | 37,969,005,664 bytes across 16 libraries of 397 modules each |
| Launcher | `ifelse-32gb`, 404,776 bytes |
| Installer | `expert`, 56 GiB free during installation |
| Lookup | 24 expert entries searched before 2,048 synthetic phrases and 49 base entries |
| Code | Six stored C++ examples, additional search phrases and three debugging topics |
| Session state | Up to 128 keys and a separate last topic per process |

The [manifest](benchmarks32/source_manifest.txt) records generator seed 32,000,000,000 and a hash for each module. The [source audit](benchmarks32/source_audit.txt) found 52,035,584 distinct rule bodies. Those counts describe the dispatch workload. The model has no trained weights, training corpus or runtime API calls.

## Reference checks

From the installed directory, exercise the first and last shards.

```console
$ ./ifelse-32gb --catalog 0 42
module=0 value=42 result=15277269984667974139
$ ./ifelse-32gb --catalog 6351 42
module=6351 value=42 result=4027025897891310203
```

The [full self-test](benchmarks32/full_test_results.txt) called every module twice with input `42` and recorded checksum `16421345474301398368`. Its peak resident memory was about 2.19 GiB. The loader keeps one shard handle open at a time. The self-test peak describes that traversal and cannot establish a minimum RAM requirement.

The [three-model run](benchmarks/family_results_all.txt) measured 11,741.2 warm replies/s over 100 repetitions of `hello`. Repeated greetings exercise one route through the engine. See [measurement notes](benchmarks32/README.md) for startup, throughput and build timing.

## Behavioral evaluation

Expert passed all 32 [paired evaluation cases](benchmarks/evaluation/README.md). Compared with [Reasoning](MODEL_CARD_14GB.md), it gained four time-first calculations, three changed subjects and three supplied relations. Both editions passed the same four lookup checks and four memory sessions. The [15-case suite](benchmarks32/README.md) also checks the capital of Italy, a debugging prompt and recall of a user-defined key.

The [engine](src32/engine.cpp) reports `knowledge_entries=2097` and `code_snippets=6` in `--stats`. Those totals cover the base tables. The expert layer has 24 fact rows, including nine capital queries and several topics already present in the base table. Counting rows would double-count some subjects.

## Limits and appropriate use

Use Expert to study rule ordering, short calculations and dynamic library loading. The travel rule assumes hours, the premise matcher handles a single relation and word matching can produce unrelated answers. The [walkthrough](README_32GB.md) includes failures for minutes, irregular plurals and an unlisted capital. The public regression cases provide no estimate of general intelligence.

Stored code and diagnostics undergo no execution or testing at query time. Remembered values can appear verbatim in terminal output. Use sample data. Keep all 16 libraries together and verify the archive before use. Linux and Windows builds remain unverified.

[Architecture](ARCHITECTURE.md) · [Build from source](docs/BUILD32.md) · [Scaling analysis](docs/SCALING.md)
