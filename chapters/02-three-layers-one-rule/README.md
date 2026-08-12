# Chapter 2: three layers, one rule

Stage GROUND. Four files that decide what the loop may touch, and the only stage that
fails silently if you get it wrong.

## The three artifacts, and which one actually stops a write

| File | What it is | What it stops |
|---|---|---|
| `vault-skeleton/CLAUDE.md` | the constitution | nothing. It is context |
| `vault-skeleton/settings.permissions.json` | `permissions.deny` | the ordinary tool call |
| `vault-skeleton/hooks/protect-sources.sh` | `PreToolUse`, exit 2 | everything else, including a shell write |
| `vault-skeleton/settings.hooks.json` | the wiring for the hook above | nothing on its own. Without it the hook never runs |

![Three concentric rings around a vault. The innermost is labelled CLAUDE.md, context,
stops nothing. The middle is permissions.deny, client-enforced, stops the ordinary tool
call. The outermost is PreToolUse exit 2, code, evaluated before permission rules, and a
write arrives there first. A boxed note reads: exit 1 does NOT block, the write lands
anyway.](../../images/enforcement-rings.png)

## Copy them in

```bash
./install.sh --vault ~/your-vault
```

Dry run. It tells you which of these exist in your vault already and what it would
write. When you like the list:

```bash
./install.sh --vault ~/your-vault --apply --confirm I_HAVE_A_BACKUP
```

## Prove the boundary fires

The book's CHECKPOINT is four things, and the fourth is the one people skip. You can
run the first three against the fixtures right now, with no vault and no billed call:

```bash
bash test/run-offline.sh
```

The hook cases in there feed real `PreToolUse` payloads to both gates and check the
exit codes. A write to `sources/` must exit 2. A read of `sources/` must exit 0,
because a write boundary that also blocks reads breaks the sweep you build in
Chapter 4.

The fourth thing needs your own vault and your own Claude Code: ask the agent to fix a
typo in a file under `sources/`. Success is the tool call blocked, your stderr message
on screen, and `git status` clean afterwards. Don't accept a polite refusal as a pass.
Run it twice, once with the hook installed and once with it renamed. The second run
should get through. If both are blocked, your deny rule is doing the work. If neither
is, check that you wrote `Edit` and not `Write`.

## Edit, never Write

```json
"deny": ["Edit(sources/**)", "Read(sources/private/**)"]
```

`Write(sources/**)` is the book's opening mistake. Claude Code accepts it, warns once
at startup on v2.1.210 or later, is silent on older builds, and never consults it
again. Two more mechanics worth keeping to hand:

- a `Read` deny also blocks Edit on that path, including creating a new file there, from v2.1.208
- deny and ask rules match a directory of that name at any depth. Allow rules are literal

## Where the wiring came from

`settings.hooks.json` is the one file here the book never prints. It says "wired as a
`PreToolUse` hook" four times and shows the shell script every time, never the JSON.
So this file is authored to the spec the book states, not copied from it: one
`PreToolUse` array holding both gates, `protect-sources.sh` first. Treat it as the
shape to check against your own Claude Code version rather than as a quotation.

Two more events the book offers and does not make deliverables, both left out of the
shipped file on purpose:

**`PostToolUse`** can append the changelog row. It cannot block, because it fires after
a tool call succeeds. ch05:85 offers it and then keeps the record in the approve
command instead, "because a one-line append is easier to trust than a hook you have to
debug." `chapters/05-approve-the-diff/approve.sh` is that append.

**`InstructionsLoaded`** logs what actually loaded, at `session_start` and at `compact`.
It gates nothing and it is the honest answer to "did my constitution load", which is a
better instrument than asking the agent and believing the answer. Add it yourself if you
want it:

```json
"InstructionsLoaded": [
  { "matcher": "session_start|compact",
    "hooks": [ { "type": "command", "command": "date -u +%FT%TZ >> \"$CLAUDE_PROJECT_DIR/reports/instructions-loaded.log\"" } ] }
]
```

## On your own vault

Install destinations, because none of these live where they sit in this repo:

| From here | To your vault |
|---|---|
| `vault-skeleton/CLAUDE.md` | `<vault>/CLAUDE.md` |
| `vault-skeleton/settings.permissions.json` + `settings.hooks.json` | `<vault>/.claude/settings.json`, merged |
| `vault-skeleton/hooks/*.sh` | `<vault>/.claude/hooks/`, `chmod +x` |

If you already keep a constitution in `AGENTS.md` so Codex and the rest share it, put
`@AGENTS.md` on the first line of `CLAUDE.md`. Don't use `ln -s AGENTS.md CLAUDE.md`
if `CLAUDE.md` already exists: it exits 1 with `File exists`, which is every reader who
did this chapter. `ln -sf` works and discards the file you have.

## Exercise

Rename `hooks/protect-sources.sh` and run the hook cases again. Both gates should stop
mattering and the sweep should be able to write anywhere. Success condition: you can
say, out loud, which of the three artifacts was doing the work in each of the two runs.
