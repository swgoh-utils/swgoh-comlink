#!/usr/bin/env bash
# Step 3 of 3: let your user run docker without sudo, start Docker on boot,
# and create your .env file.
#
# Stat-calc data lives in a Docker-managed named volume (see docker-compose.yml),
# so no host folder is created here.
#
# Safe to run more than once.
set -euo pipefail

die() { echo "ERROR: $*" >&2; exit 1; }

[[ $EUID -eq 0 ]] && die "Run this script as your normal user (it calls sudo itself), not with sudo."
command -v docker >/dev/null || die "Docker is not installed. Run ./2_install_docker_pkgs.sh first."

# The docker-ce package normally creates this group already.
getent group docker >/dev/null || sudo groupadd docker
sudo usermod -aG docker "$USER"

# Fix ownership in case docker was previously run with sudo (only if the folder exists).
if [[ -d "$HOME/.docker" ]]; then
  sudo chown -R "$USER":"$USER" "$HOME/.docker"
  sudo chmod -R g+rwx "$HOME/.docker"
fi

# Start Docker now and on every boot.
sudo systemctl enable --now docker.service containerd.service

# Create .env from the template if the user hasn't made one yet.
script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [[ ! -f "$script_dir/.env" && -f "$script_dir/.env.example" ]]; then
  cp "$script_dir/.env.example" "$script_dir/.env"
  echo "==> Created $script_dir/.env from .env.example"
fi

# NOTE: do not use 'newgrp docker' here. It starts a new shell and would pause
# this script until that shell exits. Logging out and back in applies the group.
cat <<EOF

==> Setup complete.

    IMPORTANT: log out and back in (or run 'sudo reboot') so that your user
    can run docker without sudo. Until then you will see
    'permission denied ... /var/run/docker.sock'.

    Then:
      1. Edit $script_dir/.env and set APP_NAME (see README).
      2. cd $script_dir
      3. docker compose up -d
EOF
