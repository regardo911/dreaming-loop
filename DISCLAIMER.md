# Disclaimer

**Not business or financial advice.** This repository is **educational software** that
accompanies the book *Obsidian + Claude Code: Build the Dreaming Loop*. It is provided for
learning and research only. The setup fee and retainer figures discussed in the book are
**one practitioner's self-reported numbers**, are not a market rate, and are not a
prediction of what you can charge. Any figures produced by these templates are **yours**,
computed from inputs you supply, and do not predict any outcome. This software edits files
in a knowledge vault you care about: **it defaults to a dry run, and applying changes is
entirely at your own risk, so back up your vault first.** The authors make **no warranty**
and accept **no liability** for any loss, including data loss, arising from use of this
software. You are solely responsible for your own decisions and for complying with the
laws, regulations and third-party terms that apply to you.

## What that means in practice

`install.sh` is a dry run unless you pass both `--apply` and
`--confirm I_HAVE_A_BACKUP`. A lone `--apply` writes nothing. It backs up any file it
replaces before replacing it, and it never overwrites a constitution, schema, index,
golden set or state file you already wrote.

`chapters/05-approve-the-diff/reject.sh` deletes the contents of `staging/`. That directory
is proposals, not vault content, and the reason you give is appended to
`reports/rejected.md` before anything is removed.

Nothing in this repository runs `mv` against your vault. The break-it-on-purpose drill in
Chapter 11 is documented in `chapters/11-the-day-the-connector-dies/README.md` and it stays
a command you type, on a path you name, after you have read what it does.

The sweep, the loop and the monthly eval spend your own tokens through your own Claude
Code. Nothing here estimates that spend for you or reports a cost you did not measure.
