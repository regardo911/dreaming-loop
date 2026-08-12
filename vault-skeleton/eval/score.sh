#!/usr/bin/env bash
# eval/score.sh - Chapter 8. Runs the golden set through one arm.
# Usage: score.sh <arm-name> <prompt-prefix-file>
#
# Needs your own Claude Code and it spends your own tokens: one billed call per question.
# Two lines added to the printed version, both guards rather than behaviour: a usage
# message, and a check for yq, which you install yourself (brew install yq). jq ships at
# /usr/bin/jq on recent macOS.
arm="$1"; prefix="$2"
[[ -z "$arm" || -z "$prefix" ]] && { echo "usage: score.sh <arm-name> <prompt-prefix-file>" >&2; exit 2; }
command -v yq >/dev/null || { echo "score.sh needs yq to read eval/golden-set.yaml. brew install yq" >&2; exit 127; }

out="eval/results-${arm}.jsonl"; : > "$out"

yq -r '.[] | [.id, .question] | @tsv' eval/golden-set.yaml |
while IFS=$'\t' read -r id q; do
  claude -p "$(cat "$prefix")

Question: $q" \
    --output-format json --json-schema eval/answer.schema.json \
    --permission-mode dontAsk \
  | jq -c --arg id "$id" '{id: $id, cost: .total_cost_usd, result: .result}' >> "$out"
done
