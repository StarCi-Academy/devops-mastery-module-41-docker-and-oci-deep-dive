# 2-buildkit-and-multi-arch

Demo app + Dockerfiles for the **BuildKit & Multi-Arch** lesson (module 41 — Docker & OCI Deep Dive).

## App

Simple Node 20 HTTP server with `bcrypt` (native compiled addon) to:
- exercise cache mounts (`RUN --mount=type=cache,target=/root/.npm`) — visible speedup on rebuild
- demonstrate cross-arch compile under QEMU (`linux/arm64` on `amd64` host)

Endpoints:
- `GET /health` — JSON `{ status, node, arch, platform }`
- `GET /hash` — bcrypt hash of `"starci"` (exercises native .node binary)

## Files

| File | Purpose |
|---|---|
| `index.js` | HTTP server |
| `package.json` | deps (`bcrypt`) |
| `.docker/Dockerfile.buildkit` | multi-stage + cache mount (`--mount=type=cache`) |
| `.docker/Dockerfile.secret` | multi-stage + secret mount (`--mount=type=secret`) |
| `scripts/build-multiarch.sh` | CI-grade build script with registry cache |

## Quick start (lab)

```bash
# 1. Start local registry + QEMU binfmt
docker run -d --name registry -p 5000:5000 --restart=always registry:2
docker run --privileged --rm tonistiigi/binfmt --install all

# 2. Create BuildX builder
docker buildx create --name multi --driver docker-container --use
docker buildx inspect --bootstrap

# 3. Build multi-arch image
docker buildx build \
  --file .docker/Dockerfile.buildkit \
  --platform linux/amd64,linux/arm64 \
  --tag localhost:5000/demo-app:multiarch \
  --push .

# 4. Inspect manifest list
docker buildx imagetools inspect localhost:5000/demo-app:multiarch
```
