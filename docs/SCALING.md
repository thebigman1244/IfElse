# Conditional model scaling laws

[Architecture](../ARCHITECTURE.md) · [Leaderboard](../benchmarks/README.md) · [Protocol](../benchmarks70/README.md) · [Raw measurements](../benchmarks70/family_results_v4.txt)

**The source grew 23.33× from Foundation to Frontier.** The full models went from 13 to 32 passes on a fixed set of 32 questions and commands. All of those gains had already arrived by Expert. Frontier more than doubled Expert’s source size and earned one more pass in five additional checks.

There are two experiments here. The generator changes the cost of storing and executing conditions. The handwritten engine changes which questions the program can answer. Both changed across releases, so the series cannot isolate a causal effect of source size on accuracy.

## Capacity

Let **M** count generated modules, **R** count rules per module and **B** denote average source bytes per rule, including each rule’s share of the function wrapper. The catalog contains exactly **M × R** rule bodies. For a fixed code format, **M × R × B** estimates source volume using a measured value of **B**.

| Full build | Foundation | Reasoning | Expert | Frontier |
|---|---:|---:|---:|---:|
| Modules · M | 2,382 | 2,779 | 6,352 | 8,588 |
| Rules per module · R | 2,048 | 8,192 | 8,192 | 8,192 |
| Rule bodies | 4,878,336 | 22,765,568 | 52,035,584 | 70,352,896 |
| Source bytes per rule · B | 615.06 | 615.01 | 615.01 | 995.02 |
| Module source · GB | 3.00 | 14.00 | 32.00 | 70.00 |
| Compiled libraries · GB | 3.56 | 16.61 | 37.97 | 72.89 |
| Compiled bytes per source byte | 1.186 | 1.186 | 1.186 | 1.041 |

Source excludes dispatchers, headers and the text engine. The [original generator](../tools/generate.cpp) emits 32-bit constants. The [Frontier generator](../tools/generate70.cpp) writes 64-bit constants with more hexadecimal digits. Frontier therefore uses **2.19×** the source of Expert for **1.35×** as many rule bodies. Extrapolating the earlier 615-byte ratio would overstate the number of rules.

