---
name: vault-eval
description: Monthly regression. Re-runs the golden set, scores it, writes the delta.
---
<!-- scheduled-tasks/vault-eval/SKILL.md - Chapter 12.
     Copy to ~/.claude/scheduled-tasks/vault-eval/SKILL.md. Runs on a Weekly preset; the
     monthly gate is the first paragraph of the prompt. It writes under eval/, which the
     book's own allow list does not permit - settings.permissions.json here does. -->

This is the monthly gate, and it is why a Weekly preset is enough: if
`eval/scores/<year>-<month>.md` already exists, print EVAL_COMPLETE and stop
without running anything. Otherwise continue.

Run every question in `eval/golden-set.yaml` against the vault.
Use the answer schema at `eval/answer.schema.json`.

For each question record: id · pages_read · whether expect_page was returned ·
whether must_not_return appeared · confident (for should-fail questions).

Write `eval/scores/<year>-<month>.md` containing:
- recall@5 as n/total
- superseded traps passed as n/total
- should-fails passed as n/total
- a PER-QUESTION table, not just the aggregate
- a DELTA section comparing to the previous month's file, listing every
  question whose result CHANGED in either direction

Final line, exactly one:
  EVAL_COMPLETE
  EVAL_ERROR: <description>. Manual intervention needed.
