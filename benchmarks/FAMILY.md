# Original two-generation protocol

See the [current four-model comparison](../benchmarks70/README.md) and the [earlier 15-case protocol](FAMILY32.md).

[Leaderboard](README.md) · [Runner](../tools/benchmark_family.sh) · [Recorded output](family_results.txt)

The comparison runs Foundation first, then Reasoning. Each uses its own compiled catalog and the same ten command checks, launch harness and throughput loops. Each also runs its generation's complete catalog self-test.

## Scoring

The runner searches combined standard output and standard error for a case-sensitive substring. Each match adds one point. The scoring function ignores exit status, and unsupported commands stay in the denominator. A match can therefore be weaker evidence than an exact-output assertion.

| Case | Arguments or session | Required substring |
|:--|:--|:--|
| Precedence | `--calc '2+3*4'` | `14` |
| Parentheses | `--calc '(8+4)*2'` | `24` |
| Fact | `--fact 'capital of France'` | `The capital of France is Paris.` |
| Greeting | `hello` | `Hello` |
| Dispatch | `--catalog 0 42` | `module=0 value=42 result=` |
| Statistics | `--stats` | `neural_network=no` |
| Code | `--code factorial` | `unsigned long long factorial` |
| Rate | `--reason 'a train travels 60 miles in 2 hours, how far in 5 hours'` | `150 miles` |
| Syllogism | `--reason 'Tom is a cat'` | `Tom is a mammal` |
| Recall | `remember my name is Ada` → `what is my name` → `/quit` | `Your name is Ada` |

Only the last case spans multiple turns in one process. The dispatch check accepts any result with the expected prefix. The separate full tests compare numerical values.

## Measurement boundaries

1. **Process lifetime.** [The startup harness](family_startup.cpp) measures from before `fork` until after `waitpid`, with output redirected to the null device. It runs `--version` 20 times, then `--catalog 0 42` three times. Each sample starts a new process. The OS page cache remains in play. The logs retain the minimum, mean and maximum.
2. **Response loop.** [The throughput harness](family_bench.cpp) calls module 0 twice at input 42, checks that the results agree and issues one untimed `hello`. It then times 100 calls to `Engine::respond("hello")` and sums the lengths. This excludes shell and terminal I/O.
3. **Catalog loop.** The same process times 500 calls to module 0 with inputs 0 through 499. The preceding greeting selects module 691 on Foundation and module 2,282 on Reasoning. On Reasoning the first timed direct call switches from shard 06 to shard 00. The rest reuse shard 00.
4. **Resident memory.** The harness takes the process high-water mark from `getrusage(RUSAGE_SELF)` after both loops. On macOS it divides bytes by 1,024 to report KiB. The all-module self-test runs in another process with its own peak.
5. **Catalog integrity.** The [Foundation](../tests/full_catalog_selftest.cpp) and [Reasoning](../tests14/full_catalog_selftest.cpp) sweeps call each module twice at input 42, check for agreement and combine the outputs into a checksum. Each compares the greeting suffix with a direct call. The [Foundation tests](../tests/run_full_tests.sh) and [Reasoning tests](../tests14/run_full_tests.sh) also cover first and last module answers. A sweep at one input leaves most possible inputs untested.

The short loops yield a single elapsed time each. The reported rates describe this run on macOS ARM64. There are no independent trial distributions, cold-cache controls or mixed-prompt latency percentiles in the log.

## Reproduction

Use a working checkout with both full builds and the generated source trees. The [Foundation build guide](../docs/BUILD.md) and [Reasoning build guide](../docs/BUILD14.md) cover the prerequisites. The downloaded launchers alone lack the objects needed to link the benchmark harnesses.

> [!IMPORTANT]
> The test and benchmark commands replace tracked result files. Use a dedicated working copy or save local measurements first. Run the family comparison after both builds finish.

If the full tests have already built both self-test binaries, skip the two make targets.

```sh
make test-full
make -f Makefile14 test-full
tools/benchmark_family.sh
```

The runner combines the per-model `family_accuracy_*.txt` and `family_perf_*.txt` files into [family_results.txt](family_results.txt). Compare the self-test checksums against the [reference](README.md). For timing comparisons record the machine, OS, compiler, flags, concurrent workloads and any changes to the source or shard layout.

### Build timing provenance

The family runner imports build metadata. By default it reads the [historical Foundation timing](3gb_compilation.txt) if present. A new throughput run can therefore still display the original build's 776 seconds, worker count, batch size and host load. Reasoning timing comes from local `build14` records. Fields beginning with `last_` describe the most recent build check.

Only if a new Foundation compilation measurement is needed, run [tools/build3_sandbox.sh](../tools/build3_sandbox.sh) with an unused absolute directory path. It links source inputs and builds into a separate directory. Point `IFELSE3_ROOT` at that directory and set `IFELSE3_COMPILATION_SECONDS` to the measured `full_build_elapsed_seconds` from its `build/compilation_timing.txt` when running the family script. The seconds override leaves the historical job, batch and load metadata in place if that file is present. Record actual build conditions alongside the new run.
