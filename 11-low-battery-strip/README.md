# 11 - Low Battery Red Strip (<= 30%)

## Problem
Low battery notifications can be missed when focused on work or fullscreen apps.

## Solution
Installs an Omarchy shell service plugin (`afnan.low-battery-strip`) that renders a click-through 2px **pulsing red border strip** around all four edges of every screen whenever:
- Battery is **discharging** (`UPowerDeviceState.Discharging`), **and**
- Charge level is **30% or below** (slow fade-in / fade-out loop at `11%–30%`, faster pulse at `<= 10%`).

It automatically disappears as soon as you plug in the charger or when battery rises above 30%.

---

## ⚡ Quick Shortcut (One-Command)

Run from the repository root:
```bash
./11-low-battery-strip/apply.sh
```

To remove the plugin:
```bash
./11-low-battery-strip/revert.sh
```
