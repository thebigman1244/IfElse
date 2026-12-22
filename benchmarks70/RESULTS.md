# Four-generation results · v4 verification run

**Records** · [evaluation JSON](evaluation_v4.json), [combined performance and probes](family_results_v4.txt), [Frontier full self-test](full_test_results.txt), and [source audit](source_audit.txt). The comparison used `IFELSE_SKIP_SELFTEST=1` for the family runner to avoid repeating the already completed full sweeps. The Frontier full sweep is recorded separately.

## Behavioral accuracy

The standard evaluator contains 32 cases. The additional probe set contains five cases per model covering a fact, programming guidance, a syllogism, conversation and a target-time-first rate problem.

| Model | Standard pass | Standard fail | Standard unsupported | Extra pass | Extra fail | Extra unsupported |
|---|---:|---:|---:|---:|---:|---:|
| IfElse-3GB Foundation | 13/32 | 4 | 15 | 1/5 | 4 | 0 |
| IfElse-14GB Reasoning | 22/32 | 10 | 0 | 1/5 | 2 | 2 |
| IfElse-32GB Expert | 32/32 | 0 | 0 | 4/5 | 1 | 0 |
| IfElse-70GB Frontier | 32/32 | 0 | 0 | 5/5 | 0 | 0 |

These are fixed rule-coverage measurements, not estimates of general intelligence. Frontier matched Expert on the standard set and passed every additional probe. Foundation and Reasoning also expose an `api` substring collision in some fact lookups; those incorrect replies are preserved in the raw probe transcripts.

## Source and runtime measurements

| Model | Modules | Source bytes | Compiled bytes | Build time | Launcher startup avg | First `hello` response | Warm replies/s | Catalog calls/s | Family peak RSS |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Foundation | 2,382 | 3,000,460,098 | 3,559,799,376 | 776 s | 1,222.75 µs | 1,639.50 µs | 33,241.9 | 56,630.5 | 4,768 KiB |
| Reasoning | 2,779 | 14,001,155,021 | 16,611,473,584 | 3,179 s resumed | 1,371.38 µs | 2,577.79 µs | 10,461.7 | 13,301.2 | 7,680 KiB |
| Expert | 6,352 | 32,002,640,048 | 37,969,005,664 | 7,470 s | 1,422.75 µs | 2,490.71 µs | 12,757.0 | 13,328.4 | 7,536 KiB |
| Frontier | 8,588 | 70,002,325,252 | 72,889,399,840 | 6,128 s resumed | 1,395.48 µs | 2,961.50 µs | 6,086.63 | 7,099.16 | 9,984 KiB |

Frontier has 70,352,896 unique generated rule bodies. Its full self-test called every module twice and recorded checksum `12643193137440655741`, with peak RSS `1.11182e+06 KiB` (about 1.06 GiB). The family peak RSS column measures the shorter throughput harness, not the full sweep.

The older full-sweep peaks were approximately 3.45 million KiB for Foundation, 2.02 million KiB for Reasoning, and 2.30 million KiB for Expert. Reasoning's 3,179-second build was resumed after an initial timeout. Its uninterrupted build time is unknown.

## Scaling conclusion and limitations

Increasing source size did not produce a performance improvement in this run. Frontier's warm reply rate and first-response latency were worse than Foundation's, and its warm reply rate was also below Reasoning and Expert. Accuracy matched Expert on the standard suite and improved on the additional probes because of Frontier-specific rules, not because of the larger catalog alone.

The generated modules compute integers for routing and tracing. Knowledge and code answers come from fixed tables. Memory lasts for the current process. Moving the target time again exposes a [remaining wording failure](../benchmarks/evaluation/README.md). The complete catalog is [built locally](../docs/BUILD70.md).

The [build history](build_history.txt) records two earlier stops and 242 retained objects before the timed 6,128-second invocation. No uninterrupted Frontier time is available. The [repeat run](family_repeat_v4.txt) reproduced all 20 extra probe transcripts. See the [leaderboard](../benchmarks/README.md) for the separate capital checks and session timings.
