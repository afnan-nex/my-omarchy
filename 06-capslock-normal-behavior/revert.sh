#!/bin/bash
set -euo pipefail

INPUT_FILE="$HOME/.config/hypr/input.lua"

if [ -f "$INPUT_FILE" ]; then
  echo "==> Backing up $INPUT_FILE..."
  cp "$INPUT_FILE" "${INPUT_FILE}.bak.$(date +%s)"
  echo "==> Reverting to Omarchy default CapsLock behavior (Compose key / dual Shift)..."
  if grep -q 'kb_options = ""' "$INPUT_FILE"; then
    sed -i 's/kb_options = ""/kb_options = "compose:caps,shift:both_capslock_cancel"/g' "$INPUT_FILE"
  else
    cat << 'SNIPPET' >> "$INPUT_FILE"

hl.config({
  input = {
    kb_options = "compose:caps,shift:both_capslock_cancel",
  },
})
SNIPPET
  fi
fi

if command -v hyprctl >/dev/null 2>&1; then
  echo "==> Reloading Hyprland configuration..."
  hyprctl reload >/dev/null 2>&1 || true
fi

echo "✅ Caps Lock reverted to Omarchy default (dual Shift to toggle)."
