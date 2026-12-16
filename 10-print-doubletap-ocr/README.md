# 10 - Print Screen: Single-Tap for Screenshot, Double-Tap for OCR

## Problem
By default, `PRINT` always takes a screenshot, while screen text OCR requires `SUPER + CTRL + PRINT`. On keyboards where `PrtSc` sends an instant press+release pulse, hold-duration bindings cannot distinguish a tap from a hold.

## Solution
Uses `o.bind` + `hl.timer` in `~/.config/hypr/bindings.lua`:
- **Single-tap `PRINT`**: Takes a normal screenshot (`omarchy-capture-screenshot`) after a 300ms window.
- **Double-tap `PRINT`** (within 300ms): Launches screen text OCR (`omarchy-capture-text`) immediately.

(`SUPER + PRINT` remains Color picker, and `SUPER + CTRL + PRINT` remains OCR.)

---

## ⚡ Quick Shortcut (One-Command)

Run from the repository root:
```bash
./10-print-doubletap-ocr/apply.sh
```

To revert back to the default `PRINT` binding:
```bash
./10-print-doubletap-ocr/revert.sh
```
