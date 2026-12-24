#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PLUGIN_ID="afnan.ram-usage"
PLUGIN_DIR="$HOME/.config/omarchy/plugins/$PLUGIN_ID"

echo "==> Installing $PLUGIN_ID to $PLUGIN_DIR..."
mkdir -p "$HOME/.config/omarchy/plugins"
rm -rf "$PLUGIN_DIR"
cp -a "$SCRIPT_DIR/$PLUGIN_ID" "$PLUGIN_DIR"

if command -v omarchy >/dev/null 2>&1; then
  echo "==> Adding $PLUGIN_ID to the bar after omarchy.system-update..."
  omarchy bar put "$PLUGIN_ID" --after omarchy.system-update >/dev/null 2>&1 || omarchy plugin enable "$PLUGIN_ID" >/dev/null
fi

echo "✅ RAM usage bar widget installed and enabled!"
