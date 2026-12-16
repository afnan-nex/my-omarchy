# 10 - Swap OCR & Color Picker Keybindings

## Problem
By default in Omarchy:
- `SUPER + PRINT` opens the Color picker (`hyprpicker`)
- `SUPER + CTRL + PRINT` runs screen text OCR (`omarchy-capture-text`)

If you use OCR much more often than the color picker, `SUPER + PRINT` is faster to reach.

## Solution
Uses `o.rebind(...)` in `~/.config/hypr/bindings.lua` to swap them:
- `SUPER + PRINT` → Extract text (OCR) from screenshot (`omarchy-capture-text`)
- `SUPER + CTRL + PRINT` → Color picker (`pkill hyprpicker || hyprpicker -a`)

---

## ⚡ Quick Shortcut (One-Command)

Run from the repository root:
```bash
./10-swap-ocr-colorpicker/apply.sh
```

To revert back to Omarchy defaults:
```bash
./10-swap-ocr-colorpicker/revert.sh
```
