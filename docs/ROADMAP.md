# IfElse roadmap

[Releases](https://github.com/thebigman1244/IfElse-3GB/releases) · [Changelog](../CHANGELOG.md) · [Evaluation protocol](../benchmarks/FAMILY.md)

| Generation | Status | Evidence |
|---|---|---|
| IfElse-3GB · Foundation | Released | [v1.0.0](../RELEASE_NOTES_v1.0.0.md) · single catalog |
| IfElse-14GB · Reasoning | Released | [v2.0.0](../RELEASE_NOTES_v2.0.0.md) · eight shards |
| IfElse-32GB | Planned | No release assets or measurements |
| IfElse-70GB | Planned | No release assets or measurements |

The planned names indicate source-size targets. Their runtime features, hardware requirements, packaging and release dates remain open.

## Questions for the next generation

1. **Where does a shard switch become expensive?** Compare repeated calls, sequential sweeps and alternating shards under the same compiler and cache conditions.
2. **What does another gigabyte buy?** Hold the text engine fixed. Vary module count and rules per module separately, then report source bytes, compile time, disk use, latency and peak resident memory.
3. **Which rules generalize?** Test unseen names, reordered quantities and unsupported units. Publish failures alongside exact answers and keep the original ten cases for continuity.

Before listing a generation as released, publish its source provenance, tested platform, verified downloads, known answers, complete module sweep and comparable measurements. Report interrupted builds separately from clean runs.
