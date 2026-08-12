# Chapter 10: what this actually costs you

Two commands and a five-row sheet. No scripts, and the book means that as an instruction:
the obvious move here is a wrapper that parses these and draws a dashboard, and the
wrapper breaks on a release and tells you nothing the commands do not.

Read [DISCLAIMER.md](../../DISCLAIMER.md) first. The template computes from inputs you
supply and predicts nothing.

## Per run

```bash
claude -p "$(cat ~/.claude/scheduled-tasks/vault-dream/SKILL.md)" \
  --output-format json --permission-mode dontAsk | jq '.total_cost_usd'
```

Your own Claude Code, your own tokens. Attach it to the run log you already write and you
have a per-night cost series without doing anything extra.

## Per period

```
/usage
```

Slash command, interactive session, `d` and `w` toggles. Computed from local session
history on that machine only, so if the loop runs on a different machine than the one you
work on, and it should, run `/usage` there.

Both figures are client-side estimates computed from token counts at list rates and can
differ from your actual bill. Good relative measure, approximate absolute one. If you are
billing a client from them, reconcile against a real statement once and note the ratio.

## Fill in the sheet

`cost-sheet.template.md` in this folder. Five rows, all blank.

Four inputs and only one of them comes from this chapter. Cost per run is measured above.
Runs per month is your schedule. Review minutes per month is Chapter 5 at your settled
cadence. Hand-correction time per finding is Chapter 4, and you timed it on a clock.

That last one is why nothing here can pre-fill the sheet: the payback month is driven
almost entirely by hand-correction time avoided, so the number that decides whether this
was worth doing is the one you measured in Chapter 4, not the one you measure here.

## What success looks like

You can state, from your own data, what your vault costs per month and which month it paid
for itself. Or you find that it has not, and that is a real result. Write it down.

Three levers before you conclude the approach is wrong, in this order: cut the fire
interval, because rot accrues on a slower clock than your schedule; narrow the sweep to the
phase where your findings concentrate; shrink the index, because a bloated one costs on
every single fire including the ones that find nothing.

If you have pulled all three and it still does not clear, stop running the loop and keep
the schema, the gate and the golden set. Those are cheap and they are most of the value.

## The cost that is not tokens

The money is not the cost of this system. The attention is, and attention does not show up
in `total_cost_usd`, which is why it grows without anybody noticing.

Log every minute you spend on the vault as a system rather than as a tool, for one month.
Reviewing changelogs counts. Tuning the sweep prompt counts. Reading about somebody else's
vault setup absolutely counts. Then set a ceiling and hold it.

A maintenance loop is unusually good at feeling like progress. It produces reports, the
reports have numbers, the numbers move, and none of that is your actual job.
