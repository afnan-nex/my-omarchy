#!/bin/bash
set -euo pipefail

CONFIG_DIR="$HOME/.config"

echo "==> Reverting Chrome/Chromium flags to defaults..."
cat << 'DEFAULT_FLAGS' > "$CONFIG_DIR/chrome-flags.conf"
--ozone-platform=wayland
--ozone-platform-hint=wayland
--password-store=gnome-libsecret
--enable-features=TouchpadOverscrollHistoryNavigation
--load-extension=/usr/share/omarchy/default/chromium/extensions/copy-url,/usr/share/omarchy/default/chromium/extensions/yt-dlp,/usr/share/omarchy/default/chromium/extensions/whatsapp-slim
DEFAULT_FLAGS

cp "$CONFIG_DIR/chrome-flags.conf" "$CONFIG_DIR/chromium-flags.conf"

echo "✅ Chrome/Chromium flags restored to Omarchy defaults."
