# Model roadmap

The four-generation series is complete. All four releases run locally on Apple silicon.

| Release | Model | What changed |
|---|---|---|
| [v1.0.0](https://github.com/thebigman1244/IfElse/releases/tag/v1.0.0) | [Foundation](../MODEL_CARD.md) | One library, a calculator and a fixed knowledge table |
| [v2.0.0](https://github.com/thebigman1244/IfElse/releases/tag/v2.0.0) | [Reasoning](../MODEL_CARD_14GB.md) | Eight shards, word problems, C++ examples and session state |
| [v3.0.0](https://github.com/thebigman1244/IfElse/releases/tag/v3.0.0) | [Expert](../MODEL_CARD_32GB.md) | Sixteen shards, supplied premises and named memory keys |
| [v4.0.0](https://github.com/thebigman1244/IfElse/releases/tag/v4.0.0) | [Frontier](../MODEL_CARD_70GB.md) | 64 shards, wider constants and catalog-assisted routing |

## Maintenance priorities

**Preserve the measurements.** Keep the [32-case protocol](../benchmarks/evaluation/README.md) fixed. Report changed scoring rules or additional questions as separate series. Keep failed replies available alongside successful ones.

**Test composition.** Frontier can convert minutes to hours in isolation. A travel problem involving both units can still fail. Keep [the counterexample](../README_70GB.md) when changing the rate parser.

**Check recovery.** Verify the [release inventories](RECOVERY.md), compare newly generated modules to published hashes and exercise the complete catalog before publishing replacement measurements. Record interrupted compilation separately from clean builds.

[Scaling analysis](SCALING.md) · [Changelog](../CHANGELOG.md)
