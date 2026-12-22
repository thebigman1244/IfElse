# Family benchmark protocol

`tools/benchmark_family.sh` runs the same ten accuracy cases against `build/ifelse-full` and `build14/ifelse-14gb`:

1. Calculator precedence: `2+3*4` → `14`.
2. Calculator parentheses: `(8+4)*2` → `24`.
3. Curated knowledge: capital of France → Paris.
4. Conversation: `hello` → a greeting.
5. Catalog dispatch: module 0, value 42 → a module result.
6. Local runtime statistics → `neural_network=no`.
7. Code capability: factorial snippet → `unsigned long long factorial`.
8. Multi-step rate reasoning: 60 miles in 2 hours, then 5 hours → 150 miles.
9. Syllogism reasoning: Tom is a cat, with the hardcoded cat/mammal premise → Tom is a mammal.
10. Process-local context: remember Ada, then ask for the name.

A case passes only when the expected text is present. Unsupported commands on IfElse-3GB are failures in the shared suite; they are not removed to improve its score. The suite separately reports reasoning, code, and context subscores.

Both generations use the same `benchmarks/family_bench.cpp` and `benchmarks/family_startup.cpp`:

- 100 warm `hello` responses.
- 500 direct calls to module 0 with values 0 through 499.
- 20 fresh-process `--version` launches.
- 3 fresh-process first-catalog calls to module 0, value 42.
- Peak RSS from `getrusage`.
- The complete all-module self-test for each generation, executing every module twice and recording its checksum and peak RSS.

The 14 GB loader caches one shard at a time. Direct module-0 throughput therefore measures a warm shard-0 loader after the first call; startup measurements include fresh-process shard loading. These are different measurements and are labeled separately.

Source size is the sum of `module_*.cpp` bytes. Compiled size is the original 3 GB library or the sum of the eight 14 GB shard libraries. The family runner records a 3 GB compilation time when `IFELSE3_COMPILATION_SECONDS` is supplied or `benchmarks/3gb_compilation.txt` contains a measured value; otherwise it writes `compilation_time=unmeasured`. `tools/build3_sandbox.sh` can perform a separate fresh 3 GB build without changing the original artifacts, and `IFELSE3_ROOT` can point the family runner at that sandbox. The 14 GB runner records `build_invocation_elapsed_seconds` and, after the initial timeout, `observed_active_invocation_seconds`; `uninterrupted_full_build_time` remains explicitly unmeasured. `last_`-prefixed fields record later resume checks without overwriting the original build results.

For a fresh 3 GB compilation measurement, run `tools/build3_sandbox.sh NEW_DIRECTORY`, then set `IFELSE3_ROOT` to that directory and `IFELSE3_COMPILATION_SECONDS` to the value in its `build/compilation_timing.txt`. The sandbox uses linked source inputs and a separate build directory; it does not alter the original 3 GB build or release.

A standalone original-generation self-test log is retained in `benchmarks/family_selftest_3gb.txt`; the family runner also executes both self-tests in its combined results.

Compilation and performance timings are host-load dependent. Run the final family comparison sequentially after both builds finish; earlier overlapping measurements are diagnostic rather than controlled comparisons.

All measurements are local. No runtime network or inference API is used.
