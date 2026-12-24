# 06 - RAM Usage Bar Widget

## Problem
Seeing live RAM consumption in the top bar without opening a terminal or system monitor.

## Solution
Installs an Omarchy bar widget plugin (`afnan.ram-usage`) placed on the top-left right after the workspaces indicator (`omarchy.workspaces`):
- Displays a memory icon, a live **fill bar**, and **RAM percentage** (calculated from `/proc/meminfo` `MemTotal` and `MemAvailable`, refreshing every 3 seconds).
- Uses the theme accent color below 80%, and turns **red** (`#ff3b30`) at **80% and above**.
- **Left-click** opens the Activity task manager (`omarchy-launch-tui btop`).

---

## ⚡ Quick Shortcut (One-Command)

Run from the repository root:
```bash
./06-ram-usage-bar-widget/apply.sh
```

To remove the widget:
```bash
./06-ram-usage-bar-widget/revert.sh
```
