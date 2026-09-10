#!/bin/bash
set -euo pipefail

BIN_TARGET="$HOME/.local/bin/omarchy-fullscreen-toggle"
BINDINGS_FILE="$HOME/.config/hypr/bindings.lua"

echo "==> Removing $BIN_TARGET..."
rm -f "$BIN_TARGET"

if [ -f "$BINDINGS_FILE" ]; then
  echo "==> Backing up $BINDINGS_FILE..."
  cp "$BINDINGS_FILE" "${BINDINGS_FILE}.bak.$(date +%s)"
  echo "==> Removing custom binding from $BINDINGS_FILE..."
  # Remove lines related to omarchy-fullscreen-toggle
  sed -i '/omarchy-fullscreen-toggle/d' "$BINDINGS_FILE"
  sed -i '/Rebind SUPER+F so fullscreen/d' "$BINDINGS_FILE"
fi

if command -v hyprctl >/dev/null 2>&1; then
  echo "==> Reloading Hyprland configuration..."
  hyprctl reload >/dev/null 2>&1 || true
fi

echo "✅ Chrome fullscreen fix reverted."
