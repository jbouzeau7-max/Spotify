#!/bin/sh
# Every check of the harness that needs no model, four for each core at once: they mostly wait on the clock, under a minute
# in all on ten cores.
# It builds what it runs.
# alone: a stand-in for the voice model has to keep ahead of what plays
set -e
cd "$(dirname "$0")"
./build.sh
names=$(build/sing names)
logs=$(mktemp -d "${TMPDIR:-/tmp}/sing.XXXXXX")
trap 'rm -rf "$logs"' EXIT
export logs
{ printf 'sing %s\n' $names; echo 'stage'; } | xargs -L 1 -P "$((4 * $(sysctl -n hw.ncpu)))" sh -c \
    'build/"$@" > "$logs/${2:-stage-alone}" 2>&1 || touch "$logs/failed"' sh
grep -hv '^  log ' "$logs"/[a-z]*
[ ! -e "$logs/failed" ]
