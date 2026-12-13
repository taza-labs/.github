#!/usr/bin/env bash
# =============================================================================
# ci/triage.sh — fast secret scan of a PR diff (advisory, 30 s budget).
#
# Env: PR_NUMBER, BASE_SHA, HEAD_SHA, GH_TOKEN. Writes `proceed=true|false`
# to $GITHUB_OUTPUT. A hit never blocks the PR itself; it only skips the
# expensive deep review and asks for a human look.
# =============================================================================
set -euo pipefail

DIFF_FILE="$(mktemp)"
trap 'rm -rf "$DIFF_FILE"' EXIT
gh pr diff "$PR_NUMBER" > "$DIFF_FILE" || true

LINES="$(wc -l < "$DIFF_FILE")"
SECRETS="$(grep -Ec 'AKIA[0-9A-Z]{16}|BEGIN (RSA |EC |OPENSSH )?PRIVATE KEY|ghp_[A-Za-z0-9]{20,}|xox[baprs]-' "$DIFF_FILE" || true)"
TESTS="$(git diff --name-only "${BASE_SHA}...${HEAD_SHA}" | grep -ci 'test' || true)"
echo "diff_lines=$LINES secret_hits=$SECRETS test_files=$TESTS"

if [ "$SECRETS" -gt 0 ]; then
  echo "proceed=false" >> "$GITHUB_OUTPUT"
  echo "::warning::Possible secret material in diff; deep review skipped, human look required."
else
  echo "proceed=true" >> "$GITHUB_OUTPUT"
fi
