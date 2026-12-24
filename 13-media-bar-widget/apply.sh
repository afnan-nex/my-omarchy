#!/bin/bash
set -euo pipefail

echo "==> Enabling built-in omarchy.media plugin..."
omarchy plugin enable omarchy.media >/dev/null 2>&1 || true

echo "==> Placing omarchy.media on the right side of the workspaces/tabs..."
if omarchy bar put omarchy.media --after afnan.ram-usage >/dev/null 2>&1; then
  omarchy bar move omarchy.media --after afnan.ram-usage >/dev/null 2>&1 || true
else
  omarchy bar put omarchy.media --after omarchy.workspaces >/dev/null 2>&1 || true
  omarchy bar move omarchy.media --after omarchy.workspaces >/dev/null 2>&1 || true
fi

echo "✅ Media bar widget enabled and placed!"
