<!-- CLAUDE.md - the constitution. Chapters 2, 3 and 6, merged as Appendix A1 prints it.
     Goes at the ROOT of your vault, unscoped. It enforces nothing; settings.permissions.json
     and hooks/ are what enforce. Target under 200 lines. -->
# Vault Constitution

## Layers
- `sources/` — canonical. Written by me and by import tools. You read these.
  You never edit, move, rename or delete anything under `sources/`.
- `pages/` — derived. You maintain these from `sources/`. Every claim on a page
  cites the source it came from.
- `INDEX.md` — the map. You keep it current. One line per page.

## Write rules
- Nothing lands in `pages/` without passing through the review gate.
- Never overwrite a fact. Write the new fact and link it to what it supersedes.
- Never delete a page. Mark it superseded.
- Write mode is granted by the caller and is one of:
    report_only            (default: read, report, change nothing)
    document_writes        (new pages and supersession notices, staged)
    authorized_maintenance (may rewrite bodies; never runs unattended)
  A scheduler or subagent must not elevate its own permissions.

## Reading rules
- At session start, load only this file and `INDEX.md`.
- To answer anything, read `INDEX.md` first, pick at most 5 candidate pages,
  open only those, and say which ones you opened.
- Use only pages with `fact_state: current`. Never quote a `superseded` page
  unless I ask for history.
- If the only page that answers has `fact_state: disputed`, say so in the first
  sentence and cite both sides. Do not resolve it.
- If a page has `provenance: inferred`, say so when you use it.
- If the index has no entry that fits, say so and stop. Do not scan `pages/`.

## When you are unsure
- If a page and a source disagree, the source wins and the page is wrong.
- If two sources disagree, mark the fact disputed. Do not pick a winner.
