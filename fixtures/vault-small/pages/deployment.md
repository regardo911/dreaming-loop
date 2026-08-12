---
fact_state: current
provenance: commit
decay: volatile
source_ref: sources/repo/.github/workflows/deploy.yml
supersedes: ["[[deploy-history]]"]
deploy_path: .github/workflows/deploy.yml
---

# Deployment

Pushing to `main` triggers `.github/workflows/deploy.yml`, which builds the bundle and
uploads it. `deploy.sh` is still in the repo and still runs. Do not run it.
