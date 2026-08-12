---
name: vault-dream
description: Nightly vault maintenance. One phase per run. Proposes, never lands.
---
<!-- scheduled-tasks/vault-dream/SKILL.md - Chapter 7, also printed at Appendix A4.
     Copy to ~/.claude/scheduled-tasks/vault-dream/SKILL.md. The frontmatter carries only
     name and description; schedule, working folder, model and enabled state live in the
     Desktop app and are NOT in this file. See SCHEDULE-NOTE.md. -->

# Dreaming loop

Working folder is the vault root. Read `CLAUDE.md` first; it governs this run.

## 0. State
Read `dream-state.json`. It tells you the last phase run and what has already
been dreamt about. If it is missing, start at phase 1 and create it.

## 1. Phase (one per run, in rotation)
project_audit → action_audit → people_audit → graph_hygiene → synthesis

## 2. Sweep
Run `pages/SWEEP.md` scoped to this phase's slice, ordered by inbound backlinks,
descending. Ceiling: 30 pages. Stop at the ceiling and record where you stopped.

## 3. Recontextualize (synthesis phase only)
For each finding where a newer fact overrules an older one:
- The newer page's `supersedes` points at the older page. The older page's
  `fact_state` becomes superseded and gets a `superseded_why` line.
- SAME ENTITY and SAME TYPED FIELD, or it is not a supersession. If you are
  matching on how similar the prose reads, you are doing it wrong. Stop.
- Where 3+ facts about one entity are scattered, write ONE consolidated page
  that links back to every source. Never delete a source.
- `provenance: inferred` is NEVER auto-corrected. Report it and move on.

## 4. Write
Everything goes under `staging/`. Emit `staging/CHANGELOG.md` in the four
buckets. Nothing lands in `pages/`. That is Chapter 5's gate and it is not
yours to open.

## 5. Report and signal
Write `reports/dream/<run-id>.md`: phase, pages read, findings by class and
confidence, proposals made, where you stopped.
Update `dream-state.json`.
Then print EXACTLY ONE of these as your final line:
  DREAM_CYCLE_COMPLETE
  DREAM_RUN_COMPLETE
  DREAM_ERROR: <description>. Manual intervention needed.
