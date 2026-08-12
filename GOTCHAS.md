# gotchas

things that actually bit, with the output that proves it. five of them are the book's own
artifacts behaving differently from the way the book describes them; where that happens,
this repo ships the corrected version and prints the book's beside it, here.

## stage-only.sh blocks every read the loop needs

this is the severe one. as printed at ch05:105-125 and appendix A2, the gate never looks
at `.tool_name`, so in its default `report_only` mode it exits 2 on reads as well as
writes. the loop can't read its own constitution, its own index, or its own sweep prompt.

the book's version, fed the payloads in `fixtures/payloads/`, `WRITE_MODE` unset:

```
  read-constitution    exit 2      <- Read /vault/CLAUDE.md
  read-index           exit 2      <- Read /vault/INDEX.md
  read-sweep-prompt    exit 2      <- Read /vault/pages/SWEEP.md
  read-page            exit 2
  grep-pages           exit 2
  write-staging        exit 0
```

identical under zsh. ch02:238 states the rule it breaks: "a write boundary that also
blocks reads breaks the sweep you build in Chapter 4."

the fix is one line and the book already wrote it, in the other hook. `protect-sources.sh`
carries `case "$(jq -r '.tool_name // ""' <<< "$payload" 2>/dev/null)" in Read|Grep|Glob)
exit 0 ;; esac` and it never got carried across. `vault-skeleton/hooks/stage-only.sh` has
it now. `test/run-offline.sh` asserts all five of those reads pass and both writes to
`pages/` and `sources/` still exit 2.

second edge on the same hook, not fixed: the regex `/(staging|reports)/` wants a leading
slash, so a relative `file_path` is blocked too.

```
  relative  staging/pages/x.md         exit 2
  absolute  /vault/staging/pages/x.md  exit 0
```

correct for real payloads, which carry absolute paths, and wrong for anyone hand-testing
with a relative one. every fixture payload in here uses an absolute path for that reason.

## the monthly eval cannot write its own output file

`vault-eval` runs with `--permission-mode dontAsk`, which denies anything not explicitly
allowed and means it literally, and it writes `eval/scores/<YYYY-MM>.md`. the only allow
list in the book, at appendix A2 and ch07:221-229, is:

```json
"allow": ["Read(pages/**)", "Read(sources/**)", "Edit(staging/**)",
          "Edit(reports/**)", "Edit(dream-state.json)"]
```

no `eval/` entry in either direction. and `stage-only.sh` blocks it a second time, because
`eval/` is neither `staging/` nor `reports/`:

```
  write-eval-score     exit 2      <- Write /vault/eval/scores/2026-01.md
```

so as printed, the monthly regression is inert, and the day-ninety score the back cover
promises never gets written.

`settings.permissions.json` here adds `Read(eval/**)` and `Edit(eval/**)`, and
`stage-only.sh` adds `eval/` to its writable set. four more `Read()` entries went in at the
same time, because the loop reads all four and none were allowed: `Read(INDEX.md)`,
`Read(CLAUDE.md)`, `Read(dream-state.json)`, `Read(reports/**)`. note that
`Edit(dream-state.json)` grants edit and not read, while step 0 of the loop reads it.

## the third index check misses the drift it exists to catch

ch06:103-105:

```bash
grep -rl 'fact_state: superseded' pages | while read -r p; do
  grep -q "\`$p\` .*superseded" INDEX.md || echo "STATE DRIFT: $p"
done
```

run that against `fixtures/vault-small/`, where `pages/deploy-history.md` says
`fact_state: superseded` and its index line says `current`:

```
  (exit 0, and that is all the output there was)
```

nothing. because the pattern matches the word `superseded` anywhere on the line, and the
index line is

```
- `pages/deploy-history.md` — superseded deploy paths and why each changed. current · inferred · stable
```

the hook prose satisfies the grep. that hook text is the book's own, at ch06:66. checks 1
and 2 are correct as printed. `chapters/06-three-files-not-three-hundred/index-check.sh`
reads the state segment at the end of the line instead:

```
   STATE DRIFT: pages/deploy-history.md (page says superseded, index says current)
```

## ln -s AGENTS.md CLAUDE.md fails for exactly the reader who did chapter 2

```
  clean dir:                                  exit 0
  dir that already has the ch02 CLAUDE.md:    ln: CLAUDE.md: File exists, exit 1
```

which is everybody, because ch02 BUILD STEP 2 is where you write `CLAUDE.md`. the book
offers a form that works two paragraphs earlier and that is the one to use: `@AGENTS.md`
on the first line of `CLAUDE.md`. `ln -sf` also works and it discards the file you have,
so know that before you type it.

