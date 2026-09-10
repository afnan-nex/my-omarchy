#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BIN_TARGET="$HOME/.local/bin/omarchy-fullscreen-toggle"
BINDINGS_FILE="$HOME/.config/hypr/bindings.lua"

echo "==> Installing omarchy-fullscreen-toggle to $HOME/.local/bin/..."
mkdir -p "$HOME/.local/bin"
cp "$SCRIPT_DIR/omarchy-fullscreen-toggle" "$BIN_TARGET"
chmod +x "$BIN_TARGET"

mkdir -p "$HOME/.config/hypr"
if [ ! -f "$BINDINGS_FILE" ]; then
  if [ -f "/usr/share/omarchy/config/hypr/bindings.lua" ]; then
    cp "/usr/share/omarchy/config/hypr/bindings.lua" "$BINDINGS_FILE"
  else
    touch "$BINDINGS_FILE"
  fi
fi

if grep -q "omarchy-fullscreen-toggle" "$BINDINGS_FILE"; then
  echo "==> Keybinding already present in $BINDINGS_FILE. Skipping append."
else
  echo "==> Backing up $BINDINGS_FILE..."
  cp "$BINDINGS_FILE" "${BINDINGS_FILE}.bak.$(date +%s)"
  echo "==> Appending custom binding to $BINDINGS_FILE..."
  cat << 'SNIPPET' >> "$BINDINGS_FILE"

-- Rebind SUPER+F so fullscreen fills the screen without hiding Chrome tab/search bar
hl.unbind("SUPER + F")
o.bind("SUPER + F", "Full screen", "omarchy-fullscreen-toggle")
SNIPPET
fi

if command -v hyprctl >/dev/null 2>&1; then
  echo "==> Reloading Hyprland configuration..."
  hyprctl reload >/dev/null 2>&1 || true
fi

echo "✅ Chrome fullscreen fix applied successfully! Press Super+F to test."
