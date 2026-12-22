# Frontier evaluation protocol

The four-generation runner is `tools/benchmark_family70.sh`. It uses the existing 32-case evaluator for Foundation, Reasoning, Expert, and Frontier, then runs the same additional probes against each launcher:

- a new factual lookup (`capital of Germany`);
- programming guidance (`infinite loop`);
- a novel syllogism with robins and birds;
- conversation identity;
- the target-time-first rate problem, whose correct result is 164.5 miles.

The runner writes raw JSON, performance records, and probe transcripts to a new output directory. `benchmarks/response_latency.cpp` measures ten complete `hello` processes per model and reports the first response separately from the warm average. Unsupported legacy commands remain visible as `unsupported`; incorrect answers remain `fail`. It does not substitute expected output for a model response.

Older source sizes come from `benchmarks14/source_manifest.txt` and `benchmarks32/source_manifest.txt` when their generated trees are absent. Their compiled launchers and shard libraries are the runtime artifacts used for comparison. Frontier source and compiled sizes come from its build records.

The public cases measure specific conditional rules, not general intelligence. No accuracy claim is made from catalog byte count alone.
