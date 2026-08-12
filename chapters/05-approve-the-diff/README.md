# Chapter 5: approve the diff, not the vault

The gate. Not one of the five stages: it is what decides which of their writes may land
while you are asleep, and Chapter 7 is not safe to schedule until this exists.

## Four pieces, about forty lines

| Piece | Where |
|---|---|
| the staging area | `<vault>/staging/pages/` and `<vault>/staging/CHANGELOG.md` |
| the gate | `vault-skeleton/hooks/stage-only.sh`, `PreToolUse`, exit 2 |
| the four-bucket output contract | `output-contract.md`, appended to `pages/SWEEP.md` |
| approve and reject | `approve.sh` and `reject.sh` in this folder |

![The review gate as a sequence with one fork. A loop run proposes into staging slash
pages, which produces a four bucket CHANGELOG labelled NEW, CHANGED, STALE and KEEP
slash DELETE. A human stands at the fork. The approve path runs rsync into pages, then
commit, then appends to reports slash changelog dot md. The reject path runs rm minus rf
on staging, writes reports slash rejected dot md, and an arrow carries that file back to
the next loop run.](../../images/review-gate.png)

## Review, then approve

```bash
chapters/05-approve-the-diff/approve.sh ~/your-vault
```

That prints the changelog and one diff per proposal, and then stops. It writes nothing.
One diff per proposal rather than one diff of the two directories, and that detail is
load-bearing: point `git diff --no-index` at `pages/` and `staging/pages/` and it
compares them as trees, so every page the run did not touch comes back as a deleted
file. On a four-hundred-page vault that is four hundred deletions that are not happening,
wrapped around the three changes you actually need to read.

When you agree with it:

```bash
chapters/05-approve-the-diff/approve.sh ~/your-vault --apply "loop: apply run 004"
```

That runs the rsync, commits `pages/`, appends the changelog row to
`reports/changelog.md`, and then prints the two verifications the book's CHECKPOINT
asks for.

## What success looks like, and the check that lies

The book's CHECKPOINT is "a commit containing exactly one file. If the commit contains
four files, your gate has a hole." Its printed verification does not answer that:

```bash
git --no-pager diff HEAD~1 --stat     # reports 2 files, and the commit is correct
```

`git diff HEAD~1` compares the working tree to `HEAD~1`, so it also reports the
`reports/changelog.md` append that happens after the commit. Follow the printed check
and you will conclude your gate has a hole when it does not. `approve.sh` prints this
instead for the file-count half:

```bash
git show --name-only --pretty=format: HEAD
```

and keeps `git diff HEAD~1 --stat` for the other half of the CHECKPOINT, the rejected
page, which it answers correctly. The rejected page must not appear. Not "should not".

## Rejecting is a write, not a delete

```bash
chapters/05-approve-the-diff/reject.sh ~/your-vault "supersession matched on prose, both pages are about deployment"
```

The reason is a required argument. Six weeks from now the loop will propose the same
change again, and `reports/rejected.md` is what stops it: `vault-dream/SKILL.md` reads
that file before proposing. A rejection with no reason recorded is a rejection you will
make again every Tuesday, and it is the single most common reason people turn these off.

## The auto-apply list

`auto-apply-list.md` ships with two rows and both are the book's examples. Delete them
and start empty. A class earns automation by having been boring five times in a row, and
five is arbitrary but the principle is not.

Two rules keep it from unwinding: nothing graduates into `authorized_maintenance`, ever,
because rewriting a body and marking a fact superseded are the two writes that lose
information. And auto-applied changes still appear in the changelog, marked, because
those are the rows no human looked at and the ones you scan hardest at day ninety.

## Partial approval

Delete the proposals you do not want from `staging/pages/`, then approve the rest. That
is the whole review interface. You already know how to use it and it will still work in
ten years.

## On your own vault

Add `staging/` to your vault's `.gitignore`. Nothing in it is real; it is a proposal in
file form.

`stage-only.sh` here is not the version printed in the book. It carries a `tool_name`
guard the book's version is missing, without which the hook exits 2 on every read in the
default `report_only` mode and the loop cannot read its own constitution. GOTCHAS.md has
the executed evidence and the book's text beside it.
