# Conditional model scaling laws

[Architecture](../ARCHITECTURE.md) · [Protocol](../benchmarks/FAMILY32.md) · [Release run](../benchmarks/family_results_all.txt) · [Repeat run](../benchmarks/family_repeat_v3.txt)

**Expert has 2.29 times as many modules as Reasoning. Both execute 8,192 rules for one catalog call.** This generation grew the number of destinations while keeping the length of each route fixed.

## 1 · Capacity

Let **M** be the number of generated modules and **R** the rules in each. The [generator](../tools/generate.cpp) writes whole modules until it crosses the source target. Each rule has seven conditional tests and a final fallback. One arm updates an unsigned integer. The total number of rule bodies is exactly **M × R**.

| Quantity | Foundation | Reasoning | Expert |
|:--|--:|--:|--:|
| Modules · M | 2,382 | 2,779 | 6,352 |
| Rules per module · R | 2,048 | 8,192 | 8,192 |
| Rule bodies · M × R | 4,878,336 | 22,765,568 | 52,035,584 |
| Generated module source | 3,000,460,098 B | 14,001,155,021 B | 32,002,640,048 B |
| Compiled catalog | 3,559,799,376 B | 16,611,473,584 B | 37,969,005,664 B |

Module source excludes dispatchers, headers and the handwritten engine. The [Reasoning](../benchmarks14/source_audit.txt) and [Expert](../benchmarks32/source_audit.txt) audits count distinct source bodies. Two different bodies can still produce the same result.

With this rule format the catalogs use about 615 source bytes per body and 1.186 compiled bytes per source byte. These are empirical ratios for three macOS builds. Compiler flags, instruction set and linker layout can change them.

## 2 · Work per call

One catalog call processes **R** rules. The input controls how many comparisons each rule takes. The sharded loaders also scan shard offsets and may have to open a library. In the [shared run](../benchmarks/family_results_all.txt) we divided the elapsed time of each loop by its iteration count.

| Mean elapsed time | Foundation | Reasoning | Expert |
|:--|--:|--:|--:|
| Module 0 · 500 calls | 18.46 µs | 100.23 µs | 78.87 µs |
| Warm `hello` · 100 replies | 31.10 µs | 145.77 µs | 85.17 µs |

The direct loop changes its input. The greeting loop repeats one input, selects a different module and includes text routing and formatting. Subtracting their means would give a poor estimate of the cost of text handling.

The first timed direct call switches shards on both larger releases. On a [second run](../benchmarks/family_repeat_v3.txt) Reasoning completed 13,804.8 direct calls/s and Expert 13,186.4. The order reversed. Even with identical rule counts, the selected instructions, input, page cache and system load can affect these short loops.

## 3 · Working set

Foundation maps one library. [Reasoning](../src14/catalog_dynamic.cpp) keeps one of eight shard handles open. [Expert](../src32/catalog_dynamic.cpp) uses the same policy with sixteen. A switch closes the old handle and opens the new one.

| Full sweep | Foundation | Reasoning | Expert |
|---|---:|---:|---:|
| Modules per library | 2,382 | 347 or 348 | 397 |
| Mean library size | 3.56 GB | 2.08 GB | 2.37 GB |
| Peak resident memory | 3.29 GiB | 1.92 GiB | 2.19 GiB |

Expert’s compiled footprint grew 129% over Reasoning. Its average library grew 14%, close to the 14% rise in peak RSS during the sequential sweep. Resident pages depend on the OS and access pattern. In the shorter throughput process, Expert peaked at just 7,536 KiB.

In the [128-command test](../benchmarks/evaluation/LOCALITY.md), alternating between the first and last modules triggered 127 shard switches instead of one. Median time rose from 15.63 to 74.40 ms on Expert and from 15.16 to 78.91 ms on Reasoning. The same change took Foundation from 4.95 to 5.19 ms.

## 4 · Compilation

The [Foundation build](../benchmarks/3gb_compilation.txt) took 776 seconds with two workers and 32-object batches while Reasoning also compiled. The [Reasoning record](../benchmarks/family_perf_14gb_all.txt) combines a 120-second timeout with 3,179 seconds after resumption. The [Expert builder](../tools/build32.sh) defaults to two workers and batches of 32. Its [successful invocation](../benchmarks32/full_results.txt) took 7,470 seconds, or 2 h 4 min 30 s. A later 20-second pass reused the completed catalog.

Building more modules creates more translation units. Varying **R** changes the size of each compiler job. Concurrent load, resumed work and different link layouts prevent a controlled estimate of a build-time exponent from these records.

## 5 · Capability

The [32 public cases](../benchmarks/evaluation/README.md) isolate ten additional passes over Reasoning. Expert checks the unit after the first quantity, preserves the supplied subject and parses a single relation with unfamiliar nouns. All three generations already answered four stored facts correctly. The [15 release checks](../benchmarks/FAMILY32.md) include a lookup for Italy that only Expert answered correctly.

These changes live in the [text engine](../src32/expert.cpp). Its compact build can answer the same word problems with the catalog disabled. Increasing **M** alone changes the numeric trace and leaves the answer text alone. None of these measurements supports an intelligence score or a performance forecast for [Frontier](ROADMAP.md).
