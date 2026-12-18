#!/bin/bash
set -euo pipefail

PLUGIN_ID="afnan.low-battery-strip"
PLUGIN_DIR="$HOME/.config/omarchy/plugins/$PLUGIN_ID"

if command -v omarchy >/dev/null 2>&1; then
  echo "==> Disabling $PLUGIN_ID..."
  omarchy plugin disable "$PLUGIN_ID" >/dev/null 2>&1 || true
fi

if [ -d "$PLUGIN_DIR" ]; then
  echo "==> Removing $PLUGIN_DIR..."
  rm -rf "$PLUGIN_DIR"
fi

echo "✅ Low battery red strip plugin removed."
