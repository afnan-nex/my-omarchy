#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="$HOME/.config"

echo "==> Backing up existing browser flags..."
for f in chrome-flags.conf chromium-flags.conf; do
  if [ -f "$CONFIG_DIR/$f" ]; then
    cp "$CONFIG_DIR/$f" "$CONFIG_DIR/${f}.bak.$(date +%s)"
  fi
done

echo "==> Deploying optimized GPU flags to $CONFIG_DIR/chrome-flags.conf and chromium-flags.conf..."
cp "$SCRIPT_DIR/chrome-flags.conf" "$CONFIG_DIR/chrome-flags.conf"
cp "$SCRIPT_DIR/chrome-flags.conf" "$CONFIG_DIR/chromium-flags.conf"

echo "==> Setting up symlinks for Google Chrome stable/beta..."
ln -sfn "$CONFIG_DIR/chrome-flags.conf" "$CONFIG_DIR/google-chrome-flags.conf"
ln -sfn "$CONFIG_DIR/chrome-flags.conf" "$CONFIG_DIR/google-chrome-stable-flags.conf"

echo "✅ Chrome/Chromium GPU flags installed successfully!"
echo "👉 Restart Chrome and navigate to 'chrome://gpu' to verify Hardware Acceleration & VA-API video decode."
