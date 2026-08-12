#!/usr/bin/env bash
# test/run-offline.sh - the artifacts that can be checked without a model.
#
#   bash test/run-offline.sh
#
# No network, no API key, no billed call, nothing written outside a mktemp directory.
# It covers the two hooks, the three index checks, the changelog forensic, the FTS5 sign
# proof, the runner's control flow against a stub `claude`, and the approve and reject
# path. yq tests skip with a message when yq is absent rather than failing.
#
# What it does NOT cover, and cannot: the loop's judgment. Whether a supersession at 3am
# was a real one is not something a shell script can assert, and no test in here should be
# read as saying the model behaves.
set -uo pipefail
export LC_ALL=C

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO" || exit 1

PASS=0; FAIL=0; SKIP=0
ok()   { printf '  ok    %s\n' "$1"; PASS=$((PASS + 1)); }
bad()  { printf '  FAIL  %s\n' "$1"; FAIL=$((FAIL + 1)); }
skip() { printf '  skip  %s\n' "$1"; SKIP=$((SKIP + 1)); }
group(){ printf '\n%s\n' "$1"; }

exit_of() { # exit_of <hook> <payload> [WRITE_MODE]
  if [[ -n "${3:-}" ]]; then WRITE_MODE="$3" bash "$1" < "$2" >/dev/null 2>&1
  else                       env -u WRITE_MODE bash "$1" < "$2" >/dev/null 2>&1; fi
  echo $?
}
expect_exit() { # expect_exit <want> <hook> <payload> <label> [mode]
  local got; got=$(exit_of "$2" "$3" "${5:-}")
  [[ "$got" == "$1" ]] && ok "$4 (exit $got)" || bad "$4: wanted exit $1, got $got"
}

command -v jq >/dev/null || { echo "jq is missing and both hooks need it. brew install jq" >&2; exit 1; }

# ------------------------------------------------------------------ 1. protect-sources.sh
group "protect-sources.sh (Chapter 2): blocks writes to sources/, by tool or by shell"
H=vault-skeleton/hooks/protect-sources.sh
P=fixtures/payloads
expect_exit 2 $H $P/write-source.json       "Edit under sources/ is blocked"
expect_exit 2 $H $P/bash-write-source.json  "shell write to sources/ is blocked"
expect_exit 0 $H $P/read-source.json        "Read of sources/ is allowed"
expect_exit 0 $H $P/write-page.json         "Edit under pages/ passes"
expect_exit 0 $H $P/write-staging.json      "Write under staging/ passes"
expect_exit 0 $H $P/write-report.json       "a report whose BODY cites sources/ is not blocked"

# ---------------------------------------------------------------------- 2. stage-only.sh
group "stage-only.sh (Chapter 5): unattended runs may only write under staging/"
H=vault-skeleton/hooks/stage-only.sh
for p in read-page read-index read-constitution read-sweep-prompt grep-pages; do
  expect_exit 0 $H "$P/$p.json" "report_only lets the loop $p"
done
expect_exit 0 $H $P/write-staging.json     "report_only allows a write under staging/"
expect_exit 0 $H $P/write-report.json      "report_only allows a write under reports/"
expect_exit 0 $H $P/write-dream-state.json "report_only allows dream-state.json"
expect_exit 0 $H $P/write-eval-score.json  "report_only allows eval/scores/ (vault-eval needs it)"
expect_exit 2 $H $P/write-page.json        "report_only blocks a write to pages/"
expect_exit 2 $H $P/write-source.json      "report_only blocks a write to sources/"
expect_exit 0 $H $P/write-page.json        "authorized_maintenance allows a write to pages/" authorized_maintenance

# ------------------------------------------------------------------- 3. index-check.sh
group "index-check.sh (Chapter 6): three consistency checks"
IC=chapters/06-three-files-not-three-hundred/index-check.sh
out=$(bash "$IC" fixtures/vault-small); rc=$?
[[ $rc -eq 1 ]] && ok "exit 1 on a vault where the map and the territory disagree" \
                || bad "wanted exit 1 on fixtures/vault-small, got $rc"
grep -q 'pages/onboarding.md'  <<< "$out" && ok "check 1 names the page with no index entry"   || bad "check 1 found no orphan"
grep -q 'pages/pricing.md'     <<< "$out" && ok "check 2 names the index entry with no page"   || bad "check 2 found no ghost"
grep -q 'STATE DRIFT: pages/deploy-history.md' <<< "$out" \
  && ok "check 3 names the page whose state disagrees with its index line" || bad "check 3 found no drift"

