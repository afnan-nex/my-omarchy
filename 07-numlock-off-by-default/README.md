# 07 - Disable Num Lock by Default on Boot

## Problem
Omarchy ships with a default configuration in `/usr/share/omarchy/default/hypr/input.lua` setting:
```lua
numlock_by_default = true
```
Every time the system boots, reboots, or starts Hyprland, Num Lock is forcefully turned on. On laptops without dedicated number pads or keyboards with shared keypad keys, this causes keystrokes on letter keys (like `J`, `K`, `L`, `U`, `I`, `O`) to type numbers instead of letters until manually toggled off.

## Solution
We override `numlock_by_default` in `~/.config/hypr/input.lua`:
```lua
hl.config({
  input = {
    numlock_by_default = false,
  },
})
```
This ensures Num Lock stays completely **OFF** when booting up or logging in.

---

## ⚡ Quick Shortcut (One-Command)

Run from the repository root:
```bash
./07-numlock-off-by-default/apply.sh
```

To revert to Omarchy defaults (Num Lock on by default):
```bash
./07-numlock-off-by-default/revert.sh
```

---

## 🛠️ Manual Instructions

1. Open `~/.config/hypr/input.lua`.
2. Inside your `hl.config({ input = { ... } })` block, add:
   ```lua
   numlock_by_default = false,
   ```
3. Save the file and reload Hyprland:
   ```bash
   hyprctl reload
   ```
4. Verify the active setting:
   ```bash
   hyprctl getoption input:numlock_by_default
   ```
   *(Should output `bool: false`)*
