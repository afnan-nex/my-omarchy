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

echo "==> Backing up $INPUT_FILE..."
cp "$INPUT_FILE" "${INPUT_FILE}.bak.$(date +%s)"

if grep -q "numlock_by_default" "$INPUT_FILE"; then
  echo "==> Setting numlock_by_default = false in $INPUT_FILE..."
  sed -i 's/numlock_by_default = true/numlock_by_default = false/g' "$INPUT_FILE"
else
  echo "==> Appending numlock_by_default = false override to $INPUT_FILE..."
  cat << 'SNIPPET' >> "$INPUT_FILE"

hl.config({
  input = {
    -- Turn off Num Lock by default on boot
    numlock_by_default = false,
  },
})
SNIPPET
fi

if command -v hyprctl >/dev/null 2>&1; then
  echo "==> Reloading Hyprland configuration..."
  hyprctl reload >/dev/null 2>&1 || true
fi

echo "✅ Num Lock set to OFF by default on boot!"
