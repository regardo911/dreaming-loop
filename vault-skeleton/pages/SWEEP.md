<!-- pages/SWEEP.md - the read-only audit prompt. Chapter 4. Writes exactly one file:
     reports/rot-report.md. Chapter 5 appends an Output contract to this file when you
     promote the run out of report_only; that contract is in
     chapters/05-approve-the-diff/output-contract.md. -->
# Sweep (read-only)

You are auditing this vault. You may READ anything. You may WRITE exactly one
file: `reports/rot-report.md`. Any other write is a bug, not a judgment call.

## Scope
Every page in `pages/`. Order the work by inbound backlink count, descending.

## For each page, look for
1. stale        — decay class exceeded since last verification
2. contradicted — same entity + same typed field, two sources, two values
3. duplicate    — page holds its own copy of a status/date/owner/version that
                  is authoritative elsewhere in the vault
4. orphaned     — provenance: inferred, or source_ref that no longer resolves
5. dead-ref     — external reference gone, or content hash changed since cited

## Rules
- A contradiction requires the SAME entity and the SAME typed field. Similar
  wording is not a finding. If you are matching on prose overlap, stop.
- Every finding cites BOTH sources by path, with the conflicting values quoted.
- Confidence is high only when both sources are in the vault and the field is
  typed on both. Otherwise medium or low.
- You are NOT correcting anything. Do not propose diffs. Report only.
- Head the report with the run number and the date you ran it. A report with no
  date cannot be compared to the last one, which is the only thing it is for.
- If you find nothing on a page, say nothing about that page.