clean=$(mktemp -d); mkdir -p "$clean/pages"
printf -- '---\nfact_state: current\n---\n\n# A\n' > "$clean/pages/a.md"
printf '# INDEX\n\n## T\n- `pages/a.md` — a hook. current · code · stable\n' > "$clean/INDEX.md"
bash "$IC" "$clean" >/dev/null 2>&1 \
  && ok "exit 0 on a vault where they agree" || bad "false positive on a clean vault"

grep -q 'superseded' fixtures/vault-small/INDEX.md \
  && ok "the drifting index line still contains the word superseded, which is what defeats the book's check" \
  || bad "fixture no longer reproduces the book's check-3 blind spot"

# ------------------------------------------------------------- 4. changelog-forensic.sh
group "changelog-forensic.sh (Chapter 11): repeat STALE rows"
cf=$(mktemp -d); mkdir -p "$cf/reports"
cp fixtures/changelog-with-repeat-stale.md "$cf/reports/changelog.md"
out=$(bash chapters/11-the-day-the-connector-dies/changelog-forensic.sh "$cf")
grep -qE '^ *3 pages/deploy-history\.md$' <<< "$out" \
  && ok "counts the page that appears in STALE three times" \
  || { bad "did not count the repeat"; printf '%s\n' "$out" | sed 's/^/        /'; }
bash chapters/11-the-day-the-connector-dies/changelog-forensic.sh "$(mktemp -d)" >/dev/null 2>&1 \
  && bad "should fail when there is no changelog" || ok "says so when nothing has been approved yet"

# -------------------------------------------------------------------- 5. FTS5 sign proof
group "fts5-sign-proof.sql (Chapter 8): better matches score more negative"
if command -v sqlite3 >/dev/null; then
  out=$(sqlite3 :memory: < chapters/08-stop-arguing-measure-it/fts5-sign-proof.sql 2>&1)
  first=$(grep -oE '^ *[12] +-[0-9]' <<< "$out" | head -1 | awk '{print $1}')
  [[ "$first" == "1" ]] && ok "ORDER BY bm25(ft) returns the stronger match first, no DESC" \
                        || { bad "expected rowid 1 first"; printf '%s\n' "$out" | sed 's/^/        /'; }
  grep -qE '^ *1 +-' <<< "$out" && ok "the stronger match scores negative" \
                                || bad "expected a negative bm25 for the stronger match"
else
  skip "sqlite3 not on PATH"
  skip "sqlite3 not on PATH"
fi

# ------------------------------------------------------- 6. the runner's control flow
group "bin/dream.sh (Chapters 7 and 11): control flow, against a stub claude"
mkvault() {
  local v; v=$(mktemp -d)
  mkdir -p "$v/pages" "$v/.claude/scheduled-tasks/vault-dream"
  printf -- '---\nfact_state: current\n---\n' > "$v/pages/a.md"
  printf '# INDEX\n' > "$v/INDEX.md"
  cp scheduled-tasks/vault-dream/SKILL.md "$v/.claude/scheduled-tasks/vault-dream/"
  printf '%s' "$v"
}
run() { # run <vault> [env assignments...]
  local v="$1"; shift
  env HOME="$v" PATH="$REPO/test/stub-bin:$PATH" "$@" bash "$REPO/vault-skeleton/bin/dream.sh" "$v" >/dev/null 2>&1
}

v=$(mkvault)
run "$v" && ok "exit 0 when the process exits 0 and the loop printed its signal" \
         || bad "happy path did not exit 0"
grep -q DREAM_CYCLE_COMPLETE "$v/reports/dream/last-run.log" \
  && ok "the signal is in the log the morning check greps" || bad "no signal in the log"
[[ -d "$v/.dream.lock" ]] && bad "the lock was not released on exit" || ok "the lock released on exit"

v=$(mkvault)
run "$v" STUB_CLAUDE_SIGNAL= && bad "should fail when the loop printed no signal" \
                             || ok "exit 1 when the process exits 0 but printed no signal"
[[ -s "$v/reports/dream/failures.log" ]] && ok "the failure was written to failures.log" \
                                         || bad "nothing in failures.log"

