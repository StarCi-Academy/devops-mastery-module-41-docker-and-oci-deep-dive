# 3 — Supply Chain: Cosign, SBOM, Trivy

Local supply-chain lab: sign a distroless image with cosign keyless, generate SBOM with syft, scan CVEs with trivy.

## Prerequisites

- Docker Desktop or Docker Engine + buildx
- cosign ≥ 2.2 (`brew install cosign` or GitHub release binary)
- syft ≥ 1.0 (`brew install syft` or GitHub release binary)
- trivy ≥ 0.50 (`brew install aquasecurity/trivy/trivy` or GitHub release binary)
- Google or GitHub account (OIDC browser pop-up for cosign keyless)

## Quick start

```bash
# 1. Start local registry
docker run -d --name registry -p 5000:5000 --restart=always registry:2

# 2. Build demo image
docker build -t localhost:5000/demo-app:1.0 .docker/

# 3. Push to local registry
docker push localhost:5000/demo-app:1.0

# 4. Cosign init (downloads trusted root from Sigstore)
cosign initialize

# 5. Sign image (browser tab opens for OIDC auth)
cosign sign --yes localhost:5000/demo-app:1.0

# 6. Generate SBOM (SPDX + CycloneDX)
syft localhost:5000/demo-app:1.0 -o spdx-json=sbom.spdx.json
syft localhost:5000/demo-app:1.0 -o cyclonedx-json=sbom.cdx.json

# 7. Attest SBOM
cosign attest --yes --predicate sbom.spdx.json --type spdxjson localhost:5000/demo-app:1.0

# 8. Scan CVEs (distroless = 0 HIGH+)
trivy image --severity HIGH,CRITICAL --exit-code 1 localhost:5000/demo-app:1.0

# 9. Verify
./scripts/verify.sh localhost:5000/demo-app:1.0
```

## Files

| Path | Purpose |
|---|---|
| `.docker/Dockerfile` | Multi-stage distroless Node 20 image |
| `index.js` | Simple HTTP server (health + bcrypt hash) |
| `package.json` | Node dependencies |
| `scripts/verify.sh` | Production-grade cosign verify + attestation check |
| `.github/workflows/supply-chain.yml` | Full CI pipeline: build → sign → attest → scan |
| `k8s/cluster-image-policy.yaml` | cosign policy-controller ClusterImagePolicy |

## Cleanup

```bash
rm -f sbom.spdx.json sbom.cdx.json trivy-report.json
docker rmi localhost:5000/demo-app:1.0
docker rm -f registry
docker system prune -a -f --volumes
rm -rf ~/.sigstore ~/.cosign ~/.cache/trivy
```
