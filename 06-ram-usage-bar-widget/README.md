# 06 - RAM Usage Bar Widget

## Problem
Seeing live RAM consumption in the top bar without opening a terminal or system monitor.

## Solution
Installs an Omarchy bar widget plugin (`afnan.ram-usage`) placed on the top-left right after the workspaces indicator (`omarchy.workspaces`):
- Displays a memory icon + live **RAM percentage** (calculated from `/proc/meminfo` `MemTotal` and `MemAvailable`, refreshing every 3 seconds).
- Highlights in the urgent color at **>= 85%** usage, with a hover tooltip showing `Used / Total GB`.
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
