#!/usr/bin/env bash

set -euo pipefail

TAG="$1"

git -C upstream reset --hard "$TAG"
# Apply patches
git -C upstream am --3way "$PWD"/patches/*.patch

VERSION="$(sed -n 's/^version: *"\{0,1\}\([^"]*\)"\{0,1\} *$/\1/p' "upstream/piper/config.yaml")"
echo "Building version: $VERSION"

docker buildx build \
  --platform linux/arm/v7 \
  --build-arg BUILD_FROM=ghcr.io/root-expert/base-debian:trixie@sha256:fef7a4664034ff2c2f3de20546fa512c281dc3300e40a109f637a47c1533d1fc \
  --label org.opencontainers.image.source="https://github.com/root-expert/apps-32" \
  -t ghcr.io/root-expert/app-piper:$VERSION \
  upstream/piper/ \
  --push

git -C upstream reset --hard "$TAG"

