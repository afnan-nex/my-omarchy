#!/bin/bash
set -euo pipefail

echo "==> Stopping and removing Touchpad EdgeMotion service..."
sudo systemctl disable --now touchpad-edgemotion.service 2>/dev/null || true
sudo rm -f /etc/systemd/system/touchpad-edgemotion.service /usr/local/bin/touchpad-edgemotion
sudo systemctl daemon-reload

echo "✅ Touchpad EdgeMotion service removed."
