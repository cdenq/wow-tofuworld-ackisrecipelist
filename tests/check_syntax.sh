#!/usr/bin/env bash
# Run from the repo root: bash tests/check_syntax.sh AckisRecipeList && lua5.1 tests/harness.lua AckisRecipeList
# Parses every .lua under the given folder with luac5.1 -p; a UTF-8 BOM (accepted by the WoW client) is stripped first.
set -u
fail=0; n=0
while IFS= read -r -d '' f; do
  n=$((n+1))
  sed '1s/^\xEF\xBB\xBF//' "$f" > /tmp/chk.lua
  luac5.1 -p /tmp/chk.lua 2>/tmp/chk.err || { echo "FAIL $f: $(cat /tmp/chk.err)"; fail=1; }
done < <(find "$1" -name '*.lua' -print0)
[ $fail = 0 ] && echo "ALL $n FILES PARSE"
exit $fail
