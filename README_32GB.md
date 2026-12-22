# IfElse-32GB · Expert Edition

IfElse-32GB is the third generation of the offline Large Conditional Model family. It retains the generated C++ conditional catalog and adds handwritten expert rules for supported reasoning and programming tasks.

## Run

```sh
bash ifelse-install.sh expert
./ifelse-32gb/ifelse-32gb
```

The installer verifies the release archive and catalog known answers before installing. The full model uses 16 independently loadable libraries and keeps only the requested shard open.

## Local commands

```text
/calc EXPRESSION
/fact TOPIC
/code TOPIC
/reason PROBLEM
/catalog MODULE VALUE
/remember KEY IS VALUE
/forget KEY
/context
/stats
/help
/quit
```

Supported expert behavior includes arithmetic expressions, distance/time proportion problems in either word order, premise-based syllogisms with changed subjects and novel relations, selected factual lookups, C++ snippets and debugging guidance, and bounded in-process key-value memory. It does not provide general neural-network inference, web access, trained weights, or a Python runtime.

The generated catalog is used for deterministic parity dispatch. Its numeric suffix is not a confidence score or an explanation of the selected expert rule.

## Verification

See [the model card](MODEL_CARD_32GB.md), [build guide](docs/BUILD32.md), [full test log](benchmarks32/full_test_results.txt), and [three-generation benchmark results](benchmarks/family_results_all.txt).
