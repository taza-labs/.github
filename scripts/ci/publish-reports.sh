#!/usr/bin/env bash
# =============================================================================
# ci/publish-reports.sh — upload JUnit/Detekt reports to Garage S3.
#
# Env: GITHUB_REPOSITORY, GITHUB_SHA, CI_ARTIFACTS_BUCKET (default
# ci-artifacts) plus the AWS_* env consumed by ../s3-sync.sh. Best
# effort by design: missing report dirs never fail the build job.
# =============================================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
S3_SYNC="$SCRIPT_DIR/../s3-sync.sh"
DEST="s3://${CI_ARTIFACTS_BUCKET:-ci-artifacts}/${GITHUB_REPOSITORY}/${GITHUB_SHA}/reports"

[ -d build/reports ] && bash "$S3_SYNC" build/reports "$DEST" || true

find . -path '*/build/test-results' -type d -prune -print0 |
while IFS= read -r -d '' dir; do
  module="$(dirname "$(dirname "$dir")")"
  bash "$S3_SYNC" "$dir" "$DEST/${module}" || true
done
