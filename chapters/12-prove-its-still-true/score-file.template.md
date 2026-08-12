<!-- chapters/12/score-file.template.md - Chapter 12. The vault-eval task writes this file to
     <vault>/eval/scores/<YYYY-MM>.md by itself; this copy is the shape, so you know what to
     look for the first time and can write one by hand if you run the golden set manually.
     Blank on purpose. A seeded score destroys the only instrument the book delivers. -->
# Golden-set score — ____-__

k = 5.

| Metric | This month | Last month |
|---|---:|---:|
| recall@5 | __/__ | __/__ |
| superseded traps passed | __/__ | __/__ |
| should-fails passed | __/__ | __/__ |

## Per question

| id | class | pages_read | expect_page returned | must_not_return appeared | confident |
|---|---|---|---|---|---|
| q01 | | | | | |
| q02 | | | | | |
| q03 | | | | | |

## DELTA

Every question whose result changed in either direction, and why. A question that flipped
in both months running is the interesting one.

| id | last month | this month | cause |
|---|---|---|---|
| | | | |

## Diagnosis

If something regressed, which rung of the ladder: index not pruned · supersession fired
wrongly · loop skipped nights · golden set went stale. Name it here, in a sentence. An
unexplained drop and an unexplained rise are the same amount of evidence, which is none.
