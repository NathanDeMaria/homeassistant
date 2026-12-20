Things I forgot on setup last time:

Before your first `docker-compose up -d`:
- Get your router to port forward 8123, 80, and 443

# Manual Things

- To be able to run Google Assistant commands from scripts (ex: I want to trigger something via IFTT through a webhook), add the [Google Assistant SDK](https://www.home-assistant.io/integrations/google_assistant_sdk)
- Learn remote commands with the tool at `/config/developer-tools/action`
    - Target: entity -> IR blaster
    - Device: pick a name
    - Command: pick a name
    - Click "Perform action", then hit the button on your remote
    - Check out the file `./config/.storage/<somewhere>_codes` to see them get added.

# Custom integrations

## Cync (OpenCync)

`config/custom_components/cync/` is [opencync-ha](https://github.com/iacsha/opencync-ha), vendored at tag `v0.8.0`. It replaces the built-in Cync integration (same `cync` domain, so the existing config entry, entity IDs and automations carry over). HA installs the `opencync` Python library itself on startup from the manifest.

Why: the built-in integration's library (pycync) can't handle Bluetooth-only bulbs behind a Wi-Fi device. It logs `Unable to resolve device ID for mesh ID: N` and drops the whole status packet ([pycync#17](https://github.com/Kinachi249/pycync/issues/17)).

- Requires Home Assistant >= 2026.11.0 (see the pinned image in `docker-compose.yaml`).
- A log warning that a custom integration overrides `cync` is expected.
- Update to a new tag:
  ```
  rm -rf config/custom_components/cync
  curl -sL https://github.com/iacsha/opencync-ha/archive/refs/tags/<TAG>.tar.gz \
    | tar -xz -C config/custom_components --strip-components=2 --wildcards '*/custom_components/cync'
  docker compose restart homeassistant
  ```
- Roll back to the built-in integration: `rm -rf config/custom_components/cync` and restart. The core integration takes over the same config entry.
