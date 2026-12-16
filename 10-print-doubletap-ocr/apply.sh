#!/bin/bash
set -euo pipefail

BINDINGS_FILE="$HOME/.config/hypr/bindings.lua"
BEGIN_MARKER="-- BEGIN my-omarchy 10-print-doubletap-ocr"
END_MARKER="-- END my-omarchy 10-print-doubletap-ocr"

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

-- BEGIN my-omarchy 10-print-doubletap-ocr
-- Single-tap PRINT -> Screenshot (after 300ms); double-tap PRINT -> OCR
hl.unbind("PRINT")
do
  local tap_gen = 0
  local pending = false

  o.bind("PRINT", "Screenshot (double-tap for OCR)", function()
    tap_gen = tap_gen + 1
    local gen = tap_gen
    if pending then
      pending = false
      hl.exec_cmd("omarchy-capture-text")
    else
      pending = true
      hl.timer(function()
        if gen == tap_gen and pending then
          pending = false
          hl.exec_cmd("omarchy-capture-screenshot")
        end
      end, { timeout = 300, type = "oneshot" })
    end
  end)
end
-- END my-omarchy 10-print-doubletap-ocr
SNIPPET

if command -v hyprctl >/dev/null 2>&1; then
  echo "==> Reloading Hyprland configuration..."
  hyprctl reload >/dev/null 2>&1 || true
fi

echo "✅ Print Screen configured: single-tap for Screenshot, double-tap for OCR!"
