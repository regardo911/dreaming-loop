<!-- pages/SCHEMA.md - the page schema contract. Chapter 3, printed again as Appendix A3.
     Documentation for you, instruction for the agent, and what Chapter 5's gate checks
     writes against. -->
# Page schema (contract)

Every page in `pages/` carries these five properties. Types are fixed vault-wide.

| Property | Obsidian type | Values | Meaning |
|---|---|---|---|
| `fact_state` | Text | current \| superseded \| disputed | Is this true right now |
| `provenance` | Text | code \| commit \| chat \| inferred | Where the claim came from |
| `decay` | Text | stable \| volatile \| external | How fast this class of fact expires |
| `source_ref` | Text | a path or URL | The thing you re-check against |
| `supersedes` | List | wikilinks | What this fact overrules. Empty for most pages |

## Rules
- Supersession requires the SAME entity and the SAME typed field. Never text similarity.
- Never overwrite a fact. Write the new one, point `supersedes` at the old one, set the old one's `fact_state` to superseded.
- A retired page carries two more properties, both Text vault-wide: `superseded_by` (a wikilink to what replaced it) and `superseded_why` (one line). Current pages leave them empty.
- Never delete. Superseded pages stay on disk.
- `provenance: inferred` is never eligible for automatic correction. Flag it for a human.
- If two sources disagree, set `fact_state: disputed` and cite both. Do not pick a winner.
- The five above describe the page. Add one typed field for each claim the page makes — `deploy_path`, `owner`, `version` — because those are the fields a contradiction is matched on. One type per name, vault-wide, like everything else.
