# Behavioral evaluation

[32 cases and recorded outputs](results.json) · [Runner](evaluate.py) · [Scoring tests](test_evaluate.py) · [Command order test](LOCALITY.md) · [Leaderboard](../README.md)

A bike covers 47 miles in 2 hours. How far in 7 hours?

IfElse-14GB returns **164.5 miles**. Change the first sentence to “In 2 hours a bike covers 47 miles.” The same binary now returns **0.297872340426 miles**. The [rate rule](../../src14/engine.cpp) divides the first number by the second and multiplies by the third. Switching the first two quantities exposes the difference between applying a formula and recognizing what its inputs mean.

## Protocol 1

Each cell counts passes over the cases in that row. Both full builds ran on macOS ARM64. Foundation lacks the reasoning command, so the runner records those 15 cases as unsupported. Ordinary chat accepts the memory prompts in both builds.

| Task | IfElse-3GB | IfElse-14GB |
|:--|--:|--:|
| Stored facts, exact reply | 4/4 | 4/4 |
| Arithmetic expressions | 6/6 | 6/6 |
| Invalid expressions, expected diagnostic | 3/3 | 3/3 |
| Distance first, then time | Unsupported | 4/4 |
| Time first, then distance | Unsupported | 0/4 |
| Stored conclusion about Tom | Unsupported | 1/1 |
| Same premise, different subject | Unsupported | 0/3 |
| New relations with invented nouns | Unsupported | 0/3 |
| Recall, overwrite and deletion in chat | 0/4 | 4/4 |

The stock case says “All cats are mammals. Tom is a cat.” Replacing Tom with Mira, Lin or Ivo still produces a conclusion about Tom. The three invented relations supply the premise explicitly. For “All vops are mips. Mira is a vop.” the expected conclusion is “Mira is a mip.” Reasoning reports no matching rule.

These are public regression cases selected after reading the engines. The paired prompts test narrow changes in wording. They cannot estimate general reasoning ability or performance on unseen tasks. The [original ten command checks](../FAMILY.md) use a different scoring method and remain a separate historical record.

## Reproduce

Use Python 3.9 or newer. The evaluator uses only the standard library. Run from the repository root with existing full builds.

```sh
python3 -B benchmarks/evaluation/test_evaluate.py
python3 benchmarks/evaluation/evaluate.py build/ifelse-full build14/ifelse-14gb > run.json
```

For [installed releases](../../docs/INSTALL.md), pass the paths to the installed launchers instead. Keep each launcher with its own libraries. The runner ignores `IFELSE_CATALOG_PATH`. It checks the version, positive module count and module 0 response format before scoring. Use the release checksums to verify the entire installation.

The report stores the ordered prompts, expected replies and one outcome per case per binary. Match `cases[i]` to `models[j].outcomes[i]`. Each model record includes the version, SHA-256 of the launcher, module count and per-task counts. To print the scores from a fresh run, use

```sh
python3 -c 'import json
for model in json.load(open("run.json"))["models"]:
    print(model["version"])
    for task, counts in model["summary"].items():
        print(" ", task, counts)'
```

## Scoring and future releases

- Each prompt starts a fresh process. Chat turns share one process within a single case. Only the final reply counts.
- The runner uses the slash commands advertised by `--help` to detect corresponding CLI options. This prevents Foundation from treating an unknown flag as conversational input. Unsupported cases remain visible in the report.
- The evaluator compares stripped line endings and exact text. For rate problems it accepts a bare distance in miles or the final value in the two-step format. For conclusions it compares the full answer after the last `Therefore, ` or the entire reply, ignoring one final period. It does not grade intermediate steps. Equivalent answers in an unrecognized format can fail.
- A timeout of 30 seconds per process, a nonzero exit or any standard error aborts the run with status 2. A completed evaluation exits 0 even when a model answers incorrectly.
- Append another full launcher's path to the same command to compare more models. Keep the case set, output grammar and scoring rules fixed. If the interface or rubric changes, increment the protocol version and rerun all baselines before comparing scores. Preserve the original JSON.
