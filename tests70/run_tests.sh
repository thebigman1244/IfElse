#!/bin/sh
set -eu

root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$root"

bin=${IFELSE_BIN:-./build70/ifelse-70gb-compact}

fail()
{
    echo "test failed: $*" >&2
    exit 1
}

test "$("$bin" --calc '2+3*4')" = "14" || fail "calculator precedence"
test "$("$bin" --calc '(8+4)*2')" = "24" || fail "calculator parentheses"
test "$("$bin" --calc '7%4')" = "3" || fail "calculator modulo"
test "$("$bin" --fact 'capital of France')" = "The capital of France is Paris." || fail "knowledge lookup"
"$bin" 'hello' | grep -q 'Hello' || fail "conversation"
"$bin" --stats | grep -q 'neural_network=no' || fail "local mode"
"$bin" --stats | grep -q 'model=IfElse-70GB' || fail "model identity"
"$bin" --stats | grep -q 'generated_knowledge_entries=2048' || fail "generated knowledge count"
"$bin" --fact 'conditional badger prefers if branches' | grep -q 'Parody response 0' || fail "generated knowledge lookup"
"$bin" --code factorial | grep -q 'unsigned long long factorial' || fail "code snippet"
"$bin" --code 'binary search' | grep -q 'binary_search' || fail "algorithm snippet"
"$bin" --reason 'a train travels 60 miles in 2 hours, how far in 5 hours' | grep -q '150 miles' || fail "multi-step arithmetic reasoning"
"$bin" --reason 'Tom is a cat' | grep -q 'Tom is a mammal' || fail "syllogism reasoning"
"$bin" --reason 'In 7 hours a bike covers 91 miles. How far in 6 hours?' | grep -q '78 miles' || fail "time-first proportion"
"$bin" --reason 'All cats are mammals. Mira is a cat.' | grep -q 'Mira is a mammal' || fail "changed-subject syllogism"
"$bin" --reason 'All feps are vops. Lin is a fep.' | grep -q 'Lin is a vop' || fail "novel-relation syllogism"
"$bin" --reason 'In two hours a bike covers sixty miles. How far in five hours?' | grep -q '150 miles' || fail "number-word reasoning"
test "$("$bin" --fact 'capital of Italy')" = "The capital of Italy is Rome." || fail "expert knowledge"
"$bin" --code 'segmentation fault' | grep -q 'pointer validity' || fail "programming guidance"
test "$("$bin" --fact 'capital of Morocco')" = "The capital of Morocco is Rabat." || fail "expanded knowledge"
"$bin" --code 'fizz buzz' | grep -q 'FizzBuzz' || fail "expanded programming example"
"$bin" --reason 'How far in 7 hours if a bike covers 47 miles in 2 hours?' | grep -q '164.5 miles' || fail "target-time-first proportion"
"$bin" --reason 'convert 100 kilometres to miles' | grep -q '62.1371 miles' || fail "unit conversion reasoning"
"$bin" --reason 'All mice are mammals. Mira is a mouse.' | grep -q 'Mira is a mammal' || fail "irregular-plural syllogism"
"$bin" --stats | grep -q 'expert_fact_entries=' || fail "expert fact statistics"
printf 'remember my name is Ada
forget all
what is my name
/quit\n' | "$bin" | grep -q 'I do not remember your name' || fail "context clearing"
printf 'remember my name is Ada\nwhat is my name\nremember my favorite color is blue\nremember my pet is Milo\nwhat is my pet\nwhat do you remember\nforget name\nforget pet\nwhat is my name\nwhat is my pet\n/quit\n' | "$bin" > "${TMPDIR:-/tmp}/ifelse70-context-$$"
grep -q 'Your name is Ada' "${TMPDIR:-/tmp}/ifelse70-context-$$" || fail "context name retention"
grep -q 'favorite_color=blue' "${TMPDIR:-/tmp}/ifelse70-context-$$" || fail "context catalog retention"
grep -q 'I remember pet: Milo' "${TMPDIR:-/tmp}/ifelse70-context-$$" || fail "generic context retention"
grep -q 'I do not remember your name' "${TMPDIR:-/tmp}/ifelse70-context-$$" || fail "context forget"
grep -q 'I do not remember pet' "${TMPDIR:-/tmp}/ifelse70-context-$$" || fail "generic context forget"
rm -f "${TMPDIR:-/tmp}/ifelse70-context-$$"
printf '/calc 6*7\n/fact water formula\n/quit\n' | "$bin" | grep -q '42' || fail "interactive calculator"

ledger="${TMPDIR:-/tmp}/ifelse70-api-budget-$$"
ledger_target="${TMPDIR:-/tmp}/ifelse70-api-target-$$"
ledger_cap="${TMPDIR:-/tmp}/ifelse70-api-cap-$$"
trap 'rm -f "$ledger" "$ledger_target" "$ledger_cap" "${TMPDIR:-/tmp}/ifelse70-context-$$"' EXIT HUP INT TERM
export IFELSE_API_LEDGER="$ledger"
export IFELSE_API_INPUT_PRICE_PER_MILLION=1000000
export IFELSE_API_OUTPUT_PRICE_PER_MILLION=1000000
export IFELSE_API_BUDGET_USD=3
export IFELSE_API_TARGET_USD=3
./build70/api_budget reserve request 0 1 0 >/dev/null
./build70/api_budget reserve request 1 1 0 >/dev/null
./build70/api_budget status | grep -q 'total_reserved_usd=2.000000' || fail "pending retries are not reserved"
./build70/api_budget commit request 0 1 0 >/dev/null
./build70/api_budget release request 1 >/dev/null
./build70/api_budget status | grep -q 'committed_usd=1.000000' || fail "commit accounting"
if ./build70/api_budget reserve too-large 0 4 0 >/dev/null 2>&1; then
    fail "hard budget refusal"
fi

export IFELSE_API_LEDGER="$ledger_target"
export IFELSE_API_TARGET_USD=0.5
if ./build70/api_budget reserve target-exceeded 0 1 0 >/dev/null 2>&1; then
    fail "target budget refusal"
fi

export IFELSE_API_LEDGER="$ledger_cap"
export IFELSE_API_BUDGET_USD=1
export IFELSE_API_TARGET_USD=1
if ./build70/api_budget reserve cap-exceeded 0 2 0 >/dev/null 2>&1; then
    fail "one-dollar cap refusal"
fi

echo "tests=ok"
