#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PLUGIN_ID="afnan.hotspot"
PLUGIN_DIR="$HOME/.config/omarchy/plugins/$PLUGIN_ID"

echo "==> Installing dependencies (hostapd, dnsmasq, qrencode)..."
if command -v pacman >/dev/null 2>&1; then
  sudo pacman -S --noconfirm --needed hostapd dnsmasq qrencode >/dev/null
fi

echo "==> Installing $PLUGIN_ID to $PLUGIN_DIR..."
mkdir -p "$HOME/.config/omarchy/plugins"
rm -rf "$PLUGIN_DIR"
cp -a "$SCRIPT_DIR/$PLUGIN_ID" "$PLUGIN_DIR"
chmod +x "$PLUGIN_DIR/hotspot-ctl" "$PLUGIN_DIR/hotspot-ap"

if command -v omarchy >/dev/null 2>&1; then
  echo "==> Adding $PLUGIN_ID to the bar before omarchy.bluetooth..."
  omarchy bar put "$PLUGIN_ID" --before omarchy.bluetooth >/dev/null 2>&1 || omarchy plugin enable "$PLUGIN_ID" >/dev/null
  omarchy restart shell >/dev/null 2>&1 || true
fi

echo "✅ Mobile Hotspot bar widget installed and enabled!"
