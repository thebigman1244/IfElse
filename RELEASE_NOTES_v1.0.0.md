# IfElse-3GB · Foundation

**v1.0.0** · macOS on Apple silicon · MIT

Foundation pairs a local arithmetic and lookup engine with a single compiled library. Ordinary text replies include a reproducible integer from one of 2,382 generated functions. Direct dispatch exposes the same functions through `--catalog`.

## Install

Allow 6 GiB free. From a writable folder, download the [installer](https://github.com/thebigman1244/IfElse/blob/main/install.sh) and run it.

```sh
curl -fL https://raw.githubusercontent.com/thebigman1244/IfElse/main/install.sh -o ifelse-install.sh
bash ifelse-install.sh foundation
./ifelse-3gb/ifelse-3gb
```

## Manual installation

Save the [binary archive](https://github.com/thebigman1244/IfElse/releases/download/v1.0.0/ifelse-3gb-v1.0.0-macos-arm64.tar.gz) and [SHA256SUMS](https://github.com/thebigman1244/IfElse/releases/download/v1.0.0/SHA256SUMS) together in a new folder. From that folder run

```sh
(
  set -e
  shasum -a 256 -c SHA256SUMS
  tar -xzf ifelse-3gb-v1.0.0-macos-arm64.tar.gz
  cd ifelse-3gb-v1.0.0-macos-arm64
  shasum -a 256 -c SHA256SUMS
  ./ifelse-3gb --catalog 0 42
)
```

Expect `module=0 value=42 result=17780631814432537083`. Keep the launcher beside `libifelse_catalog.dylib`.

Archive SHA-256 is `02dea22bbd8eb2ba6772dc5bc7997b750209a3866578db7faa1b4cd0580b53a7`.

## Evaluation

The [behavioral comparison](https://github.com/thebigman1244/IfElse/blob/main/benchmarks/evaluation/README.md) reports stored lookup, arithmetic, session recall and changes to the wording of a problem separately. The [command order test](https://github.com/thebigman1244/IfElse/blob/main/benchmarks/evaluation/LOCALITY.md) measures how the catalog handles alternating requests.

## Verification

- 3,000,460,098 bytes of [generated module source](https://github.com/thebigman1244/IfElse/tree/v1.0.0/generated/cpp) and 3,559,799,376 bytes of compiled library.
- 40 curated lookup entries and 2,048 synthetic fixtures. Each request is independent.
- [Complete sweep](https://github.com/thebigman1244/IfElse/blob/v1.0.0/benchmarks/full_test_results.txt) checksum `4395663707413328957`.
- [Original run](https://github.com/thebigman1244/IfElse/blob/v1.0.0/benchmarks/full_results.txt) measured 31,828.6 repeated greetings/s. Use the later [family leaderboard](https://github.com/thebigman1244/IfElse/blob/main/benchmarks/README.md) for comparisons across releases.

[Model card](https://github.com/thebigman1244/IfElse/blob/main/MODEL_CARD.md) · [Installation help](https://github.com/thebigman1244/IfElse/blob/main/docs/INSTALL.md)
