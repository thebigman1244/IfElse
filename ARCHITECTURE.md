# Large Conditional Models

A full IfElse reply can carry two independent results. The engine chooses the words. A compiled C++ function turns the same prompt into a 64-bit integer. The CLI appends the integer to the reply.

![In Expert, a conversation rule selects the greeting. A separate hash routes hello to module 5,061 in shard 12.](docs/assets/architecture.svg)

## Trace one prompt

Run `hello` from each [release directory](docs/INSTALL.md). Foundation and Reasoning look up the same greeting. Expert reaches its conversation rule first.

```console
$ ./ifelse-3gb hello
Hello. You have entered a program made mostly of decisions. [full-catalog module=691 result=389926822571826123 else]
$ ./ifelse-14gb hello
Hello. You have entered a program made mostly of decisions. [full-catalog module=2282 result=6801485149279537125 else]
$ ./ifelse-32gb hello
Hello. I am ready to branch on your behalf. [full-catalog module=5061 result=6129220419403068229 else]
```

The suffix comes from the original trimmed bytes, with case preserved. All three engines perform the following operations with unsigned 64-bit wraparound.

```text
h = initial_hash
for each byte b in prompt:
    h = (h XOR b) × 1099511628211
module = h mod module_count
value  = h XOR (h >> 17) XOR 0x9e3779b9
result = catalog(module, value)
```

| Input to dispatch | Foundation | Reasoning | Expert |
|---|---:|---:|---:|
| Initial hash | 1469598103 | 14695981039 | 14695981039 |
| Module count | 2,382 | 2,779 | 6,352 |
| Module selected for `hello` | 691 | 2,282 | 5,061 |
| Value passed to that module | 5759577057490762010 | 10052854855442794772 | 10052854855442794772 |

Reasoning and Expert start with the same hash seed. Their module counts differ, so the same value reaches two different functions. Replay the dispatches without running the language rules.

```console
$ ./ifelse-3gb --catalog 691 5759577057490762010
module=691 value=5759577057490762010 result=389926822571826123
$ ./ifelse-14gb --catalog 2282 10052854855442794772
module=2282 value=10052854855442794772 result=6801485149279537125
$ ./ifelse-32gb --catalog 5061 10052854855442794772
module=5061 value=10052854855442794772 result=6129220419403068229
```

Even results print `if`, odd results print `else`. This label reports parity. It carries no information about confidence, correctness or the last branch taken.

## Response selection

[Foundation](src/engine.cpp) tries arithmetic, then lookup, then a conversational fallback. [Reasoning](src14/engine.cpp) checks for session commands, code requests and reasoning patterns before that sequence. Both return successful arithmetic immediately. Their lookup path checks [2,048 synthetic phrases](src/knowledge_catalog.cpp) before scanning the curated keys in order. The first substring match wins.

[Expert](src32/engine.cpp) handles session commands first. It then calls [a second set of rules](src32/expert.cpp) before falling back to the earlier patterns. This changes both the selected text and when the catalog runs.

| Input to Expert | First matching operation | Catalog call |
|---|---|---|
| `remember my pet is Milo` | Store a value for this process | No |
| `(8+4)*2` | Evaluate the expression and record the topic | Yes |
| `--calc '(8+4)*2'` | Call the shared [calculator](src/calculator.cpp) directly | No |
| `All feps are vops. Lin is a fep.` | Match the two premises and form a conclusion | Yes |
| `--reason 'All feps are vops. Lin is a fep.'` | Call the reasoning method directly | No |
| `/fact capital of Italy` | Route the topic through ordinary chat | Yes |
| `--fact 'capital of Italy'` | Search the expert fact table first | No |

The distinction between interactive `/fact` and shell `--fact` applies to [Foundation](src/main.cpp), [Reasoning](src14/main.cpp) and [Expert](src32/main.cpp). The calculator uses double precision, observes operator precedence and rejects division or remainder by zero.

Reasoning keeps four named value slots. Expert normalizes arbitrary keys and accepts up to 128 of them. Each engine also keeps its last matched topic separately. See the [Reasoning](README_14GB.md) and [Expert](README_32GB.md) sessions for examples.

## Inside a module

The [generator](tools/generate.cpp) emits complete functions until their source files meet the decimal byte target. The module count excludes headers, dispatchers and smoke tests. Each function initializes state from its input, mixes in a constant at each rule, then evaluates up to seven predicates followed by a default `else`. Each selected arm updates state using XOR or multiplication followed by addition. A final XOR produces the return value.

One detail matters when interpreting scale. In [Foundation module 0](generated/cpp/module_00000.cpp), the first predicate is

```cpp
(x + 0x6daa1374U) % 0x0be18d25U == 0xaa1906d6U
```

The target exceeds the divisor, so this equality can never hold. The generator issues the constants independently of the remainder range. Counting distinct rule bodies measures source volume. It cannot establish that every branch is reachable, much less that the model has learned a corresponding number of facts.

## Dispatch and memory

![The 3.56 GB Foundation catalog spans one library. Reasoning splits 16.61 GB across eight shards. Expert splits 37.97 GB across sixteen.](docs/assets/shards.svg)

| Build | Catalog organization | Loading behavior |
|---|---|---|
| Compact | [Stub](src/catalog_stub.cpp) with zero modules | Keeps the language rules and omits numeric suffixes |
| Foundation | [One library](src/catalog_dynamic.cpp) with 2,382 modules | Resolves count and dispatch symbols on first use and keeps the handle open |
| Reasoning | [Eight libraries](src14/catalog_dynamic.cpp) with 347 or 348 modules each | Maps global IDs to shard offsets, closes the previous handle on a switch and loads the requested shard |
| Expert | [Sixteen libraries](src32/catalog_dynamic.cpp) with 397 modules each | Uses the same single-handle strategy with a new offset table |

For `hello`, Reasoning selects module 2,282 in shard 06, which starts at 2,085. The loader calls local module 197. Expert selects module 5,061 in shard 12, which starts at 4,764. It calls local module 297.

Repeating the request reuses the open handle. Switching shards can incur loading costs and page faults. In the [command order experiment](benchmarks/evaluation/LOCALITY.md), 128 Expert calls took a median 15.63 ms grouped by shard and 74.40 ms alternating between shards 00 and 15.

The [Reasoning](benchmarks14/source_manifest.txt) and [Expert](benchmarks32/source_manifest.txt) launchers know their module ranges before opening a library. Their `--stats` output alone cannot confirm that all shards load. A failed load can print a diagnostic to standard error and return a numeric zero. Verify the packaged checksums and compare known answers when checking an installation.

## Reproduction

The [Foundation](tests/full_catalog_selftest.cpp), [Reasoning](tests14/full_catalog_selftest.cpp) and [Expert](tests32/full_catalog_selftest.cpp) self-tests call every module twice with input `42`, accumulate a checksum and check the greeting against direct dispatch. This tests repeatability at one input per module. The [behavioral evaluation](benchmarks/evaluation/README.md) scores the text separately.

[Foundation build](docs/BUILD.md) · [Reasoning build](docs/BUILD14.md) · [Expert build](docs/BUILD32.md) · [Conditional scaling](docs/SCALING.md) · [Optional budget tool](docs/API_BUDGET.md)
