#!/usr/bin/env bash
# hooks/stage-only.sh - Chapter 5, CORRECTED. Installs to <your-vault>/.claude/hooks/,
# wired as PreToolUse.
#
# Two differences from the version printed at ch05:105-125 and Appendix A2, both
# required for the loop to run at all. GOTCHAS.md has the executed evidence.
#   1. The tool_name guard below. Without it this hook exits 2 on every Read, Grep and
#      Glob in the default report_only mode, so the loop cannot read CLAUDE.md, INDEX.md
#      or pages/SWEEP.md. ch02:238: "a write boundary that also blocks reads breaks the
#      sweep you build in Chapter 4." The book's own protect-sources.sh carries this
#      guard; it was never carried across.
#   2. eval/ is in the writable set. The vault-eval task writes eval/scores/<YYYY-MM>.md
#      and this hook blocked it.
#
# Unattended runs may only write under staging/. WRITE_MODE is granted by the
# caller; a run cannot set it for itself.
payload=$(cat)
mode="${WRITE_MODE:-report_only}"

case "$(jq -r '.tool_name // ""' <<< "$payload" 2>/dev/null)" in Read|Grep|Glob) exit 0 ;; esac

path=$(grep -oE '"(file_path|path)"[[:space:]]*:[[:space:]]*"[^"]*"' <<< "$payload" | head -1)
[[ -z "$path" ]] && exit 0

case "$mode" in
  authorized_maintenance) exit 0 ;;                      # you are watching
  # staging/ is where proposals go. reports/, eval/ and dream-state.json are the run's
  # own records, not vault content, so they are always writable.
  *) if ! grep -qE '/(staging|reports|eval)/|/dream-state\.json"' <<< "$path"; then
       echo "BLOCKED (mode=$mode): propose it under staging/, don't write the vault." >&2
       exit 2
     fi ;;
esac
exit 0
