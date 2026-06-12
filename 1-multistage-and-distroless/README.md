# 1 — Multi-stage & Distroless

Sample Node app (`http` server + native `bcrypt`) built three ways to compare image size and CVE surface:

| Dockerfile | Strategy | Runtime base |
|---|---|---|
| `.docker/Dockerfile.single` | single-stage baseline | `node:20` (full Debian) |
| `.docker/Dockerfile.multi-alpine` | multi-stage | `node:20-alpine` |
| `.docker/Dockerfile.multi-distroless` | multi-stage | `gcr.io/distroless/nodejs20-debian12:nonroot` |

## Why the distroless builder is `node:20-slim`, not alpine

`bcrypt` is a native addon. The distroless runtime is **glibc** (Debian). If you compile the
addon on **alpine (musl)** and run it on distroless, you get:

```
Error: libc.musl-x86_64.so.1: cannot open shared object file: No such file or directory
```

So the builder for a glibc runtime must also be glibc (`node:20-slim`). The alpine variant uses an
alpine builder + alpine runtime (musl-consistent), which is why it works.

## Run the lab

```bash
# Pre-pull base images
docker pull node:20 && docker pull node:20-alpine \
  && docker pull node:20-slim \
  && docker pull gcr.io/distroless/nodejs20-debian12:nonroot

# Build all 3
docker build -f .docker/Dockerfile.single        -t demo-app:single .
docker build -f .docker/Dockerfile.multi-alpine  -t demo-app:alpine .
docker build -f .docker/Dockerfile.multi-distroless -t demo-app:distroless .

# Or run the full flow script
bash run-lab.sh
```

## Real numbers (verified 2026-06-11, Docker 29.5.2, Trivy 0.71.0)

```
size:  single 1.59GB | alpine 198MB | distroless 176MB
CVE:   single 456     | alpine 19    | distroless 12   (HIGH+CRITICAL)
```

distroless residual = base `libssl3` (fresh 2026 CVEs) + `tar` (a bcrypt transitive dep), NOT the
build toolchain. `docker exec demo-app:distroless sh` fails ("no shell").
