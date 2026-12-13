#!/usr/bin/env bash
# =============================================================================
# ci/oc-fix-apply.sh — let OpenCode attempt the fix for a failed build.
#
# Env: GITHUB_REPOSITORY, PR_NUMBER, PROMPT_FILE (prompts/fix.md),
# GH_TOKEN, GITHUB_OUTPUT. Writes skip=true|false for later steps.
# Dedupe: a previous `oc-fix-applied: <HEAD>` marker comment on the PR
# makes this run a no-op for the same HEAD (bot-loop guard).
# =============================================================================
set -euo pipefail

PROMPT_FILE="${PROMPT_FILE:?PROMPT_FILE is required}"
HEAD_SHA="$(git rev-parse HEAD)"

if gh api "repos/${GITHUB_REPOSITORY}/issues/${PR_NUMBER}/comments?per_page=100" \
    --jq '.[].body' | grep -q "oc-fix-applied: $HEAD_SHA"; then
  echo "already fixed at $HEAD_SHA"
  echo "skip=true" >> "$GITHUB_OUTPUT"
  exit 0
fi

opencode run "$(cat "$PROMPT_FILE")"
echo "skip=false" >> "$GITHUB_OUTPUT"
