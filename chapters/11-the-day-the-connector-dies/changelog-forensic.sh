#!/usr/bin/env bash
# chapters/11/changelog-forensic.sh - Chapter 11. Read your own state flips cold, away from
# the moment you approved them.
#
#   changelog-forensic.sh <vault-dir>
#
# Counts how often each page appears in a ### STALE section of reports/changelog.md. A page
# appearing more than once is suspicious on its face: something already superseded should
# not need superseding again. Whether a given repeat is a false supersession is your call.
# This prints counts, not verdicts.
set -uo pipefail

VAULT="${1:?usage: changelog-forensic.sh <vault-dir>}"
LOG="$VAULT/reports/changelog.md"
[[ -f "$LOG" ]] || { echo "no $LOG. Nothing has been approved through the gate yet." >&2; exit 1; }

awk '/^### STALE/{s=1;next} /^### /{s=0} s' "$LOG" |
  grep -oE 'pages/[^ ]+' | sort | uniq -c | sort -rn | head -20
