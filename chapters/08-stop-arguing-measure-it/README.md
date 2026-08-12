# Chapter 8: stop arguing, measure it

Stage PROVE, first half. Four credible people gave four incompatible answers about
retrieval and none of them measured the same vault. This chapter replaces that with a
number from yours.

## Count your tokens before you build anything

```bash
cd ~/your-vault
find pages -name '*.md' -exec cat {} + | wc -c | awk '{printf "%d chars ≈ %d tokens\n", $1, $1/4}'
```

Runs bare, no model, no key. If you come in under 200,000 tokens, about 500 pages of
material, then the whole knowledge base fits in a prompt and arms two and three are
optional for you. Run them anyway to find out by how much, not whether.

## The FTS5 trap, proved on two rows

```bash
sqlite3 :memory: < chapters/08-stop-arguing-measure-it/fts5-sign-proof.sql
```

Runs bare. Better matches score more negative, so `ORDER BY bm25(ft)` returns best first
with no `DESC`, and adding `DESC` because it looks right gives you the worst matches
first, ranked confidently, with no error. The author lost a day and a half to it, in the
direction that confirmed what he already believed.

The magnitudes depend on your corpus statistics. The sign and the ordering are what
matters and they hold. `k1` and `b` are hard-coded at 1.2 and 0.75 and you can't tune
them.

## Build the golden set

`vault-skeleton/eval/golden-set.yaml` ships empty, with the book's three stanzas printed
above the blanks as the format. Twenty questions minimum, including at least three
superseded traps and three should-fails. Budget an hour.

Use questions you have actually asked. Go through your own history rather than inventing
plausible ones: invented questions are unconsciously written to match the pages you
remember writing, and a set like that scores high on everything and discriminates nothing.

Every fact you have marked superseded is a golden question, because "what is the deploy
path" must return the new page and must not return the old one. That is the behavior
Chapter 3 built and nothing has ever verified it.

## Score an arm

```bash
cd ~/your-vault
eval/score.sh index chapters/08-stop-arguing-measure-it/prefix-index.txt
```

Needs your own Claude Code, `jq`, and `yq` which you install yourself. One billed call
per question. Writes `eval/results-<arm>.jsonl`, one line per question, cost captured per
call. Keep every one of those files forever: at day ninety the interesting artifact is the
diff between this month's failures and last month's, and you can't reconstruct that from
an aggregate.

Fix k and say so. k is 5 here, because Chapter 6's retrieval rule permits five reads, so
recall@5 describes your real system rather than a hypothetical one.

## Fill in the table

`bakeoff.template.md` in this folder, and every cell in it is blank. That is deliberate
and it is the book's own position: "Those illustrative numbers are from my vault and they
are not your answer." The book's filled table is printed inside the template, labelled,
below the blank one.

Look at the shape rather than the values. Raw recall is the number everybody quotes and
the least useful column in the table. The trap columns are the ones that tell you whether
your loop can be trusted, because arms two and three have to retrieve a page before they
can discover it is dead, and an index-based arm filters before it reads.

## What success looks like

You can state a recall number for your own vault and defend the arm you picked, including
naming the questions it fails. If you can't name the failures you have an aggregate, not
a measurement.

And write the reversal conditions. A decision with no reversal condition is a preference,
and in six months you won't remember which one you had.

## Three of the four failure shapes are fixed by writing

Vocabulary mismatch, where the question says "release" and the page says "shipping": fix
the index hook, not the retrieval layer. Over-answering on a should-fail question: fix the
retrieval rule, because the model's helpfulness is outvoting "if the index has no entry
that fits, say so and stop". Right page and wrong answer: the page holds two facts where
you thought it had one, and it wants splitting.

Only state leak needs machinery, and it needs `fact_state` in whatever index you search.
