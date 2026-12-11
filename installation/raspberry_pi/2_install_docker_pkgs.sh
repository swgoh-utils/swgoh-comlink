#!/usr/bin/env bash
# Step 2 of 3: install Docker Engine and the Compose plugin.
#
# Safe to run more than once.
set -euo pipefail

die() { echo "ERROR: $*" >&2; exit 1; }

[[ $EUID -eq 0 ]] && die "Run this script as your normal user (it calls sudo itself), not with sudo."
[[ -f /etc/apt/sources.list.d/docker.list ]] || die "Docker apt repository not found. Run ./1_setup_docker_apt_repo.sh first."

sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

echo "==> Installed: $(docker --version)"
echo "==> Installed: $(docker compose version)"
echo "==> Next: ./3_setup_docker_env.sh"
