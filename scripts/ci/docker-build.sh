#!/usr/bin/env bash
# =============================================================================
# ci/docker-build.sh — build the project image when a Dockerfile exists.
#
# Projects without a root Dockerfile are built by Google Cloud Build
# instead (see templates/external-ci/cloudbuild.yaml), hence the skip.
# =============================================================================
set -euo pipefail

if [ -f Dockerfile ]; then
  docker build -t ci-image .
else
  echo "No root Dockerfile; build is owned by Google Cloud Build."
fi
