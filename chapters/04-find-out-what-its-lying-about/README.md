# Chapter 4: find out what it's already lying about

Stage SWEEP, run once by hand so you see what it finds before you ever let it run while
you sleep.

## The one command

```bash
cd ~/your-vault
claude -p "$(cat pages/SWEEP.md)" --permission-mode dontAsk
```

Needs your own Claude Code, and it spends your own tokens. Expect a few minutes on a
vault of a few hundred pages.

`dontAsk` denies anything not explicitly allowed and it means that literally, so this
run needs the allow list from `vault-skeleton/settings.permissions.json` beside the deny
block, or it comes back having read nothing and written nothing and exited clean.

## What success looks like

The report names at least one page you would have defended, and cites both sources so
you can't argue with it.

That is the whole test and it is deliberately unpleasant. The finding count is yours.
This repo does not ship a number, an expected class mix, or a sample `rot-report.md`
with results in it, because nobody has published which finding class yields most in a
personal vault and a seeded report would be a fabricated result sitting in the one file
whose entire job is evidence.

`rot-report-format.md` in this folder is the block format, printed as the book prints
it and labelled as the book's own vault, not yours.

A report that comes back nearly clean is also a real result, and the chapter gives you
three reasons it happens. Don't manufacture a finding to make the run feel like it
worked.

## Time one fix by hand

Pick a single high-confidence finding and correct it end to end. Read both sources,
decide what is true, write the new page, mark the old fact superseded with a reason,
update the pages that linked to it. Time it.

Write that number somewhere you will find it again. You need it three times: it is the
input to the payback model in Chapter 10, the baseline for what the loop saves you in
Chapter 7, and the thing you compare against at day ninety.

Nothing in this repo can supply it. It is minutes on a clock in your own room.

## On your own vault

| From here | To your vault |
|---|---|
| `vault-skeleton/pages/SWEEP.md` | `<vault>/pages/SWEEP.md` |
| `vault-skeleton/settings.permissions.json` | merged into `<vault>/.claude/settings.json` |

The report writes itself to `reports/rot-report.md`. Commit it. Chapter 12 reads the
stack, and a report with no date cannot be compared to the last one, which is the only
thing it is for.

## Do not fix anything yet

You will finish the report wanting to hand all seventeen findings back to the agent and
say go. Chapter 5 builds the gate that makes that safe. Until it exists, the correct
number of writes is zero.
