#!/usr/bin/env bash
# =============================================================================
# ci/fetch-reports.sh — download CI reports from Garage into ./ci-reports.
#
# Env: GITHUB_REPOSITORY, CI_ARTIFACTS_BUCKET (default ci-artifacts),
# SRC_SHA (default: current HEAD), SRC_SHA2 (optional second key).
# Best effort: an empty bucket is a normal outcome, never an error.
# =============================================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
S3_SYNC="$SCRIPT_DIR/../s3-sync.sh"
DEST_DIR="${DEST_DIR:-./ci-reports}"
SRC_SHA="${SRC_SHA:-$(git rev-parse HEAD)}"

for sha in "$SRC_SHA" "${SRC_SHA2:-}"; do
  [ -n "$sha" ] || continue
  SRC="s3://${CI_ARTIFACTS_BUCKET:-ci-artifacts}/${GITHUB_REPOSITORY}/${sha}/reports"
  bash "$S3_SYNC" "$SRC" "$DEST_DIR" || true
done
