#!/bin/bash
set -euo pipefail

MONITORS_FILE="$HOME/.config/hypr/monitors.lua"

mkdir -p "$HOME/.config/hypr"
if [ -f "$MONITORS_FILE" ]; then
  echo "==> Backing up $MONITORS_FILE..."
  cp "$MONITORS_FILE" "${MONITORS_FILE}.bak.$(date +%s)"
fi

echo "==> Setting display scaling to 1x native in $MONITORS_FILE..."
cat << 'EOF_MON' > "$MONITORS_FILE"
-- See https://wiki.hypr.land/Configuring/Basics/Monitors/
-- List current monitors and supported resolutions with: hyprctl monitors all

local omarchy_gdk_scale = 1
local omarchy_monitor_scale = 1

hl.env("GDK_SCALE", tostring(omarchy_gdk_scale))
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = omarchy_monitor_scale })
EOF_MON

if command -v hyprctl >/dev/null 2>&1; then
  echo "==> Reloading Hyprland..."
  hyprctl reload >/dev/null 2>&1 || true
fi

echo "✅ Display scale set to 1x native scale successfully!"