v=$(mkvault)
run "$v" STUB_CLAUDE_EXIT=1 && bad "should fail on a non-zero exit" \
                            || ok "exit 1 when the process exits non-zero even with a signal"

v=$(mkvault); rm "$v/INDEX.md"
run "$v" && bad "should fail the liveness check" || ok "exit 1 when INDEX.md is missing"
grep -q 'DREAM_ERROR: INDEX.md missing.' "$v/reports/dream/last-run.log" \
  && ok "the liveness failure emits the same DREAM_ERROR the loop emits" \
  || bad "liveness failure did not emit DREAM_ERROR"

v=$(mkvault); mkdir -p "$v/reports/dream" "$v/.dream.lock"
run "$v" && bad "should refuse to start while another run holds the lock" \
         || ok "exit 1 when another run holds the lock"
[[ -d "$v/.dream.lock" ]] && ok "a contended run leaves the existing lock alone" \
                          || bad "the second run removed the first run's lock"

# --------------------------------------------------------- 7. approve.sh and reject.sh
group "approve.sh / reject.sh (Chapter 5): the gate, in a throwaway git repo"
v=$(mktemp -d); mkdir -p "$v/pages" "$v/staging/pages" "$v/reports"
( cd "$v" && git init -q && git config user.email t@example.com && git config user.name t \
  && printf 'old\n' > pages/one.md && git add -A && git commit -qm base )
printf 'new\n'  > "$v/staging/pages/one.md"
printf 'fresh\n' > "$v/staging/pages/two.md"
printf '### CHANGED\n- pages/one.md · body · old → new · source: sources/x.md\n' > "$v/staging/CHANGELOG.md"
AP=chapters/05-approve-the-diff/approve.sh
out=$(bash "$AP" "$v" 2>&1)
grep -q 'fresh' <<< "$out" && ok "review prints a diff per proposal" || bad "review printed no diff"
[[ -f "$v/pages/two.md" ]] && bad "review wrote to pages/" || ok "review writes nothing"
rm "$v/staging/pages/two.md"
out=$(bash "$AP" "$v" --apply "loop: apply run 004" 2>&1)
files=$(cd "$v" && git show --name-only --pretty=format: HEAD | grep -c .)
[[ "$files" == "1" ]] && ok "the commit contains exactly one file" || bad "commit contains $files files, wanted 1"
grep -q 'reports/changelog.md' <<< "$out" \
  && ok "and it says why git diff HEAD~1 --stat reports two" || bad "no note about the second file"
[[ -s "$v/reports/changelog.md" ]] && ok "the record was appended to reports/changelog.md" || bad "no changelog append"

printf 'rejected\n' > "$v/staging/pages/three.md"
printf '### STALE\n- pages/three.md · prose match\n' > "$v/staging/CHANGELOG.md"
bash chapters/05-approve-the-diff/reject.sh "$v" >/dev/null 2>&1 \
  && bad "reject.sh ran without a reason" || ok "reject.sh refuses without a reason"
bash chapters/05-approve-the-diff/reject.sh "$v" "both pages are about deployment" >/dev/null 2>&1
[[ -f "$v/pages/three.md" ]] && bad "a rejected page reached pages/" || ok "the rejected page did not land"
grep -q 'both pages are about deployment' "$v/reports/rejected.md" \
  && ok "the reason is in reports/rejected.md, which the loop reads before proposing" \
  || bad "no reason recorded"

# ----------------------------------------------------------------------- 8. score.sh
group "eval/score.sh (Chapter 8): guards, and the golden set parses"
bash vault-skeleton/eval/score.sh >/dev/null 2>&1
[[ $? -eq 2 ]] && ok "exits 2 with a usage message when called with no arm" || bad "no usage guard"
if command -v yq >/dev/null; then
  ids=$(yq -r '.[] | [.id, .question] | @tsv' vault-skeleton/eval/golden-set.yaml | cut -f1 | tr '\n' ' ')
  grep -q 'q01' <<< "$ids" && ok "yq reads the golden set the way score.sh does ($ids)" \
                           || bad "yq could not read golden-set.yaml"
else
  skip "yq not on PATH, so the golden-set parse is unchecked. brew install yq"
fi

# ----------------------------------------------------------------------------- totals
printf '\n%d passed · %d failed · %d skipped\n' "$PASS" "$FAIL" "$SKIP"
[[ $FAIL -eq 0 ]] || exit 1
