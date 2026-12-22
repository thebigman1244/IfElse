# Benchmark leaderboard

[Behavioral protocol](evaluation/README.md) · [Raw answers](evaluation/results-v3.json) · [Session timings](evaluation/locality-v3.json) · [Shared run](family_results_all.txt)

## What each engine can do

We sent the same [32 cases](evaluation/README.md) to each full launcher. The rows separate retrieval, calculation, session state and the ability to apply a rule after a change in wording.

| Task | Foundation | Reasoning | Expert |
|:--|--:|--:|--:|
| Fixed fact lookup | 4/4 | 4/4 | 4/4 |
| Arithmetic | 6/6 | 6/6 | 6/6 |
| Invalid expression diagnostics | 3/3 | 3/3 | 3/3 |
| Session memory | 0/4 | 4/4 | 4/4 |
| Rate problems, distance first | Unsupported | 4/4 | 4/4 |
| Same problems, time first | Unsupported | 0/4 | 4/4 |
| Stored conclusion | Unsupported | 1/1 | 1/1 |
| Changed subject | Unsupported | 0/3 | 3/3 |
| Invented relations | Unsupported | 0/3 | 3/3 |

Foundation lacks `--reason`. Reasoning repeats a conclusion about Tom when given three other names. Expert extracts the subject from the premise and handles all three. The cases were public before Expert shipped. Passing them measures coverage of these particular requests.

## Release checks

The [15-case suite](FAMILY32.md) adds checks for Italy’s capital, number words, debugging advice and recall of a second key. Its scoring rules differ from the 32-case evaluation. Several prompts overlap.

| Release | Passed | Reasoning | Code | Recall | Failed | Flagged unsupported |
|:--|--:|--:|--:|--:|--:|--:|
| [Expert](family_accuracy_32gb_all.txt) | **15/15** | 5/5 | 2/2 | 1/1 | 0 | 0 |
| [Reasoning](family_accuracy_14gb_all.txt) | **8/15** | 1/5 | 1/2 | 0/1 | 4 | 3 |
| [Foundation](family_accuracy_3gb_all.txt) | **6/15** | 0/5 | 0/2 | 0/1 | 9 | 0 |

The runner looks for substrings. Foundation treats unknown flags as chat, so several missing commands count as failures. Reasoning can recall a name but misses the second key. A stored factorial signature earns credit without running the code.

## Execution

![Foundation has the highest warm throughput. Reasoning has the lowest peak resident memory in the full sweep. Expert falls between them on both measurements.](../docs/assets/runtime.svg)

| Workload | [Foundation](family_perf_3gb_all.txt) | [Reasoning](family_perf_14gb_all.txt) | [Expert](family_perf_32gb_all.txt) |
|:--|--:|--:|--:|
| Launch and exit · 20 runs, mean | 1,338.09 µs | 2,254.05 µs | 2,043.30 µs |
| Launch, call module 0 and exit · 3 runs, mean | 1,725.06 µs | 3,786.75 µs | 7,797.28 µs |
| Warm `hello` · 100 responses | 32,153/s | 6,859.97/s | 11,741.2/s |
| Direct module 0 · 500 calls | 54,185.4/s | 9,976.62/s | 12,679.7/s |
| Peak RSS · timed loops and setup | 4,752 KiB | 7,696 KiB | 7,536 KiB |
| Peak RSS · all-module self-test | ≈3.29 GiB | ≈1.92 GiB | ≈2.19 GiB |
| Modules checked twice at input 42 | 2,382 | 2,779 | 6,352 |

In this run Expert completed 71% more warm greetings per second than Reasoning. The three first-call samples for Expert ranged from 2.53 to 18.29 ms. On a [repeat run](family_repeat_v3.txt) the greeting advantage narrowed to 19% and the direct-call ranking reversed. These short runs cannot establish a stable speed advantage. Each self-test visits every module in order in a separate process. Its peak resident set size (RSS) depends on the access pattern.

## Access order

| Median session, 128 calls | Foundation | Reasoning | Expert |
|:--|--:|--:|--:|
| First module, then last | 4.95 ms | 15.16 ms | 15.63 ms |
| Alternating endpoints | 5.19 ms | 78.91 ms | 74.40 ms |

The [session benchmark](evaluation/LOCALITY.md) includes process startup, input and output. Each cell reports ten trials. The throughput loops above time the engine directly.

## Compilation

| Artifact or observation | Foundation | Reasoning | Expert |
|:--|--:|--:|--:|
| Generated modules, bytes | 3,000,460,098 | 14,001,155,021 | 32,002,640,048 |
| Compiled libraries, bytes | 3,559,799,376 | 16,611,473,584 | 37,969,005,664 |
| Launcher, bytes | 328,328 | 365,528 | 404,776 |
| Observed build time | [776 s](3gb_compilation.txt) | [120 s + 3,179 s](family_perf_14gb_all.txt) | [7,470 s](family_perf_32gb_all.txt) |

Foundation compiled under concurrent load. Reasoning hit a timeout and resumed. Expert’s record covers one successful invocation. See [scaling laws](../docs/SCALING.md) for build settings and limits on comparisons.

## Earlier runs

- [Original ten-command comparison](FAMILY.md) · [Output](family_results.txt). Foundation passed 6/10 and Reasoning passed 10/10. The later suite changed the questions and recall criteria.
- [Original Foundation run](full_results.txt) · [Tests](full_test_results.txt) · [Harness](full_bench.cpp). This loop visits 500 different modules.
- [Reasoning](../benchmarks14/README.md) and [Expert](../benchmarks32/README.md) have separate release runs. Each uses the shared harness at a different time.
- [Compact run](results.txt) · [Harness](bench.cpp). This exercises the calculator, conversation and a generated smoke fixture without the full catalog.
