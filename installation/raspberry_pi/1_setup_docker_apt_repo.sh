#!/usr/bin/env bash
# Step 1 of 3: add Docker's official apt repository.
# REF: https://docs.docker.com/engine/install/debian/#install-using-the-repository
#
# Safe to run more than once.
set -euo pipefail

die() { echo "ERROR: $*" >&2; exit 1; }

# --- Pre-flight checks -------------------------------------------------------
[[ $EUID -eq 0 ]] && die "Run this script as your normal user (it calls sudo itself), not with sudo."

arch="$(dpkg --print-architecture)"
[[ "$arch" == "arm64" ]] || die "Detected '$arch'. A 64-bit OS (arm64) is required.
       Re-image the SD card with 'Raspberry Pi OS (64-bit)' using Raspberry Pi Imager."

# shellcheck source=/dev/null
. /etc/os-release
case "${ID:-}:${ID_LIKE:-}" in
  debian:* | *:*debian*) ;;
  *) die "Unsupported OS '${ID:-unknown}'. These scripts target Raspberry Pi OS / Debian." ;;
esac
codename="${VERSION_CODENAME:-}"
[[ -n "$codename" ]] || die "Could not determine the Debian release codename from /etc/os-release."

echo "==> Detected ${PRETTY_NAME:-$ID} ($codename, $arch)"

# --- Remove conflicting distro packages (ignored if not installed) ----------
for pkg in docker.io docker-doc docker-compose podman-docker containerd runc; do
  if dpkg -s "$pkg" &>/dev/null; then
    echo "==> Removing conflicting package: $pkg"
    sudo apt-get remove -y "$pkg"
  fi
done

# --- Add Docker's GPG key ---------------------------------------------------
sudo apt-get update
sudo apt-get install -y ca-certificates curl
sudo install -m 0755 -d /etc/apt/keyrings
# Writing the ASCII key directly avoids gpg's interactive "overwrite?" prompt on re-runs.
sudo curl -fsSL --retry 3 https://download.docker.com/linux/debian/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc
# Clean up the key location used by earlier versions of this script.
sudo rm -f /etc/apt/keyrings/docker.gpg

# --- Add the repository -----------------------------------------------------
echo "deb [arch=${arch} signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/debian ${codename} stable" |
  sudo tee /etc/apt/sources.list.d/docker.list >/dev/null
sudo apt-get update

echo "==> Docker apt repository configured. Next: ./2_install_docker_pkgs.sh"
