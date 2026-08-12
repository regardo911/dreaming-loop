<!-- chapters/09/install-sequence.md - Chapter 9, BUILD STEP 1. Thirteen ordered steps, no
     commentary. Hand it to a second person and watch without helping. Then delete every
     step that says "adjust to taste": those are the steps you will be on the phone about. -->
# Install sequence

1. Create `sources/` and `pages/`. Move anything with an origin outside the agent into `sources/`. Commit.
2. Write the constitution at the project-root `CLAUDE.md`, unscoped, under 200 lines.
3. Write the deny block: `Edit(sources/**)`, `Read(sources/private/**)`.
4. Install `protect-sources.sh` as a `PreToolUse` hook. Confirm `jq --version` first.
5. Write `pages/SCHEMA.md`. Decide one Obsidian type per property name, vault-wide.
6. Migrate ten pages: one by hand, nine by prompt, table of values reported before any write.
7. Build `INDEX.md` from `pages/`, 150-character hooks, grouped under H2 headings.
8. Add the retrieval rule to the constitution: index first, at most 5 pages, say which ones.
9. Install `pages/SWEEP.md` and run the first sweep in `report_only`.
10. Install `stage-only.sh` and the four-bucket output contract. Add `staging/` to `.gitignore`.
11. Install the scheduled task: `SKILL.md` to `~/.claude/scheduled-tasks/vault-dream/`, working folder set to the vault root, Keep computer awake on. Record the schedule settings in the vault.
12. Build the golden set from their own questions. Twenty minimum, three traps, three should-fails.
13. Run the bake-off. Record the arm, the recall number, and what would reverse the decision.

Steps 1 to 11 are the install. Steps 12 and 13 are the instrument, and they are what makes
the retainer defensible, so do not let them slide to "later".
