# Using IfElse-14GB

[Install Reasoning](docs/INSTALL.md) · [Model card](MODEL_CARD_14GB.md) · [Architecture](ARCHITECTURE.md) · [Source build](docs/BUILD14.md)

Run the following examples from the extracted macOS release directory. For a full source build, replace `./ifelse-14gb` with `./build14/ifelse-14gb` from the repository root.

## Change one input

The rate rule takes the first three numbers as distance, elapsed time and target time. Change only the distance and the answer changes proportionally.

```console
$ ./ifelse-14gb --reason 'a train travels 60 miles in 2 hours, how far in 5 hours'
Step 1: speed = 60 / 2 = 30 miles per hour. Step 2: distance = 30 * 5 = 150 miles.
$ ./ifelse-14gb --reason 'a train travels 90 miles in 2 hours, how far in 5 hours'
Step 1: speed = 90 / 2 = 45 miles per hour. Step 2: distance = 45 * 5 = 225 miles.
```

The trigger is the substring `train` or `how far`. The engine assumes miles and hours, ignores additional numbers and rejects zero elapsed time. It cannot infer units or rearrange the problem.

Now change one name.

```console
$ ./ifelse-14gb --reason 'Tom is a cat'
Step 1: the hardcoded premise says all cats are mammals. Step 2: Tom is a cat. Therefore, Tom is a mammal.
$ ./ifelse-14gb --reason 'Mira is a cat'
No hardcoded reasoning rule matched that problem.
```

Adding the premise changes which rule matches. In the [paired evaluation](benchmarks/evaluation/README.md), `All cats are mammals. Mira is a cat.` triggers the [stored conclusion](src14/engine.cpp) about Tom. The word “Mira” never appears in the answer.

## Inspect session memory

Start `./ifelse-14gb` without arguments. Enter each line after the prompt in the same session.

```text
ifelse14> remember my name is Ada
Remembered name: Ada
ifelse14> what is my name
Your name is Ada.
ifelse14> /context
name=Ada

ifelse14> forget name
Forgot context key: name
ifelse14> what is my name
I do not remember your name.
ifelse14> /quit
```

| Input | Storage key |
|---|---|
| `remember my name is Ada` | `name` |
| `remember my favorite color is teal` | `favorite_color` |
| `remember I like trains` | `like` |
| `remember platform 4` | `note` |

A second write replaces the value under that key. Use `forget KEY` to remove it. A separate `what did you just discuss` command recalls the last matched fact, code or reasoning prompt routed through ordinary chat. Direct `/code` and `/reason` commands bypass that update. A new process starts empty, so separate shell invocations cannot share memory.

## Retrieve a snippet

```console
$ ./ifelse-14gb --code factorial
C++ factorial:
unsigned long long factorial(unsigned int n) {
    if (n <= 1) { return 1; } else { return n * factorial(n - 1); }
}
```

The other topics are `fibonacci`, `binary search`, `hello world`, `reverse string` and `sort`. These are fixed examples. Review their assumptions before reuse. For instance, the factorial snippet overflows a 64-bit result at 21.

## Exercise the catalog

The commands above run entirely in the response engine. To exercise the generated C++ directly, supply a global module number from 0 to 2,778 and an unsigned 64-bit input in decimal.

```console
$ ./ifelse-14gb --catalog 2778 42
module=2778 value=42 result=8095032558978075291
```

This reaches shard 07. A successful `--stats` alone does not test library loading. Check standard error for loader diagnostics and verify all eight libraries using the [installation guide](docs/INSTALL.md). A compact build deliberately reports `catalog=compact-stub` for direct calls.