Each rule contains up to seven tests followed by a fallback. The [source audit](../benchmarks70/source_audit.txt) counts distinct bodies. Some predicates can never succeed, as the [first Foundation module illustrates](../ARCHITECTURE.md#inside-a-module). Conditional bodies are executable instructions. They have no correspondence to learned neural network parameters.

## What improved

| Test | Foundation | Reasoning | Expert | Frontier |
|---|---:|---:|---:|---:|
| [Protocol 1](../benchmarks/evaluation/README.md) | 13/32 | 22/32 | 32/32 | 32/32 |
| Of which, fixed facts | 4/4 | 4/4 | 4/4 | 4/4 |
| Of which, distance and time in either order | Unsupported | 4/8 | 8/8 | 8/8 |
| Of which, changed subjects and invented relations | Unsupported | 0/6 | 6/6 | 6/6 |
| [Additional release probes](../benchmarks70/RESULTS.md) | 1/5 | 1/5 | 4/5 | 5/5 |
| [Targeted capital lookups](../benchmarks70/lookup.json) | 2/12 | 3/12 | 6/12 | 9/12 |

**Foundation to Reasoning.** Foundation has no reasoning command. Reasoning earned four passes on distance-first questions, one for a stored conclusion and four for session memory. Changing the subject of the premise still produced an answer about Tom.

**Reasoning to Expert.** Expert recognized the unit after the first number and extracted a name and category from a supplied premise. Those changes account for all ten additional passes. The original public suite ran out of questions that Expert missed.

**Expert to Frontier.** A new rule looks for the target time after “how far”. That fixed the only miss in Expert’s five release probes. Putting the target time before those words still defeats the rule. Frontier can [convert 30 minutes to half an hour](../README_70GB.md) and still report five miles for a trip that should cover 48 miles when the same conversion is required inside a rate problem.

**Factual coverage.** Frontier’s extra fact table grew from Expert’s 24 rows to 55. Rows can overlap. A [separate check](../benchmarks70/README.md#capital-lookups) sampled earlier, added and absent entries after inspecting the tables. Frontier supplied three additional capitals and still returned the API disclaimer for Peru. This is evidence of expanded lookup coverage on selected prompts. It provides no population estimate of factual accuracy.

### Does the catalog ever change an answer?

Yes. The first three generations use the integer for the printed trace. In full Frontier, [the router](../src70/router.cpp) also consults it when handlers tie or no keyword matches. With the same text rules, compact Frontier gives a fallback for `recursion` while full Frontier selects the stored definition. Both return that definition for `--fact recursion`.

This [paired example](../ARCHITECTURE.md#frontier-routing) isolates a real effect of enabling the catalog. It does not show that a larger catalog selects better answers. A different integer could select a less suitable handler. None of the tests measures general intelligence.

## Work per reply

A direct call visits one module and processes **R** rules. A clear winner such as `hello` needs one catalog call for its trace. A tie or unmatched prompt in Frontier can require another call for routing. The [shared harness](../benchmarks/family_bench.cpp) measures the clear-winner path.

| Recorded workload | Foundation | Reasoning | Expert | Frontier |
|---|---:|---:|---:|---:|
| Module 0 · mean of 500 calls | 17.66 µs | 75.18 µs | 75.03 µs | 140.86 µs |
| Warm `hello` · mean of 100 replies | 30.08 µs | 95.59 µs | 78.39 µs | 164.30 µs |
| Complete replies per second | 33,241.9 | 10,461.7 | 12,757 | 6,086.63 |
| Launch, reply and exit · mean of 10 | 1.56 ms | 2.14 ms | 2.09 ms | 2.28 ms |

The first two rows divide [elapsed loop durations](../benchmarks70/family_results_v4.txt) by iteration counts. The direct loop changes inputs and switches back to shard 00 once on the sharded builds. The greeting loop repeats a different module. Subtracting the means would give a poor estimate of text handling cost. Replies are complete strings, so these rates cannot be compared with language model tokens per second.

Frontier delivered 48% of Expert’s warm throughput. The [repeat](../benchmarks70/family_repeat_v4.txt) gave 5,985.89 versus 12,507.9 replies/s, again about 48%. Two short loops leave mixed prompts, tail latency and cold caches uncharacterized.

## Working set

![One, eight, sixteen and sixty-four libraries. Orange marks the library selected by hello.](assets/shards.svg)

| Measure | Foundation | Reasoning | Expert | Frontier |
|---|---:|---:|---:|---:|
| Libraries | 1 | 8 | 16 | 64 |
| Mean library size · GB | 3.56 | 2.08 | 2.37 | 1.14 |
| Throughput peak RSS · KiB | 4,768 | 7,680 | 7,536 | 9,984 |
| Full sweep peak RSS | [3.29 GiB](../benchmarks/full_test_results.txt) | [1.92 GiB](../benchmarks14/full_test_results.txt) | [2.19 GiB](../benchmarks32/full_test_results.txt) | [1.06 GiB](../benchmarks70/full_test_results.txt) |

The short harness touches a small part of each catalog. A separate sequential self-test touches every module twice. The sharded loaders keep one handle open at a time. Frontier nearly doubled Expert’s compiled footprint while cutting the mean library size and sweep peak by about half. Resident memory also depends on the OS and which pages the process touches. Neither peak specifies minimum RAM.

Changing access order has a cost. Grouping 64 calls to each endpoint causes one switch on Frontier. Interleaving them causes 127. Across [ten trials per order](../benchmarks/evaluation/LOCALITY.md), median session time rose from 28.07 to 106.35 ms. Foundation changed from 4.87 to 5.42 ms with one library.

## Compilation and storage

| Model | Observed compilation | Distribution | Installer free space |
|---|---|---|---:|
| [Foundation](../benchmarks/3gb_compilation.txt) | 776 s, concurrent load | 1.35 GB prebuilt | 6 GiB |
| [Reasoning](../benchmarks/family_perf_14gb_all.txt) | 120 s timeout + 3,179 s resumed | 6.30 GB prebuilt | 24 GiB |
| [Expert](../benchmarks32/full_results.txt) | 7,470 s successful invocation | 14.40 GB prebuilt | 56 GiB |
| [Frontier](../benchmarks70/build_history.txt) | 6,128 s final resumed invocation | 640 KB generator | 300 GiB |
| [Frontier compact](RELEASE70.md) | No local compilation | 479 KB prebuilt | 1 GiB |

Frontier retained 242 objects after two stops and used four workers in its final invocation. The later 24-second check reused the completed build. Expert’s builder defaults to two workers. The records do not establish that Frontier compiles faster or support a compilation-time exponent.

The [pre-cleanup inventory](../benchmarks70/storage_before_cleanup.txt) records 70.00 GB of generated files, 72.33 GB of objects and 72.32 GB of batches. Add 72.89 GB of [linked libraries](../benchmarks70/build_results.txt) and those four groups occupied **267.79 GiB** together. The [resource monitor](../benchmarks70/resource_monitor.log) samples the entire volume. It cannot isolate the model’s peak disk use.

A controlled follow-up would keep the router, tables, seed, compiler and shard layout fixed, vary module count and rule count independently, then compare the same prompts with and without catalog routing. The four released builds establish how these particular systems behaved.
