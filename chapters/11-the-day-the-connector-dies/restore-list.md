<!-- chapters/11/restore-list.md - Chapter 11's deliverable. Keep it in the vault, and keep a
     copy somewhere that is not the vault. Not a backup script: a list, because the script is
     easy and the list is what people get wrong. -->
# Restore list

- [ ] vault repo (git remote)          — pages, sources, INDEX.md, CLAUDE.md, SCHEMA.md
- [ ] .claude/settings.json            — the deny block
- [ ] .claude/hooks/                   — stage-only.sh, protect-sources.sh
- [ ] ~/.claude/scheduled-tasks/vault-dream/SKILL.md
- [ ] ~/.claude/scheduled-tasks/vault-eval/SKILL.md
- [ ] schedule settings (NOT in SKILL.md): Daily · folder=<vault root> · Keep computer awake ON
- [ ] eval/golden-set.yaml + eval/answer.schema.json + eval/results-*.jsonl
- [ ] eval/scores/                       — the series is the deliverable, not the last file
- [ ] dream-state.json

## The drill

1. Move the vault aside. `mv ~/vault ~/vault.hidden`. Move it, do not copy it.
2. Restore into a fresh directory using only this list. Reach for something not on it and you add it and start again.
3. Time it. Write the elapsed time here: ______
4. Re-run three golden-set questions, including one superseded trap.

Pass condition is the restored vault scoring what it scored before you broke it. Files
being present is not the test.

## Row 6 is the one that gets people

The schedule, working folder, model and enabled state live in the Desktop app, not in
`SKILL.md`. Restore from backup and you get the prompt back with no schedule attached, and
nothing errors, and the loop simply never fires again.
`scheduled-tasks/SCHEDULE-NOTE.md` is where you write those four values down.
