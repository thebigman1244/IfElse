# The cost of switching shards

A session sends 64 requests to the first module and 64 to the last. Group the requests by module, then repeat the same work in alternating order. The inputs and expected outputs stay fixed. Only the order changes.

| Median wall time for 128 commands | Grouped | Alternating | Ratio |
|---|---:|---:|---:|
| IfElse-3GB | 4.87 ms | 5.42 ms | 1.11× |
| IfElse-14GB | 15.61 ms | 80.50 ms | 5.16× |
| IfElse-32GB | 15.89 ms | 78.32 ms | 4.93× |
| IfElse-70GB | 28.07 ms | 106.35 ms | 3.79× |

[Four-model timings](locality-v4.json) · [Measurement code](locality.py)

![In each sharded model, 64 requests to each endpoint in sequence cause one switch. Interleaving the same calls causes 127 switches.](../../docs/assets/order.svg)

The [Foundation loader](../../src/catalog_dynamic.cpp) keeps both functions in one library. [Reasoning](../../src14/catalog_dynamic.cpp) visits shards 00 and 07, [Expert](../../src32/catalog_dynamic.cpp) visits 00 and 15, and [Frontier](../../src70/catalog_dynamic.cpp) visits 00 and 63. After the initial load, a grouped session changes shards once. An alternating session changes shards 127 times.

Frontier took the longest in both orders. Its smaller ratio reflects a higher starting time. Alternation added about 78 ms to the median Frontier session and 62 ms to Expert’s. This workload uses only the first and last module, regardless of how many others the launcher can reach.

## Method

Run from the repository root using Python 3.9 or newer and four full binaries. No build step runs.

```sh
python3 -B benchmarks/evaluation/locality.py \
  build/ifelse-full build14/ifelse-14gb build32/ifelse-32gb build70/ifelse-70gb > locality-run.json
```

1. The harness reads the module count and records direct answers at input 42 for modules 0 and `count - 1`. Every interactive reply must match its direct answer.
2. Each condition gets one discarded session. Ten timed rounds follow. Each round visits every combination of model and order once. Odd rounds run in the supplied model order with grouped requests first. Even rounds reverse the entire sequence.
3. Each sample starts a new process. Timing includes launch, pipes, prompt formatting, catalog execution and exit. The harness builds input before starting the clock and checks answers after stopping it. A process error, timeout, diagnostic on stderr or wrong transcript aborts the run.
4. The table reports the median session duration and the alternating median divided by the grouped median. The JSON retains all 80 observations. Ratios use the medians before rounding to two decimal places.

The four-model run used an Apple M5, 16 GB RAM, macOS 26.5.2 and Python 3.14.4. The harness leaves the OS page cache in place and does not control background load. These are end-to-end session times on one machine. They include scheduling noise and cannot isolate the cost of a single loader operation.

## Prior runs

The [two-model run](locality.json) included a 67.7 ms Foundation outlier while a release download was active. The [three-model run](locality-v3.json) measured Expert at 15.63 ms grouped and 74.40 ms alternating. The table above uses fresh sessions for all four models on the same host.
