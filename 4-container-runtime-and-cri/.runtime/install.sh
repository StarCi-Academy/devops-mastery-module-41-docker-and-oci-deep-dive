#!/usr/bin/env bash
# install.sh — install containerd, runc, and crictl on Ubuntu/Debian without Docker
# Used by: 4-container-runtime-and-cri lab
set -euo pipefail

# Detect Linux distribution from /etc/os-release
DISTRO=$(. /etc/os-release && echo "$ID")

case "$DISTRO" in
  ubuntu|debian)
    # Install containerd and runc from official apt repo (no Docker required)
    sudo apt-get update
    sudo apt-get install -y containerd runc
    ;;
  *)
    # Only ubuntu/debian supported in this lab
    echo "Unsupported distro: $DISTRO (only ubuntu/debian supported in lab)"
    exit 1
    ;;
esac

# Install crictl manually — not always available in apt for target versions
VERSION="v1.30.0"
# Download and extract crictl binary to /usr/local/bin
curl -L "https://github.com/kubernetes-sigs/cri-tools/releases/download/${VERSION}/crictl-${VERSION}-linux-amd64.tar.gz" \
  | sudo tar -C /usr/local/bin -xz

echo "Installed: containerd + runc + crictl ${VERSION}"
