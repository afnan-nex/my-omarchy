# 13 - Media Player Bar Widget (`omarchy.media`)

## Problem
Omarchy's built-in `omarchy.media` widget is disabled by default, so there is no music/media playback control on the upper bar.

## Solution
Enables `omarchy.media` and places it in the left section right after the workspaces/tabs (and RAM bar if present):
- **Left-click**: Play / Pause
- **Middle-click**: Next track
- **Scroll up / down**: Previous / Next track
- **Right-click**: Opens the media popup card with album art, track details, Previous / Play-Pause / Next buttons, and player switcher.

---

## ⚡ Quick Shortcut (One-Command)

Run from the repository root:
```bash
./13-media-bar-widget/apply.sh
```

To disable it:
```bash
./13-media-bar-widget/revert.sh
```
