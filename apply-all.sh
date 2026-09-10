#!/bin/bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "========================================================"
echo "           My-Omarchy Customizations Installer          "
echo "========================================================"
echo "This script will apply the 7 curated Omarchy modifications:"
echo " 1. Chrome Fullscreen Tab Bar Fix (Super+F keeps tabs)"
echo " 2. Chrome/Chromium GPU Acceleration & VA-API Video Decode"
echo " 3. Touchpad Natural Scrolling & Sensitivity"
echo " 4. Native 1x Display Scaling"
echo " 5. Kernel Boot Parameters (i8042 Keyboard/Touchpad Fix)"
echo " 6. Standard Windows-Style Caps Lock (Single-Key Toggle)"
echo " 7. Num Lock OFF by Default on Boot"
echo "========================================================"
echo ""

echo "[1/7] Applying Chrome Fullscreen Fix..."
bash "$REPO_DIR/01-chrome-fullscreen-fix/apply.sh"
echo ""

echo "[2/7] Applying Chrome GPU Flags..."
bash "$REPO_DIR/02-chrome-gpu-acceleration/apply.sh"
echo ""

echo "[3/7] Applying Touchpad Natural Scroll..."
bash "$REPO_DIR/03-touchpad-natural-scroll/apply.sh"
echo ""

echo "[4/7] Applying Native 1x Display Scaling..."
bash "$REPO_DIR/04-display-scaling/apply.sh"
echo ""

echo "[5/7] Applying Boot Parameters Fix (may prompt for sudo password)..."
bash "$REPO_DIR/05-boot-parameters-fix/apply.sh"
echo ""

echo "[6/7] Applying Windows-Style Caps Lock Fix..."
bash "$REPO_DIR/06-capslock-normal-behavior/apply.sh"
echo ""

echo "[7/7] Applying Num Lock OFF by Default on Boot..."
bash "$REPO_DIR/07-numlock-off-by-default/apply.sh"
echo ""

echo "========================================================"
echo "🎉 All 7 modifications have been applied successfully!"
echo "========================================================"
