#!/bin/bash
set -euo pipefail

PLUGIN_ID="afnan.hotspot"
PLUGIN_DIR="$HOME/.config/omarchy/plugins/$PLUGIN_ID"

if [ -x "$PLUGIN_DIR/hotspot-ctl" ]; then
  "$PLUGIN_DIR/hotspot-ctl" stop >/dev/null 2>&1 || true
fi

if command -v omarchy >/dev/null 2>&1; then
  echo "==> Disabling $PLUGIN_ID..."
  omarchy plugin disable "$PLUGIN_ID" >/dev/null 2>&1 || true
fi

if [ -d "$PLUGIN_DIR" ]; then
  echo "==> Removing $PLUGIN_DIR..."
  rm -rf "$PLUGIN_DIR"
fi

if command -v omarchy >/dev/null 2>&1; then
  omarchy restart shell >/dev/null 2>&1 || true
fi

echo "✅ Mobile Hotspot bar widget removed."
