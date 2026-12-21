Things I forgot on setup last time:

Before your first `docker-compose up -d`:
- Get your router to port forward 8123, 80, and 443

# Manual Things

- Reverse proxy settings (needed for Caddy, so remote access and the phone app work). HA moved these from `configuration.yaml` to the UI. Under Settings > System > Network > HTTP server:
    - Enable "Use X-Forwarded-For".
    - Trusted proxies: your LAN subnet (e.g. `192.168.0.0/24`) and the `ha_net` docker bridge subnet (`docker network inspect homeassistant_ha_net --format '{{(index .IPAM.Config 0).Subnet}}'`).
- To be able to run Google Assistant commands from scripts (ex: I want to trigger something via IFTT through a webhook), add the [Google Assistant SDK](https://www.home-assistant.io/integrations/google_assistant_sdk)
- Learn remote commands with the tool at `/config/developer-tools/action`
    - Target: entity -> IR blaster
    - Device: pick a name
    - Command: pick a name
    - Click "Perform action", then hit the button on your remote
    - Check out the file `./config/.storage/<somewhere>_codes` to see them get added.

# Custom integrations

## Cync (OpenCync)

Cync runs on [opencync-ha](https://github.com/iacsha/opencync-ha) instead of the built-in integration. It uses the same `cync` domain, so the existing config entry, entity IDs and automations carry over. Nothing from it is committed here:

- The `opencync-ha` service in `docker-compose.yaml` runs `init/fetch-opencync-ha.sh` before Home Assistant starts. That script downloads the release pinned by `OPENCYNC_HA_VERSION` into `config/custom_components/cync/` (gitignored). It skips the download if that version is already installed, and keeps the installed copy if the download fails.
- Home Assistant then pip-installs the `opencync` library itself, from the integration's manifest.

Why: the built-in integration's library (pycync) can't handle Bluetooth-only bulbs behind a Wi-Fi device. It logs `Unable to resolve device ID for mesh ID: N` and drops the whole status packet ([pycync#17](https://github.com/Kinachi249/pycync/issues/17)).

- Requires Home Assistant >= 2026.11.0 (see the pinned image in `docker-compose.yaml`).
- A log warning that a custom integration overrides `cync` is expected.
- Upgrade: bump `OPENCYNC_HA_VERSION` (release tag without the `v`), then
  ```
  docker compose run --rm opencync-ha && docker compose restart homeassistant
  ```
- Roll back to the built-in integration: remove the `opencync-ha` service and the `depends_on` that points at it, `sudo rm -rf config/custom_components/cync`, and restart. The core integration takes over the same config entry.
