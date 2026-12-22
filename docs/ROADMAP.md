# Model roadmap

| Generation | Status | Available evidence |
|---|---|---|
| IfElse-3GB · Foundation | [Released](https://github.com/thebigman1244/IfElse/releases/tag/v1.0.0) | [Model card](../MODEL_CARD.md), single catalog |
| IfElse-14GB · Reasoning | [Released](https://github.com/thebigman1244/IfElse/releases/tag/v2.0.0) | [Model card](../MODEL_CARD_14GB.md), eight shards |
| IfElse-32GB | Planned | No build or measurements published |
| IfElse-70GB | Planned | No build or measurements published |

The planned sizes are targets for generated C++ source. Hardware requirements, release dates and features remain open.

## Questions for the next build

**Can the engine identify quantities by unit?** The [paired rate problems](../benchmarks/evaluation/README.md) exposed an assumption about word order. Keep those eight prompts unchanged. Test new units and extra quantities in a separate series.

**Does a rule use the supplied premise?** Compare the current stock conclusion against substitutions of the subject and relation. Report the exact output for each failure. Separate retrieval from deductions on unfamiliar terms.

**What does a larger catalog cost?** Hold compiler, engine and seed fixed. Vary the number of modules independently from the number of rules within a module. Repeat the [grouped and alternating workload](../benchmarks/evaluation/LOCALITY.md), then measure random access separately. Report clean and resumed compilation times separately.

## Release criteria

A generation moves to released when the source, binaries, hashes, model card and reproduction instructions are public. Record the tested hardware, run the complete module sweep and repeat the published protocols on the existing models alongside the candidate. Keep historical reports available when changing the scoring rules.
