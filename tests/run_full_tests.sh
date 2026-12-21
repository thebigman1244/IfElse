#!/bin/sh
set -eu

root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$root"
full=./build/ifelse-full
catalog_library=$root/build/libifelse_catalog.so
if [ "$(uname -s)" = "Darwin" ]; then
    catalog_library=$root/build/libifelse_catalog.dylib
fi
export IFELSE_CATALOG_PATH=${IFELSE_CATALOG_PATH:-$catalog_library}

fail()
{
    echo "full test failed: $*" >&2
    exit 1
}

test -x "$full" || fail "full executable missing"
test "$($full --catalog 0 42)" = "module=0 value=42 result=17780631814432537083" || fail "module 0 dispatch"
test "$($full --catalog 2381 42)" = "module=2381 value=42 result=9063905139166817947" || fail "last module dispatch"
test "$($full --catalog 2382 42)" = "error: module out of range" || fail "module bounds"
$full --stats | grep -q 'catalog_modules=2382' || fail "full module count"
$full --stats | grep -q 'catalog_mode=dynamic' || fail "full runtime mode"
$full 'hello' | grep -q 'full-catalog module=' || fail "chat uses full catalog"
printf '/catalog 0 42\n/fact capital of France\n/quit\n' | $full | grep -q 'full-catalog module=' || fail "interactive catalog integration"
IFELSE_BIN="$full" tests/run_tests.sh
selftest_output=$(./build/full_catalog_selftest)
printf '%s\n' "$selftest_output"
printf '%s\n' "$selftest_output" | grep -q 'full_catalog_selftest=ok modules=2382' || fail "all-module selftest"
printf '%s\n' "$selftest_output" | grep -q 'chat_catalog_integration=ok' || fail "chat/catalog accuracy"
echo "full_tests=ok"
