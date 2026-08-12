#!/usr/bin/env bash
# install.sh - Chapter 9's install sequence, as a command that reads your vault first.
#
#   ./install.sh --vault ~/your-vault
#       Dry run. Writes nothing. Tells you which governance files your vault already has,
#       which are missing, which differ from the ones here, and exactly what it would do.
#
#   ./install.sh --vault ~/your-vault --apply --confirm I_HAVE_A_BACKUP
#       Writes. Backs up anything it replaces to <file>.bak.<timestamp> first.
#
# Two classes of file, and the difference is deliberate. SEED files are yours once they
# exist: your constitution, your index, your schema, your golden set, your state file.
# This never replaces one. It is the vault you have had for months, not a fresh clone.
# SYNC files are this repo's: the hooks, the runner, the scorer, the answer schema. Those
# get replaced, after a backup, because a stale copy of a gate is the failure mode the
# whole book is about.
#
# It never touches ~/.claude. The scheduled tasks live outside the vault you named, so it
# prints the two commands and lets you run them.
set -uo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKEL="$REPO/vault-skeleton"
VAULT=""
APPLY=0
CONFIRM=""
STAMP="$(date -u +%Y%m%dT%H%M%SZ)"

usage() {
  cat <<'EOF'
usage: install.sh --vault <path> [--apply --confirm I_HAVE_A_BACKUP]

  --vault <path>   the vault to inspect. Required.
  --apply          write. Needs --confirm as well; a lone --apply does nothing.
  --confirm STR    must be exactly I_HAVE_A_BACKUP.

Without --apply this is a dry run and writes nothing.
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --vault)   VAULT="${2:-}"; shift 2 ;;
    --apply)   APPLY=1; shift ;;
    --confirm) CONFIRM="${2:-}"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "unknown argument: $1" >&2; usage >&2; exit 2 ;;
  esac
done

[[ -z "$VAULT" ]] && { echo "install.sh needs a vault. Nothing here has a default path." >&2; usage >&2; exit 2; }
case "$VAULT" in "~"*) VAULT="$HOME${VAULT#\~}" ;; esac
VAULT="${VAULT%/}"

if [[ ! -d "$VAULT" ]]; then
  echo "no directory at $VAULT" >&2
  echo "This book starts at month six: point it at the Obsidian vault you already have." >&2
  exit 1
fi

if [[ $APPLY -eq 1 && "$CONFIRM" != "I_HAVE_A_BACKUP" ]]; then
  echo "--apply on its own does nothing. This edits files in a knowledge vault you care about." >&2
  echo "Back up the vault, then repeat with: --apply --confirm I_HAVE_A_BACKUP" >&2
  exit 2
fi

DIRS="sources pages staging/pages reports reports/dream eval eval/scores bin .claude .claude/hooks"

# src|dest|mode|exec
MANIFEST="
CLAUDE.md|CLAUDE.md|seed|no
INDEX.md|INDEX.md|seed|no
OPERATING.md|OPERATING.md|seed|no
dream-state.json|dream-state.json|seed|no
pages/SCHEMA.md|pages/SCHEMA.md|seed|no
pages/SWEEP.md|pages/SWEEP.md|seed|no
eval/golden-set.yaml|eval/golden-set.yaml|seed|no
eval/answer.schema.json|eval/answer.schema.json|sync|no
eval/score.sh|eval/score.sh|sync|yes
bin/dream.sh|bin/dream.sh|sync|yes
hooks/protect-sources.sh|.claude/hooks/protect-sources.sh|sync|yes
hooks/stage-only.sh|.claude/hooks/stage-only.sh|sync|yes
"

n_write=0; n_skip=0; n_backup=0; n_same=0

banner() { printf '\n%s\n' "$1"; printf '%s\n' "${1//?/-}"; }

if [[ $APPLY -eq 1 ]]; then
  banner "APPLYING to $VAULT"
else
  banner "DRY RUN on $VAULT"
  echo "Nothing below is written. Add --apply --confirm I_HAVE_A_BACKUP when you agree with it."
fi

banner "directories"
for d in $DIRS; do
  if [[ -d "$VAULT/$d" ]]; then
    printf '  have    %s/\n' "$d"
  else
    printf '  create  %s/\n' "$d"
    [[ $APPLY -eq 1 ]] && mkdir -p "$VAULT/$d"
  fi
done

