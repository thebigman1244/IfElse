# Benchmark leaderboard

[Protocol](FAMILY.md) · [Raw family run](family_results.txt) · [Scaling laws](../docs/SCALING.md) · [IfElse](../README.md)

**Reasoning passed four more checks. Foundation processed 3.50 times as many warm greetings per second.** Both results come from the same sequential comparison of the full macOS ARM64 builds. They answer different questions, so the leaderboard reports them separately.

## Command coverage

Ranked by the number of fixed CLI checks passed. Each case has equal weight. The six core checks cover two calculations, one fact, a greeting, catalog dispatch and runtime statistics.

| Model | Total | Core | Reasoning | C++ | Recall |
|:--|--:|--:|--:|--:|--:|
| [IfElse-14GB](family_accuracy_14gb.txt) | **10/10** | 6/6 | 2/2 | 1/1 | 1/1 |
| [IfElse-3GB](family_accuracy_3gb.txt) | **6/10** | 6/6 | 0/2 | 0/1 | 0/1 |

The runner calls this metric `accuracy_percent`. It looks for a string in the output of each command. A matching factorial signature earns the code point without compiling the snippet. These ten cases establish coverage of specific examples. They cannot estimate accuracy on unseen problems.

## Execution

The two columns link to the individual logs from the [combined run](family_results.txt). Lower times and memory are preferable. Higher rates mean more completed operations per second.

| Workload | [IfElse-3GB](family_perf_3gb.txt) | [IfElse-14GB](family_perf_14gb.txt) |
|:--|--:|--:|
| Launch and exit · 20 runs, mean | 1,292.39 µs | 1,505.22 µs |
| Launch, call module 0 and exit · 3 runs, mean | 1,713.33 µs | 2,856.08 µs |
| Warm `hello` · 100 responses | 32,846.6/s | 9,382.26/s |
| Direct module 0 · 500 calls | 54,460.5/s | 12,047.7/s |
| Peak RSS · timed loops and setup | 4,752 KiB | 7,712 KiB |
| Peak RSS · all-module self-test | ≈3.29 GiB | ≈1.92 GiB |
| Modules checked twice at input 42 | 2,382 | 2,779 |
| Self-test checksum | `4395663707413328957` | `14422299745491494156` |

Peak resident set size (RSS) depends on the code touched. The second process visits every module in order. Its peak fell by about 42% with the sharded catalog, even as the short benchmark's peak rose. Neither number specifies minimum system RAM.

## Compilation

| Artifact or observation | IfElse-3GB | IfElse-14GB |
|:--|--:|--:|
| Generated modules, bytes | 3,000,460,098 | 14,001,155,021 |
| Compiled libraries, bytes | 3,559,799,376 | 16,611,473,584 |
| Launcher, bytes | 328,328 | 365,528 |
| Observed build time | [776 s](3gb_compilation.txt) | [120 s + 3,179 s](family_perf_14gb.txt) |

Foundation compiled in a fresh sandbox with two workers and 32-object batches while the other build was running. Reasoning hit a harness timeout at 120 seconds and resumed for 3,179 seconds, giving 3,299 seconds of active invocation time. The 6-second rerun reused completed work. No uninterrupted Reasoning build time was captured.

## Other measurements

- [Original Foundation run](full_results.txt) · [Tests](full_test_results.txt) · [Harness](full_bench.cpp). The direct loop visits 500 **different** modules. Its 3,974.44 calls/s and 728,800 KiB peak belong to that wider access pattern.
- [Standalone Reasoning run](../benchmarks14/README.md). The same response and module loops ran on a separate occasion. The leaderboard uses only the shared run.
- [Compact run](results.txt) · [Harness](bench.cpp). This exercises the calculator, conversation and a generated smoke fixture without the full catalog.

For exact inputs, timing boundaries and reproduction commands, see the [family protocol](FAMILY.md).
