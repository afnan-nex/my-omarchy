# 10 - Print Screen: Tap for Screenshot, Hold 1s for OCR

## Problem
By default, `PRINT` always takes a screenshot, while screen text OCR requires `SUPER + CTRL + PRINT`.

## Solution
Uses `o.bind_hold` + `hl.timer` in `~/.config/hypr/bindings.lua`:
- **Tap `PRINT` (< 1s)**: Takes a normal screenshot (`omarchy-capture-screenshot`).
- **Hold `PRINT` (1s)**: Launches screen text OCR (`omarchy-capture-text`) as soon as 1 second elapses.

(`SUPER + PRINT` remains Color picker, and `SUPER + CTRL + PRINT` remains OCR.)

---

## ⚡ Quick Shortcut (One-Command)

Run from the repository root:
```bash
./10-print-hold-ocr/apply.sh
```

To revert back to the default `PRINT` binding:
```bash
./10-print-hold-ocr/revert.sh
```