banner "files"
while IFS='|' read -r src dest mode ex; do
  [[ -z "$src" ]] && continue
  from="$SKEL/$src"; to="$VAULT/$dest"
  if [[ ! -f "$to" ]]; then
    printf '  write     %-34s (missing)\n' "$dest"
    n_write=$((n_write + 1))
    if [[ $APPLY -eq 1 ]]; then
      mkdir -p "$(dirname "$to")" && cp "$from" "$to"
      [[ "$ex" == yes ]] && chmod +x "$to"
    fi
  elif cmp -s "$from" "$to"; then
    printf '  same      %-34s\n' "$dest"
    n_same=$((n_same + 1))
    [[ $APPLY -eq 1 && "$ex" == yes ]] && chmod +x "$to"
  elif [[ "$mode" == seed ]]; then
    printf '  keep      %-34s (yours, and it differs)\n' "$dest"
    printf '              diff %s %s\n' "$to" "$from"
    n_skip=$((n_skip + 1))
  else
    printf '  replace   %-34s (backup to %s.bak.%s)\n' "$dest" "$dest" "$STAMP"
    n_backup=$((n_backup + 1))
    if [[ $APPLY -eq 1 ]]; then
      cp "$to" "$to.bak.$STAMP" && cp "$from" "$to"
      [[ "$ex" == yes ]] && chmod +x "$to"
    fi
  fi
done <<< "$MANIFEST"

banner ".claude/settings.json"
SETTINGS="$VAULT/.claude/settings.json"
if [[ -f "$SETTINGS" ]]; then
  echo "  You already have one. This does not merge it for you, because a blind merge would"
  echo "  drop whichever allow or deny array it lost the argument with, and those are the"
  echo "  rules the whole vault is standing on."
  echo
  echo "  The permissions and hooks blocks to fold in are here:"
  echo "    $SKEL/settings.permissions.json"
  echo "    $SKEL/settings.hooks.json"
  echo "  Both PreToolUse entries have to be present or the gates never fire."
else
  echo "  write     .claude/settings.json (merged from settings.permissions.json + settings.hooks.json)"
  n_write=$((n_write + 1))
  if [[ $APPLY -eq 1 ]]; then
    if command -v jq >/dev/null; then
      jq -s '.[0] * .[1]' "$SKEL/settings.permissions.json" "$SKEL/settings.hooks.json" > "$SETTINGS"
    else
      echo "  jq is missing, so the two files were copied unmerged. Install jq and combine them by hand." >&2
      cp "$SKEL/settings.permissions.json" "$VAULT/.claude/settings.permissions.json"
      cp "$SKEL/settings.hooks.json" "$VAULT/.claude/settings.hooks.json"
    fi
  fi
fi

banner "gitignore"
if [[ -f "$VAULT/.gitignore" ]] && grep -qE '^\s*staging/?\s*$' "$VAULT/.gitignore"; then
  echo "  have    staging/ is ignored"
else
  echo "  add     staging/ to $VAULT/.gitignore. Nothing in it is real; it is a proposal in file form."
fi

banner "not installed, on purpose"
cat <<EOF
  The two scheduled-task prompts live in your home directory, outside the vault you named,
  so this prints the commands rather than running them:

    mkdir -p ~/.claude/scheduled-tasks/vault-dream ~/.claude/scheduled-tasks/vault-eval
    cp $REPO/scheduled-tasks/vault-dream/SKILL.md ~/.claude/scheduled-tasks/vault-dream/
    cp $REPO/scheduled-tasks/vault-eval/SKILL.md  ~/.claude/scheduled-tasks/vault-eval/

  Then set the schedule, working folder, model and enabled state in the Desktop app and
  write those four values into scheduled-tasks/SCHEDULE-NOTE.md. They are in no file.

  vault-skeleton/pages/deployment.md is not installed either. It is the book's worked
  example and its one claim is wrong on purpose, which is the point of it. Read it, do
  not put it in a vault you ask questions of.
EOF

banner "summary"
printf '  %d to write · %d already identical · %d yours and left alone · %d to replace with a backup\n' \
  "$n_write" "$n_same" "$n_skip" "$n_backup"
[[ $n_skip -gt 0 ]] && cat <<'EOF'

  The "keep" rows are files you already wrote. Nothing here merges a constitution or a
  schema you have been running for months. Open the diff and fold in the sections you
  want, in that direction. If CLAUDE.md is one of them, the sections to look for are
  Layers, Write rules, Reading rules and When you are unsure.
EOF

if [[ $APPLY -eq 0 ]]; then
  cat <<EOF

Next:
  ./install.sh --vault $VAULT --apply --confirm I_HAVE_A_BACKUP
EOF
else
  cat <<EOF

Done. Prove the boundary before you trust it:
  bash test/run-offline.sh
Then, in your own Claude Code, ask it to edit a file under sources/ and watch it get blocked.
EOF
fi
