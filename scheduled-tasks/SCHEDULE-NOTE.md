# The settings that are not in SKILL.md

Restore a `SKILL.md` from backup and you get the prompt back with no schedule attached.
That is not a bug, it is where the Desktop app keeps them, and ch11:187 is blunt about
what it costs: a five-line note has saved the author twice.

So write yours down here, in the vault, before you need them.

## vault-dream

| Setting | Value |
|---|---|
| Schedule | |
| Working folder | |
| Model | |
| Enabled | |
| Keep computer awake | |

## vault-eval

| Setting | Value |
|---|---|
| Schedule | |
| Working folder | |
| Model | |
| Enabled | |

The book's own configuration is Daily for `vault-dream`, working folder set to the vault
root, Keep computer awake on; and the Weekly preset for `vault-eval`, with the monthly
gate living in the prompt instead. Copy that if it fits. Fill the tables either way,
because the point is that these four values exist nowhere else on disk.

## Install

```bash
mkdir -p ~/.claude/scheduled-tasks/vault-dream ~/.claude/scheduled-tasks/vault-eval
cp scheduled-tasks/vault-dream/SKILL.md ~/.claude/scheduled-tasks/vault-dream/
cp scheduled-tasks/vault-eval/SKILL.md  ~/.claude/scheduled-tasks/vault-eval/
```

Then open the Desktop app, point a scheduled task at each one, and set the four values
above. `install.sh` prints these two commands and does not run them: they write outside
the vault you named, into your home directory, and nothing here writes somewhere you
did not point it.

## Where WRITE_MODE goes, and where it cannot

A Desktop task runs the `SKILL.md` directly. Its only settings are schedule, working
folder, model and enabled state, so there is nowhere to put `WRITE_MODE`. A Desktop
loop runs at whatever the prompt file says, and you move between `report_only` and
`document_writes` by editing the prompt.

`authorized_maintenance` is unreachable from Desktop by design, because the hook reads
the mode from the environment. The `cron` runner is the one that takes the variable:

```cron
0 3 * * * WRITE_MODE=document_writes /Users/you/vault/bin/dream.sh
```
