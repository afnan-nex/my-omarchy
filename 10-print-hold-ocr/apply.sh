#!/bin/bash
set -euo pipefail

BINDINGS_FILE="$HOME/.config/hypr/bindings.lua"
BEGIN_MARKER="-- BEGIN my-omarchy 10-print-hold-ocr"
END_MARKER="-- END my-omarchy 10-print-hold-ocr"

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

-- BEGIN my-omarchy 10-print-hold-ocr
-- Short press PRINT -> Screenshot (was: Screenshot); hold PRINT for 1s -> OCR
hl.unbind("PRINT")
do
  local hold_gen = 0
  local ocr_triggered = false

  o.bind_hold(
    "PRINT",
    "Screenshot (hold 1s for OCR)",
    function()
      hold_gen = hold_gen + 1
      local gen = hold_gen
      ocr_triggered = false
      hl.timer(function()
        if gen == hold_gen then
          ocr_triggered = true
          hl.exec_cmd("omarchy-capture-text")
        end
      end, { timeout = 1000, type = "oneshot" })
    end,
    nil,
    function()
      hold_gen = hold_gen + 1
      if not ocr_triggered then
        hl.exec_cmd("omarchy-capture-screenshot")
      end
    end
  )
end
-- END my-omarchy 10-print-hold-ocr
SNIPPET

if command -v hyprctl >/dev/null 2>&1; then
  echo "==> Reloading Hyprland configuration..."
  hyprctl reload >/dev/null 2>&1 || true
fi

echo "✅ Print Screen configured: tap for Screenshot, hold 1s for OCR!"
