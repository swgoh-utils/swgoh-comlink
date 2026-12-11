## Installation Instructions for Raspberry Pi OS 64-bit

This folder contains an example `docker-compose.yml` file along with shell scripts for first time setup of the docker
package repository, docker installation, and environment configuration for hosting both the `swgoh-comlink` and
`swgoh-stats` containers. Some adjustments may be required for individual environment specifics, but these should
provide a solid foundation to use as templates.

### Requirements

- Raspberry Pi 3, 4, or 5
- **Raspberry Pi OS (64-bit)**, Bookworm or newer. The 32-bit OS is not supported. Check with `dpkg --print-architecture`,
  which must print `arm64`.
- Internet access to `download.docker.com` and `ghcr.io`
- A normal user account with `sudo` rights. Run the scripts as that user, **not** with `sudo`.

### Basic Usage

After cloning this repository or downloading this folder's contents, run everything **from this folder**:

```bash
cd installation/raspberry_pi
chmod +x *.sh

./1_setup_docker_apt_repo.sh
./2_install_docker_pkgs.sh
./3_setup_docker_env.sh
```

**Log out and back in (or reboot)** after step 3. This applies the `docker` group to your user so you can run `docker`
without `sudo`.

Then set your app name and start the containers:

```bash
cd installation/raspberry_pi
nano .env                 # set APP_NAME (step 3 created this file from .env.example)
docker compose up -d
```

`-d` runs the containers in the background, so they keep running after you close your terminal or SSH session. Docker
starts them again after a reboot.

#### Choosing `APP_NAME`

Comlink creates anonymous guest accounts from your `APP_NAME`, your public IP, and the port. Pick a short, unique name
(for example `myguild-comlink`) **once** and don't change it, or comlink will create new guest accounts.

### Verify

```bash
docker compose ps                     # both containers should show "(healthy)" or "Up"
docker compose logs -f                # watch the logs, Ctrl-C to stop watching
curl -s -X POST http://localhost:3200/metadata -H 'Content-Type: application/json' -d '{}' | head -c 300
```

The `curl` command should print the start of a JSON document. `swgoh-stats` listens on port `3223`.

If you enabled `ACCESS_KEY`/`SECRET_KEY`, unsigned requests like the `curl` above are rejected. That is expected.

### Configuration (`.env`)

| Variable       | Default   | Purpose                                                                  |
|----------------|-----------|--------------------------------------------------------------------------|
| `APP_NAME`     | *(none)*  | **Required.** See above.                                                 |
| `COMLINK_PORT` | `3200`    | Host port for comlink.                                                   |
| `STATS_PORT`   | `3223`    | Host port for swgoh-stats.                                               |
| `BIND_ADDRESS` | `0.0.0.0` | `127.0.0.1` allows only this Pi to connect. `0.0.0.0` allows your whole network. |
| `ACCESS_KEY` / `SECRET_KEY` | *(unset)* | Optional HMAC auth. Also uncomment the matching lines in `docker-compose.yml`. |

Don't forward these ports on your router unless you have enabled HMAC auth.

### Updating

```bash
docker compose pull
docker compose up -d
docker image prune -f      # remove old images to free SD card space
```

The compose file uses the `latest` tags. To control when upgrades happen, pin a specific release tag instead.

### Stat-calc data

`swgoh-stats` stores its data in a Docker-managed named volume, `statCalcData`. Docker creates it on first start and
makes sure the container can write to it. You don't need to manage these files. Docker names the volume after the
project folder, for example `raspberry_pi_statCalcData`; `docker volume ls` shows it.

To reset the stat data, stop the containers and remove the volume. `swgoh-stats` recreates the data on its next start:

```bash
docker compose down
docker volume rm raspberry_pi_statCalcData   # use the name shown by `docker volume ls`
docker compose up -d
```

**Upgrading from an older version of these instructions?** Earlier versions stored this data in
`/opt/docker/statCalcData` on the Pi. It isn't used anymore. After `docker compose up -d` is running with the new
compose file, you can delete that folder with `sudo rm -r /opt/docker/statCalcData`.

### Troubleshooting

| Symptom | Fix |
|---|---|
| `permission denied while trying to connect to the Docker daemon socket` | You haven't logged out and back in since step 3. Do that, or reboot. |
| `required variable APP_NAME is missing a value` | Set `APP_NAME` in `.env` in this folder. |
| `no configuration file provided: not found` | Run `docker compose` from this folder, where `docker-compose.yml` is. |
| `exec format error` or `no matching manifest for linux/arm/v7` | You are on 32-bit Raspberry Pi OS. Re-image with the 64-bit version. |
| `port is already allocated` | Change `COMLINK_PORT` or `STATS_PORT` in `.env`. |
| `swgoh-stats` won't start / waits forever | It waits for comlink to be healthy. Check `docker compose logs swgoh-comlink`. |
| A script prints `Run this script as your normal user` | Run it without `sudo`. The script uses `sudo` itself where needed. |
