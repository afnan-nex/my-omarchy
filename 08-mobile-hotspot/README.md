# 08 - Windows-Style Mobile Hotspot Bar Widget

## Problem
Omarchy has no built-in Mobile Hotspot toggle, network/password editor, or hotspot QR code generator in the bar.

## Solution
Installs a themed Omarchy bar widget (`afnan.hotspot`) on the left side of the Bluetooth icon (`omarchy.bluetooth`):
- **Left-click**: Opens the Mobile Hotspot popup card (themed with `Commons.Color` and `Commons.Style`).
- **Right-click** (or the header toggle switch): Turns the NetworkManager Wi-Fi hotspot (`omarchy-hotspot`) ON or OFF.
- **Edit network properties**: Change **Network name (SSID)**, **Password** (with **Show/Hide** and a **Generate New** random password button), and **Network band** (`Auto`, `2.4 GHz`, `5 GHz`).
- **Connected devices**: Shows active IP and connected client count/names/IPs when running.
- **QR Code**: Generates a scannable Wi-Fi QR code (`WIFI:T:WPA;...`) right inside the card via `qrencode`.

---

## ⚡ Quick Shortcut (One-Command)

Run from the repository root:
```bash
./08-mobile-hotspot/apply.sh
```

To remove the widget:
```bash
./08-mobile-hotspot/revert.sh
```
