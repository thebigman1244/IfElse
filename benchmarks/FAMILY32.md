# Three-generation benchmark protocol

This historical comparison covers Foundation through Expert. See the [four-model protocol](../benchmarks70/README.md) for Frontier.

[Leaderboard](README.md) · [Runner](../tools/benchmark_family_all.sh) · [Release measurements](family_results_all.txt) · [Repeat run](family_repeat_v3.txt)

## Reproduce the comparison

For an installed release, use the [32-case evaluator](evaluation/README.md) and [session timing test](evaluation/LOCALITY.md). They need only the launchers and their catalogs. The 15 release checks and in-process loops below use the local build layout.

With all three full builds, generated trees, timing records and test executables present, run from the repository root. Choose a new output directory.

```sh
tools/benchmark_family_all.sh ../ifelse-results
```

This command runs the existing binaries. It writes one accuracy file and one performance file per generation plus a combined report. Omitting the argument retains the original packaging workflow and **replaces tracked logs** in `benchmarks/`.

If preparing a fresh comparison, follow the [Foundation](../docs/BUILD.md), [Reasoning](../docs/BUILD14.md) and [Expert](../docs/BUILD32.md) guides first. In a disposable full build tree with all object files still present, create the harnesses with the following scripts.

```sh
tools/build_family_3gb.sh
tools/build_full_selftest.sh
tools/build14_bench.sh
tools/build14_startup.sh
tools/build14_selftest.sh
tools/build32_bench.sh
tools/build32_startup.sh
tools/build32_selftest.sh
```

## Scoring

Each check looks for a case-sensitive substring in the command output, including standard error. A match wins one point even if the process exits unsuccessfully. The five reasoning prompts and two programming prompts also receive subtotals.

| Cases | Required output |
|---|---|
| Two calculations | `14` and `24` on the precedence and parentheses examples |
| Two facts | Fixed replies naming Paris and Rome |
| Greeting, direct dispatch, stats | `Hello`, the module 0 result prefix at input 42 and `neural_network=no` |
| Three rates | 150 miles distance first, 164.5 miles time first, 150 miles with number words |
| Two premises | Mira is a mammal, Lin is a vop |
| Two programming prompts | A factorial signature and the phrase `pointer validity` |
| One session | Recall Ada followed by the pet value Milo in the same process |

The [runner](../tools/benchmark_family_all.sh) flags a miss as unsupported when it sees `No hardcoded`, `Unknown command`, `usage:` or a nonzero exit. The session check uses exit status alone to classify misses. A fallback chat response can count as a failure even when the option is missing. For explicit command support and the actual replies use [Protocol 1](evaluation/results-v3.json).

## Measurement boundaries

The [startup harness](family_startup.cpp) measures process creation through exit for 20 version queries and three module 0 queries. The OS can cache files between runs. The [throughput harness](family_bench.cpp) checks module 0 twice, warms up with one greeting, times 100 greetings and then calls module 0 at inputs 0 through 499. The first timed direct call switches from shard 06 on Reasoning and shard 12 on Expert to shard 00. Foundation keeps one library open.

The throughput process reports its own peak resident memory. A separate process visits every module twice at input 42. Compare its checksum with the release logs for [Foundation](full_test_results.txt), [Reasoning](../benchmarks14/full_test_results.txt) and [Expert](../benchmarks32/full_test_results.txt).

The runner imports Foundation’s [original build timing](3gb_compilation.txt) and the other two local build records. These fields describe earlier compilation work. Repeating a measurement does not compile a model. Keep the [original ten-case series](FAMILY.md) separate when comparing results.
