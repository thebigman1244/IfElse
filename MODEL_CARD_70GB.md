# IfElse-70GB · Frontier

**Model card** · [v4.0.0](https://github.com/thebigman1244/IfElse/releases/tag/v4.0.0) · [MIT](LICENSE) · [Installation](docs/INSTALL.md) · [Worked examples](README_70GB.md)

Frontier Edition adds a [router](src70/router.cpp) to the handwritten text engine. It scores five possible handlers. When the highest score is tied or no keyword matches, the full build uses the generated catalog to choose which handler to try first. Both builds work offline with no trained weights or runtime API calls.

## Specification

| Property | Released configuration |
|---|---|
| Platform | macOS on Apple silicon, 16 GB RAM on the reference machine |
| Runtime | C++17 CLI with a C bridge |
| Distribution | Compact launcher or deterministic source generator |
| Generated C++ | 70,002,325,252 bytes in 8,588 modules |
| Module geometry | 8,192 rules per module, eight arms per rule, 64-bit constants |
| Compiled catalog | 72,889,399,840 bytes across 64 libraries of 134 or 135 modules each |
| Reference launcher | 441,960 bytes for the full build, separate from the libraries |
| Lookup | 55 expert rows searched before 2,048 synthetic phrases and 49 base rows |
| Programming | 14 expert rows covering nine examples and five debugging topics, plus six base rows |
| Session state | Up to 128 keys and a separate last topic per process |

The [generator](tools/generate70.cpp) uses seed `70000000000`. The [manifest](benchmarks70/source_manifest.txt) lists every module digest and shard range. The [source audit](benchmarks70/source_audit.txt) counted **70,352,896 distinct rule bodies**. These are executable conditional statements. The count says nothing about how many questions the engine can answer.

## Reference checks

Use `frontier-compact` for the prebuilt text engine. Use `frontier` for a [full local build](docs/BUILD70.md). The latter checks for 300 GiB of free disk space before starting. The release archives omit both the generated module tree and the compiled catalog.

From either installed `ifelse-70gb/` directory, check the version and a stored fact.

```console
$ ./ifelse-70gb --version
IfElse-70GB 4.0.0 (local conditional parody)
$ ./ifelse-70gb --fact 'capital of Germany'
The capital of Germany is Berlin.
```

Only the full build returns these first and last module results. The compact build returns `catalog=compact-stub` on both calls.

```console
$ ./ifelse-70gb --catalog 0 42
module=0 value=42 result=16070563979273024272
$ ./ifelse-70gb --catalog 8587 42
module=8587 value=42 result=14760324720400994514
```

The [full self-test](benchmarks70/full_test_results.txt) called all 8,588 modules twice with input `42` and recorded checksum `12643193137440655741`. The loader keeps one shard handle open at a time. Peak resident memory during this sweep was about 1.06 GiB. Minimum system RAM remains unmeasured.

The [four-model run](benchmarks70/family_results_v4.txt) measured 6,086.63 warm replies/s for 100 repetitions of `hello`. Each reply contains a complete greeting and a numeric trace. This benchmark counts calls to the response method. There is no token generation step.

## Behavioral evaluation

Frontier and [Expert](MODEL_CARD_32GB.md) each passed all 32 [standard checks](benchmarks/evaluation/README.md). Frontier passed 5/5 [additional probes](benchmarks70/README.md) against Expert’s 4/5. The difference was one rate problem with the target time first. Both answered the additional Germany lookup correctly. Frontier answered 9 of 12 [targeted capital queries](benchmarks70/lookup.json), compared with 6 of 12 for Expert. The expanded tables contain overlapping entries and provide no estimate of accuracy on unknown facts.

The [worked examples](README_70GB.md) show where the new rules help and where they stop. Frontier can convert minutes to hours on request and still miss a travel problem that requires that conversion. Its premise matcher recognizes six irregular plural pairs. An unmatched topic may produce an unrelated answer.

## Limits and appropriate use

Use Frontier for experiments with deterministic routing, conditional computation and dynamic loading. A catalog result can change which stored answer appears. Its parity gives no indication of correctness. Check generated calculations independently and review stored code before using it. Session values can appear verbatim in terminal output. Linux and Windows builds remain unverified.

[Architecture](ARCHITECTURE.md) · [Build from source](docs/BUILD70.md) · [Scaling analysis](docs/SCALING.md)
