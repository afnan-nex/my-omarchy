# 03 - Touchpad Natural Scrolling, Sensitivity & Gestures

## Problem
1. By default, trackpad/touchpad scrolling on Linux moves the viewport rather than moving the content (traditional wheel behavior), which feels inverted on modern laptops.
2. Omarchy's default 3- and 4-finger gestures differ from natural/Windows-style workflows (workspace swipe direction, fullscreen keeping browser/app UI, continuous volume adjustment, and launcher pinch).

## Solution
In Omarchy, user-specific input overrides live in `~/.config/hypr/input.lua`. We configure:
- **Natural Scrolling & Sensitivity**:
  - `natural_scroll = true`: Two-finger swipe up moves content up, swipe down moves content down.
  - `sensitivity = 1.0`: Normalized 1:1 cursor speed.
  - `drag_lock = 0`: Drops dragged items/windows immediately when you lift your finger off the touchpad (EdgeMotion handles continuing drags at the edge instead).
- **3-Finger Gestures** (unsetting Omarchy's defaults first):
  - **Swipe Left / Right**: Live-slide between workspaces under your fingers (`action = "workspace"` with sliding `workspaces` animation enabled and `workspace_swipe_use_r = true` so empty workspaces aren't skipped).
  - **Swipe Up / Down**: Enter / leave fullscreen (`fullscreen_state` with `internal = 2, client = 0` so apps like Chrome keep their UI/tabs).
  - **Tap**: Copy (`SUPER + C`, terminal-aware `CTRL+C` / `CTRL+SHIFT+C`; scoped to touchpad devices so a mouse middle-click keeps working).
  - **Hold (600ms)**: Select all (`SUPER + A` / `CTRL+A`, emitted as `BTN_FORWARD` / `mouse:277` by the EdgeMotion daemon).
  - **Pinch In**: Toggle clipboard history (`omarchy:panel.omarchy.clipboard`).
- **4-Finger Gestures**:
  - **Tap**: Paste (`SUPER + V`, terminal-aware `CTRL+V` / `CTRL+SHIFT+V`; emitted as `BTN_TASK` / `mouse:279` by the EdgeMotion daemon below).
  - **Drag Up / Down** (unsetting default 4-finger down fullscreen): Continuous Windows-style volume control (`omarchy:audio.raise` / `omarchy:audio.lower` every `15` px of vertical movement) with the Omarchy OSD.
- **1-Finger Hold + 2-Finger Double-Tap**:
  - Rest 1 finger on the touchpad and double-tap with 2 other fingers (`1 → 3 → 1 → 3 → 1`) to **close the active window** (`SUPER + W`, emitted as `BTN_EXTRA` / `mouse:276` by the EdgeMotion daemon).
- **5-Finger Gestures**:
  - **Tap**: Open Omarchy menu (`SUPER + SPACE`, emitted as `BTN_SIDE` / `mouse:275` by the EdgeMotion daemon).
  - **Drag Up / Down**: Continuous brightness control (`omarchy:brightness.raise` / `omarchy:brightness.lower` every `15` px of vertical movement) with the Omarchy OSD.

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

### EdgeMotion Daemon (Optional)
For Windows Synaptics/ELAN-style **EdgeMotion** (auto-moving the cursor when holding your finger at the touchpad edge/corner while dragging):
```bash
./03-touchpad-settings/install-edgemotion.sh
```
To remove the EdgeMotion service:
```bash
./03-touchpad-settings/revert-edgemotion.sh
```

---

## 🛠️ Manual Instructions

1. Open `~/.config/hypr/input.lua` in your editor.
2. Add the snippet from [`input-snippet.lua`](./input-snippet.lua).
3. Save the file. Hyprland hot-reloads automatically, or you can run:
   ```bash
   hyprctl reload
   ```
