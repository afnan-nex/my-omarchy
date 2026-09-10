#!/bin/bash
set -euo pipefail

MONITORS_FILE="$HOME/.config/hypr/monitors.lua"

if [ -f "$MONITORS_FILE" ]; then
  echo "==> Backing up $MONITORS_FILE..."
  cp "$MONITORS_FILE" "${MONITORS_FILE}.bak.$(date +%s)"
fi

echo "==> Reverting display scaling to Omarchy defaults (GDK 2x / auto)..."
cat << 'EOF_DEF' > "$MONITORS_FILE"
-- See https://wiki.hypr.land/Configuring/Basics/Monitors/
-- List current monitors and supported resolutions with: hyprctl monitors all

local omarchy_gdk_scale = 2
local omarchy_monitor_scale = "auto"

hl.env("GDK_SCALE", tostring(omarchy_gdk_scale))
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = omarchy_monitor_scale })
EOF_DEF

if command -v hyprctl >/dev/null 2>&1; then
  echo "==> Reloading Hyprland..."
  hyprctl reload >/dev/null 2>&1 || true
fi

echo "✅ Display scaling reverted to Omarchy defaults."
