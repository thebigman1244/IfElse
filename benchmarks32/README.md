# IfElse-32GB · Verification records

[Model card](../MODEL_CARD_32GB.md) · [Build guide](../docs/BUILD32.md) · [Three-generation results](../benchmarks/family_results_all.txt)

## Catalog

The generator produced 6,352 modules and 32,002,640,048 bytes of module source with 8,192 rules per module and 16 shards. `source_audit.txt` is produced by the streaming audit; `source_manifest.txt` records shard ranges and module hashes. Distinct source text does not establish distinct behavior or factual knowledge.

## Tests and measurements

`full_test_results.txt` records compact and full-catalog checks. `full_results.txt` records source and compiled sizes, build timing, startup samples, response/catalog throughput, memory usage, and the all-module self-test. `../benchmarks/family_results_all.txt` uses the same behavioral cases for Foundation, Reasoning, and Expert Edition, including unseen time-first, changed-subject, novel-relation, number-word, and generic-memory cases.

The generated catalog suffix is a parity-dispatch result, not a confidence score. Expert answers come from the handwritten local rules described in the model card. Unsupported inputs and rule-based limitations are reported by the tests rather than hidden.

The [project ledger](api_ledger.txt) records zero project reservations and zero runtime API calls. It cannot observe account-level spending.

## Recorded Expert measurements

| Metric | Value |
|:--|--:|
| Source bytes | 32,002,640,048 |
| Modules | 6,352 |
| Unique rule bodies | 52,035,584 |
| Compiled library bytes | 37,969,005,664 |
| Original build | 7,470 seconds |
| Incremental rebuild | 20 seconds, reused |
| Launcher startup average | 4,729.95 µs |
| First catalog call average | 17,013.6 µs |
| Warm responses | 9,719.71/s |
| Catalog calls | 12,325.8/s |
| Full self-test peak RSS | 2.30096 × 10^6 KiB |
| Full self-test checksum | 16421345474301398368 |

The shared accuracy results, including unsupported cases and limitations, are in [family_results_all.txt](../benchmarks/family_results_all.txt).

## Shared 15-case behavioral suite

| Model | Passed | Failed | Unsupported | Accuracy | Reasoning | Code | Context |
|:--|--:|--:|--:|--:|--:|--:|--:|
| IfElse-3GB | 6 | 9 | 0 | 40.00% | 0/5 | 0/2 | 0 |
| IfElse-14GB | 8 | 4 | 3 | 53.33% | 1/5 | 1/2 | 0 |
| IfElse-32GB | 15 | 0 | 0 | 100.00% | 5/5 | 2/2 | 1 |

These are small rule-based regression cases, not evidence of general intelligence. The generated catalog suffix remains a parity result rather than a confidence score.
