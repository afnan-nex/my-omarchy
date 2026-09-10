# 06 - Standard Windows-Style Caps Lock Fix

## Problem
By default, Omarchy configures Hyprland keyboard options with:
```lua
kb_options = "compose:caps,shift:both_capslock_cancel"
```
Under this setting:
- The physical **Caps Lock** key is remapped into a **Compose key** (used for typing special unicode characters).
- Caps Lock functionality is shifted to **pressing both Left Shift + Right Shift together**.

For users expecting standard Windows/Mac/Linux behavior, pressing the Caps Lock key does nothing, and toggling Caps Lock requires pressing both Shift keys simultaneously.

## Solution
We override `kb_options` in `~/.config/hypr/input.lua` by setting:
```lua
hl.config({
  input = {
    kb_options = "",
  },
})
```
This disables the compose remapping and restores the physical **Caps Lock** key to immediately toggle uppercase/lowercase with a single press, exactly like Windows.

---

## ⚡ Quick Shortcut (One-Command)

Run from the repository root:
```bash
./06-capslock-normal-behavior/apply.sh
```

To revert to Omarchy's dual-Shift default:
```bash
./06-capslock-normal-behavior/revert.sh
```

---

## 🛠️ Manual Instructions

1. Open `~/.config/hypr/input.lua` in your editor.
2. Inside your `hl.config({ input = { ... } })` block, add:
   ```lua
   kb_options = "",
   ```
3. Save the file and reload Hyprland:
   ```bash
   hyprctl reload
   ```
4. Press the **Caps Lock** key. The Caps Lock indicator LED will turn on/off with a single press!
