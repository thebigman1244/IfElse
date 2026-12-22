# IfElse-70GB · Frontier Edition

Frontier is the fourth IfElse generation: a large conditional catalog with a separate conditional router and lazy-loaded expert libraries. It runs locally on Apple silicon without trained weights or runtime inference services.

## Try the compact engine

```sh
make -f Makefile70 compact
./build70/ifelse-70gb-compact --calc '(8+4)*2'
./build70/ifelse-70gb-compact --fact 'capital of Germany'
./build70/ifelse-70gb-compact --reason 'All feps are vops. Lin is a fep.'
```

Expected results are `24`, `The capital of Germany is Berlin.`, and a conclusion that `Lin is a vop`.

## Build the complete catalog

```sh
make -f Makefile70 build70/generate
tools/generate70.sh
IFELSE_BUILD_JOBS=4 IFELSE_CATALOG_BATCH_SIZE=32 make -f Makefile70 full
./build70/ifelse-70gb --stats
```

The full source target is 70,000,000,000 bytes. The reference generation produced 70,002,325,252 bytes in 8,588 modules and 64 shard dispatchers. See [the build guide](docs/BUILD70.md) for resource guards, logs and reproduction details.

## Router and memory

Ordinary text is scored for conversation, knowledge, mathematics, programming and reasoning experts. Ties and unmatched prompts use a deterministic catalog result as a tie-breaker or fallback route. Explicit `remember`, `forget`, and recall commands are handled before routing and remain in process memory.

```console
remember my name is Ada
what is my name
/quit
```

The reply includes `Your name is Ada.` The catalog suffix is a parity/dispatch trace, not a confidence score.

## Known limitations

This is a rule-based parody, not a general AI system. The generated modules do not contain 70 billion facts. Knowledge and code answers come from fixed tables, reasoning covers supported patterns, and memory lasts only for the current process. Frontier handles the tested target-time-first rate wording and unit conversions; earlier generations retain their documented failures. See [the model card](MODEL_CARD_70GB.md) and [evaluation protocol](benchmarks70/README.md) for measured results.

The compact archive omits the full catalog. The complete model requires local generation and compilation; no large generated source tree is hidden in Git or GitHub's automatic source archive.
