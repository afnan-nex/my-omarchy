#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TMP_BIN="$(mktemp)"
trap 'rm -f "$TMP_BIN"' EXIT

echo "==> Compiling touchpad-edgemotion..."
gcc -O2 -Wall -Wextra -Werror "$SCRIPT_DIR/touchpad-edgemotion.c" -o "$TMP_BIN"

echo "==> Installing binary and systemd service (may prompt for password)..."
sudo install -Dm755 "$TMP_BIN" /usr/local/bin/touchpad-edgemotion
sudo install -Dm644 "$SCRIPT_DIR/touchpad-edgemotion.service" /etc/systemd/system/touchpad-edgemotion.service
sudo systemctl daemon-reload
sudo systemctl enable --now touchpad-edgemotion.service

echo "✅ Touchpad EdgeMotion service installed and running!"
