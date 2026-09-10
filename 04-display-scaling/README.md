# 04 - Native 1x Display Scaling

## Problem
Omarchy ships with a default configuration in `~/.config/hypr/monitors.lua` that sets:
```lua
local omarchy_gdk_scale = 2
local omarchy_monitor_scale = "auto"
```
On standard 1080p, 1366x768, and 1440p displays, setting GDK scale to `2` forces GTK applications, toolbars, fonts, and window controls to render at 200% zoom. This wastes valuable screen real estate and makes apps appear excessively large.

## Solution
We set both `omarchy_gdk_scale` and `omarchy_monitor_scale` to `1`.
- `omarchy_gdk_scale = 1`: Exports `GDK_SCALE=1` for GTK/GNOME apps, rendering them at crisp native pixel resolution.
- `omarchy_monitor_scale = 1`: Instructs Hyprland to output without fractional or double scaling on all connected monitors.

---

## ⚡ Quick Shortcut (One-Command)

Run from the repository root:
```bash
./04-display-scaling/apply.sh
```

To revert to Omarchy defaults (2x scale):
```bash
./04-display-scaling/revert.sh
```

---

## 🛠️ Manual Instructions

1. Open `~/.config/hypr/monitors.lua`.
2. Modify the scale variables at the top of the file:
   ```lua
   local omarchy_gdk_scale = 1
   local omarchy_monitor_scale = 1
   ```
3. Save the file and reload Hyprland:
   ```bash
   hyprctl reload
   ```
