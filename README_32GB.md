# Using IfElse-32GB

[Install Expert](docs/INSTALL.md) · [Model card](MODEL_CARD_32GB.md) · [Architecture](ARCHITECTURE.md) · [Source build](docs/BUILD32.md)

On an Apple silicon Mac with 56 GiB free, open Terminal in a writable directory. The [installer](install.sh) downloads the binary parts, verifies them and tests each shard.

```sh
curl -fL https://raw.githubusercontent.com/thebigman1244/IfElse/main/install.sh -o ifelse-install.sh
bash ifelse-install.sh expert
cd ifelse-32gb
```

Run the examples below in that directory. For a full source build, use `./build32/ifelse-32gb` from the repository root instead.

## Put time first

[Reasoning](README_14GB.md) reads the first number as a distance. Expert checks the word after that number. If it sees `hour`, `hours`, `hr` or `hrs`, it swaps the first two quantities before dividing.

```console
$ ./ifelse-32gb --reason 'In 2 hours a bike covers 47 miles. How far in 7 hours?'
Step 1: speed = 47 / 2 = 23.5 miles per hour. Step 2: distance = 23.5 * 7 = 164.5 miles.
$ ./ifelse-32gb --reason 'In two hours a bike covers sixty km. How far in five hours?'
Step 1: speed = 60 / 2 = 30 kilometres per hour. Step 2: distance = 30 * 5 = 150 kilometres.
```

The [travel rule](src32/expert.cpp) looks for `how far` or `distance` and uses the first three quantities. It recognizes number words from 0 to 99. For compound numbers, write `twenty three` with a space. Keep both times in hours. Watch what happens with minutes.

```console
$ ./ifelse-32gb --reason 'In 30 minutes a bike covers 12 miles. How far in 2 hours?'
Step 1: speed = 30 / 12 = 2.5 miles per hour. Step 2: distance = 2.5 * 2 = 5 miles.
```

The correct distance is 48 miles. The engine treats 30 as miles and 12 as hours. It performs no unit conversion.

## Supply a premise

```console
$ ./ifelse-32gb --reason 'All feps are vops. Lin is a fep.'
Step 1: all feps are vops. Step 2: Lin is a fep. Therefore, Lin is a vop.
$ ./ifelse-32gb --reason 'All mice are rodents. Lin is a mouse.'
No hardcoded reasoning rule matched that problem.
```

The first example supplies the entire relation. Expert matches `fep` to `feps` and removes the final `s` from `vops`. That operation cannot turn `mice` into `mouse`. A separate rule supplies a category for cats, dogs, robins and sparrows when the general premise is missing.

## Look up a fact or a diagnostic

```console
$ ./ifelse-32gb --fact 'capital of Italy'
The capital of Italy is Rome.
$ ./ifelse-32gb --fact 'capital of Peru'
The CLI does not call an API or the internet at runtime.
$ ./ifelse-32gb --code 'segmentation fault'
Check pointer validity and array bounds before dereferencing. A debugger backtrace and the failing source line are the next useful evidence.
```

Italy has an explicit entry. The second query falls through to an older table where the key `api` matches the middle of `capital`. The debugging advice also comes from a table. Expert never opens your source files.

## Keep a value for one session

Start `./ifelse-32gb` with no arguments. Enter each line after the prompt.

```text
ifelse32> /remember my train line is North
Remembered train_line: North
ifelse32> what is my train-line
I remember train_line: North
ifelse32> /remember train_line=West
Remembered train_line: West
ifelse32> /context
train_line=West

ifelse32> /forget train line
Forgot context key: train_line
ifelse32> /context
Context is empty.
ifelse32> /quit
```

Keys are lowercase. The engine removes a leading `my ` or `the ` and replaces spaces and hyphens with underscores. Omit the question mark when recalling a value. Punctuation is part of the key.

A session holds up to 128 keys. At capacity you can replace a value or forget a key to make room. A separate `what did you just discuss` command recalls the last matched topic. Starting a new process clears both kinds of memory.

## Choose a command

| Shell | Interactive | Result |
|---|---|---|
| `--calc '(8+4)*2'` | `/calc (8+4)*2` | Just the result, `24` |
| `--reason 'Mira is a cat.'` | `/reason Mira is a cat.` | A rule trace or a diagnostic |
| `--code factorial` | `/code factorial` | A stored C++ example |
| `--fact 'capital of Italy'` | `/fact capital of Italy` | The shell does a direct lookup. The interactive command uses ordinary chat and can append a catalog result. |
| `--catalog 6351 42` | `/catalog 6351 42` | Direct call to the last module in shard 15 |
| `--stats` | `/stats` | Engine counters and catalog configuration |
| `--help` | `/help` | Command summary |

The full release accepts module numbers 0 through 6,351. Compare the output with the [known answers](MODEL_CARD_32GB.md#reference-checks). The compact build reports `catalog=compact-stub`.
