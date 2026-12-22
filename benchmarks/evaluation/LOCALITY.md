# The cost of switching shards

A session sends 64 requests to the first module and 64 to the last. Group the requests by module, then repeat the same work in alternating order. The inputs and expected outputs stay fixed. Only the order changes.

| Median wall time for 128 commands | Grouped | Alternating | Ratio |
|---|---:|---:|---:|
| IfElse-3GB | 5.06 ms | 5.71 ms | 1.13× |
| IfElse-14GB | 16.33 ms | 85.79 ms | 5.25× |

[Raw timings](locality.json) · [Measurement code](locality.py) · [Loader](../../src14/catalog_dynamic.cpp)

![Foundation keeps one library open. Reasoning maps the first and last modules to separate libraries, 00 and 07.](../../docs/assets/shards.svg)

The [Foundation loader](../../src/catalog_dynamic.cpp) keeps both functions in one library. Reasoning loads shard 00 for the first module and shard 07 for the last. After the initial load, a grouped session changes shards once. An alternating session changes shards 127 times. The highlighted shard 06 in the figure serves the [greeting example](../../ARCHITECTURE.md) and stays out of this test.

## Method

Run from the repository root using Python 3.9 or newer and two full binaries. No build step runs.

```sh
python3 -B benchmarks/evaluation/locality.py \
  build/ifelse-full build14/ifelse-14gb > locality-run.json
```

1. The harness reads the module count and records direct answers at input 42 for modules 0 and `count - 1`. Every interactive reply must match its direct answer.
2. Each condition gets one discarded session. Ten timed rounds follow. Each round visits every combination of model and order once. Odd rounds run in the supplied model order with grouped requests first. Even rounds reverse the entire sequence.
3. Each sample starts a new process. Timing includes launch, pipes, prompt formatting, catalog execution and exit. The harness builds input before starting the clock and checks answers after stopping it. A process error, timeout, diagnostic on stderr or wrong transcript aborts the run.
4. The table reports the median session duration and the alternating median divided by the grouped median. The JSON retains all 40 observations, including a 67.7 ms Foundation outlier. The ratios use unrounded values.

The recorded run used an Apple M5, 16 GB RAM, macOS 26.5.2 and Python 3.14.4. A release download was active. The OS page cache was left in place. These are end-to-end session times on one machine. They include scheduling noise and cannot isolate the cost of a single loader operation.

For a new generation, append its launcher path and rerun the baselines on the same host. Check whether the new endpoints actually cross a shard boundary. Compare access patterns within a model before comparing absolute times across machines.
