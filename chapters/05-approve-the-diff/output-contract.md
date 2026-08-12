<!-- chapters/05/output-contract.md - Chapter 5, BUILD STEP 3. Append the block below to
     pages/SWEEP.md when you promote the sweep out of report_only. Its first line replaces
     the single-file write rule Chapter 4 put at the top of that prompt, or the prompt
     argues with itself. -->
## Output contract
You may WRITE under `staging/` and `reports/` only. This replaces the
single-file rule above.
Write every proposal under `staging/pages/`, mirroring the vault path.
Then write `staging/CHANGELOG.md` with exactly these four sections:

### NEW        — pages that do not exist yet. One line each: path, why, source.
### CHANGED    — existing pages. One line each: path, field, old value, new value, source.
### STALE      — pages to mark superseded. One line each: path, what supersedes it, why.
### KEEP/DELETE— pages you believe are redundant. NEVER act on these. List only.

Rules:
- Every row cites the source that justifies it. A row without a source is a bug.
- Rows are ordered by confidence, high first.
- If a page is static, it may appear in STALE but never in CHANGED.
