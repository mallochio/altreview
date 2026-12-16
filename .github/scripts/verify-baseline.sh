#!/usr/bin/env bash
set -euo pipefail

baseline="${1:-.swiftlint-baseline.json}"
fresh="$(mktemp)"
baseline_entries="$(mktemp)"
fresh_entries="$(mktemp)"
trap 'rm -f "$fresh" "$baseline_entries" "$fresh_entries"' EXIT

if ! jq -e 'type == "array"' "$baseline" >/dev/null; then
  echo "error: $baseline is not a SwiftLint baseline array"
  exit 1
fi

if jq -e 'any(.[]; .violation.ruleIdentifier == "no_explanatory_comments" or .violation.ruleIdentifier == "no_block_comments")' "$baseline" >/dev/null; then
  echo "error: remove comment violations from $baseline; explanatory comments are never baselined"
  exit 1
fi

status=0
swiftlint lint --quiet --write-baseline "$fresh" >/dev/null || status=$?
if [ "$status" -ne 0 ] && [ "$status" -ne 2 ]; then
  echo "error: swiftlint failed to run (exit $status); refusing to treat the baseline as current"
  exit "$status"
fi

jq -r '.[] | [.violation.location.file, .violation.ruleIdentifier, .violation.reason] | @tsv' "$baseline" | sort > "$baseline_entries"
jq -r '.[] | [.violation.location.file, .violation.ruleIdentifier, .violation.reason] | @tsv' "$fresh" | sort > "$fresh_entries"

stale="$(comm -23 "$baseline_entries" "$fresh_entries")"
if [ -n "$stale" ]; then
  echo "error: baseline entries are stale, remove them from $baseline and commit the smaller file:"
  echo "$stale"
  exit 1
fi

echo "baseline matches the tree"
