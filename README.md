# Home Assistant Supervised on Synology NAS

Run a full [Home Assistant Supervised](https://github.com/home-assistant/supervised-installer) installation inside Docker on your Synology NAS. This gives you the complete Home Assistant experience including Add-ons, automatic updates, and backups.

|             | HAOS | Supervised | Container | Core |
|:-----------:|:----:|:----------:|:---------:|:----:|
| Automations |  Y   |     Y      |     Y     |  Y   |
| Dashboards  |  Y   |     Y      |     Y     |  Y   |
| Integrations|  Y   |     Y      |     Y     |  Y   |
| Add-ons     |  Y   |     Y      |     N     |  N   |
| Updates     |  Y   |     Y      |     N     |  N   |
| Backups     |  Y   |     Y      |     Y     |  Y   |

### Prerequisites

- Synology NAS with Docker support (DSM 7+)
- SSH access to your NAS
- `docker` and `docker compose` available

### Quick Start (Docker Compose)

```bash
# Clone this repo or copy the files to your NAS
cd /volume1/docker/hass-super
mkdir -p data

# Set your timezone (optional, defaults to UTC)
export TZ=America/New_York

# Build and start
docker compose up -d
```

The `data/` directory stores all Home Assistant configuration, add-ons, and backups. The `docker_lib` named volume stores the inner Docker engine's images and containers (uses significant space; do not bind-mount this to a local directory due to storage driver requirements).

### Manual Docker Run

```bash
docker volume create hass_super_docker

docker run -d \
  --name hass-super \
  -v /volume1/docker/hass-super/data:/var/lib/homeassistant:shared \
  -v /run/dbus:/run/dbus:ro \
  -v hass_super_docker:/var/lib/docker \
  -e DEFAULT_TZ=America/New_York \
  --device /dev/net/tun \
  --restart unless-stopped \
  --network host \
  --hostname hassio \
  --privileged \
  hass-super
```

### First Boot

The first start takes several minutes while it installs Docker CE, OS-Agent, and pulls the Home Assistant Supervisor and Core images. Be patient.

- Supervisor status: `http://<NAS_IP>:4357`
- Home Assistant UI: `http://<NAS_IP>:8123`

### Environment Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `DEFAULT_TZ` | `Etc/UTC` | Container timezone |
| `DEFAULT_LANG` | (system) | Locale (e.g. `en_US.UTF-8`) |
| `MACHINE` | (auto-detected) | HA machine type override |
| `APT_LINE` | `keep` | Custom Debian APT mirror URL |
| `APT_HTTP_PROXY` | (none) | APT HTTP proxy |
| `DOCKER_STORAGE_DRIVER` | (default) | Docker storage driver |

### Troubleshooting

If you see "no host internet connection", try disabling IPv6 in HA's [network settings](https://my.home-assistant.io/redirect/network/).

If Home Assistant is not reachable after 10+ minutes, check the logs:

```bash
docker exec -it hass-super tail -f /tmp/hassio.log -n 500
docker exec -it hass-super journalctl -f -u docker -n 100
docker exec -it hass-super journalctl -f -u hassio-supervisor -n 200
docker exec -it hass-super docker logs -f hassio_supervisor
docker exec -it hass-super ha core info
```

### License

Apache License 2.0
