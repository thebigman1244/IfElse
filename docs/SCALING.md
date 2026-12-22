# Conditional model scaling laws

[Architecture](../ARCHITECTURE.md) · [Benchmark protocol](../benchmarks/FAMILY.md) · [Measurements](../benchmarks/family_results.txt)

**The catalog grew by 4.67×. A single dispatch still calls one module.** The distinction between the number of modules available and the work inside the selected module explains why size, speed and peak memory move at different rates.

## 1 · Capacity

Let **M** be the number of generated modules and **R** the number of rules in each. The [generator](../tools/generate.cpp) emits a complete module at a time until the source reaches its byte target. Each rule has seven conditional tests and a final fallback. One arm updates a running unsigned integer. The total number of rule bodies is exactly **M × R** for this layout.

| Quantity | Foundation | Reasoning | Ratio |
|:--|--:|--:|--:|
| Modules · M | 2,382 | 2,779 | 1.17× |
| Rules per module · R | 2,048 | 8,192 | 4.00× |
| Rule bodies · M × R | 4,878,336 | 22,765,568 | 4.67× |
| Generated module source | 3,000,460,098 B | 14,001,155,021 B | 4.67× |
| Compiled catalog | 3,559,799,376 B | 16,611,473,584 B | 4.67× |

The rule counts follow from the [generator defaults](../tools/generate.cpp) and [Reasoning configuration](../Makefile14). The [source audit](../benchmarks14/source_audit.txt) independently counted the Reasoning bodies. Module source excludes dispatchers, headers and the handwritten runtime.

With this fixed rule format, source size grows approximately linearly with the number of bodies. The two macOS builds each used about **1.186 compiled bytes per source byte**. That coefficient describes these artifacts. Compiler flags, architecture and linker layout can change it.

## 2 · Work per call

One invocation of a module processes **R** rules. At fixed branch count, increasing **M** expands the set of possible destinations while increasing **R** adds work to every dispatch. The number of tests taken within each rule depends on the input. A compiler can also eliminate impossible comparisons.

| Mean elapsed time per operation | Foundation | Reasoning | Ratio |
|:--|--:|--:|--:|
| Direct call to module 0 | 18.36 µs | 83.00 µs | 4.52× |
| Warm response to `hello` | 30.44 µs | 106.58 µs | 3.50× |

These are arithmetic means derived from the [recorded loop durations](../benchmarks/family_results.txt), dividing by 500 calls and 100 responses respectively. The direct loop changes input each time. The greeting loop repeats one input and includes text routing and formatting. The two loops visit different modules, so subtracting their means would give a poor estimate of the cost of text handling.

The Reasoning run also pays for a shard change at the start of the direct loop. A workload alternating between two shards would exercise the loader much more often. A [separate 128-call experiment](../benchmarks/evaluation/LOCALITY.md) held the number of calls to each endpoint fixed. Alternating instead of grouping them raised median session time from 16.33 to 85.79 ms on Reasoning. The corresponding Foundation medians were 5.06 and 5.71 ms.

## 3 · Working set

Foundation maps one catalog library. The [Reasoning loader](../src14/catalog_dynamic.cpp) holds one handle, closes it on a shard change and opens the next library. Each of the eight shards covers 347 or 348 modules. The size of the mapped file and the number of its pages resident in memory are separate quantities.

During the sequential all-module test, **peak RSS fell from about 3.29 GiB to 1.92 GiB**. This 42% drop is consistent with visiting one shard at a time. During the much shorter throughput benchmark, peak RSS instead rose from 4,752 to 7,712 KiB. The operating system, access order and process lifetime all matter. Dividing total library size by eight cannot predict peak memory.

## 4 · Compilation

Both builds compile individual translation units and combine object files in batches. The [Foundation builder](../tools/build_catalog.sh) defaults to four workers and 64-object batches. The [Reasoning builder](../tools/build14.sh) defaults to two workers and 32-object batches, checks for 96 GiB of free disk by default and links shards separately. The free-space check is a build safeguard. It says nothing about installation size.

The [776-second Foundation build](../benchmarks/3gb_compilation.txt) used two workers and 32-object batches under concurrent load. The [Reasoning record](../benchmarks/family_perf_14gb.txt) combines a 120-second timeout with a 3,179-second resumed build. A controlled comparison would need uninterrupted clean builds on an otherwise idle machine with matching settings. These records cannot establish a compilation-time exponent.

## 5 · Capability

The four additional passes in the [ten-case suite](../benchmarks/FAMILY.md) correspond to a factorial snippet, two reasoning rules and recall of a name. They come from the [handwritten engine](../src14/engine.cpp). The generated code supplies the numeric trace. Enlarging that catalog alone cannot teach the engine another syllogism.

The [32-case evaluation](../benchmarks/evaluation/README.md) separates arithmetic from applying a rule under changed wording. Reasoning calculated all four distances correctly when the first quantity was a distance. It missed all four when time came first. Replacing Tom with another subject in the stock syllogism changed none of the three conclusions. These cases test the limits of specific rules. No increase in source size can be credited with reasoning transfer from these results.

A useful next experiment would hold the engine, compiler, seed and shard layout fixed, vary **M** and **R** independently and measure repeated, sequential and random access separately. With just two releases and several changes at once, the results cannot predict accuracy or throughput for IfElse-32GB and IfElse-70GB. Both remain planned.
