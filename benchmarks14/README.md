# IfElse-14GB · Verification records

[Model card](../MODEL_CARD_14GB.md) · [Family leaderboard](../benchmarks/README.md) · [Build guide](../docs/BUILD14.md)

## Catalog

The [source audit](source_audit.txt) found **22,765,568 distinct rule bodies** in 2,779 modules, with zero duplicate bodies and no blank-line or comment padding. The [manifest](source_manifest.txt) records generator settings, eight shard ranges and the SHA-256 digest of each generated module. Distinct source text does not establish distinct behavior.

The [full test log](full_test_results.txt) records checksum `14422299745491494156` after checking every module twice at input 42. The test also checks the greeting against direct dispatch. To spot-check an extracted release, run these commands beside the eight libraries.

```console
$ ./ifelse-14gb --catalog 0 42
module=0 value=42 result=9352074353943845371
$ ./ifelse-14gb --catalog 2778 42
module=2778 value=42 result=8095032558978075291
```

These hit the first and last shards. Checking all eight requires broader coverage, such as the [full self-test](../tests14/full_catalog_selftest.cpp).

## Measurements

| Workload | [Standalone](full_results.txt) | [Original family comparison](../benchmarks/family_perf_14gb.txt) |
|:--|--:|--:|
| Launcher mean | 2,206.86 µs | 1,505.22 µs |
| First catalog command mean | 5,674.37 µs | 2,856.08 µs |
| Warm responses/s | 9,820.41 | 9,382.26 |
| Module 0 calls/s | 11,358.7 | 12,047.7 |
| Benchmark peak RSS | 7,696 KiB | 7,712 KiB |

The two runs used the same [throughput harness](../benchmarks/family_bench.cpp) at different times. The [family protocol](../benchmarks/FAMILY.md) explains the launch samples, shard switch and memory accounting. Use the [four-generation run](../benchmarks70/family_results_v4.txt) for current comparisons.

The [project ledger](api_ledger.txt) records zero reservations. It only covers this project's optional accounting tool and cannot report account-wide spending.
