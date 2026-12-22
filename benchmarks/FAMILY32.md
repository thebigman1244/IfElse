# Shared three-generation protocol

`tools/benchmark_family_all.sh` runs the same command cases against IfElse-3GB, IfElse-14GB, and IfElse-32GB. Cases cover calculator precedence, factual lookup, conversation, direct catalog dispatch, local-mode stats, C++ assistance, distance-first and time-first proportions, changed-subject and novel-relation syllogisms, number-word reasoning, debugging guidance, and two turns of in-process memory.

The runner records passes, failures, and unsupported responses separately where the CLI exposes them. It then runs the existing startup, throughput, and full-catalog self-test binaries sequentially for each generation. Foundation and Reasoning use their retained runtime artifacts; Expert Edition uses the new 16-shard runtime.

The unseen cases are regression tests for weaknesses in the earlier Reasoning evaluation. They are not trained examples or neural-network evaluations. Results are written to `family_accuracy_*_all.txt`, `family_perf_*_all.txt`, and `family_results_all.txt` without replacing the original release logs.
