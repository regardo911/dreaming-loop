#!/usr/bin/env bash
# hooks/protect-sources.sh - Chapter 2, byte-identical to Appendix A2.
# Installs to <your-vault>/.claude/hooks/protect-sources.sh, wired as PreToolUse.
# Fails OPEN (exit 0) when jq is absent. Run `jq --version` before you trust it;
# 127 means install jq now rather than debugging a hook that never fires.
# Blocks WRITES to sources/, by tool or by shell. PreToolUse: exit 2 blocks, exit 1 does NOT.
payload=$(cat)
case "$(jq -r '.tool_name // ""' <<< "$payload" 2>/dev/null)" in Read|Grep|Glob) exit 0 ;; esac
target=$(jq -r '[.tool_input.file_path, .tool_input.path, .tool_input.notebook_path,
                 .tool_input.command] | map(select(.)) | join(" ")' <<< "$payload" 2>/dev/null)
grep -qE '(^|[^A-Za-z0-9_])sources/' <<< "$target" || exit 0
echo "BLOCKED: sources/ is canonical and read-only. Write the correction to pages/ instead." >&2
exit 2
