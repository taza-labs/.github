#!/usr/bin/env bash
# =============================================================================
# ci/run-review.sh — run the static deep review with the locked agent.
#
# Env: PROMPT_FILE (path to prompts/review.md in the factory checkout),
# OPENCODE_API_KEY. Output: review-stdout.txt (tee'd stream), plus
# review.json/review.md when the agent writes them. Assumes
# ci/bootstrap-review-agent.sh ran first so `--agent review` exists.
# =============================================================================
set -euo pipefail

PROMPT_FILE="${PROMPT_FILE:?PROMPT_FILE is required}"
opencode run --agent review "$(cat "$PROMPT_FILE")" | tee review-stdout.txt
