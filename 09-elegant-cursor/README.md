# 09 - Elegant Dark Cursor Theme

## Problem
Omarchy uses the default Adwaita cursor theme, whereas users coming from Windows/custom setups may prefer the **Elegant Dark** cursor theme from [afnan-nex/Elegant](https://github.com/afnan-nex/Elegant).

## Solution
This modification packages **Elegant-Dark** in both **Hyprcursor** (`hyprcursors/*.hlc` + `manifest.hl`) and **XCursor** (`cursors/*` + `index.theme`, sizes 24/32/48, including the animated `busy.ani` and `work.ani` cursors), and configures:
- `~/.local/share/icons/Elegant-Dark/`
- `~/.icons/default/index.theme`
- `~/.config/gtk-3.0/settings.ini`, `~/.config/gtk-4.0/settings.ini`, and `gsettings`
- `~/.config/hypr/looknfeel.lua` (`XCURSOR_THEME`, `HYPRCURSOR_THEME`, `XCURSOR_SIZE`, `HYPRCURSOR_SIZE`)
- Live activation via `hyprctl setcursor Elegant-Dark 24`

---

## ⚡ Quick Shortcut (One-Command)

Run from the repository root:
```bash
./09-elegant-cursor/apply.sh
```

To revert back to the default `Adwaita` cursor:
```bash
./09-elegant-cursor/revert.sh
```
