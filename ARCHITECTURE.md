# Large Conditional Models

A full IfElse reply can carry two results. Handwritten rules supply the words. A compiled C++ function turns the same prompt into a 64-bit integer. In the first three generations the integer appears only in the trace. In Frontier it can also select the first set of rules to try.

![In Frontier, hello selects the conversation handler. A separate hash sends the same prompt to module 7,057 in shard 52.](docs/assets/architecture.svg)

## Trace one prompt

Run `hello` from each [full installation](docs/INSTALL.md). Foundation and Reasoning look up the same greeting. Expert reaches its conversation rule first. Frontier assigns four points to conversation and zero to its other handlers.

```console
$ ./ifelse-3gb hello
Hello. You have entered a program made mostly of decisions. [full-catalog module=691 result=389926822571826123 else]
$ ./ifelse-14gb hello
Hello. You have entered a program made mostly of decisions. [full-catalog module=2282 result=6801485149279537125 else]
$ ./ifelse-32gb hello
Hello. I am ready to branch on your behalf. [full-catalog module=5061 result=6129220419403068229 else]
$ ./ifelse-70gb hello
Hello. I am ready to branch on your behalf. [full-catalog module=7057 result=2846940153999434128 if]
```

The suffix comes from the original trimmed bytes, with case preserved. All four engines perform the following operations with unsigned 64-bit wraparound.

```text
h = initial_hash
for each byte b in prompt:
    h = (h XOR b) × 1099511628211
module = h mod module_count
value  = h XOR (h >> 17) XOR 0x9e3779b9
result = catalog(module, value)
```

| Model | Initial hash | Modules | Selected ID | Value for `hello` |
|---|---:|---:|---:|---:|
| Foundation | 1469598103 | 2,382 | 691 | 5759577057490762010 |
| Reasoning | 14695981039 | 2,779 | 2,282 | 10052854855442794772 |
| Expert | 14695981039 | 6,352 | 5,061 | 10052854855442794772 |
| Frontier | 14695981039 | 8,588 | 7,057 | 10052854855442794772 |

Reasoning, Expert and Frontier start with the same hash seed. Their module counts differ, so the same value reaches three different functions. Replay the dispatches without running the language rules.

