#!/usr/bin/env bash
# =============================================================================
# ci/static-lint.sh — run detekt/ktlint tasks when the project has them.
#
# Tries the canonical task names first; when a project configures only
# one of them, reruns with exactly the tasks Gradle reported. Projects
# with neither task pass silently (lint is opt-in per repository).
# =============================================================================
set -euo pipefail

TASKS="$(./gradlew tasks --all --console=plain 2>/dev/null \
  | grep -E '^(detekt|ktlintCheck)\b' || true)"
if [ -z "$TASKS" ]; then
  echo "No detekt/ktlint tasks configured; skipping."
  exit 0
fi

./gradlew detekt ktlintCheck --build-cache --parallel \
  || ./gradlew $TASKS --build-cache --parallel
