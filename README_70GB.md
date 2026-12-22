# Using IfElse-70GB

[Install Frontier](docs/INSTALL.md) · [Model card](MODEL_CARD_70GB.md) · [Architecture](ARCHITECTURE.md) · [Source build](docs/BUILD70.md)

Start with the compact launcher on an Apple silicon Mac. It runs the same calculator, knowledge tables, reasoning rules and session commands as the full build. You can try all the examples below except the full catalog trace.

```sh
curl -fL https://raw.githubusercontent.com/thebigman1244/IfElse/main/install.sh -o ifelse-install.sh
bash ifelse-install.sh frontier-compact
cd ifelse-70gb
./ifelse-70gb --version
```

Expect `IfElse-70GB 4.0.0 (local conditional parody)`. Run `./ifelse-70gb` for a session or supply a command for a single answer. Both editions use the same executable name. To [build the full catalog](docs/BUILD70.md), choose `frontier` in a separate working directory.

## Put the question first

[Expert](README_32GB.md) assumes the last time in the sentence is the one to solve for. Frontier looks for the first time in hours after “how far”.

```console
$ ./ifelse-70gb --reason 'How far in 7 hours if a bike covers 47 miles in 2 hours?'
Step 1: speed = 47 / 2 = 23.5 miles per hour. Step 2: distance = 23.5 * 7 = 164.5 miles.
```

Now give the [travel rule](src70/expert.cpp) one duration in minutes.

```console
$ ./ifelse-70gb --reason 'In 30 minutes a bike covers 12 miles. How far in 2 hours?'
Step 1: speed = 30 / 12 = 2.5 miles per hour. Step 2: distance = 2.5 * 2 = 5 miles.
```

The correct answer is **48 miles**. The travel rule needs two times in hours. When that match fails, an older rule divides the first number by the second. Frontier can convert minutes to hours in a separate request.

```console
$ ./ifelse-70gb --reason 'convert 30 minutes to hours'
Step 1: convert 30 minutes to hours. Step 2: result = 0.5 hours.
$ ./ifelse-70gb --reason 'In 0.5 hours a bike covers 12 miles. How far in 2 hours?'
Step 1: speed = 12 / 0.5 = 24 miles per hour. Step 2: distance = 24 * 2 = 48 miles.
```

The conversion rule also accepts miles and kilometres in either direction.

## Change the noun

```console
$ ./ifelse-70gb --reason 'All mice are rodents. Lin is a mouse.'
Step 1: all mice are rodents. Step 2: Lin is a mouse. Therefore, Lin is a rodent.
$ ./ifelse-70gb --reason 'All oxen are animals. Lin is an ox.'
No hardcoded reasoning rule matched that problem.
```

Frontier has six explicit irregular plural pairs. The list includes `mice` and `mouse`. It omits `oxen` and `ox`.

## Request a specific table

```console
$ ./ifelse-70gb --calc '(8+4)*2'
24
$ ./ifelse-70gb --fact 'capital of Morocco'
The capital of Morocco is Rabat.
$ ./ifelse-70gb --fact 'capital of Peru'
The CLI does not call an API or the internet at runtime.
$ ./ifelse-70gb --code 'infinite loop'
Check the loop condition and every state update. Add a bounded test case that must terminate.
```

Morocco has its own entry. Peru falls through to a base table where `api` matches the middle of `capital`. The programming answer is stored advice. The launcher never reads or executes your program.

## Keep one session open

Run `./ifelse-70gb`. Enter the text after each prompt.

```text
ifelse70> remember my train line is North
Remembered train_line: North
ifelse70> what is my train-line
I remember train_line: North
ifelse70> /forget train line
Forgot context key: train_line
ifelse70> what is my train line
I do not remember train_line.
ifelse70> /quit
```

Spaces and hyphens in a key become underscores. Use `/context` to inspect up to 128 values, `forget all` to clear them and `/help` to list commands. Closing the process clears the session. Each shell invocation starts a new one.

## Compare compact and full routing

Type the single word `recursion` as ordinary chat. No routing keyword matches. The compact launcher defaults to conversation.

```console
$ ./ifelse-70gb recursion
If you say so. Else, I have no further information.
```

With the full catalog, module 5,705 selects the knowledge table.

```console
$ ./ifelse-70gb recursion
Recursion is when a function calls itself with a smaller problem and a clear exit. [full-catalog module=5705 result=17398045535496296116 if]
```

The compact launcher has the same definition. Ask for it directly in either installation.

```console
$ ./ifelse-70gb --fact recursion
Recursion is when a function calls itself with a smaller problem and a clear exit.
```

The interactive `/fact` command sends its argument through ordinary chat. Use the shell option `--fact` for a direct lookup. See [how the router selects a handler](ARCHITECTURE.md#frontier-routing) and [how to check the installed catalog](MODEL_CARD_70GB.md#reference-checks).
