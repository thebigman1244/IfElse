#!/bin/sh
# Exercise fresh and partially populated destinations without building a catalog.
set -eu
root=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
work=$(mktemp -d "${TMPDIR:-/tmp}/ifelse-generator.XXXXXXXX")
trap 'rm -rf -- "$work"' EXIT
cd "$work"
generator=$root/build70/generate
test -x "$generator"
reject() {
    if "$generator" --target-bytes 1 --rules-per-module 1 --shards 1 "$@" 2>error; then
        echo "Unexpected generation success: $*" >&2
        exit 1
    fi
}
reject
grep -q 'specify --output' error
mkdir generated
ln -s generated alias
reject --output alias
grep -q 'Foundation' error
for file in module_00002.cpp shard_01.cpp catalog.h catalog.cpp shards.h shards.txt; do
    mkdir -p "$file/cpp"
    printf 'keep\n' > "$file/cpp/$file"
    reject --output "$file"
    grep -q 'catalog files exist' error
    grep -qx keep "$file/cpp/$file"
    test ! -e "$file/cpp/smoke.cpp"
done
"$generator" --output fresh --target-bytes 1 --rules-per-module 1 --shards 1 >/dev/null
test -s fresh/cpp/module_00000.cpp
echo 'Generator checks passed'
