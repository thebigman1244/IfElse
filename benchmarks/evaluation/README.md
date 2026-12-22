# Behavioral evaluation

[Four-model results](../../benchmarks70/evaluation_v4.json) · [Runner](evaluate.py) · [Scoring tests](test_evaluate.py) · [Command order test](LOCALITY.md) · [Leaderboard](../README.md)

A bike covers 47 miles in 2 hours. How far in 7 hours?

Reasoning, Expert and Frontier all return **164.5 miles**. Start with “In 2 hours a bike covers 47 miles” and [Reasoning](../../src14/engine.cpp) divides the first number by the second, returning **0.297872340426 miles**. [Expert](../../src32/expert.cpp) and [Frontier](../../src70/expert.cpp) both recognize the hours and still return **164.5 miles**.

## Protocol 1

The table shows passes per task on four full macOS ARM64 builds. Foundation lacks `--reason`, so the runner marks those 15 cases unsupported. All four accept the chat prompts.

| Task | Foundation | Reasoning | Expert | Frontier |
|:--|--:|--:|--:|--:|
| Stored facts, exact reply | 4/4 | 4/4 | 4/4 | 4/4 |
| Arithmetic expressions | 6/6 | 6/6 | 6/6 | 6/6 |
| Invalid expressions, expected diagnostic | 3/3 | 3/3 | 3/3 | 3/3 |
| Distance first, then time | Unsupported | 4/4 | 4/4 | 4/4 |
| Time first, then distance | Unsupported | 0/4 | 4/4 | 4/4 |
| Stock conclusion about Tom | Unsupported | 1/1 | 1/1 | 1/1 |
| Same premise, different subject | Unsupported | 0/3 | 3/3 | 3/3 |
| New relations with invented nouns | Unsupported | 0/3 | 3/3 | 3/3 |
| Recall, overwrite and deletion in chat | 0/4 | 4/4 | 4/4 | 4/4 |
| **Passed out of 32** | **13** | **22** | **32** | **32** |

The stock case says “All cats are mammals. Tom is a cat.” Replacing Tom with Mira, Lin or Ivo still produces a conclusion about Tom in Reasoning. Expert and Frontier extract the name. Given “All vops are mips. Mira is a vop.” both conclude “Mira is a mip.”

The [two-model](results.json), [three-model](results-v3.json) and [four-model](../../benchmarks70/evaluation_v4.json) records use identical prompts. Every returning launcher reproduced its earlier transcript and score. Expert already passed all 32 cases before Frontier shipped. This public suite can detect regressions in those examples but has no remaining points to award for improvements.

### Put the question first

One of the [five separate release probes](../../benchmarks70/README.md) moves the target time to the beginning. The [Expert transcript](../../benchmarks70/v4-run-verified/IfElse-32GB.probes.txt) gives 13.4285714286 miles. Frontier handles this wording.

```console
$ ./build70/ifelse-70gb --reason 'How far in 7 hours if a bike covers 47 miles in 2 hours?'
Step 1: speed = 47 / 2 = 23.5 miles per hour. Step 2: distance = 23.5 * 7 = 164.5 miles.
```

Move “in 7 hours” ahead of “how far” in an additional, unscored check.

```console
$ ./build70/ifelse-70gb --reason 'In 7 hours, how far does a bike go if it covers 47 miles in 2 hours?'
Step 1: speed = 47 / 7 = 6.71428571429 miles per hour. Step 2: distance = 6.71428571429 * 2 = 13.4285714286 miles.
```

The correct distance is still 164.5 miles. The [travel rule](../../src70/expert.cpp) takes the first quantity in hours after “how far” as the target. That selects 2 hours in the second prompt and leaves 7 hours for the divisor.

## Reproduce

Use Python 3.9 or newer. The evaluator uses only the standard library. Run from the repository root with existing full builds.

```sh
python3 -B benchmarks/evaluation/test_evaluate.py
python3 -B benchmarks/evaluation/evaluate.py \
  build/ifelse-full build14/ifelse-14gb build32/ifelse-32gb build70/ifelse-70gb > run.json
```

To test one model, pass just its launcher path. For [installed releases](../../docs/INSTALL.md), keep each launcher with its own libraries. Frontier requires the complete build for this protocol. The compact download has zero catalog modules. The runner ignores `IFELSE_CATALOG_PATH`. It checks the version, positive module count and module 0 response format before scoring. Verify the installation separately.

The report stores the ordered prompts, expected replies and one outcome per case per binary. Match `cases[i]` to `models[j].outcomes[i]`. Each model record includes the version, SHA-256 of the launcher, module count and per-task counts. Print scores from a fresh run with this command.

```sh
python3 -c 'import json
for model in json.load(open("run.json"))["models"]:
    print(model["version"])
    for task, counts in model["summary"].items():
        print(" ", task, counts)'
```

## Scoring

- Each prompt starts a fresh process. Chat turns share one process within a single case. Only the final reply counts.
- The runner uses the slash commands advertised by `--help` to detect corresponding CLI options. This prevents Foundation from treating an unknown flag as conversational input. Unsupported cases remain visible in the report.
- The evaluator compares stripped line endings and exact text. For rate problems it accepts a bare distance in miles or the final value in the two-step format. For conclusions it compares the full answer after the last `Therefore, ` or the entire reply, ignoring one final period. It does not grade intermediate steps. Equivalent answers in an unrecognized format can fail.
- A timeout of 30 seconds per process, a nonzero exit or any standard error aborts the run with status 2. A completed evaluation exits 0 even when a model answers incorrectly.
- Keep the case set, output grammar and scoring rules fixed. If the interface or rubric changes, increment the protocol version and rerun all baselines before comparing scores. Preserve the original JSON.
