<!-- chapters/04/rot-report-format.md - Chapter 4. The block format for reports/rot-report.md.
     Everything below the line is the book's own vault at ch04:211-227, reprinted so you can
     see the shape. The counts, the page paths and the confidence values are the author's.
     Your report is written by your own sweep and its numbers are yours. -->
# The rot report format

One block per finding, evidence on every line, ordered by inbound backlinks descending.
The header block is not decoration: counts by class and by confidence are the only part
of this report you compare across runs, and in Chapter 12 they become the trend line.

Below is the example as the book prints it, from the author's own vault.

---

```markdown
# Rot report — run 001 · <run date>

17 findings across 214 pages.
By class: contradicted 4 · duplicate 7 · stale 3 · orphaned 2 · dead-ref 1
By confidence: high 6 · medium 8 · low 3

---

## 3. contradicted · high · pages/deployment.md
**Field:** `deploy_path`
**Page says:** "deploys by running deploy.sh from the project root"
**Source A:** `sources/repo/.github/workflows/deploy.yml` — deploy runs on push to main
**Source B:** `sources/transcripts/2026-03-11-standup.md` — "we're off deploy.sh as of today"
**Page provenance:** inferred · **decay:** volatile · **backlinks:** 9
**Why this is high confidence:** both sources present in vault, field typed on both.
```

## What to read the confidence value as

High only when both sources are in the vault and the field is typed on both. That value is
what Chapter 5 gates automation on, so a sweep handing out `high` freely is a sweep that
will write things you did not agree to. `stale` is the one class that fires without a
contradiction underneath it, so it never earns high on its own, and `orphaned` is never
eligible for automatic correction at any confidence.