## the chapter 5 checkpoint command reports two files where its prose says one

ch05:200 wants "a commit containing exactly one file. If the commit contains four files,
your gate has a hole." ch05:195 offers `git --no-pager diff HEAD~1 --stat` to check it.
that compares the working tree to `HEAD~1`, so it also reports the `reports/changelog.md`
append that ch05:178 does after the commit. two files, and the gate is fine.

`chapters/05-approve-the-diff/approve.sh --apply` prints
`git show --name-only --pretty=format: HEAD` for the file-count half, and keeps
`git diff HEAD~1 --stat` for the rejected-page half, which that command answers correctly.

## rsync -a can skip the page you just approved

not the book's, ours, and it cost an hour during this build. the approve step at ch05:177
is `rsync -a staging/pages/ pages/`. rsync's quick check skips a file whose size and mtime
both match, and a frontmatter flip staged in the same second as the page it replaces hits
exactly that. what it looked like:

```
nothing added to commit but untracked files present
RC=1
--- changelog ---
cat: reports/changelog.md: No such file or directory
```

the approve reported success on the rsync and `pages/` never moved. `approve.sh` uses
`rsync -aI`. it bites in a test, and it bites when you approve twice inside a second; on a
proposal written at 3am against a page from last month, plain `-a` is fine. worth one flag
either way.

## check 1 reports SCHEMA.md and SWEEP.md as orphans forever

the first thing a freshly installed vault does, on a five-page test vault:

```
1. pages with no index entry (invisible to retrieval, will never be read)
   pages/SCHEMA.md
   pages/SWEEP.md
   pages/p1.md
   ...
```

`pages/SCHEMA.md` and `pages/SWEEP.md` are where ch03:142 and ch04:150 put them, and they
are a contract and a prompt rather than pages. the printed one-liner is
`find pages -name '*.md'` and has no way to know that, so it names both on every run you
will ever do. a check that prints two known false positives every time is a check you stop
reading by week three, which is the same decay ch05 predicts for the review queue.
`index-check.sh` excludes those two filenames and nothing else.

the same run also flagged a ghost, because the shipped `INDEX.md` used to carry one
example entry pointing at `pages/deployment.md`, which `install.sh` deliberately does not
install. it ships with no entries now. the entries are yours.

## there is no .claude/ directory in this repo, on purpose

this repo ships two `PreToolUse` hooks, and the one above exits 2 on reads in its default
mode. a live `.claude/settings.json` in a clone would mean opening Claude Code inside this
repo and being unable to read its own README. so the files sit at
`vault-skeleton/settings.permissions.json`, `vault-skeleton/settings.hooks.json` and
`vault-skeleton/hooks/`, and the copy table in the README names where each one goes. the
scheduled-task prompts are under `scheduled-tasks/` for the same reason: they belong in
your home directory, not in a repo you cloned.

## smaller edges, noted and not fixed

**both hooks want jq, and one of them fails open without it.** with jq off the PATH and
everything else present, `protect-sources.sh` returns 0 on a write to `sources/` instead of
2, and `stage-only.sh` starts blocking reads again because its guard is the jq one. the
book pre-empts this at ch02:220, "Run `jq --version` before you paste this", and
`test/run-offline.sh` refuses to run without it.

```
  protect-sources.sh, Edit sources/  : exit 0   (want 2)
  stage-only.sh,      Read CLAUDE.md : exit 2   (want 0)
```

**`protect-sources.sh` blocks any directory whose name ends in `sources/`.** a write to
`/vault/pages/data-sources/x.md` exits 2. that is the regex `(^|[^A-Za-z0-9_])sources/`
doing what ch02:130's deny-at-any-depth argument asks for, and narrowing it would need a
ruling the book does not give, so it stands. name a directory `data-sources` and you will
find out.

**one contradiction in the book is left open rather than resolved.** ch05:148's output
contract says "You may WRITE under `staging/` and `reports/` only", and step 5 of
`vault-dream/SKILL.md` has the same run update `dream-state.json` at the vault root. both
permission layers allow it; only the prose is narrower. this repo follows the permission
layers, and the prose is the thing to read as approximate.

## what nothing here tests

the loop's judgment. `test/run-offline.sh` covers hooks, index checks, a changelog count,
a SQL sign convention, the runner's control flow against a stub, and the approve path.
whether a supersession written at 3am was a real one is not something a shell script can
assert, and the only instrument for it is the golden set in chapter 8.
