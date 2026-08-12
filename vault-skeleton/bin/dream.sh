#!/usr/bin/env bash
# bin/dream.sh - the runner. Chapter 7's fourteen lines with Chapter 11's lock and
# liveness checks, assembled in the Appendix A4 order (the order matters: $VAULT has to
# exist before the lock builds a path out of it).
#
# One change from the printed version. ch07:203 hardcodes VAULT=~/vault; here the vault
# root comes from $1 or the VAULT environment variable, and ~/vault is only the default.
#
#   ./bin/dream.sh ~/my-vault
#   WRITE_MODE=document_writes VAULT=~/my-vault ./bin/dream.sh
#
# It runs the loop and then verifies the LOOP said it worked. Green is not evidence.
# Keep it this size. The moment it starts parsing the JSON and deciding whether the run
# was good enough, it is a program that needs its own tests (ch07:231).
VAULT="${1:-${VAULT:-$HOME/vault}}"
cd "$VAULT" || exit 1   # cron starts in $HOME. The project CLAUDE.md only loads from here.
LOCK="$VAULT/.dream.lock"
LOG="$VAULT/reports/dream/last-run.log"
mkdir -p "$VAULT/reports/dream"

mkdir "$LOCK" 2>/dev/null || { echo "DREAM_ERROR: another run holds the lock. Manual intervention needed." >&2; exit 1; }
trap 'rm -rf "$LOCK"' EXIT
# A killed run must say so. Without this the drill in Chapter 11 produces silence.
trap 'printf "DREAM_ERROR: the run was killed before it finished. Manual intervention needed.\n" >> "$LOG"; exit 143' TERM INT

die() { printf 'DREAM_ERROR: %s Manual intervention needed.\n' "$1" | tee "$LOG" >&2; exit 1; }
[[ -d "$VAULT/pages"    ]] || die "vault not mounted."
[[ -f "$VAULT/INDEX.md" ]] || die "INDEX.md missing."

claude -p "Write mode for this run: ${WRITE_MODE:-report_only}.

$(cat ~/.claude/scheduled-tasks/vault-dream/SKILL.md)" \
  --permission-mode dontAsk --output-format json > "$LOG" 2>&1
rc=$?
tail -c 4000 "$LOG" | grep -qE 'DREAM_(CYCLE|RUN)_COMPLETE' && ok=1 || ok=0
[[ $rc -eq 0 && $ok -eq 1 ]] || { printf 'DREAM FAILED rc=%s signal=%s\n' "$rc" "$ok" \
  >> "$VAULT/reports/dream/failures.log"; exit 1; }
