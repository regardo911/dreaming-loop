<!-- chapters/08/bakeoff.template.md - Chapter 8's deliverable. Copy to <vault>/eval/bakeoff-001.md
     and fill it. Every cell ships blank because every cell is yours: the book prints its own
     table and then disowns it, "Those illustrative numbers are from my vault and they are not
     your answer." The book's filled version is at the bottom, labelled, so you can see the
     shape without inheriting the values. -->
# Retrieval bake-off — run 1 · vault: ___ pages ≈ ___ tokens

k = 5. State it, because recall@5 is a different claim from recall@10.

| Arm | recall@5 | superseded traps passed | should-fails passed | cost/query |
|---|---:|---:|---:|---:|
| 1. INDEX.md + targeted reads | | | | |
| 2. FTS5 lexical (rank, weighted hook) | | | | |
| 3. Embeddings (pgvector, top-5) | | | | |

## Per-question failures

One line per failed question, with the reason. This section is the deliverable; the table
above is the summary of it.

- q__ — 
- q__ — 
- q__ — 

## Decision



## What would change this

A decision with no reversal condition is a preference. Name the thresholds:

- vault passes 200k tokens (currently ___) → re-run; the whole-vault fallback dies first
- trap column on arm 2 reaches 3/3 (would need `fact_state` in the FTS index)
- recall@5 on the chosen arm drops below ___ on a monthly re-run → investigate before switching

---

## The book's own table, for shape only

These are one practitioner's numbers on a 214-page vault. They are not a target and they
are not a baseline for yours.

```markdown
| Arm | recall@5 | superseded traps passed | should-fails passed | cost/query |
|---|---:|---:|---:|---:|
| 1. INDEX.md + targeted reads | 17/20 | 3/3 | 2/3 | $0.011 |
| 2. FTS5 lexical (rank, weighted hook) | 18/20 | 1/3 | 1/3 | $0.004 |
| 3. Embeddings (pgvector, top-5) | 16/20 | 0/3 | 0/3 | $0.009 |
```

The shape is what transfers: the arms land within two of each other on raw recall and
separate completely on the trap columns.
