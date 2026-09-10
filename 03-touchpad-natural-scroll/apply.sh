#!/bin/bash
set -euo pipefail

INPUT_FILE="$HOME/.config/hypr/input.lua"

mkdir -p "$HOME/.config/hypr"
if [ ! -f "$INPUT_FILE" ]; then
  if [ -f "/usr/share/omarchy/config/hypr/input.lua" ]; then
    cp "/usr/share/omarchy/config/hypr/input.lua" "$INPUT_FILE"
  else
    touch "$INPUT_FILE"
  fi
fi

if grep -q "natural_scroll" "$INPUT_FILE"; then
  echo "==> Updating natural_scroll in $INPUT_FILE..."
  cp "$INPUT_FILE" "${INPUT_FILE}.bak.$(date +%s)"
  sed -i 's/natural_scroll = false/natural_scroll = true/g' "$INPUT_FILE"
else
  echo "==> Backing up $INPUT_FILE..."
  cp "$INPUT_FILE" "${INPUT_FILE}.bak.$(date +%s)"
  echo "==> Insering touchpad natural scroll override..."
  cat << 'SNIPPET' >> "$INPUT_FILE"

hl.config({
  input = {
    sensitivity = 1.0,
    touchpad = {
      natural_scroll = true,
    },
  },
})
SNIPPET
fi

if command -v hyprctl >/dev/null 2>&1; then
  echo "==> Reloading Hyprland..."
  hyprctl reload >/dev/null 2>&1 || true
fi

echo "✅ Touchpad natural scroll enabled successfully!"
