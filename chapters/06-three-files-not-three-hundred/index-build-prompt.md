<!-- chapters/06/index-build-prompt.md - Chapter 6, BUILD STEP 1. Run once against the pages
     you already have, then rebuild on a schedule rather than patching lines by hand. -->
Build INDEX.md from every file in pages/.

Format: one line per page, grouped under H2 topic headings.
  - `path` — hook, max 150 chars. Then ` · ` and the page's fact_state,
    provenance and decay values from its frontmatter.

Rules:
- The hook says what question this page answers. Not what it is "about."
- Never exceed 150 characters. If it does not fit, the page is doing two jobs;
  list it and flag it at the bottom under "## Pages that need splitting".
- Include superseded pages. Mark them. The point is that they can be skipped
  without being opened.
- Write to staging/ per the review gate. Do not touch INDEX.md directly.
