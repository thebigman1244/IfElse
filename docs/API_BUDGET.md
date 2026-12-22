# API budget guard

All three models run independently of this tool. The generator, tests and runtime work offline. This optional utility tracks reservations for clients that explicitly call it. The [Reasoning](../benchmarks14/api_ledger.txt) and [Expert](../benchmarks32/api_ledger.txt) ledgers contain no reservations.

## Configuration

Run `make compact` to build the tool. Set both prices in dollars per million tokens before reserving a request.

```sh
export IFELSE_API_INPUT_PRICE_PER_MILLION=...
export IFELSE_API_OUTPUT_PRICE_PER_MILLION=...
```

The standalone default budget is $3.00 with a $0.50 target. Makefile14 sets a $1.00 budget for its recipes.

```sh
export IFELSE_API_BUDGET_USD=3.00
export IFELSE_API_TARGET_USD=0.50
```

The ledger defaults to `.ifelse_api_ledger` in the current directory. Set `IFELSE_API_LEDGER` to choose another path. The hard budget cannot be disabled. Setting `IFELSE_API_ALLOW_ABOVE_TARGET=1` disables only the lower target check for an intentional local exception.

## Attempt protocol

Reserve before sending each request:

```sh
./build/api_budget reserve request-123 0 1200 800
```

The fields are request ID, attempt number, input tokens, and maximum expected output tokens. If the request is retried, reserve a new attempt before sending that retry:

```sh
./build/api_budget reserve request-123 1 1200 800
```

Pending attempts count toward the projected total, so retries cannot hide inside an uncounted request. After a response, settle the attempt with actual token counts:

```sh
./build/api_budget commit request-123 0 1200 731
```

If a reserved request is cancelled without being sent, release it:

```sh
./build/api_budget release request-123 1
```

Inspect the ledger with:

```sh
./build/api_budget status
```

The status reports committed dollars, pending estimated dollars, total reserved dollars, remaining hard-budget dollars, and record count. Ledger updates use an exclusive lock; status uses a shared lock.

The guard is deliberately not a network client. A future client must call `reserve` before sending, use conservative output estimates, and call `commit` or `release` afterward. If actual usage exceeds the reservation, the client must surface that event rather than hiding it.
