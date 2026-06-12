#!/usr/bin/env bash
# verify.sh — production-grade cosign verify + attestation check.
# Usage: ./scripts/verify.sh [IMAGE_REF]
# Env:   EXPECTED_ISSUER, EXPECTED_IDENTITY (regex) override defaults.
set -euo pipefail

IMAGE="${1:-localhost:5000/demo-app:1.0}"

# Pin OIDC issuer to GitHub Actions token endpoint.
# WHY: accepting any issuer (".*") would allow an attacker with any OIDC provider to forge a valid cert.
EXPECTED_ISSUER="${EXPECTED_ISSUER:-https://token.actions.githubusercontent.com}"

# Pin identity to the starci-academy GitHub org.
# Production: set to exact workflow path (e.g. "^https://github.com/starci-academy/repo/.github/workflows/supply-chain.yml@refs/heads/main$").
EXPECTED_IDENTITY="${EXPECTED_IDENTITY:-https://github.com/starci-academy/.*}"

echo "==> Verifying image signature: ${IMAGE}"
# cosign verify: confirms signature blob in registry + cert chain to Fulcio root + Rekor entry.
cosign verify "${IMAGE}" \
  --certificate-oidc-issuer="${EXPECTED_ISSUER}" \
  --certificate-identity-regexp="${EXPECTED_IDENTITY}"

echo ""
echo "==> Verifying SBOM attestation: ${IMAGE}"
# cosign verify-attestation: confirms DSSE envelope integrity + predicateType = spdxjson.
# Pipe through jq to extract the SBOM predicate from the base64-encoded payload.
cosign verify-attestation "${IMAGE}" \
  --type spdxjson \
  --certificate-oidc-issuer="${EXPECTED_ISSUER}" \
  --certificate-identity-regexp="${EXPECTED_IDENTITY}" \
  | jq -r '.payload | @base64d | fromjson | .predicate' > /tmp/sbom.json

# Print package count as a quick sanity check that the SBOM is populated.
echo "SBOM packages: $(jq '.packages | length' /tmp/sbom.json)"
