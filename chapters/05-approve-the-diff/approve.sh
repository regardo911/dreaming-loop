#!/usr/bin/env bash
# chapters/05/approve.sh - Chapter 5, BUILD STEP 4. The approval step is git diff.
#
#   approve.sh <vault-dir>                          review only. Writes nothing.
#   approve.sh <vault-dir> --apply "<commit msg>"   rsync, commit, append the record.
#
# The book's CHECKPOINT verification, git diff HEAD~1 --stat, reports two files where the
# prose says one: it compares the working tree to HEAD~1, so it picks up the
# reports/changelog.md append that happens after the commit. The commit itself is right.
# So --apply prints git show --name-only for the file-count half and keeps git diff for
# the rejected-page half, which that command answers correctly.
set -uo pipefail

VAULT="${1:?usage: approve.sh <vault-dir> [--apply \"<commit message>\"]}"
MODE="${2:-}"
MSG="${3:-loop: apply staged proposals}"

cd "$VAULT" || exit 1
[[ -d staging/pages ]] || { echo "no staging/pages in $VAULT. Nothing to review." >&2; exit 1; }
[[ -f staging/CHANGELOG.md ]] || echo "warning: no staging/CHANGELOG.md. A run that staged pages without a changelog did not follow the output contract." >&2

echo "=== staging/CHANGELOG.md ==="
[[ -f staging/CHANGELOG.md ]] && cat staging/CHANGELOG.md

echo
echo "=== one diff per proposal ==="
(cd staging/pages && find . -type f -name '*.md') | while read -r p; do
  p=${p#./}; old="pages/$p"; [ -f "$old" ] || old=/dev/null
  git --no-pager diff --no-index -- "$old" "staging/pages/$p"
done

if [[ "$MODE" != "--apply" ]]; then
  echo
  echo "Reviewed nothing away. To land these:"
  echo "  $0 $VAULT --apply \"$MSG\""
  echo "To reject them, with a reason that stops the loop re-proposing:"
  echo "  ${0%/*}/reject.sh $VAULT \"<why>\""
  exit 0
fi

# -I, not the bare -a the book prints. rsync's quick check skips a file whose size and
# mtime both match, and a one-line frontmatter flip staged in the same second as the page
# it replaces hits exactly that: the approve reports success and pages/ never moves.
rsync -aI staging/pages/ pages/ && git add pages/ && git commit -m "$MSG" || exit 1
[[ -f staging/CHANGELOG.md ]] && cat staging/CHANGELOG.md >> reports/changelog.md

echo
echo "=== files in the commit (the CHECKPOINT's 'exactly one file') ==="
git show --name-only --pretty=format: HEAD

echo "=== working tree vs HEAD~1 (for 'the rejected page must not appear') ==="
git --no-pager diff HEAD~1 --stat
echo "reports/changelog.md appears here because the append happens after the commit. That is correct."
