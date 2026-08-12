#!/usr/bin/env bash
# chapters/06/index-check.sh - Chapter 6. The three index consistency checks, as one
# script that takes a vault. No language model, under a second on any personal vault.
#
#   index-check.sh <vault-dir>
#   exit 0 clean · exit 1 the map and the territory have separated · exit 2 bad usage
#
# Checks 1 and 2 are the book's one-liners unchanged. Check 3 is not: the printed version
# greps for the word "superseded" anywhere on the index line, and the book's own hook text
# for a retired page is "superseded deploy paths and why each changed", so the prose
# satisfies the grep and a real drift prints nothing. This one reads the state segment at
# the end of the line instead. GOTCHAS.md prints the book's version beside the evidence.
set -uo pipefail
export LC_ALL=C

VAULT="${1:?usage: index-check.sh <vault-dir>}"
cd "$VAULT" || exit 2
[[ -d pages && -f INDEX.md ]] || { echo "need pages/ and INDEX.md under $VAULT" >&2; exit 2; }

found=0

# pages/SCHEMA.md and pages/SWEEP.md live under pages/ because that is where the book puts
# them, and they are a contract and a prompt rather than pages. The printed one-liner has
# no way to know that and reports both as orphans on every single run, which is how a check
# stops getting read.
pagelist() { find pages -name '*.md' ! -name 'SCHEMA.md' ! -name 'SWEEP.md' | sort; }
indexed()  { grep -oE '`pages/[^`]+`' INDEX.md | tr -d '`' | sort; }

echo "1. pages with no index entry (invisible to retrieval, will never be read)"
orphans=$(comm -23 <(pagelist) <(indexed))
[[ -n "$orphans" ]] && { echo "$orphans" | sed 's/^/   /'; found=1; }

echo "2. index entries pointing at pages that no longer exist"
ghosts=$(comm -13 <(pagelist) <(indexed))
[[ -n "$ghosts" ]] && { echo "$ghosts" | sed 's/^/   /'; found=1; }

echo "3. state disagreements between a page and its index line"
while IFS= read -r p; do
  [[ -z "$p" ]] && continue
  line=$(grep -F "\`$p\`" INDEX.md | head -1)
  [[ -z "$line" ]] && continue          # no entry at all: check 1 owns that one
  state=$(sed -E 's/.*\. //; s/ · .*$//' <<< "$line" | tr -d '[:space:]')
  case "$state" in
    superseded) ;;
    current|disputed) echo "   STATE DRIFT: $p (page says superseded, index says $state)"; found=1 ;;
    *)                echo "   UNPARSEABLE INDEX LINE: $p"; found=1 ;;
  esac
done < <(grep -rl 'fact_state: superseded' pages 2>/dev/null || true)

exit "$found"
