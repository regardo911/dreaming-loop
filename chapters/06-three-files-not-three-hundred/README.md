# Chapter 6: three files, not three hundred

The read path. Two things load at session start, the constitution and `INDEX.md`, and
everything else is on demand. This is what makes a nightly loop affordable.

## Run the checks on the sample vault first

```bash
chapters/06-three-files-not-three-hundred/index-check.sh fixtures/vault-small
```

That is a five-page vault with an `INDEX.md`, and it isn't clean. Three things in it
disagree with each other and the script's job is to name them. Run it before you look at
the fixture, then go and read what it found. `SPOILERS.md` at the repo root has the
answer key, and opening it first spoils a two-minute exercise.

Exit 0 means clean. Exit 1 means the map and the territory have separated.

## Then on your own vault

```bash
chapters/06-three-files-not-three-hundred/index-check.sh ~/your-vault
```

Run it every time the loop runs. Under a second on a vault of any personal size.

Check 1 is the dangerous one. A page with no index entry is a page the agent will never
open under your retrieval rule, and it fails silently and permanently. You wrote the
page, it went into the vault, and it doesn't exist as far as retrieval is concerned.

## The third check does not match the book

The printed version is this:

```bash
grep -rl 'fact_state: superseded' pages | while read -r p; do
  grep -q "\`$p\` .*superseded" INDEX.md || echo "STATE DRIFT: $p"
done
```

It matches the word `superseded` anywhere on the index line. The book's own index example
gives a retired page the hook "superseded deploy paths and why each changed", so the
prose satisfies the grep, and flipping that line's state to `current` while the page still
says `superseded` prints nothing at all. Checks 1 and 2 are correct as printed.
`index-check.sh` reads the state segment at the end of the line instead.

## Build the index

`index-build-prompt.md` in this folder. Run it once against the pages you already have,
then rebuild rather than patch: every line in the index is derived from a page, so the
correct operation when it drifts is to regenerate the section, not to fix the line. A
patched derived file disagrees with its source in one more place than it did before, and
nothing recorded that.

The flag at the bottom is worth more than the index on the first run. A page whose hook
does not fit in 150 characters is almost always two pages that got merged in a hurry, and
those are disproportionately the ones that rot, because half of a merged page can go bad
while the other half stays true.

## Measure it

```
/context
```

Slash command, inside your own Claude Code session. Run it in a fresh session before you
wire the index, and again after, and note two things each time: the total and how many
files got opened answering a question you ask often.

Files opened should drop to five or fewer, and the agent should name them.

There is no tool here that computes that delta and there is not going to be. The number
that matters in this chapter is yours, in your `/context` output, on your vault. A wrapper
around `/context` would print an estimate of a number you can read directly, which is the
worst of both.

Write it down somewhere you will find it again. It is the baseline you compare against at
day ninety.

Honest branch: a small delta is a real result. It means your index was already lean or
your vault is small. The 150-character budget is what stops it going bad at four hundred
pages, and that is the part that was worth the chapter.

## What loads, and what survives a compaction

Your `INDEX.md` has no cap. Nothing measures it, nothing warns about it, nothing
truncates it. The 200-lines-or-25KB cap everybody repeats applies to `MEMORY.md` and to
nothing else here, not to `CLAUDE.md` and not to your index. The danger is not truncation.
It is that nothing stops the file growing and nothing bills you visibly for it.

And keep the constitution in the project-root `CLAUDE.md`, unscoped. Rules carrying
`paths:` frontmatter are lost after a compaction until a matching file is read again. An
overnight run that compacts at 2am finishes the night ungoverned: not blocked, not
errored, ungoverned, and in the morning you have a changelog with a clean first half.
