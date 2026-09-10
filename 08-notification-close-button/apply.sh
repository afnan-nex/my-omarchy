#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
USER_NAME="${USER:-$(id -un)}"
PLUGIN_ID="${USER_NAME}.notifications"
PLUGIN_DIR="$HOME/.config/omarchy/plugins/$PLUGIN_ID"

echo "==> Ensuring user notification plugin exists ($PLUGIN_ID)..."
if [ ! -d "$PLUGIN_DIR" ]; then
  echo "==> Cloning omarchy.notifications into $PLUGIN_DIR..."
  omarchy plugin clone omarchy.notifications >/dev/null 2>&1 || true
fi

echo "==> Installing updated NotificationCard.qml with Close Button..."
mkdir -p "$PLUGIN_DIR/components"
cp "$SCRIPT_DIR/components/NotificationCard.qml" "$PLUGIN_DIR/components/NotificationCard.qml"

echo "==> Enabling $PLUGIN_ID..."
omarchy plugin enable "$PLUGIN_ID" >/dev/null 2>&1 || true

echo "==> Restarting Omarchy shell..."
omarchy restart shell >/dev/null 2>&1 || true

echo "✅ Notification close button installed and shell restarted!"
if command -v notify-send >/dev/null 2>&1; then
  notify-send -a "Omarchy" "Notification Close Button" "Click the ✕ button to dismiss this notification!"
fi
