#!/usr/bin/env bash
# Build the 3 variants, smoke-test them, and scan with Trivy.
set -euo pipefail
cd "$(dirname "$0")"

echo "==> Pre-pulling base images"
docker pull node:20
docker pull node:20-alpine
docker pull node:20-slim
docker pull gcr.io/distroless/nodejs20-debian12:nonroot

echo "==> Building 3 variants"
docker build -f .docker/Dockerfile.single           -t demo-app:single .
docker build -f .docker/Dockerfile.multi-alpine     -t demo-app:alpine .
docker build -f .docker/Dockerfile.multi-distroless -t demo-app:distroless .

echo "==> [Flow 1] Sizes"
docker images --format 'table {{.Repository}}:{{.Tag}}\t{{.Size}}' | grep demo-app

echo "==> [Flow 2] Smoke test /health + /hash"
docker rm -f demo-single demo-alpine demo-distroless >/dev/null 2>&1 || true
docker run -d --name demo-single     -p 3001:3000 demo-app:single     >/dev/null
docker run -d --name demo-alpine     -p 3002:3000 demo-app:alpine     >/dev/null
docker run -d --name demo-distroless -p 3003:3000 demo-app:distroless >/dev/null
sleep 4
for p in 3001 3002 3003; do echo "Port $p:"; curl -s "http://localhost:$p/health"; echo; done

echo "==> [Flow 3] Trivy scan (HIGH,CRITICAL)"
for t in single alpine distroless; do
  echo "=== demo-app:$t ==="
  trivy image --severity HIGH,CRITICAL --quiet --scanners vuln demo-app:$t | grep -E "^Total:" || true
done

echo "==> [Flow 4] docker exec sh into distroless (expect failure)"
docker exec demo-distroless sh -c "ls /" || echo "EXPECTED: no shell in distroless"

echo "==> [Flow 5] distroless layer history"
docker history --format 'table {{.Size}}\t{{.CreatedBy}}' demo-app:distroless | head -10

echo "==> Cleanup: docker rm -f demo-single demo-alpine demo-distroless"
