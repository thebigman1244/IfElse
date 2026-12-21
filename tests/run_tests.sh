#!/bin/sh
set -eu

root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$root"

bin=${IFELSE_BIN:-./build/ifelse}

fail()
{
    echo "test failed: $*" >&2
    exit 1
}

test "$("$bin" --calc '2+3*4')" = "14" || fail "calculator precedence"
test "$("$bin" --calc '(8+4)*2')" = "24" || fail "calculator parentheses"
test "$("$bin" --calc '7%4')" = "3" || fail "calculator modulo"
test "$("$bin" --fact 'capital of France')" = "The capital of France is Paris. The croissants have declined to comment." || fail "knowledge lookup"
"$bin" 'hello' | grep -q 'Hello' || fail "conversation"
"$bin" --stats | grep -q 'neural_network=no' || fail "local mode"
"$bin" --stats | grep -q 'generated_knowledge_entries=2048' || fail "generated knowledge count"
"$bin" --fact 'conditional badger prefers if branches' | grep -q 'Parody response 0' || fail "generated knowledge lookup"
printf '/calc 6*7\n/fact water formula\n/quit\n' | "$bin" | grep -q '42' || fail "interactive calculator"
./build/catalog_smoke | grep -q 'catalog_smoke=ok' || fail "generated C++ smoke"
./build/rust_smoke >/dev/null || fail "generated Rust smoke"

ledger="${TMPDIR:-/tmp}/ifelse-api-budget-$$"
ledger_target="${TMPDIR:-/tmp}/ifelse-api-target-$$"
trap 'rm -f "$ledger" "$ledger_target"' EXIT HUP INT TERM
export IFELSE_API_LEDGER="$ledger"
export IFELSE_API_INPUT_PRICE_PER_MILLION=1000000
export IFELSE_API_OUTPUT_PRICE_PER_MILLION=1000000
export IFELSE_API_BUDGET_USD=3
export IFELSE_API_TARGET_USD=3
./build/api_budget reserve request 0 1 0 >/dev/null
./build/api_budget reserve request 1 1 0 >/dev/null
./build/api_budget status | grep -q 'total_reserved_usd=2.000000' || fail "pending retries are not reserved"
./build/api_budget commit request 0 1 0 >/dev/null
./build/api_budget release request 1 >/dev/null
./build/api_budget status | grep -q 'committed_usd=1.000000' || fail "commit accounting"
if ./build/api_budget reserve too-large 0 4 0 >/dev/null 2>&1; then
    fail "hard budget refusal"
fi

export IFELSE_API_LEDGER="$ledger_target"
export IFELSE_API_TARGET_USD=0.5
if ./build/api_budget reserve target-exceeded 0 1 0 >/dev/null 2>&1; then
    fail "target budget refusal"
fi

echo "tests=ok"
