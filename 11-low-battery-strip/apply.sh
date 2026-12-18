#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PLUGIN_ID="afnan.low-battery-strip"
PLUGIN_DIR="$HOME/.config/omarchy/plugins/$PLUGIN_ID"

echo "==> Installing $PLUGIN_ID to $PLUGIN_DIR..."
mkdir -p "$HOME/.config/omarchy/plugins"
rm -rf "$PLUGIN_DIR"
cp -a "$SCRIPT_DIR/$PLUGIN_ID" "$PLUGIN_DIR"

if command -v omarchy >/dev/null 2>&1; then
  echo "==> Enabling $PLUGIN_ID..."
  omarchy plugin enable "$PLUGIN_ID" >/dev/null
fi

echo "✅ Low battery red strip plugin installed and enabled!"
