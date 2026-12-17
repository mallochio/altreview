#!/usr/bin/env bash
set -euo pipefail

baseline="${1:-.swiftlint-baseline.json}"
base_baseline="${2:-}"
fresh="$(mktemp)"
baseline_entries="$(mktemp)"
base_entries="$(mktemp)"
fresh_entries="$(mktemp)"
trap 'rm -f "$fresh" "$baseline_entries" "$base_entries" "$fresh_entries"' EXIT

if ! jq -e 'type == "array"' "$baseline" >/dev/null; then
  echo "error: $baseline is not a SwiftLint baseline array"
  exit 1
fi

if [ -n "$base_baseline" ] && ! jq -e 'type == "array"' "$base_baseline" >/dev/null; then
  echo "error: $base_baseline is not a SwiftLint baseline array"
  exit 1
fi

if jq -e 'any(.[];
  .violation.ruleIdentifier == "no_explanatory_comments" or
  .violation.ruleIdentifier == "no_block_comments" or
  .violation.ruleIdentifier == "suppression_needs_reason" or
  .violation.ruleIdentifier == "import_not_top_level"
)' "$baseline" >/dev/null; then
  echo "error: remove policy violations from $baseline; policy violations are never baselined"
  exit 1
fi

status=0
swiftlint lint --quiet --no-cache --write-baseline "$fresh" >/dev/null || status=$?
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

if [ -n "$base_baseline" ]; then
  jq -r '.[] | [.violation.location.file, .violation.ruleIdentifier, .violation.reason] | @tsv' "$base_baseline" | sort > "$base_entries"
  added="$(comm -13 "$base_entries" "$baseline_entries")"
  if [ -n "$added" ]; then
    echo "error: baseline entries were added relative to $base_baseline; fix violations instead of baselining them:"
    echo "$added"
    exit 1
  fi
fi

echo "baseline matches the tree"
