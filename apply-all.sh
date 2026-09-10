#!/bin/bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "========================================================"
echo "           My-Omarchy Customizations Installer          "
echo "========================================================"
echo "This script will apply the 5 curated Omarchy modifications:"
echo " 1. Chrome Fullscreen Tab Bar Fix (Super+F keeps tabs)"
echo " 2. Chrome/Chromium GPU Acceleration & VA-API Video Decode"
echo " 3. Touchpad Natural Scrolling & Sensitivity"
echo " 4. Native 1x Display Scaling"
echo " 5. Kernel Boot Parameters (i8042 Keyboard/Touchpad Fix)"
echo "========================================================"
echo ""

echo "[1/5] Applying Chrome Fullscreen Fix..."
bash "$REPO_DIR/01-chrome-fullscreen-fix/apply.sh"
echo ""

echo "[2/5] Applying Chrome GPU Flags..."
bash "$REPO_DIR/02-chrome-gpu-acceleration/apply.sh"
echo ""

echo "[3/5] Applying Touchpad Natural Scroll..."
bash "$REPO_DIR/03-touchpad-natural-scroll/apply.sh"
echo ""

echo "[4/5] Applying Native 1x Display Scaling..."
bash "$REPO_DIR/04-display-scaling/apply.sh"
echo ""

echo "[5/5] Applying Boot Parameters Fix (may prompt for sudo password)..."
bash "$REPO_DIR/05-boot-parameters-fix/apply.sh"
echo ""

echo "========================================================"
echo "🎉 All modifications have been applied successfully!"
echo "========================================================"
