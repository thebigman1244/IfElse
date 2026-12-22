# Benchmark leaderboard

[Protocol 1](evaluation/README.md) · [Raw answers](../benchmarks70/evaluation_v4.json) · [Release probes and timings](../benchmarks70/family_results_v4.txt) · [Reproduction](../benchmarks70/README.md)

## What each engine can do

All four full launchers received the same 32 public cases. Expert and Frontier tied. Moving the target time to the beginning of a rate question separated them in a second test.

| Protocol 1 | Foundation | Reasoning | Expert | Frontier |
|:--|--:|--:|--:|--:|
| **Passed** | **13/32** | **22/32** | **32/32** | **32/32** |
| Failed | 4 | 10 | 0 | 0 |
| Unsupported | 15 | 0 | 0 | 0 |
| Stored facts | 4/4 | 4/4 | 4/4 | 4/4 |
| Arithmetic and diagnostics | 9/9 | 9/9 | 9/9 | 9/9 |
| Session memory | 0/4 | 4/4 | 4/4 | 4/4 |
| Distance first | Unsupported | 4/4 | 4/4 | 4/4 |
| Time first | Unsupported | 0/4 | 4/4 | 4/4 |
| Stock conclusion | Unsupported | 1/1 | 1/1 | 1/1 |
| Changed subject | Unsupported | 0/3 | 3/3 | 3/3 |
| Invented relations | Unsupported | 0/3 | 3/3 | 3/3 |

Foundation lacks `--reason`. Reasoning repeats a conclusion about Tom when given three other names. Expert and Frontier extract the supplied subject. The [case list](evaluation/README.md) shows what the evaluator accepts.

## Two additional tests

| Test | Foundation | Reasoning | Expert | Frontier |
|---|---:|---:|---:|---:|
| [Five release probes](../benchmarks70/RESULTS.md) | 1/5 | 1/5 | 4/5 | 5/5 |
| [Twelve capital lookups](../benchmarks70/lookup.json) | 2/12 | 3/12 | 6/12 | 9/12 |

The release probes check Berlin, a loop diagnostic, a premise about robins, model identity and a rate question. Only the last response improved from Expert to Frontier. The [full transcript](../benchmarks70/v4-run-verified/IfElse-70GB.probes.txt) includes the reasoning trace.

The capital test deliberately samples old, added and absent keys. Frontier returned the correct capitals for Morocco, Kenya and Ireland. For Peru, Austria and Chile, all four returned an API disclaimer because `capital` contains `api`. The [scoring rules](../benchmarks70/README.md#capital-lookups) accept Foundation’s extra sentence after naming Paris. These suites overlap. Adding the scores together would count some facts twice.

## Execution

![Foundation completed the most warm greetings per second. Frontier completed the fewest and had the smallest resident peak in the full sweep.](../docs/assets/runtime.svg)

| Workload | [Foundation](../benchmarks70/v4-run-verified/IfElse-3GB.performance.txt) | [Reasoning](../benchmarks70/v4-run-verified/IfElse-14GB.performance.txt) | [Expert](../benchmarks70/v4-run-verified/IfElse-32GB.performance.txt) | [Frontier](../benchmarks70/v4-run-verified/IfElse-70GB.performance.txt) |
|:--|--:|--:|--:|--:|
| Launch and exit · mean of 20 | 1.22 ms | 1.37 ms | 1.42 ms | 1.40 ms |
| Launch and call module 0 · mean of 3 | 1.57 ms | 2.19 ms | 2.18 ms | 2.41 ms |
| Launch and reply to `hello` · mean of 10 | 1.56 ms | 2.14 ms | 2.09 ms | 2.28 ms |
| Warm `hello` · 100 replies | 33,241.9/s | 10,461.7/s | 12,757/s | 6,086.63/s |
| Direct module 0 · 500 calls | 56,630.5/s | 13,301.2/s | 13,328.4/s | 7,099.16/s |
| Peak RSS · timed loops and setup | 4,768 KiB | 7,680 KiB | 7,536 KiB | 9,984 KiB |
| Peak RSS · separate full sweep | 3.29 GiB | 1.92 GiB | 2.19 GiB | 1.06 GiB |

Each warm operation returns a complete reply in one process. No token generation occurs. The [repeat run](../benchmarks70/family_repeat_v4.txt) gave Frontier 5,985.89 replies/s and Expert 12,507.9. Startup times varied more. Full sweeps come from [separate tests](../docs/SCALING.md#working-set) and touch every module.

## Access order

| Median session, 128 calls | Foundation | Reasoning | Expert | Frontier |
|:--|--:|--:|--:|--:|
| First module, then last | 4.87 ms | 15.61 ms | 15.89 ms | 28.07 ms |
| Alternating endpoints | 5.42 ms | 80.50 ms | 78.32 ms | 106.35 ms |

The [session benchmark](evaluation/LOCALITY.md) includes process startup, input and output. Each cell reports ten trials. Grouping the same work saves 126 library switches on each sharded build.

## Compilation

| Artifact or observation | Foundation | Reasoning | Expert | Frontier |
|:--|--:|--:|--:|--:|
| Generated modules · bytes | 3,000,460,098 | 14,001,155,021 | 32,002,640,048 | 70,002,325,252 |
| Compiled libraries · bytes | 3,559,799,376 | 16,611,473,584 | 37,969,005,664 | 72,889,399,840 |
| Launcher · bytes | 328,328 | 365,528 | 404,776 | 441,960 |
| Recorded time | [776 s](3gb_compilation.txt) | [120 + 3,179 s](family_perf_14gb_all.txt) | [7,470 s](family_perf_32gb_all.txt) | [6,128 s resumed](../benchmarks70/build_history.txt) |

Foundation ran under concurrent load. Reasoning resumed after a timeout. Expert’s record covers one successful invocation. Frontier resumed with 242 objects retained. See [scaling laws](../docs/SCALING.md) for the timing limits.

## Earlier runs

- [Ten-command series](FAMILY.md) · [15-case series](FAMILY32.md). These older checks use different prompts and scoring.
- [Foundation](full_results.txt) · [Reasoning](../benchmarks14/README.md) · [Expert](../benchmarks32/README.md) · [Frontier](../benchmarks70/full_results.txt). The standalone Foundation loop visits 500 different modules.
- [Compact run](results.txt) · [Harness](bench.cpp). This measures a smoke fixture without the full catalog.
