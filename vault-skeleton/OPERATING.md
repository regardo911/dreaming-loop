<!-- OPERATING.md - the operating calendar. Chapter 12. Lives at the vault root, because a
     calendar in your head is not a deliverable. Times and days are the book's; change them
     to yours, but keep the "Runs it" column filled on every row. -->
# Operating calendar

| When | What | Runs it | Output |
|---|---|---|---|
| Nightly 03:00 | sweep, one phase, ceiling 30 | Desktop task `vault-dream` (Daily) | `reports/dream/<run>.md` + exit signal |
| Weekly, Fri | review changelog, prune index | me, 15 min | approved diff, `reports/rejected.md` |
| Monthly, 1st | golden-set re-run + cost sheet | Desktop task `vault-eval` | `eval/scores/<YYYY-MM>.md` |
| Quarterly | schema + golden-set + scope review | me, 1 hr | updated `SCHEMA.md`, retired questions |

Scheduler note: `/loop` is NOT used anywhere here. It expires after 7 days.
Desktop tasks skip runs when the machine sleeps; check for gaps in reports/dream/.
