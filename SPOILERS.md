# Spoilers: what is wrong with fixtures/vault-small

Stop here if you haven't run the index checks against it yet. The whole point of that
exercise is finding these yourself, and it takes two minutes.

```bash
chapters/06-three-files-not-three-hundred/index-check.sh fixtures/vault-small
```

---

Three defects, one for each check.

**`pages/onboarding.md` has no entry in `INDEX.md`.** Check 1. Under the retrieval rule
the agent reads the index first and opens at most five candidate pages, so a page with no
line in the index is never opened. It is in the vault, it is correct, and it does not
exist as far as retrieval is concerned. No error, nothing looks wrong, and this is the
failure that stays hidden longest.

**`INDEX.md` has a line for `pages/pricing.md`, which is not there.** Check 2. The index
is a duplicate of record: it holds its own copy of which pages exist, and a copy is wrong
the instant the original moves. Rebuild the section rather than deleting the line, because
patching a derived file makes it disagree with its source in one more place.

**`pages/deploy-history.md` says `fact_state: superseded` and its index line says
`current`.** Check 3. The page is retired and the map still advertises it as live, so a
question about the deploy path can pull back the version the vault already knows is dead.
That line is also the reason the book's own third check does not catch this: its hook text
starts with the word "superseded", the printed grep matches that word anywhere on the
line, and a real drift prints nothing. GOTCHAS.md has the run.

Everything else in that fixture is consistent on purpose. If you found a fourth thing,
open an issue, because that is a bug in the fixture.
