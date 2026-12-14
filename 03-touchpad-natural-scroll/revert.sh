#!/bin/bash
set -euo pipefail

INPUT_FILE="$HOME/.config/hypr/input.lua"
BEGIN_MARKER="-- BEGIN my-omarchy 03-touchpad-gestures"
END_MARKER="-- END my-omarchy 03-touchpad-gestures"

if [ -f "$INPUT_FILE" ]; then
  echo "==> Backing up $INPUT_FILE..."
  cp "$INPUT_FILE" "${INPUT_FILE}.bak.$(date +%s)"
  echo "==> Setting natural_scroll = false..."
  sed -i 's/natural_scroll = true/natural_scroll = false/g' "$INPUT_FILE"
  if grep -qF -- "$BEGIN_MARKER" "$INPUT_FILE"; then
    echo "==> Removing custom 3 & 4 finger gestures from $INPUT_FILE..."
    sed -i "/^${BEGIN_MARKER}$/,/^${END_MARKER}$/d" "$INPUT_FILE"
  fi
fi

if command -v hyprctl >/dev/null 2>&1; then
  echo "==> Reloading Hyprland..."
  hyprctl reload >/dev/null 2>&1 || true
fi

echo "✅ Touchpad natural scroll and custom gestures reverted."
