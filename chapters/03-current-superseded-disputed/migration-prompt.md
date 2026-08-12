<!-- chapters/03/migration-prompt.md - Chapter 3, BUILD STEP 3. Hand this to your own
     Claude Code after you have migrated one page by hand. Replace the bracketed line
     with nine real paths from your vault. -->
Read pages/SCHEMA.md. Then migrate these nine pages to it:
[list your nine paths]

For each page:
- Add all five properties, plus one typed field for each claim the page makes
  (deploy_path, owner, version). Those are what a contradiction matches on.
- Never invent a source_ref; if you cannot point at a
  specific file, commit or message, write "unknown" and set provenance: inferred.
- Set decay by asking how long this class of fact stays true, not this fact.
- Do not change any prose. Frontmatter only.
- Report a table of the nine with the values you chose and one line of reasoning
  each, before you write anything.
