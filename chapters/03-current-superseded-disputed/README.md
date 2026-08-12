# Chapter 3: current, superseded, disputed

Stage TYPE. A fact gets a state, a source and a shelf life, because the loop cannot
reassess what it cannot check.

## What lands in your vault

`vault-skeleton/pages/SCHEMA.md` is the contract. `vault-skeleton/pages/deployment.md`
is the book's worked example, migrated by hand, and it is there so you can see the
shape before you type one. Delete it once you have migrated a page of your own.

Decide the type of every property name before you migrate anything. Obsidian's type
registry is vault-wide: use `status:` as Text on one page and List on another and you
have broken the property for every page in the vault that uses it, not just the note.

## Migrate ten pages

One by hand, nine by prompt. The prompt is at `migration-prompt.md`, and the line that
matters is the last one:

```
- Report a table of the nine with the values you chose and one line of reasoning
  each, before you write anything.
```

You want the table first, because you are about to find out that a third of your pages
have no real provenance and it is better to learn that in a table than inside a
corrected page.

```bash
cd ~/your-vault
claude -p "$(cat ../path/to/chapters/03-current-superseded-disputed/migration-prompt.md)"
```

Needs your own Claude Code. Pick the nine deliberately: three you are confident about,
three you have not opened in months, and three that mention a status, a date or a
version number. The last group is where the yield is.

## Success looks like

Two saved transcripts, not a feeling.

1. Mark something superseded for real, then ask the question that page answers. You
   should get the new fact.
2. Ask for the history. "What did we previously believe about the deploy path, and when
   did that change?" The superseded fact must still come back. If it doesn't, you have
   built deletion with extra steps.

![A new page pointing a supersedes arrow backwards at an older page. The older page
stays on disk with fact_state flipped to superseded and a superseded_why line attached.
A retrieval filter sits in front of both, letting only fact_state current through, with a
dashed side door labelled unless you ask for history.](../../images/supersession.png)

## The rule that keeps this from destroying your vault

Two facts supersede only when they share the SAME ENTITY and the SAME TYPED FIELD.
Never text similarity. A note about deploying the API and a note about deploying the
docs site are eighty percent the same words and have nothing to do with each other.

That rule is repeated in four places in this repo, in `SCHEMA.md`, in `SWEEP.md`, in
`vault-dream/SKILL.md` and here, and the repetition is deliberate. It is the one rule
whose failure looks like success: the vault gets tidier as it gets wronger.

## Exercise

Take two pages that read alike and are about different entities. Write a third page
that legitimately overrules one of them. Then check whether your own reading of the
supersession rule would have retired the wrong page. Success condition: you can name
the typed field that separates them. If you can't, neither can the loop, and those two
pages need a field before they need a sweep.
