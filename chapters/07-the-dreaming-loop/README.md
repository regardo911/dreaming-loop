# Chapter 7: the dreaming loop

Stage RECONTEXTUALIZE, and the chapter where stages 1 through 4 stop being four things
you run and become one thing that runs without you.

Four files, and they live in three places because two of them are not in your vault:

| File | Where it goes |
|---|---|
| `scheduled-tasks/vault-dream/SKILL.md` | `~/.claude/scheduled-tasks/vault-dream/SKILL.md` |
| `vault-skeleton/bin/dream.sh` | `<vault>/bin/dream.sh`, `chmod +x` |
| `vault-skeleton/dream-state.json` | `<vault>/dream-state.json` |
| `vault-skeleton/settings.permissions.json` | merged into `<vault>/.claude/settings.json` |

## Run it once, by hand, before you schedule anything

```bash
WRITE_MODE=report_only ~/your-vault/bin/dream.sh ~/your-vault
```

Needs your own Claude Code. The runner takes the vault root as `$1` or as the `VAULT`
environment variable; the printed version hardcodes `VAULT=~/vault` and that is the one
line in it that has to change.

Then check the signal, before you look at anything else:

```bash
grep -oE 'DREAM_(CYCLE_COMPLETE|RUN_COMPLETE|ERROR)' ~/your-vault/reports/dream/last-run.log | tail -1
```

If that prints nothing, or prints `DREAM_ERROR`, the run didn't finish and it doesn't
matter what any dashboard says. A green status means the session started and exited
without an infrastructure error. It does not mean the task in your prompt succeeded, and
the author watched eleven consecutive greens over a job that was doing nothing at all.

## What the runner is allowed to be

Two conditions, both required: the process exited zero, and the loop printed its own
completion signal. Either one alone is a lie somebody has already believed.

```bash
tail -c 4000 "$LOG" | grep -qE 'DREAM_(CYCLE|RUN)_COMPLETE' && ok=1 || ok=0
[[ $rc -eq 0 && $ok -eq 1 ]] || { ... exit 1; }
```

Keep it that size. The moment it starts parsing the JSON, extracting counts and deciding
whether the run was good enough, it is a program that needs its own tests and you will be
debugging your monitor instead of your vault.

Its control flow is testable without a model, and `test/run-offline.sh` does exactly that
with a stub `claude` on `PATH` that echoes a canned payload. That test covers the lock,
the liveness checks, the signal grep and the exit code. It does not test the loop, and
nothing here does: what the model decides to supersede at 3am is not something a shell
script can assert.

## Pick a scheduler, and know its disqualifier

| Option | Sees local files | The disqualifier |
|---|---|---|
| `/loop`, in-session | yes | expires 7 days after creation, fires once more, deletes itself. Only fires while Claude Code is running and idle |
| Cloud routines | **no (fresh clone)** | runs against a clone in the cloud. Minimum interval 1 hour |
| **Desktop scheduled tasks** | yes | sleeps through a scheduled time and the run is skipped. Closing the lid still sleeps. One catch-up run, not a backlog |
| `cron` plus `claude -p` | yes | portable, and it is the only one that can carry `WRITE_MODE` |

Desktop with Keep computer awake on, or `cron` if the machine stays up anyway. Both are
in `scheduled-tasks/SCHEDULE-NOTE.md` with the four settings that are not in `SKILL.md`.

```cron
0 3 * * * WRITE_MODE=document_writes /Users/you/vault/bin/dream.sh
```

## Do not add --bare

The documentation recommends it for scripted calls, and it skips hooks, skills, MCP
servers, auto memory and `CLAUDE.md`. That is your `PreToolUse` gate and your
constitution, absent from the one run nobody is watching. And bare mode does not use your
subscription login, so it bills an `ANTHROPIC_API_KEY` instead, nightly, with nothing
announcing the switch.

If you must, pass `--append-system-prompt-file` to put the constitution back and set the
key knowing what it means.

## What success looks like

It ran while you were asleep, it found something you did not know about, and it told you
so. Three things in the morning, in that order: the signal, then the changelog, then open
both pages of a supersession and confirm the old one is still there, still readable,
marked superseded, with a line saying what overruled it. If the old page is gone or its
body has been rewritten, stop and fix the prompt.

## The first fortnight gets three things wrong

Run in `report_only` for a week. A new loop is miscalibrated in three predictable ways
and all three are cheap to fix before it can write anything.

It finds too much, and about half of that is `stale` class firing on elapsed time alone.
Don't make the sweep less sensitive; raise the bar for what reaches the changelog so
only `high` confidence proposes.

It finds the same thing every night, which is the `dreamt` list not doing its job plus
`reports/rejected.md` not being read. `reject.sh` in Chapter 5 writes that file, and the
`SKILL.md` reads it.

And it proposes supersessions that are not supersessions. Look at the `STALE` bucket and
ask, for every row, whether the two pages genuinely share an entity and a typed field or
whether they merely read alike. More than one or two in a week means the sweep prompt is
matching on prose and you tighten it before granting write mode.

The number to watch is not findings. It is findings you acted on divided by findings
proposed, and that ratio is yours to measure. Under ten percent and the loop is generating
work rather than doing it.

## Exercise

Time one correction through the loop: read the changelog row, decide, apply. You timed
the same job by hand in Chapter 4. Success condition is two numbers written down, both
from your own clock, because those two are the entire input to Chapter 10's payback month
and nothing in this repo can supply either.
