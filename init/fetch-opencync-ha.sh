#!/bin/sh
# Installs the pinned opencync-ha release (https://github.com/iacsha/opencync-ha)
# into /config/custom_components/cync. It replaces Home Assistant's built-in Cync
# integration. Runs as a one-shot container before Home Assistant starts; see the
# opencync-ha service in docker-compose.yaml.
#
# - Skips the download when the pinned version is already installed.
# - If the download fails, keeps the installed copy and exits 0 so HA still starts.
set -u
: "${OPENCYNC_HA_VERSION:?OPENCYNC_HA_VERSION must be set}"

DEST=/config/custom_components/cync
STAMP="$DEST/.opencync-ha-version"
INSTALLED=$(cat "$STAMP" 2>/dev/null || echo none)

if [ "$INSTALLED" = "$OPENCYNC_HA_VERSION" ]; then
  echo "opencync-ha $OPENCYNC_HA_VERSION already installed"
  exit 0
fi

URL="https://github.com/iacsha/opencync-ha/archive/refs/tags/v${OPENCYNC_HA_VERSION}.tar.gz"
SRC="opencync-ha-${OPENCYNC_HA_VERSION}/custom_components/cync"
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

echo "Downloading opencync-ha $OPENCYNC_HA_VERSION (installed: $INSTALLED)"
if wget -qO- "$URL" | tar -xz -C "$TMP" "$SRC" && [ -f "$TMP/$SRC/manifest.json" ]; then
  mkdir -p "$(dirname "$DEST")"
  rm -rf "$DEST"
  mv "$TMP/$SRC" "$DEST"
  echo "$OPENCYNC_HA_VERSION" > "$STAMP"
  echo "Installed opencync-ha $OPENCYNC_HA_VERSION"
else
  echo "WARNING: could not download $URL; keeping installed version: $INSTALLED" >&2
fi
exit 0
