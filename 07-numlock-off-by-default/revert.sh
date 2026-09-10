#!/bin/bash
set -euo pipefail

INPUT_FILE="$HOME/.config/hypr/input.lua"

if [ -f "$INPUT_FILE" ]; then
  echo "==> Backing up $INPUT_FILE..."
  cp "$INPUT_FILE" "${INPUT_FILE}.bak.$(date +%s)"
  echo "==> Reverting to Omarchy default (numlock_by_default = true)..."
  if grep -q "numlock_by_default" "$INPUT_FILE"; then
    sed -i 's/numlock_by_default = false/numlock_by_default = true/g' "$INPUT_FILE"
  else
    cat << 'SNIPPET' >> "$INPUT_FILE"

hl.config({
  input = {
    numlock_by_default = true,
  },
})
SNIPPET
  fi
fi

if command -v hyprctl >/dev/null 2>&1; then
  echo "==> Reloading Hyprland configuration..."
  hyprctl reload >/dev/null 2>&1 || true
fi

echo "✅ Reverted: Num Lock will now turn ON by default on boot."
