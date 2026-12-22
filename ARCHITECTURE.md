# Large Conditional Models

A full IfElse reply can carry two independent results. The engine chooses the words. A compiled C++ function turns the same prompt into a 64-bit integer. The CLI prints them on one line.

![A lookup selects the text. A separate hash routes hello to a compiled function in shard 06.](docs/assets/architecture.svg)

## Trace one prompt

Run `hello` from each [release directory](docs/INSTALL.md). Both engines find the same greeting in their handwritten tables.

```console
$ ./ifelse-3gb hello
Hello. You have entered a program made mostly of decisions. [full-catalog module=691 result=389926822571826123 else]
$ ./ifelse-14gb hello
Hello. You have entered a program made mostly of decisions. [full-catalog module=2282 result=6801485149279537125 else]
```

The suffix comes from the original trimmed bytes, with case preserved. Both engines perform the following operations with unsigned 64-bit wraparound.

```text
h = initial_hash
for each byte b in prompt:
    h = (h XOR b) × 1099511628211
module = h mod module_count
value  = h XOR (h >> 17) XOR 0x9e3779b9
result = catalog(module, value)
```

| Input to dispatch | Foundation | Reasoning |
|---|---:|---:|
| Initial hash | 1469598103 | 14695981039 |
| Module count | 2,382 | 2,779 |
| Module selected for `hello` | 691 | 2,282 |
| Value passed to that module | 5759577057490762010 | 10052854855442794772 |

Replay the two dispatches without running the language rules.

```console
$ ./ifelse-3gb --catalog 691 5759577057490762010
module=691 value=5759577057490762010 result=389926822571826123
$ ./ifelse-14gb --catalog 2282 10052854855442794772
module=2282 value=10052854855442794772 result=6801485149279537125
```

Even results print `if`, odd results print `else`. This label reports parity. It carries no information about confidence, correctness or the last branch taken.

## Response selection

[Foundation](src/engine.cpp) tries arithmetic, then lookup, then a conversational fallback. [Reasoning](src14/engine.cpp) checks for session commands, code requests and reasoning patterns before that sequence. Successful arithmetic and session operations return immediately. Ordinary fact, fallback, code and reasoning replies can carry a catalog suffix.

- The [calculator](src/calculator.cpp) parses expressions by recursive descent. It uses double precision, observes operator precedence and rejects division or remainder by zero.
- Lookup lowercases the topic, searches [2,048 synthetic phrases](src/knowledge_catalog.cpp), then scans curated keys in order. The first substring match wins.
- Reasoning keeps a map of remembered values and a separate last-topic string in one engine instance. The [usage guide](README_14GB.md) shows which turns update them.

Direct CLI options such as `--fact` invoke individual methods. Interactive `/fact` passes the topic to the ordinary response router in both [Foundation](src/main.cpp) and [Reasoning](src14/main.cpp). That difference explains why a terminal session can show a catalog result for a lookup that returns only text from the shell.

## Inside a module

The [generator](tools/generate.cpp) emits complete functions until their source files meet the decimal byte target. The module count excludes headers, dispatchers and smoke tests. Each function initializes state from its input, mixes in a constant at each rule, then evaluates up to seven predicates followed by a default `else`. Each selected arm updates state using XOR or multiplication followed by addition. A final XOR produces the return value.

One detail matters when interpreting scale. In [Foundation module 0](generated/cpp/module_00000.cpp), the first predicate is

```cpp
(x + 0x6daa1374U) % 0x0be18d25U == 0xaa1906d6U
```

The target exceeds the divisor, so this equality can never hold. The generator issues the constants independently of the remainder range. Counting distinct rule bodies measures source volume. It cannot establish that every branch is reachable, much less that the model has learned a corresponding number of facts.

## Dispatch and memory

![The 3.56 GB Foundation catalog spans one library. Reasoning splits 16.61 GB across eight shards.](docs/assets/shards.svg)

| Build | Catalog organization | Loading behavior |
|---|---|---|
| Compact | [Stub](src/catalog_stub.cpp) with zero modules | Keeps the language rules and omits numeric suffixes |
| Foundation | [One library](src/catalog_dynamic.cpp) with 2,382 modules | Resolves count and dispatch symbols on first use and keeps the handle open |
| Reasoning | [Eight libraries](src14/catalog_dynamic.cpp) with 347 or 348 modules each | Maps global IDs to shard offsets, closes the previous handle on a switch and loads the requested shard |

For example, module 2,282 belongs to shard 06, which starts at 2,085. The loader calls local module 197. Repeating that request reuses the open handle. Changing shards can incur loader and page faults. A handle count alone does not predict resident memory. The [command order experiment](benchmarks/evaluation/LOCALITY.md) measures the effect of repeatedly switching between shards 00 and 07.

The Reasoning launcher knows the [module ranges](benchmarks14/source_manifest.txt) before it opens any library. Its `--stats` output alone cannot confirm that all shards load. A failed load can print a diagnostic to standard error and return a numeric zero. Verify the packaged checksums and compare known answers when checking an installation.

## Reproduction

The [Foundation](tests/full_catalog_selftest.cpp) and [Reasoning](tests14/full_catalog_selftest.cpp) self-tests call every module twice with input `42`, accumulate a checksum and check the greeting against direct dispatch. This tests repeatability at one input per module. The [family benchmark](benchmarks/FAMILY.md) evaluates command behavior separately.

[Foundation build](docs/BUILD.md) · [Reasoning build](docs/BUILD14.md) · [Conditional scaling](docs/SCALING.md) · [Optional budget tool](docs/API_BUDGET.md)
