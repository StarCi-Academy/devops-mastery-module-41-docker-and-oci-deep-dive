# Supply-chain demo image — distroless Node 20 runtime.
# Built from the same source as lesson 1 (multistage-and-distroless).
# Used as the subject for cosign sign/attest, syft SBOM gen, and trivy scan.
#
# Build:  docker build -t localhost:5000/demo-app:1.0 .
# Push:   docker push localhost:5000/demo-app:1.0  (requires local registry on :5000)
#
# WHY distroless: zero shell, no package manager, nonroot user → minimal attack surface
# and near-zero CVE surface for the scan gate demo (exit 0 expected).

# Stage 1 — install production deps using the glibc Debian base so native addons
# (bcrypt) are compatible with the distroless glibc runtime.
FROM node:20-slim AS builder
WORKDIR /app

# Install native build tools only in the builder — stripped from final image.
RUN apt-get update \
    && apt-get install -y --no-install-recommends python3 build-essential \
    && rm -rf /var/lib/apt/lists/*

# Copy manifests first — Docker layer cache re-uses npm install when no dep changes.
COPY package*.json ./

# --omit=dev: exclude devDependencies from production image.
RUN npm install --omit=dev

# Copy application source after deps to keep the expensive install layer stable.
COPY . .

# Stage 2 — distroless nonroot runtime; no shell means no RUN, only COPY + CMD.
FROM gcr.io/distroless/nodejs20-debian12:nonroot
WORKDIR /app

# Copy final app + node_modules from builder, chown to nonroot (uid 65532).
COPY --from=builder --chown=nonroot:nonroot /app /app

EXPOSE 3000

# distroless entrypoint = /nodejs/bin/node; CMD provides the script argument only.
CMD ["index.js"]
