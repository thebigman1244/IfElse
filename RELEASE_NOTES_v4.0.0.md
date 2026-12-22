# IfElse-70GB · Frontier Edition

Frontier completes the four-generation IfElse family. Its router scores five handlers. On a tie or an unmatched prompt, the full build consults one of 8,588 compiled modules to decide which handler to try first.

## Start on Apple silicon

The [compact package](https://github.com/thebigman1244/IfElse/releases/download/v4.0.0/ifelse-70gb-v4.0.0-macos-arm64-compact.tar.gz) is 478,501 bytes. It runs offline with the text rules and a catalog stub. Allow 1 GiB free for the installer.

```sh
curl -fL -o ifelse-install.sh https://raw.githubusercontent.com/thebigman1244/IfElse/main/install.sh
bash ifelse-install.sh frontier-compact
./ifelse-70gb/ifelse-70gb
```

Try `/reason How far in 7 hours if a bike covers 47 miles in 2 hours?` and expect 164.5 miles. Type `/help` for commands or `/quit` to exit.

## Build the full catalog

Choose a separate working directory with **300 GiB free**, Xcode Command Line Tools and several hours available. The [source generator](https://github.com/thebigman1244/IfElse/releases/download/v4.0.0/ifelse-70gb-v4.0.0-source-generator.tar.gz) is 640,216 bytes. The installer generates the modules, verifies their hashes and builds 64 libraries locally. The release has no precompiled full catalog.

```sh
curl -fL -o ifelse-install.sh https://raw.githubusercontent.com/thebigman1244/IfElse/main/install.sh
bash ifelse-install.sh frontier
./ifelse-70gb/ifelse-70gb --catalog 0 42
```

Expect `module=0 value=42 result=16070563979273024272`. See [build and recovery](https://github.com/thebigman1244/IfElse/blob/main/docs/BUILD70.md) or [verify both archives](https://github.com/thebigman1244/IfElse/blob/main/docs/RELEASE70.md).

**Manifest correction.** The original archives carry two stale header fields. The actual generator is `tools/generate70.cpp` and the shard count is 64. The [corrected manifest](https://github.com/thebigman1244/IfElse/blob/main/benchmarks70/source_manifest.txt) retains all 64 range rows and all 8,588 module hashes.

## Reference results

The full build contains 70,002,325,252 bytes of generated C++ and 72,889,399,840 bytes of libraries. The self-test visited every module twice with checksum `12643193137440655741`. The last resumed compilation took 6,128 seconds after two earlier stops.

Frontier and Expert each passed the 32 standard checks. Frontier passed 5/5 additional probes against Expert’s 4/5. The gain came from parsing the target time in a rate question. Both the corrected answer and a remaining word-order failure appear in the [evaluation](https://github.com/thebigman1244/IfElse/blob/main/benchmarks/evaluation/README.md).

[Model card](https://github.com/thebigman1244/IfElse/blob/main/MODEL_CARD_70GB.md) · [Worked examples](https://github.com/thebigman1244/IfElse/blob/main/README_70GB.md) · [Four-model results](https://github.com/thebigman1244/IfElse/blob/main/benchmarks/README.md) · [Scaling laws](https://github.com/thebigman1244/IfElse/blob/main/docs/SCALING.md)
