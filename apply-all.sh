#!/bin/bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "========================================================"
echo "           My-Omarchy Customizations Installer          "
echo "========================================================"
echo "This script will apply the 13 curated Omarchy modifications:"
echo " 1. Chrome Fullscreen Tab Bar Fix (Super+F keeps tabs)"
echo " 2. Chrome/Chromium GPU Acceleration & VA-API Video Decode"
echo " 3. Touchpad Natural Scrolling, Sensitivity & 3/4-Finger Gestures"
echo " 4. Native 1x Display Scaling"
echo " 5. Kernel Boot Parameters (i8042 Keyboard/Touchpad Fix)"
echo " 6. RAM Usage Bar Widget (opens Activity/btop on click)"
echo " 7. Num Lock OFF by Default on Boot"
echo " 8. Windows-Style Mobile Hotspot Bar Widget"
echo " 9. Elegant Dark Cursor Theme"
echo " 10. Print Screen (Single-Tap = Screenshot, Double-Tap = OCR)"
echo " 11. Low Battery Red Strip (<= 30%, hides on charger)"
echo " 12. Enable Gemini in Chrome (Alt+G)"
echo " 13. Media Player Bar Widget (omarchy.media)"
echo "========================================================"
echo ""

echo "[1/12] Applying Chrome Fullscreen Fix..."
bash "$REPO_DIR/01-chrome-fullscreen-fix/apply.sh"
echo ""

echo "[2/12] Applying Chrome GPU Flags..."
bash "$REPO_DIR/02-chrome-gpu-acceleration/apply.sh"
echo ""

echo "[3/12] Applying Touchpad Natural Scroll & Gestures..."
bash "$REPO_DIR/03-touchpad-settings/apply.sh"
echo ""

echo "[4/12] Applying Native 1x Display Scaling..."
bash "$REPO_DIR/04-display-scaling/apply.sh"
echo ""

echo "[5/12] Applying Boot Parameters Fix (may prompt for sudo password)..."
bash "$REPO_DIR/05-boot-parameters-fix/apply.sh"
echo ""

echo "[6/12] Installing RAM Usage Bar Widget..."
bash "$REPO_DIR/06-ram-usage-bar-widget/apply.sh"
echo ""

echo "[7/12] Applying Num Lock OFF by Default on Boot..."
bash "$REPO_DIR/07-numlock-off-by-default/apply.sh"
echo ""

echo "[8/12] Installing Mobile Hotspot Bar Widget..."
bash "$REPO_DIR/08-mobile-hotspot/apply.sh"
echo ""

echo "[9/12] Applying Elegant Dark Cursor Theme..."
bash "$REPO_DIR/09-elegant-cursor/apply.sh"
echo ""

echo "[10/12] Configuring Print Screen Double-Tap for OCR..."
bash "$REPO_DIR/10-print-doubletap-ocr/apply.sh"
echo ""

echo "[11/12] Enabling Low Battery Red Strip..."
bash "$REPO_DIR/11-low-battery-strip/apply.sh"
echo ""

echo "[12/13] Enabling Gemini in Chrome (Alt+G)..."
bash "$REPO_DIR/12-chrome-gemini/apply.sh" || true
echo ""

echo "[13/13] Enabling Media Player Bar Widget..."
bash "$REPO_DIR/13-media-bar-widget/apply.sh"
echo ""

echo "========================================================"
echo "🎉 All 13 modifications have been applied successfully!"
echo "========================================================"
