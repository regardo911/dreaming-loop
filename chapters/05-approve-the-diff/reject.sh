#!/usr/bin/env bash
# chapters/05/reject.sh - Chapter 5. Rejecting is a write, not a delete.
#
#   reject.sh <vault-dir> "<why you rejected it>"
#
# ch05:181 rejects with rm -rf staging/pages/* staging/CHANGELOG.md, and ch05:198 says the
# row goes into reports/rejected.md with one line about why. Both, or the loop proposes
# the same change on Tuesday: vault-dream/SKILL.md reads rejected.md before proposing.
# The reason is a required argument for that reason.
set -uo pipefail

VAULT="${1:?usage: reject.sh <vault-dir> \"<why>\"}"
WHY="${2:?a reason is required. The loop reads reports/rejected.md before proposing.}"

cd "$VAULT" || exit 1
[[ -d staging/pages ]] || { echo "no staging/pages in $VAULT. Nothing to reject." >&2; exit 1; }

mkdir -p reports
{
  printf '\n## rejected %s\n' "$(date -u +%FT%TZ)"
  printf 'why: %s\n\n' "$WHY"
  [[ -f staging/CHANGELOG.md ]] && cat staging/CHANGELOG.md
} >> reports/rejected.md

rm -rf staging/pages/* staging/CHANGELOG.md
echo "staging cleared. Reason recorded in $VAULT/reports/rejected.md"
