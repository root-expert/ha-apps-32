#!/usr/bin/env bash

set -euo pipefail

git -C upstream reset --hard "$(git ls-files -s upstream | awk '{print $2}')"
# Apply patches
git -C upstream apply "$PWD"/patches/*.patch

VERSION="$(sed -n 's/^version: *"\{0,1\}\([^"]*\)"\{0,1\} *$/\1/p' "upstream/mosquitto/config.yaml")"
echo "Building version: $VERSION"

docker buildx build \
  --platform linux/arm/v7 \
  --build-arg BUILD_FROM=ghcr.io/root-expert/base-debian:trixie@sha256:fef7a4664034ff2c2f3de20546fa512c281dc3300e40a109f637a47c1533d1fc \
  --label org.opencontainers.image.source="https://github.com/root-expert/apps-32" \
  -t ghcr.io/root-expert/app-mosquitto:$VERSION \
  upstream/mosquitto/ \
  --push

git -C upstream reset --hard "$(git ls-files -s upstream | awk '{print $2}')"

