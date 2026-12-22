# The cost of switching shards

A session sends 64 requests to the first module and 64 to the last. Group the requests by module, then repeat the same work in alternating order. The inputs and expected outputs stay fixed. Only the order changes.

| Median wall time for 128 commands | Grouped | Alternating | Ratio |
|---|---:|---:|---:|
| IfElse-3GB | 4.95 ms | 5.19 ms | 1.05× |
| IfElse-14GB | 15.16 ms | 78.91 ms | 5.21× |
| IfElse-32GB | 15.63 ms | 74.40 ms | 4.76× |

[Three-model timings](locality-v3.json) · [Measurement code](locality.py)

![Reasoning and Expert each switch shards once with 64 requests to each endpoint in sequence. Interleaving the same calls causes 127 switches.](../../docs/assets/order.svg)

The [Foundation loader](../../src/catalog_dynamic.cpp) keeps both functions in one library. [Reasoning](../../src14/catalog_dynamic.cpp) loads shards 00 and 07 for these endpoints. [Expert](../../src32/catalog_dynamic.cpp) uses 00 and 15. After the initial load, a grouped session changes shards once. An alternating session changes shards 127 times.

## Method

Run from the repository root using Python 3.9 or newer and three full binaries. No build step runs.

```sh
python3 -B benchmarks/evaluation/locality.py \
  build/ifelse-full build14/ifelse-14gb build32/ifelse-32gb > locality-run.json
```

1. The harness reads the module count and records direct answers at input 42 for modules 0 and `count - 1`. Every interactive reply must match its direct answer.
2. Each condition gets one discarded session. Ten timed rounds follow. Each round visits every combination of model and order once. Odd rounds run in the supplied model order with grouped requests first. Even rounds reverse the entire sequence.
3. Each sample starts a new process. Timing includes launch, pipes, prompt formatting, catalog execution and exit. The harness builds input before starting the clock and checks answers after stopping it. A process error, timeout, diagnostic on stderr or wrong transcript aborts the run.
4. The table reports the median session duration and the alternating median divided by the grouped median. The JSON retains all 60 observations. The ratios use unrounded values.

The three-model run used an Apple M5, 16 GB RAM, macOS 26.5.2 and Python 3.14.4. The harness leaves the OS page cache in place and does not control background load. These are end-to-end session times on one machine. They include scheduling noise and cannot isolate the cost of a single loader operation.

For a new generation, append its launcher path and rerun the baselines on the same host. Check whether the new endpoints actually cross a shard boundary. Compare access patterns within a model before comparing absolute times across machines.

## Prior run

The [earlier two-model run](locality.json) measured 5.06 ms grouped and 5.71 ms alternating on Foundation, and 16.33 ms grouped and 85.79 ms alternating on Reasoning. A release download was active during that run. Its 40 observations include a 67.7 ms Foundation outlier. The comparison above uses fresh measurements for all three models.
