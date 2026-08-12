# Chapter 11: the day the connector dies

Five failure classes. Each one has happened to somebody, each has a recovery, and the
rule for this chapter is that a drill you have not run is not a runbook, it is a wish.

## Test the fallback while nothing is broken

Two minutes. Quit Obsidian entirely, not minimized, quit. Then from the vault root:

```bash
claude -p "$(cat pages/SWEEP.md)" --permission-mode dontAsk
```

No MCP server, no plugin, no socket. If that fails, your loop has a hard dependency you
did not know about, and the usual culprit is a sweep prompt that shells out to `obsidian`
for something a plain file read would do. Find it on a Tuesday afternoon rather than on
the morning something goes down.

## The restore list

`restore-list.md` in this folder. Nine checkboxes, because the script is easy and the list
is what people get wrong.

Your vault is in git so pages come back. Three things don't, and they're the ones that
make the vault work:

- the configuration, including the scheduled task's four settings that are not in `SKILL.md`
- the eval history: your per-run `.jsonl` files are probably not in the vault, and the series is the deliverable
- the transcripts, which have a setting you should choose rather than inherit

## Break it on purpose

```bash
mv ~/vault ~/vault.hidden
```

Move it, not copy it, so the failure is real. Then restore from your list into a fresh
directory and time it, using only the list. If you reach for something not on it, add it
and start again.

Nothing in this repo scripts that move. It is one line, it is a reader's real notes, and
a script that runs `mv` against a path somebody typed once is the wrong shape of tool.

## What success looks like

The restored vault scores the same as it did before you broke it. Not "the files are
there". The same recall on the same questions, from your Chapter 8 golden set, including
one superseded trap.

If the score drops, you restored the pages and not the index, or not the schema. That
finding is worth more than the drill: your backup preserved the content and lost the
machinery that made the content findable.

## The kill drill

```bash
./bin/dream.sh & sleep 20; kill %1
```

Three things to check. The lock released, because a `trap` that did not fire leaves you
locked out in the morning. The failure wrote a `DREAM_ERROR` line rather than silence, a
killed run that reports nothing being indistinguishable from a run that had nothing to do.
And on restarting, it reads `dream-state.json`, sees where the cursor stopped and resumes
rather than redoing. Run that last part after a night that finished cleanly: a first-ever
run has no state to resume from, and that is correct rather than broken.

`test/run-offline.sh` exercises the lock, the liveness checks and the signal handling
against a stub `claude`, so you can see the control flow behave before you spend a token
on it. It cannot tell you whether your real loop resumes. Only your own log can.

## It ran, and it was wrong

The worst failure in the book and the least dramatic to look at. The signal says
`DREAM_CYCLE_COMPLETE`, the changelog has nine rows, eight are correct, and one marked a
true page as superseded on a prose match. Nothing looks wrong. The vault looks tidier. And
a correct page has been filtered out of every answer from now on.

```bash
chapters/11-the-day-the-connector-dies/changelog-forensic.sh ~/your-vault
```

Runs bare against `reports/changelog.md`. A page appearing in `STALE` more than once is
suspicious on its face: something already superseded should not need superseding again.
Whether a given repeat is a false supersession is your call, not the script's.

The narrow fix, because everything the loop does is additive:

```bash
git log --oneline -- pages/deployment.md
git revert <sha>
```

The `superseded_why` line is what makes this a two-minute job instead of an archaeology
project. Read the reason, see that it says something like "both pages describe deployment",
recognize that as a prose match rather than a field match, revert.

## One writer

Readers are unlimited. Humans editing pages is a git problem and git already handles it.
The rule is one scheduled writer, enforced by the `mkdir` lock in `bin/dream.sh`, and the
review gate is the second line: even if two runs overlap, both write to staging and
neither lands unreviewed.

A stale lock in the morning is a run that died hard, and that is information rather than
an inconvenience.
