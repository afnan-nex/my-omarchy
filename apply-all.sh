#!/bin/bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "========================================================"
echo "           My-Omarchy Customizations Installer          "
echo "========================================================"
echo "This script will apply the 9 curated Omarchy modifications:"
echo " 1. Chrome Fullscreen Tab Bar Fix (Super+F keeps tabs)"
echo " 2. Chrome/Chromium GPU Acceleration & VA-API Video Decode"
echo " 3. Touchpad Natural Scrolling, Sensitivity & 3/4-Finger Gestures"
echo " 4. Native 1x Display Scaling"
echo " 5. Kernel Boot Parameters (i8042 Keyboard/Touchpad Fix)"
echo " 6. Standard Windows-Style Caps Lock (Single-Key Toggle)"
echo " 7. Num Lock OFF by Default on Boot"
echo " 8. Notification Close Button (Dismiss on Click)"
echo " 9. Elegant Dark Cursor Theme"
echo "========================================================"
echo ""

echo "[1/9] Applying Chrome Fullscreen Fix..."
bash "$REPO_DIR/01-chrome-fullscreen-fix/apply.sh"
echo ""

echo "[2/9] Applying Chrome GPU Flags..."
bash "$REPO_DIR/02-chrome-gpu-acceleration/apply.sh"
echo ""

echo "[3/9] Applying Touchpad Natural Scroll & Gestures..."
bash "$REPO_DIR/03-touchpad-settings/apply.sh"
echo ""

echo "[4/9] Applying Native 1x Display Scaling..."
bash "$REPO_DIR/04-display-scaling/apply.sh"
echo ""

echo "[5/9] Applying Boot Parameters Fix (may prompt for sudo password)..."
bash "$REPO_DIR/05-boot-parameters-fix/apply.sh"
echo ""

echo "[6/9] Applying Windows-Style Caps Lock Fix..."
bash "$REPO_DIR/06-capslock-normal-behavior/apply.sh"
echo ""

echo "[7/9] Applying Num Lock OFF by Default on Boot..."
bash "$REPO_DIR/07-numlock-off-by-default/apply.sh"
echo ""

echo "[8/9] Applying Notification Close Button..."
bash "$REPO_DIR/08-notification-close-button/apply.sh"
echo ""

echo "[9/9] Applying Elegant Dark Cursor Theme..."
bash "$REPO_DIR/09-elegant-cursor/apply.sh"
echo ""

echo "========================================================"
echo "🎉 All 9 modifications have been applied successfully!"
echo "========================================================"
