# Model roadmap

| Generation | Status | Available evidence |
|---|---|---|
| IfElse-3GB · Foundation | [Released](https://github.com/thebigman1244/IfElse/releases/tag/v1.0.0) | [Model card](../MODEL_CARD.md), single catalog |
| IfElse-14GB · Reasoning | [Released](https://github.com/thebigman1244/IfElse/releases/tag/v2.0.0) | [Model card](../MODEL_CARD_14GB.md), eight shards |
| IfElse-32GB · Expert | [Released](https://github.com/thebigman1244/IfElse/releases/tag/v3.0.0) | [Model card](../MODEL_CARD_32GB.md), sixteen shards |
| IfElse-70GB · Frontier | Planned | No build, downloads or measurements published |

Frontier’s 70 GB refers to a target for generated C++ source. Hardware requirements, features and release date remain open.

## Questions for Frontier

**Which time is the question asking about?** Expert solved all eight [paired rate problems](../benchmarks/evaluation/README.md). Moving the target time to the beginning still changes the result. Keep the original pairs and test target placement, extra quantities and unit conversions separately.

**When should a rule decline to answer?** Expert handles invented nouns with regular plurals. [Irregular plurals and missing facts](../README_32GB.md) expose two different failure modes. Record explicit refusals and unrelated replies separately.

**What does another shard cost?** Hold the compiler, engine and seed fixed. Vary module count independently from rules per module. Repeat the [grouped and alternating workload](../benchmarks/evaluation/LOCALITY.md), then measure random access separately. Report clean and resumed compilation times separately.

## Release criteria

Publish source, binaries, hashes, model card and reproduction instructions. Record the tested hardware, run the complete module sweep and repeat the protocols on the released models alongside the candidate. Keep historical reports available when changing the scoring rules.
