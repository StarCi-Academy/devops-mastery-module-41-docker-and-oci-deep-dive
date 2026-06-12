#!/usr/bin/env bash
# build-multiarch.sh — CI-grade multi-arch build script using BuildX.
# Usage: REGISTRY=localhost:5000 IMAGE=demo-app TAG=multiarch bash build-multiarch.sh
set -euo pipefail

REGISTRY="${REGISTRY:-localhost:5000}"
IMAGE="${IMAGE:-demo-app}"
TAG="${TAG:-multiarch}"
BUILDER="${BUILDER:-multi}"

# Idempotent: create builder only if it does not exist yet.
# 2>/dev/null silences "builder already exists" error; || docker buildx use
# ensures we switch to it regardless.
docker buildx create \
  --name "${BUILDER}" \
  --driver docker-container \
  --use 2>/dev/null \
  || docker buildx use "${BUILDER}"

# --bootstrap starts the buildkitd container and waits until it is ready.
# Without this, the next buildx build may race with container startup.
docker buildx inspect --bootstrap

# Build for both platforms in a single invocation.
# --push is REQUIRED for multi-arch: local image store does not support
# manifest lists (--load would fail with "load not supported for multiple
# platforms").
#
# --cache-from / --cache-to with type=registry,mode=max:
#   - mode=max includes intermediate (non-final) layers in the cache export,
#     maximising hit-rate on subsequent runs (~95% vs ~20% with mode=min).
#   - The cache tag is separate from the image tag so it can be pruned
#     independently without losing the released image.
docker buildx build \
  --file .docker/Dockerfile.buildkit \
  --platform linux/amd64,linux/arm64 \
  --cache-from "type=registry,ref=${REGISTRY}/${IMAGE}:cache" \
  --cache-to   "type=registry,ref=${REGISTRY}/${IMAGE}:cache,mode=max" \
  --tag "${REGISTRY}/${IMAGE}:${TAG}" \
  --push \
  .

echo "Done: ${REGISTRY}/${IMAGE}:${TAG}"
echo "Inspect with: docker buildx imagetools inspect ${REGISTRY}/${IMAGE}:${TAG}"
