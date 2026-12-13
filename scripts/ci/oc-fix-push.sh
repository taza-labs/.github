#!/usr/bin/env bash
# =============================================================================
# ci/oc-fix-push.sh — commit and push an applied /oc fix as the GitHub App.
#
# Env: APP_SLUG, GH_TOKEN (App installation token), GITHUB_REPOSITORY,
# PR_NUMBER. No-op when the agent produced no change. The marker
# comment records the pre-fix HEAD so reruns on the same state skip.
# =============================================================================
set -euo pipefail

if git diff --quiet && git diff --cached --quiet; then
  echo "No fix produced."
  exit 0
fi

BASE_SHA="$(git rev-parse HEAD)"
git config user.name "${APP_SLUG}[bot]"
git config user.email "${APP_SLUG}[bot]@users.noreply.github.com"
git add -A
git commit -m "fix: automated /oc fix"
git push

gh api -X POST "repos/${GITHUB_REPOSITORY}/issues/${PR_NUMBER}/comments" \
  -f "body=Auto-fix pushed. oc-fix-applied: ${BASE_SHA}"
