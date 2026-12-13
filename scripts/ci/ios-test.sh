#!/usr/bin/env bash
# =============================================================================
# ci/ios-test.sh — iOS simulator tests, Gradle task when present.
#
# Prefers the project's iosSimulatorTest Gradle task (KMP); falls back
# to a plain xcodebuild run of the App scheme. Signing always disabled:
# simulator builds must never require a developer certificate.
# =============================================================================
set -euo pipefail

if ./gradlew tasks --all --console=plain 2>/dev/null | grep -q '^iosSimulatorTest\b'; then
  ./gradlew iosSimulatorTest --build-cache --parallel
else
  xcodebuild test -scheme App \
    -destination 'platform=iOS Simulator,name=iPhone 16' \
    CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO
fi
