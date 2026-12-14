# 03 - Touchpad Natural Scrolling, Sensitivity & Gestures

## Problem
1. By default, trackpad/touchpad scrolling on Linux moves the viewport rather than moving the content (traditional wheel behavior), which feels inverted on modern laptops.
2. Omarchy's default 3- and 4-finger gestures differ from natural/Windows-style workflows (workspace swipe direction, fullscreen keeping browser/app UI, continuous volume adjustment, and launcher pinch).

## Solution
In Omarchy, user-specific input overrides live in `~/.config/hypr/input.lua`. We configure:
- **Natural Scrolling & Sensitivity**:
  - `natural_scroll = true`: Two-finger swipe up moves content up, swipe down moves content down.
  - `sensitivity = 1.0`: Normalized 1:1 cursor speed.
- **3-Finger Gestures** (unsetting Omarchy's defaults first):
  - **Swipe Left / Right**: Live-slide between workspaces under your fingers (`action = "workspace"` with sliding `workspaces` animation enabled and `workspace_swipe_use_r = true` so empty workspaces aren't skipped).
  - **Swipe Up / Down**: Enter / leave fullscreen (`fullscreen_state` with `internal = 2, client = 0` so apps like Chrome keep their UI/tabs).
  - **Pinch Out / In**: Copy (`SUPER + C`) / Paste (`SUPER + V`), terminal-aware (`CTRL+C`/`CTRL+V`, or `CTRL+SHIFT+C`/`CTRL+SHIFT+V` in terminals).
- **4-Finger Gestures**:
  - **Drag Up / Down** (unsetting default 4-finger down fullscreen): Continuous Windows-style volume control (`omarchy:audio.raise` / `omarchy:audio.lower` every `15` px of vertical movement) with the Omarchy OSD.
  - **Pinch In**: Toggle clipboard history (`omarchy:panel.omarchy.clipboard`).

---

## ⚡ Quick Shortcut (One-Command)

Run from the repository root:
```bash
./03-touchpad-settings/apply.sh
```

To revert to standard scrolling and default gestures:
```bash
./03-touchpad-settings/revert.sh
```

---

## 🛠️ Manual Instructions

1. Open `~/.config/hypr/input.lua` in your editor.
2. Add the snippet from [`input-snippet.lua`](./input-snippet.lua).
3. Save the file. Hyprland hot-reloads automatically, or you can run:
   ```bash
   hyprctl reload
   ```
