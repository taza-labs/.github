#!/usr/bin/env bash
# =============================================================================
# ci/bootstrap-review-agent.sh — ensure the locked-down `review` agent.
#
# The laptop runner image already mounts this config read-only; hosted
# fallbacks get the same file written under $HOME. Either way the
# `review` agent can read the repo, write review.json/review.md, and
# run no shell command at all.
# =============================================================================
set -euo pipefail

CFG_DIR="${REVIEW_AGENT_CONFIG_DIR:-$HOME/.config/opencode}"
mkdir -p "$CFG_DIR"
if [ -f "$CFG_DIR/opencode.jsonc" ]; then
  echo "review agent config already present: $CFG_DIR/opencode.jsonc"
  exit 0
fi

cat > "$CFG_DIR/opencode.jsonc" <<'EOF'
{
  "$schema": "https://opencode.ai/config.json",
  "permissions": [
    { "action": "*", "resource": "*", "effect": "deny" },
    { "action": "read", "resource": "*", "effect": "allow" },
    { "action": "read", "resource": "**/.env*", "effect": "deny" },
    { "action": "edit", "resource": "*", "effect": "deny" },
    { "action": "edit", "resource": "review.json", "effect": "allow" },
    { "action": "edit", "resource": "review.md", "effect": "allow" },
    { "action": "shell", "resource": "*", "effect": "deny" }
  ],
  "agents": {
    "review": {
      "description": "Read-only static review agent: never builds, tests or deploys",
      "mode": "primary",
      "system": "Static analysis only: never run ./gradlew, mvn, xcodebuild, docker, tests, deploy or ssh. Report findings with file and line evidence."
    }
  }
}
EOF
echo "review agent config written: $CFG_DIR/opencode.jsonc"
