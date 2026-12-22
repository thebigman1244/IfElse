# Four-generation benchmark protocol

[Leaderboard](../benchmarks/README.md) · [Release results](RESULTS.md) · [First run](family_results_v4.txt) · [Repeat](family_repeat_v4.txt)

## Reproduce the comparison

For the standard test, use [Protocol 1](../benchmarks/evaluation/README.md). The [order test](../benchmarks/evaluation/LOCALITY.md) uses the same four full launchers. Neither needs compiler objects. Compact builds lack the catalog required for those comparisons.

For the complete [family runner](../tools/benchmark_family70.sh), use a repository checkout with all four full build directories, timing records, startup and throughput harnesses and self-tests. The Frontier source package alone contains no earlier builds. The [three-generation guide](../benchmarks/FAMILY32.md) lists the earlier harness build commands. From a fresh full Frontier build with the object files still present, prepare its tools once.

```sh
make -f Makefile70 build70/response_latency
tools/build70_bench.sh
tools/build70_startup.sh
tools/build70_selftest.sh
```

If the tools are already present, skip those commands. Choose an unused output directory under the repository root.

```sh
IFELSE_SKIP_SELFTEST=1 tools/benchmark_family70.sh benchmarks70/local-run
```

This matches the release protocol. Omit the environment setting to run all four full sweeps as well. The runner refuses an existing directory. It imports historical build records and reads Reasoning and Expert source sizes from their manifests. It can run after the generated trees for those models have been removed.

## Scoring

The [32 cases](evaluation_v4.json) separate missing commands from failed answers. The five release probes use substring checks on combined output. On a miss the runner marks a nonzero exit or a recognized diagnostic as unsupported. Foundation treats several missing options as chat and receives failures instead. Only the identity check requires ordinary conversation.

| Input | Required text |
|---|---|
| `--fact 'capital of Germany'` | `Berlin` |
| `--code 'infinite loop'` | `loop condition` |
| `--reason 'All robins are birds. Ivo is a robin.'` | `Ivo is a bird` |
| `who are you` | `IfElse-` |
| `--reason 'How far in 7 hours if a bike covers 47 miles in 2 hours?'` | `164.5 miles` |

These are public regression cases. A stored diagnostic can satisfy the programming check. The runner never executes the code the model returns.

## Capital lookups

The [lookup script](lookup.py) uses 12 prompts selected after inspecting the tables. Three sample earlier entries, three sample Expert additions, three sample Frontier additions and three have no matching capital key. This deliberately tests coverage and fallback behavior. It cannot estimate accuracy across all countries.

```sh
python3 benchmarks70/lookup.py build/ifelse-full build14/ifelse-14gb \
  build32/ifelse-32gb build70/ifelse-70gb > capital-run.json
```

The first sentence must exactly name the country and capital in the expected form. A following sentence is allowed because Foundation adds a remark about croissants after naming Paris. The [record](lookup.json) includes the expected text, complete output and launcher SHA-256 for every model.

## Timing boundaries

- [Startup](../benchmarks/family_startup.cpp) measures fork through process exit for 20 version queries and three direct catalog calls.
- [Response latency](../benchmarks/response_latency.cpp) launches ten separate `hello` processes. The reported mean includes the first sample. The first sample can use cached pages.
- [Throughput](../benchmarks/family_bench.cpp) checks module 0 twice, warms up with a greeting, times 100 identical greetings and then 500 calls to module 0 at inputs 0 through 499. The first direct call switches back to shard 00 on the three sharded builds. The timer excludes terminal I/O.
- Peak resident set size comes from the throughput process after both loops. [Full self-tests](full_test_results.txt) report a separate peak while calling each module twice at input 42.

The [standalone Frontier run](full_results.txt) recorded 4,357.2 warm replies/s. Use only the shared four-model runs for comparisons. Report hardware, compiler settings, concurrent load and access order when publishing another run.
