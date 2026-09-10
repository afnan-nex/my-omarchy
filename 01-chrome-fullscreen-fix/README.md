# 01 - Chrome / Chromium Fullscreen Tab Bar Fix

## Problem
In Hyprland on Wayland, pressing the default fullscreen key (`SUPER + F`) instructs the active window (client) to enter fullscreen mode (`client = 1`). Browsers like Google Chrome, Chromium, Brave, and Edge respond by automatically hiding the tab bar, bookmark bar, and omnibox/search bar.

When multitasking or browsing on a laptop or single monitor, you usually want Chrome to maximize and fill the entire screen space (removing borders, gaps, and status bars) **while keeping the tab bar and URL bar accessible**.

## Solution
Hyprland provides granular control over fullscreen modes using `fullscreenstate <internal> <client>`:
- `internal = 2`: Tells Hyprland to maximize the window to fill the entire monitor workspace (covering gaps/bars).
- `client = 0`: Tells the application itself (Chrome) that it is **not** in fullscreen mode, so it keeps its top navigation UI visible.

We create a toggle script `~/.local/bin/omarchy-fullscreen-toggle` and bind `SUPER + F` to execute it instead of Hyprland's default toggle.

---

## ⚡ Quick Shortcut (One-Command)

Run from the repository root:
```bash
./01-chrome-fullscreen-fix/apply.sh
```

Or run directly from anywhere:
```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/.../01-chrome-fullscreen-fix/apply.sh)"
```

To revert:
```bash
./01-chrome-fullscreen-fix/revert.sh
```

---

## 🛠️ Manual Instructions

1. Copy `omarchy-fullscreen-toggle` into your user binaries directory:
   ```bash
   cp omarchy-fullscreen-toggle ~/.local/bin/
   chmod +x ~/.local/bin/omarchy-fullscreen-toggle
   ```

2. Add the binding to `~/.config/hypr/bindings.lua`:
   ```lua
   -- Rebind SUPER+F so fullscreen fills the screen without hiding Chrome tab/search bar
   hl.unbind("SUPER + F")
   o.bind("SUPER + F", "Full screen", "omarchy-fullscreen-toggle")
   ```

3. Reload Hyprland:
   ```bash
   hyprctl reload
   ```

4. Press `Super + F` on a Chrome/Chromium window. It will fill the screen while preserving your tabs and URL bar!
