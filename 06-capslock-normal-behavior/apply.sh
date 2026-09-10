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

if grep -q "kb_options" "$INPUT_FILE"; then
  echo "==> Updating existing kb_options in $INPUT_FILE..."
  sed -i 's/kb_options = "[^"]*"/kb_options = ""/g' "$INPUT_FILE"
else
  echo "==> Insering Windows-style Caps Lock override into $INPUT_FILE..."
  cat << 'SNIPPET' >> "$INPUT_FILE"

hl.config({
  input = {
    -- Restore normal Caps Lock behavior (disables Omarchy compose:caps and shift:both_capslock_cancel)
    kb_options = "",
  },
})
SNIPPET
fi

if command -v hyprctl >/dev/null 2>&1; then
  echo "==> Reloading Hyprland configuration..."
  hyprctl reload >/dev/null 2>&1 || true
fi

echo "✅ Caps Lock restored to standard Windows-style behavior (single key press)!"
