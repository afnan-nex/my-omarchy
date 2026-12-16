#!/bin/bash
set -euo pipefail

BINDINGS_FILE="$HOME/.config/hypr/bindings.lua"
BEGIN_MARKER="-- BEGIN my-omarchy 10-swap-ocr-colorpicker"
END_MARKER="-- END my-omarchy 10-swap-ocr-colorpicker"

if [ -f "$BINDINGS_FILE" ] && grep -qF -- "$BEGIN_MARKER" "$BINDINGS_FILE"; then
  echo "==> Backing up $BINDINGS_FILE..."
  cp "$BINDINGS_FILE" "${BINDINGS_FILE}.bak.$(date +%s)"
  echo "==> Removing OCR/Color picker swap from $BINDINGS_FILE..."
  sed -i "/^${BEGIN_MARKER}$/,/^${END_MARKER}$/d" "$BINDINGS_FILE"
fi

if command -v hyprctl >/dev/null 2>&1; then
  echo "==> Reloading Hyprland configuration..."
  hyprctl reload >/dev/null 2>&1 || true
fi

echo "✅ Reverted SUPER+PRINT (Color picker) and SUPER+CTRL+PRINT (OCR) to Omarchy defaults."