```console
$ ./ifelse-3gb --catalog 691 5759577057490762010
module=691 value=5759577057490762010 result=389926822571826123
$ ./ifelse-14gb --catalog 2282 10052854855442794772
module=2282 value=10052854855442794772 result=6801485149279537125
$ ./ifelse-32gb --catalog 5061 10052854855442794772
module=5061 value=10052854855442794772 result=6129220419403068229
$ ./ifelse-70gb --catalog 7057 10052854855442794772
module=7057 value=10052854855442794772 result=2846940153999434128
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

The distinction between interactive `/fact` and shell `--fact` applies to [Foundation](src/main.cpp), [Reasoning](src14/main.cpp), [Expert](src32/main.cpp) and [Frontier](src70/main.cpp). The calculator uses double precision, observes operator precedence and rejects division or remainder by zero.

Reasoning keeps four named value slots. Expert and Frontier normalize arbitrary keys and accept up to 128 of them. Each engine also keeps its last matched topic separately. See the [Reasoning](README_14GB.md), [Expert](README_32GB.md) and [Frontier](README_70GB.md) sessions for examples.

## Frontier routing

The [Frontier engine](src70/engine.cpp) handles session commands before routing ordinary text. Its [router](src70/router.cpp) lowercases a copy of the prompt for matching. Each handler earns its score once if any of its tests succeeds. Repeating a keyword earns no extra points.

| ID | Handler | Score | Example triggers |
|---:|---|---:|---|
| 0 | Conversation | 4 | `hello`, `who are you` |
| 1 | Knowledge | 5 | `capital`, `gravity` |
| 2 | Mathematics | 6 | Numeric expression, `multiply` |
| 3 | Programming | 7 | `factorial`, `memory leak` |
| 4 | Reasoning | 6 | `how far`, `convert` |

When one handler wins, it gets the first attempt. Only mathematics and reasoning can tie for a positive lead. The full build uses the catalog result modulo two to choose between them in ID order. With all scores zero it uses the result modulo five. The compact build takes the first tied handler or defaults to conversation when all scores are zero.

If the first attempt yields no answer, the engine tries the [expert rules](src70/expert.cpp), fact lookup, reasoning, code and finally chat. The conversation handler always has a fallback line, so a conversation match can prevent later lookups.

Consider the single word `recursion`. All five scores are zero. The catalog call behind the full response can be replayed directly.

```console
$ ./ifelse-70gb --catalog 5705 7314716868842185714
module=5705 value=7314716868842185714 result=17398045535496296116
```

The remainder on division by five is **1**. The full engine retrieves a definition from the knowledge table. The compact engine starts with conversation and gives a fallback reply. The [two transcripts](README_70GB.md#compare-compact-and-full-routing) show how to retrieve the same definition directly from either build.

For a tie or an unscored input, the full engine calls the same module twice, once to route and once to print the suffix. The [timed greeting](benchmarks/family_bench.cpp) has a clear winner and makes only the suffix call.

## Inside a module

The [original generator](tools/generate.cpp) and [Frontier generator](tools/generate70.cpp) emit complete functions until their source files meet the decimal byte target. Frontier writes 64-bit constants in place of the earlier 32-bit constants. That increases the source occupied by a single rule even with the same eight arms. The module count excludes headers, dispatchers and smoke tests. Each function initializes state from its input, mixes in a constant at each rule, then evaluates up to seven predicates followed by a default `else`. Each selected arm updates state using XOR or multiplication followed by addition. A final XOR produces the return value.

One detail matters when interpreting scale. In [Foundation module 0](generated/cpp/module_00000.cpp), the first predicate is

```cpp
(x + 0x6daa1374U) % 0x0be18d25U == 0xaa1906d6U
```

The target exceeds the divisor, so this equality can never hold. The generator issues the constants independently of the remainder range. Counting distinct rule bodies measures source volume. It cannot establish that every branch is reachable, much less that the model has learned a corresponding number of facts.

## Dispatch and memory

![The 3.56 GB Foundation catalog spans one library. Reasoning splits 16.61 GB across eight shards. Expert splits 37.97 GB across sixteen. Frontier splits 72.89 GB across 64.](docs/assets/shards.svg)

| Build | Catalog organization | Loading behavior |
|---|---|---|
| Compact | [Stub](src/catalog_stub.cpp) with zero modules | Keeps the language rules and omits numeric suffixes |
| Foundation | [One library](src/catalog_dynamic.cpp) with 2,382 modules | Resolves count and dispatch symbols on first use and keeps the handle open |
| Reasoning | [Eight libraries](src14/catalog_dynamic.cpp) with 347 or 348 modules each | Maps global IDs to shard offsets, closes the previous handle on a switch and loads the requested shard |
| Expert | [Sixteen libraries](src32/catalog_dynamic.cpp) with 397 modules each | Uses the same single-handle strategy with a new offset table |
| Frontier | [64 libraries](src70/catalog_dynamic.cpp) with 134 or 135 modules each | Opens one shard at a time for routing, direct calls and traces |

For `hello`, Reasoning selects module 2,282 in shard 06, which starts at 2,085. The loader calls local module 197. Expert selects module 5,061 in shard 12, which starts at 4,764. It calls local module 297. Frontier selects module 7,057 in shard 52, which starts at 6,980. It calls local module 77.

Repeating the request reuses the open handle. Switching shards can incur loading costs and page faults. In the [command order experiment](benchmarks/evaluation/LOCALITY.md), 128 Frontier calls took a median 28.07 ms grouped by shard and 106.35 ms alternating between shards 00 and 63.

The [Reasoning](benchmarks14/source_manifest.txt), [Expert](benchmarks32/source_manifest.txt) and [Frontier](benchmarks70/source_manifest.txt) launchers know their module ranges before opening a library. Their `--stats` output alone cannot confirm that all shards load. A failed load can print a diagnostic to standard error and return a numeric zero. Verify the packaged checksums and compare known answers when checking an installation.

## Reproduction

The [Foundation](tests/full_catalog_selftest.cpp), [Reasoning](tests14/full_catalog_selftest.cpp), [Expert](tests32/full_catalog_selftest.cpp) and [Frontier](tests70/full_catalog_selftest.cpp) self-tests call every module twice with input `42`, accumulate a checksum and check the greeting against direct dispatch. This tests repeatability at one input per module. The [behavioral evaluation](benchmarks/evaluation/README.md) scores the text separately.

[Foundation build](docs/BUILD.md) · [Reasoning build](docs/BUILD14.md) · [Expert build](docs/BUILD32.md) · [Frontier build](docs/BUILD70.md) · [Conditional scaling](docs/SCALING.md) · [Optional budget tool](docs/API_BUDGET.md)
