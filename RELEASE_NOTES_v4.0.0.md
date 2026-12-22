# IfElse-70GB Frontier Edition · v4.0.0

Frontier adds the fourth generation to the IfElse family with 8,588 generated modules, 70,002,325,252 bytes of module source, 64 lazy-loaded catalog shards, 64-bit generator constants, and a keyword/catalog conditional router.

The release includes the compact macOS ARM64 launcher and a deterministic source-generator archive. The complete 70 GB catalog is built locally; it is not included as an oversized GitHub source asset. Previous v1.0.0, v2.0.0 and v3.0.0 tags and release assets remain unchanged.

## Verification records

- [Build and reproduction guide](docs/BUILD70.md)
- [Model card](MODEL_CARD_70GB.md)
- [Four-generation evaluation protocol](benchmarks70/README.md)
- [Frontier worked examples](README_70GB.md)

The release archives contain SHA-256 manifests. The source generator uses seed `70000000000`; no neural networks, trained weights, Python runtime, or external inference are used by the model.

## Limits

The catalog is a conditional dispatch and routing workload, not a collection of 70 billion facts. Accuracy, startup, latency, memory and scaling results are reported from the actual four-generation runs. Known reasoning and coverage limitations remain documented rather than being hidden by the larger source size.
