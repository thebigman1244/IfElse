# IfElse-32GB · Verification records

[Model card](../MODEL_CARD_32GB.md) · [Build guide](../docs/BUILD32.md) · [Release checks](../docs/RELEASE32.md) · [Family benchmarks](../benchmarks/README.md)

## Two runs of the same workload

The [three-model family run](../benchmarks/family_results_all.txt) below predates Frontier. Use the [four-model comparison](../benchmarks/README.md) for current results. The [standalone run](full_results.txt) measured Expert separately. Each column below comes from one record.

| Measurement | Family run | Standalone run |
|:--|--:|--:|
| Mean launch with `--version`, 20 processes | 2.04 ms | 4.73 ms |
| Mean launch with `--catalog 0 42`, 3 processes | 7.80 ms | 17.01 ms |
| Warm replies/s, 100 repetitions of `hello` | 11,741.2 | 9,719.71 |
| Direct calls/s, 500 inputs to module 0 | 12,679.7 | 12,325.8 |
| Peak RSS of throughput process | 7,536 KiB | 7,552 KiB |
| Peak RSS of all-module self-test | ≈2.19 GiB | ≈2.19 GiB |

The [startup timer](../benchmarks/family_startup.cpp) measures the whole child process from fork through exit. The three catalog launches in the standalone run ranged from 2.25 to 46.48 ms. The timer leaves the operating system's file cache in place.

The [throughput test](../benchmarks/family_bench.cpp) warms the greeting route before timing it, then calls module 0 with values 0 through 499. The first timed direct call switches from shard 12 to shard 00. The two loops in the family run lasted 8.517 ms and 39.4331 ms. Neither loop measures a varied conversation.

## What the tests cover

The [15-case runner](../tools/benchmark_family_all.sh) checks for expected text in command output. The memory case checks both a name and a custom key within one session.

| Model | Passed | Failed | Unsupported | Reasoning | Code | Memory |
|:--|--:|--:|--:|--:|--:|--:|
| Foundation | 6/15 | 9 | 0 | 0/5 | 0/2 | 0/1 |
| Reasoning | 8/15 | 4 | 3 | 1/5 | 1/2 | 0/1 |
| Expert | 15/15 | 0 | 0 | 5/5 | 2/2 | 1/1 |

Expert gained seven passes over Reasoning. Four came from time-first travel, travel with number words, a changed subject and a supplied relation. The others came from a Rome lookup, a stored debugging hint and recall of a pet's name.

The runner infers unsupported commands from diagnostic text or a nonzero exit. Foundation can treat an unknown flag as a chat prompt, so its nine failures include missing commands. The [32-case evaluation](../benchmarks/evaluation/README.md) checks command availability first and records each answer. The two suites overlap and use different scoring rules. Keep their totals separate.

## Source and build

The [manifest](source_manifest.txt) lists 6,352 module hashes and the first module and count for each of 16 shards. The [audit](source_audit.txt) counted 32,002,640,048 bytes of module source and 52,035,584 distinct rule bodies. The [auditor](../tools/source_audit32.cpp) compares source bytes when two rule hashes match. Distinct text can still produce identical behavior.

The successful [build invocation](full_results.txt) took 7,470 seconds and produced 37,969,005,664 bytes of libraries. A later invocation reused the build and finished in 20 seconds. The launcher adds 404,776 bytes.

## All-module check

The [self-test](../tests32/full_catalog_selftest.cpp) calls each module twice with input `42`, rejects a failed load or a mismatch, and compares the greeting trace with direct dispatch. The [test log](full_test_results.txt) records checksum `16421345474301398368`. This is the run that reached about 2.19 GiB of resident memory while traversing the catalog.

For a short check on an installed binary, use the [first and last modules](../MODEL_CARD_32GB.md#reference-checks). The [release verifier](../docs/RELEASE32.md) checks every shard. To repeat the measurements with an existing full build and benchmark executables, run from the repository root.

```sh
(
  export IFELSE_CATALOG_PATH="$PWD/build32/shards"
  ./build32/family_startup32 ./build32/ifelse-32gb
  ./build32/family_bench32
  ./build32/full_catalog_selftest32
)
```

These commands print new measurements without replacing the archived reports. The [project ledger](api_ledger.txt) records zero reservations and zero runtime API calls. It has no access to account-level spending.
