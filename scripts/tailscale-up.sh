#!/usr/bin/env bash
# =============================================================================
# tailscale-up.sh — join the tailnet from a CI runner, Linux or macOS.
#
# Env: TS_AUTHKEY (skip silently when empty), TS_HOSTNAME (default
# ephemeral-ci), CITADEL_TAILSCALE_IP / GARAGE_S3_PORT (informational).
# Failure is non-fatal by design: the build continues without the
# citadel caches, matching every caller's previous behaviour.
# =============================================================================
set -u

TS_HOSTNAME="${TS_HOSTNAME:-ephemeral-ci}"

if [ -z "${TS_AUTHKEY:-}" ]; then
  echo "TS_AUTHKEY is empty; skipping Tailscale (remote caches unreachable, build continues)."
  exit 0
fi

case "$(uname -s)" in
  Darwin)
    # Kernel-tun daemon: no --tun flag, so macOS creates a utun interface
    # and routes 100.64.0.0/10 through it (userspace mode would not).
    brew install tailscale >/dev/null 2>&1 || {
      echo "warning: tailscale install failed; continuing without remote caches."
      exit 0
    }
    mkdir -p /tmp/tailscale-ci
    sudo tailscaled \
      --state=/tmp/tailscale-ci/tailscaled.state \
      --socket=/tmp/tailscale-ci/tailscaled.sock \
      >/tmp/tailscale-ci/tailscaled.log 2>&1 &
    sudo tailscale --socket=/tmp/tailscale-ci/tailscaled.sock up \
      --authkey="$TS_AUTHKEY" --hostname="$TS_HOSTNAME" --accept-routes \
      || echo "warning: tailscale up failed; continuing without remote caches."
    ;;
  Linux)
    if ! command -v tailscale >/dev/null 2>&1; then
      curl -fsSL https://tailscale.com/install.sh | sudo sh >/dev/null 2>&1 || {
        echo "warning: tailscale install failed; continuing without remote caches."
        exit 0
      }
    fi
    sudo tailscale up \
      --authkey="$TS_AUTHKEY" --hostname="$TS_HOSTNAME" --accept-routes \
      || echo "warning: tailscale up failed; continuing without remote caches."
    ;;
  *)
    echo "warning: unsupported OS $(uname -s); continuing without remote caches."
    ;;
esac
