#!/bin/sh
set -eu

root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$root"
printf 'objects='
find build32/catalog/objects -name '*.o' -type f 2>/dev/null | wc -l | tr -d ' '
printf 'modules='
find generated32/cpp -name 'module_*.cpp' -type f 2>/dev/null | wc -l | tr -d ' '
printf 'libraries='
find build32/shards -name 'libifelse32_shard_*' -type f 2>/dev/null | wc -l | tr -d ' '
printf 'available_kib='
df -k . | awk 'NR == 2 {print $4}'
if command -v memory_pressure >/dev/null 2>&1; then
    memory_pressure | awk '/System-wide memory free percentage/ {print "memory_free=" $NF; exit}'
fi
if [ -f build32/catalog/STOP ]; then
    printf 'stop_sentinel=present\n'
else
    printf 'stop_sentinel=absent\n'
fi
if [ -f build32/catalog/progress.log ]; then
    tail -5 build32/catalog/progress.log
fi
