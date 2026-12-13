#!/usr/bin/env bash
# =============================================================================
# s3-sync.sh — aws s3 sync against Garage with path-style addressing.
#
# Usage: s3-sync.sh <local-dir> <s3://bucket/prefix>
# Env: AWS_ACCESS_KEY_ID, AWS_SECRET_ACCESS_KEY (from caller secrets),
# CITADEL_TAILSCALE_IP (default 100.65.121.119), GARAGE_S3_PORT (3900),
# GARAGE_REGION (citadel). Path-style is required: Garage does not serve
# virtual-hosted addressing on a bare IP endpoint.
# =============================================================================
set -euo pipefail

SRC="${1:?usage: s3-sync.sh <local-dir> <s3://bucket/prefix>}"
DEST="${2:?usage: s3-sync.sh <local-dir> <s3://bucket/prefix>}"

mkdir -p ~/.aws
printf '[default]\ns3 =\n  addressing_style = path\n' > ~/.aws/config

export AWS_ENDPOINT_URL="${AWS_ENDPOINT_URL:-http://${CITADEL_TAILSCALE_IP:-100.65.121.119}:${GARAGE_S3_PORT:-3900}}"
export AWS_DEFAULT_REGION="${AWS_DEFAULT_REGION:-${GARAGE_REGION:-citadel}}"

aws s3 sync "$SRC" "$DEST" --only-show-errors
