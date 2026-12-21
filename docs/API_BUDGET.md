# API budget guard

The project's generation and tests make no direct API requests. The guard is provided so a future client cannot silently exceed the requested spending limits.

## Configuration

Set both prices explicitly in dollars per million tokens:

```sh
export IFELSE_API_INPUT_PRICE_PER_MILLION=...
export IFELSE_API_OUTPUT_PRICE_PER_MILLION=...
```

The hard budget defaults to `$3.00`; the target defaults to `$0.50`:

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

## Measured build expenditure

No direct Venice API request was made by the generator, compiler, tests, benchmarks, or packager. Their direct API expenditure is `$0.00`. The build environment does not expose a billing statement for the surrounding conversation, so no claim is made about that separate inference charge.
