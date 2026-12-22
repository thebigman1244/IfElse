# IfElse-70GB · Frontier

**Model card** · [Build guide](docs/BUILD70.md) · [Evaluation protocol](benchmarks70/README.md) · [MIT](LICENSE)

Frontier Edition extends the IfElse family with a keyword-scored conditional router, catalog-based tie-breaking, specialized knowledge, mathematics, programming and reasoning experts, and in-process conversation memory. It is an offline C++17 conditional-logic parody, not a neural network and not a trained language model.

## Specification

| Property | Configuration |
|---|---|
| Platform | macOS on Apple silicon; reference machine has 16 GB RAM |
| Runtime | Offline C++17 CLI with a C bridge and dynamic catalog libraries |
| Generated C++ | 70,002,325,252 bytes in 8,588 modules |
| Module geometry | 8,192 rules per module, eight arms per rule, 64-bit constants |
| Generator | Seed `70000000000`; deterministic local `tools/generate70.cpp` |
| Catalog organization | 64 independently loadable shard libraries |
| Loading | One shard handle open at a time; no whole-catalog runtime load |
| Router | Keyword scores with deterministic catalog tie-breaking |
| Session state | Up to 128 keys and a separate last topic per process |
| Runtime API calls | Zero |

The source manifest and compiled measurements are recorded under `benchmarks70/`. The generated catalog supplies deterministic fallback routing and numeric dispatch traces; the handwritten engine supplies the actual text behavior. Source byte count is not a measure of knowledge or general intelligence.

## Reference checks

From a complete local build:

```console
$ ./build70/ifelse-70gb --version
IfElse-70GB 4.0.0 (local conditional parody)
$ ./build70/ifelse-70gb --calc '(8+4)*2'
24
$ ./build70/ifelse-70gb --fact 'capital of Germany'
The capital of Germany is Berlin.
```

Use `tools/benchmark_family70.sh` with all four full launchers for the identical behavioral and performance comparison. The runner preserves unsupported legacy commands and incorrect answers instead of hiding them.

## Limits and appropriate use

The catalog contains generated conditional computations and routing traces, not 70 billion facts. The text engine has 55 expert fact rows and 14 expert code entries in addition to the base tables, pattern-based word-problem handling, unit conversion, irregular-plural syllogisms, and process-local memory. It does not execute stored code snippets at query time. Frontier handles the tested target-time-first rate wording; earlier generations retain their recorded failures. Full-build timing, memory, accuracy and limitations are reported from the recorded runs rather than inferred from scale.

The compact release archive contains only the text engine and catalog stub. The complete 70 GB catalog is reproduced with the deterministic source generator; it is not silently represented as a small download.
