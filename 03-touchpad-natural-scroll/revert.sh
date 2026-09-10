#!/bin/bash
set -euo pipefail

INPUT_FILE="$HOME/.config/hypr/input.lua"

if [ -f "$INPUT_FILE" ]; then
  echo "==> Backing up $INPUT_FILE..."
  cp "$INPUT_FILE" "${INPUT_FILE}.bak.$(date +%s)"
  echo "==> Setting natural_scroll = false..."
  sed -i 's/natural_scroll = true/natural_scroll = false/g' "$INPUT_FILE"
fi

if command -v hyprctl >/dev/null 2>&1; then
  echo "==> Reloading Hyprland..."
  hyprctl reload >/dev/null 2>&1 || true
fi

echo "✅ Touchpad natural scroll reverted to standard scrolling."
