# Chapter 12: prove it's still true in ninety days

A correct setup is one that still scores against its own golden set ninety days later.
Not one that runs, not one that looks well-organized. One that answers the questions you
actually ask as accurately in month four as it did in month one, and can show you the
difference.

## The calendar

`vault-skeleton/OPERATING.md` goes at the vault root. Four rows, each naming its
scheduler, because a calendar that does not say what runs it is a list of intentions.

```bash
cp vault-skeleton/OPERATING.md ~/your-vault/OPERATING.md
```

Change the times and the days to yours. Keep the "Runs it" column filled on every row, and
keep the scheduler note: `/loop` cannot carry a ninety-day cadence, because recurring tasks
expire seven days after creation, fire one last time and delete themselves.

## The monthly run

```bash
mkdir -p ~/.claude/scheduled-tasks/vault-eval
cp scheduled-tasks/vault-eval/SKILL.md ~/.claude/scheduled-tasks/vault-eval/
```

Then point a Desktop task at it on the Weekly preset. The monthly gate is the first
paragraph of the prompt: if this month's score file already exists, print `EVAL_COMPLETE`
and stop without running anything.

As printed in the book, that task cannot write its own output file. It runs with
`--permission-mode dontAsk`, which denies anything not explicitly allowed and means it
literally, and the book's only allow list has no `eval/` entry in either direction, while
`stage-only.sh` blocks it a second time. Both artifacts are corrected here. GOTCHAS.md has
the book's list beside the one that ships.

## The score file

`score-file.template.md` in this folder, blank. The delta section is the entire point: an
aggregate that goes from 17/20 to 17/20 looks like stability and can hide two questions
breaking while two others start passing. Per question, or you are measuring nothing.

## What success looks like

Two dated scores and a named cause for the difference between them.

Read that again, because it isn't "the second score is higher". A drop is a legitimate
result and it is often the more useful one. The diagnosis ladder, in order:

1. **the vault grew and the index did not get pruned.** Most common by a distance
2. **a supersession fired wrongly.** Check this first if a question that used to pass now fails cleanly. Chapter 11 has the detection and the revert
3. **the loop skipped nights.** Look for gaps in `reports/dream/`
4. **the golden set went stale.** The expected answer changed and nobody updated the question. Fix the question, not the vault, and treat it as a good sign

A score that falls and is explained is a working instrument. A score that only ever rises
is usually a golden set nobody has updated. If you are reporting these to a client, say
that out loud in the first month, before you have a drop to explain.

## Your next ninety days

Week 1, schedule nothing. Run the sweep by hand in `report_only` and tune the prompt.
Weeks 2 to 4, schedule it, review weekly, graduate nothing. Day 30, first score and the
cost sheet the same day. Days 31 to 60, graduate exactly one class. Day 60, second score
and your first delta, and read the per-question rows rather than the total. Day 90,
quarterly review and an honest call about whether this earned its keep.

Both answers are fine at day ninety. If the numbers say it never paid back, keep the
schema, the gate and the golden set, run them quarterly by hand, and stop the scheduled
job.

Put those five dates in whatever you actually look at. Not in the vault.
