# Pre-baked CI runner image (multi-arch amd64+arm64), published weekly to
# ghcr.io by build-runner-image.yml so cloud jobs start in seconds instead
# of installing the toolchain per job. Keep root: the pinned base entrypoint
# drops privileges itself via gosu. Pin every version ARG when bumping.
FROM myoung34/github-runner:latest@sha256:94c185c37c98184a3b3580a1a1b5f163cbfe52bcc43d4d887822d3e1270f8e67

ARG OPENJDK_VERSION=21
ARG GRADLE_VERSION=8.14.3
ARG OPENCODE_VERSION=

RUN apt-get update && apt-get install -y --no-install-recommends \
      "openjdk-${OPENJDK_VERSION}-jdk-headless" \
      awscli \
      jq \
      libgl1 \
      libx11-6 \
      libfontconfig1 \
      fonts-dejavu-core \
  && curl -fsSL "https://services.gradle.org/distributions/gradle-${GRADLE_VERSION}-bin.zip" -o /tmp/gradle.zip \
  && unzip -q /tmp/gradle.zip -d /opt \
  && ln -s "/opt/gradle-${GRADLE_VERSION}/bin/gradle" /usr/local/bin/gradle \
  && curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg | dd of=/usr/share/keyrings/githubcli-archive-keyring.gpg \
  && echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" > /etc/apt/sources.list.d/github-cli.list \
  && apt-get update && apt-get install -y --no-install-recommends gh \
  && if [ -n "$OPENCODE_VERSION" ]; then curl -fsSL https://opencode.ai/install | bash -s -- --version "$OPENCODE_VERSION"; else curl -fsSL https://opencode.ai/install | bash; fi \
  && ln -s "$HOME/.opencode/bin/opencode" /usr/local/bin/opencode \
  && rm -rf /var/lib/apt/lists/* /tmp/gradle.zip
