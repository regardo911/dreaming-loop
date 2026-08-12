# The Dreaming Loop

**Wake up to a list of every fact your vault got wrong overnight, and a recall score you
can still defend at day ninety.**

Companion repository to the book *Obsidian + Claude Code: Build the Dreaming Loop*, from
[youcanbuildthings.com](https://youcanbuildthings.com).

In everyday words: this is a set of small config and prompt files that turn the Obsidian
vault you already have into one that checks itself. A nightly job reads your notes, finds
the facts that stopped being true, and writes up what it wants to change. You approve or
reject each one. Once a month it scores itself on questions you wrote, so you can tell
whether the thing is getting better or worse. You will meet the words *sweep*, *review
gate*, *supersession* and *golden set* below; you don't need any of them yet, and each
one has a folder that explains it when you get there. Start with the branch that sounds
like you.

![The dreaming loop drawn as one machine: five stages in a row, GROUND, TYPE, SWEEP,
RECONTEXTUALIZE and PROVE, each labelled with the chapter that builds it, with the review
gate and the index sitting beside the line as supports rather than in
it.](images/hero.png)

## Start here

**I have a vault, it's months old, and I don't trust what it tells me.** This is the
one. See what would change before anything changes:

```bash
git clone https://github.com/regardo911/dreaming-loop
cd dreaming-loop
./install.sh --vault ~/your-vault
```

Dry run. It reads your vault, tells you which governance files you already have, which
are missing, which differ from the ones here, and exactly what it would write. Nothing is
written until you add `--apply --confirm I_HAVE_A_BACKUP`.

**I want to know whether these files even work before I point them at my notes.**

```bash
bash test/run-offline.sh
```

Runs bare. No network, no API key, no billed call, nothing written outside a temp
directory. It feeds real hook payloads to both gates, runs the index checks against a
small broken vault in `fixtures/`, and exercises the runner against a stub.

**I finished the book and I just want the files.** The copy table is next. Every artifact
is at the path the book uses.

**I have not read the book.** Start at `chapters/02-three-layers-one-rule/`. Each folder
says what you build, the one command, and what success looks like. The book explains why;
these folders don't repeat it.

## The copy table

Where each thing goes. Three destinations: your vault, your home directory, and "run it
from here".

| Chapter | In this repo | Goes to |
|---|---|---|
| 2, 3, 6 | `vault-skeleton/CLAUDE.md` | `<vault>/CLAUDE.md` |
| 2, 4, 5, 7, 12 | `vault-skeleton/settings.permissions.json` + `settings.hooks.json` | `<vault>/.claude/settings.json`, merged |
| 2, 5 | `vault-skeleton/hooks/protect-sources.sh`, `stage-only.sh` | `<vault>/.claude/hooks/`, `chmod +x` |
| 3 | `vault-skeleton/pages/SCHEMA.md` | `<vault>/pages/SCHEMA.md` |
| 3 | `vault-skeleton/pages/deployment.md` | nowhere. Read it, don't install it |
| 4 | `vault-skeleton/pages/SWEEP.md` | `<vault>/pages/SWEEP.md` |
| 5 | `chapters/05-approve-the-diff/output-contract.md` | appended to `<vault>/pages/SWEEP.md` |
| 5 | `chapters/05-approve-the-diff/auto-apply-list.md` | `<vault>/`, emptied first |
| 6 | `vault-skeleton/INDEX.md` | `<vault>/INDEX.md`, then rebuilt from your pages |
| 7, 11 | `vault-skeleton/bin/dream.sh`, `vault-skeleton/dream-state.json` | `<vault>/bin/`, `<vault>/` |
| 7, 12 | `scheduled-tasks/vault-dream/SKILL.md`, `scheduled-tasks/vault-eval/SKILL.md` | `~/.claude/scheduled-tasks/<name>/` |
| 8 | `vault-skeleton/eval/golden-set.yaml`, `answer.schema.json`, `score.sh` | `<vault>/eval/` |
| 8, 9, 10, 12 | `chapters/*/*.template.md` | wherever you keep that deliverable, blank |
| 11 | `chapters/11-the-day-the-connector-dies/restore-list.md` | `<vault>/`, and a copy somewhere that is not the vault |
| 11 | `scheduled-tasks/SCHEDULE-NOTE.md` | `<vault>/`, with your four Desktop settings filled in |
| 12 | `vault-skeleton/OPERATING.md` | `<vault>/OPERATING.md` |

Everything under `chapters/*/` that ends in `.sh`, `.sql`, `.txt` or `-prompt.md` runs
from this repo and takes your vault as an argument. Nothing to copy.

`./install.sh` does the first six rows and the twelfth. It prints the two commands for the
scheduled tasks rather than running them, because those write outside the vault you named.

## Chapter map

| Chapter | What you build | The command | Success |
|---|---|---|---|
| 2 | the write boundary that actually fires | `./install.sh --vault ~/v` | the agent is blocked editing `sources/`, and can still read it |
| 3 | a fact schema, on ten pages | your own `claude -p` with `migration-prompt.md` | a superseded fact is suppressed by default and comes back when you ask for history |
| 4 | the read-only sweep | `claude -p "$(cat pages/SWEEP.md)"` | the report names a page you would have defended, with both sources |
| 5 | the review gate | `approve.sh ~/v` then `--apply` | one rejected page, and a commit containing exactly one file |
| 6 | the index and the three checks | `index-check.sh ~/v` | five or fewer files opened per answer, and the agent names them |
| 7 | the scheduled loop | `bin/dream.sh ~/v` | it ran while you were asleep, found something you did not know, and said so |
| 8 | the golden set and the bake-off | `eval/score.sh <arm> <prefix>` | a recall number you can defend, including the questions it fails |
| 9 | the install sequence and the scope sheet | hand `install-sequence.md` to somebody else | they reach a working vault without asking you a question |
| 10 | the cost sheet | `claude -p ... \| jq '.total_cost_usd'` | a monthly number and a payback month, or an honest finding that it has not paid back |
| 11 | the restore list and the drills | `mv ~/vault ~/vault.hidden`, then restore | the restored vault scores what it scored before you broke it |
| 12 | the operating calendar and the monthly regression | Desktop task `vault-eval` | two dated scores and a named cause for the difference |

Chapter 1 has no folder. It is the hook, and it asks you to run Chapter 4's sweep early.

## Architecture

One sentence, and everything else is an implementation of it: **your source notes stay
canonical, and the agent only ever writes the layer above them.**

![Three layers stacked. sources slash at the bottom, written by you only. pages slash
above it, written by the agent from sources. INDEX dot md at the top, written by the agent
from pages. Arrows point upward only, with a note that nothing ever writes
downward.](images/three-layers.png)

Writes flow strictly upward. Layer 1 is yours. Layer 2 is derived from layer 1 and is
allowed to be wrong, because you can rebuild it. Layer 3 is derived from layer 2. Nothing
ever writes downward, which is why a bad night costs you a derived page and never a source
note.

The loop is five stages plus two supports. GROUND fixes what it may touch, TYPE makes a
fact checkable, SWEEP finds what is wrong, RECONTEXTUALIZE links new facts to old, PROVE
measures whether any of it helped. The review gate decides what may land while you are
asleep, and the index is what keeps a full pass cheap enough to run nightly.

## What it needs to run

`bash`, `git`, `jq`, `rsync`, `sqlite3`, and the standard userland. Recent macOS ships
`jq` at `/usr/bin/jq`; run `jq --version` before you trust either hook, because
`protect-sources.sh` fails open without it. `yq` is yours to install
(`brew install yq`) and only `eval/score.sh` needs it. Obsidian is optional: strip it out
and everything here still works, because everything here is markdown, frontmatter and a
CLI.

**The sweep, the loop and the monthly eval need your own Claude Code, and they spend your
own tokens.** That is the book's central skill and you already own it. Those commands are
marked in every chapter folder. Nothing here simulates one, fakes a run log, or prints a
finding count, because a repo that manufactures the loop's output reproduces the exact
failure the book exists to kill.

**Nothing here tests the model's judgment.** `test/run-offline.sh` tests that the files
and the gates behave: exit codes, path matching, control flow, a SQL sign convention.
Whether a supersession written at 3am was a real one is what the golden set in Chapter 8
is for, and it runs on your vault with your questions.

Four numbers are yours and no tool in here will invent them: the sweep's findings and
their class mix, your `/context` delta, every cell of the bake-off, and the minutes you
spend reviewing and hand-correcting. Every template ships blank for that reason, with the
book's own filled version printed beside it and labelled.

## Why a few things are not where you expect

**No `.claude/` directory.** This repo ships two `PreToolUse` hooks and one of them exits
2 on reads in its default mode, so a live `.claude/settings.json` here would stop anyone
who opened Claude Code inside the clone from reading this file. The permission block, the
hook wiring and the hooks live under `vault-skeleton/` with the copy table above naming
their destinations.

Three artifacts differ from the book: `stage-only.sh` gains the `tool_name` guard its
sibling hook already had, `settings.permissions.json` carries the allow entries the book's
own scheduled jobs need, and `index-check.sh` reads the index state segment rather than
grepping for a word. Each one is in `GOTCHAS.md` with the executed output and the book's
version printed beside it.

There's no CI, no package manifest and no task runner, because there's no build, no
dependency graph and nothing to compile. `test/run-offline.sh` is the check and you run it
by hand. Two commands isn't a Makefile's worth of work.

## Before you point this at real notes

`install.sh` is a dry run by default and a lone `--apply` does nothing: it wants
`--apply --confirm I_HAVE_A_BACKUP`. It backs up any file it replaces, and it never
replaces a constitution, schema, index, golden set or state file you already wrote, even
with the confirm string. Back up the vault anyway. These are your notes.

`reject.sh` deletes the contents of `staging/` after recording your reason. Nothing here
scripts `mv ~/vault`, and Chapter 11's break-it-on-purpose drill stays a command you type
on a path you name.

## Known bugs, testing, configuration

`GOTCHAS.md` has all of it: five places where the book's own artifacts behave differently
from the way the book describes them, the `rsync -a` flag that cost an hour during this
build, the two hooks' dependency on `jq`, and the edges that are noted and not fixed.

`fixtures/vault-small/` is a five-page vault with three real defects in it, unlabelled,
and `test/run-offline.sh` passes with all three still there because the checks are
supposed to find them. `SPOILERS.md` is the answer key. Run the checks first.

## Contributing

Fixes welcome, especially a case where one of these artifacts behaves differently on your
machine. New features are out of scope: this repo mirrors a book on purpose, and an
artifact the book doesn't teach would send a reader looking for a chapter that is not
there. Open an issue with the command and its output.

## License

MIT. See `LICENSE`.

Educational software, not business or financial advice. Read [DISCLAIMER.md](DISCLAIMER.md)
before using the pricing templates in Chapters 9 and 10.
