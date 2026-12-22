#!/bin/sh
set -eu

root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$root"
full=./build32/ifelse-32gb
export IFELSE_CATALOG_PATH=${IFELSE_CATALOG_PATH:-$root/build32/shards}

fail()
{
    echo "full test failed: $*" >&2
    exit 1
}

test -x "$full" || fail "full executable missing"
modules=$($full --stats | awk -F= '/^catalog_modules=/{print $2}')
test -n "$modules" && test "$modules" -gt 0 || fail "full module count"
test -f build32/known_answers.txt || fail "known answers missing; run make -f Makefile32 full"
first=$(awk -F= '/^first=/{print $2}' build32/known_answers.txt)
last=$(awk -F= '/^last=/{print $2}' build32/known_answers.txt)
test -n "$first" && test -n "$last" || fail "known answer values"
printf 'known_answers=ok modules=%s first=%s last=%s\n' "$modules" "$first" "$last"
last_module=$((modules - 1))
test "$($full --catalog 0 42)" = "module=0 value=42 result=$first" || fail "module 0 dispatch"
test "$($full --catalog "$last_module" 42)" = "module=$last_module value=42 result=$last" || fail "last module dispatch"
test "$($full --catalog "$modules" 42)" = "error: module out of range" || fail "module bounds"
$full --stats | grep -q "catalog_modules=$modules" || fail "full module count"
$full --stats | grep -q 'catalog_mode=dynamic-shards' || fail "sharded runtime mode"
$full 'hello' | grep -q 'full-catalog module=' || fail "chat uses full catalog"
printf '/catalog 0 42\n/fact capital of France\n/quit\n' | $full | grep -q 'full-catalog module=' || fail "interactive catalog integration"
IFELSE_BIN="$full" tests32/run_tests.sh
selftest_output=$(./build32/full_catalog_selftest32)
printf '%s\n' "$selftest_output"
printf '%s\n' "$selftest_output" | grep -q "full_catalog_selftest=ok modules=$modules" || fail "all-module selftest"
printf '%s\n' "$selftest_output" | grep -q 'chat_catalog_integration=ok' || fail "chat/catalog accuracy"
echo "full_tests=ok"
