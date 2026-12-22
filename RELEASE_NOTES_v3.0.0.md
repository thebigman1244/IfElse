# IfElse-32GB · Expert Edition

Expert adds rules for time-first word problems, written numbers, single-premise deductions, factual lookups and debugging prompts. A session can remember up to 128 keys. The 16 libraries supply the numeric trace alongside a reply. The text engine runs offline without trained weights.

## Install on Apple silicon

Allow **56 GiB free** during installation. The installer fetches 27 macOS parts (14.40 GB), checks the combined archive and tests each shard.

```sh
curl -fL -o ifelse-install.sh https://raw.githubusercontent.com/thebigman1244/IfElse/main/install.sh
bash ifelse-install.sh expert
./ifelse-32gb/ifelse-32gb --reason 'All feps are vops. Lin is a fep.'
./ifelse-32gb/ifelse-32gb
```

The conclusion is `Lin is a vop.` Type `/help` for commands or `/quit` to exit.

For [offline installation](https://github.com/thebigman1244/IfElse/blob/main/docs/INSTALL.md#manual-downloads-and-offline-installation), download the macOS parts through `.part_ba` and `SHA256SUMS`. For a [full source build](https://github.com/thebigman1244/IfElse/blob/main/docs/INSTALL.md#expert-source-archive), use the 35 custom source parts through `.part_bi`, `SOURCE_SHA256SUMS` and `ARCHIVE_SHA256SUMS`. The automatic GitHub snapshots omit the Expert catalog.

## Measurements

The generator produced 32,002,640,048 bytes of C++ across 6,352 modules. The recorded build took 7,470 seconds and produced 37,969,005,664 bytes of libraries. The full sweep checked every module twice at input 42 and recorded checksum `16421345474301398368`.

Expert passed 15/15 release checks, compared with 8/15 for Reasoning and 6/15 for Foundation. On the separate 32-case evaluation it solved four time-first rate problems that Reasoning missed. The target time still has to come last. These public examples measure specific rules.

[Model card](https://github.com/thebigman1244/IfElse/blob/main/MODEL_CARD_32GB.md) · [Examples](https://github.com/thebigman1244/IfElse/blob/main/README_32GB.md) · [Benchmarks](https://github.com/thebigman1244/IfElse/blob/main/benchmarks/README.md) · [Verify assets](https://github.com/thebigman1244/IfElse/blob/main/docs/RELEASE32.md) · [Reasoning v2](https://github.com/thebigman1244/IfElse/releases/tag/v2.0.0) · [Foundation v1](https://github.com/thebigman1244/IfElse/releases/tag/v1.0.0)
