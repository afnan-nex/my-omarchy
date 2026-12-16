#!/bin/bash
set -euo pipefail

BINDINGS_FILE="$HOME/.config/hypr/bindings.lua"
BEGIN_MARKER="-- BEGIN my-omarchy 10-swap-ocr-colorpicker"
END_MARKER="-- END my-omarchy 10-swap-ocr-colorpicker"

mkdir -p "$HOME/.config/hypr"
if [ ! -f "$BINDINGS_FILE" ]; then
  if [ -f "/usr/share/omarchy/config/hypr/bindings.lua" ]; then
    cp "/usr/share/omarchy/config/hypr/bindings.lua" "$BINDINGS_FILE"
  else
    touch "$BINDINGS_FILE"
  fi
fi

echo "==> Backing up $BINDINGS_FILE..."
cp "$BINDINGS_FILE" "${BINDINGS_FILE}.bak.$(date +%s)"

if grep -qF -- "$BEGIN_MARKER" "$BINDINGS_FILE"; then
  sed -i "/^${BEGIN_MARKER}$/,/^${END_MARKER}$/d" "$BINDINGS_FILE"
fi

cat << 'SNIPPET' >> "$BINDINGS_FILE"

-- BEGIN my-omarchy 10-swap-ocr-colorpicker
-- Swap SUPER+PRINT (was: Color picker) and SUPER+CTRL+PRINT (was: Extract text (OCR) from screenshot)
o.rebind("SUPER + PRINT", "Extract text (OCR) from screenshot", "omarchy-capture-text")
o.rebind("SUPER + CTRL + PRINT", "Color picker", "pkill hyprpicker || hyprpicker -a")
-- END my-omarchy 10-swap-ocr-colorpicker
SNIPPET

if command -v hyprctl >/dev/null 2>&1; then
  echo "==> Reloading Hyprland configuration..."
  hyprctl reload >/dev/null 2>&1 || true
fi

echo "✅ Swapped SUPER+PRINT (OCR) and SUPER+CTRL+PRINT (Color picker)!"
