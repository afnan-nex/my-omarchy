# 03 - Touchpad Natural Scrolling & Sensitivity

## Problem
By default, trackpad/touchpad scrolling on Linux moves the viewport rather than moving the content (traditional wheel behavior). For users accustomed to smartphones, macOS, or modern laptops, scrolling with two fingers feels inverted and unnatural.

## Solution
In Omarchy, user-specific input overrides live in `~/.config/hypr/input.lua`. We configure:
- `natural_scroll = true`: Two-finger swipe up moves content up, two-finger swipe down moves content down (matching modern touchscreen conventions).
- `sensitivity = 1.0`: Normalized 1:1 cursor speed.

---

## ⚡ Quick Shortcut (One-Command)

Run from the repository root:
```bash
./03-touchpad-natural-scroll/apply.sh
```

To revert to reverse/traditional scrolling:
```bash
./03-touchpad-natural-scroll/revert.sh
```

---

## 🛠️ Manual Instructions

1. Open `~/.config/hypr/input.lua` in your editor.
2. Add or update the `hl.config` block:
   ```lua
   hl.config({
     input = {
       sensitivity = 1.0,
       touchpad = {
         natural_scroll = true,
       },
     },
   })
   ```
3. Save the file. Hyprland hot-reloads automatically, or you can run:
   ```bash
   hyprctl reload
   ```
