# 08 - Windows-Style Mobile Hotspot Bar Widget

## Problem
Omarchy has no built-in Mobile Hotspot toggle, network/password editor, or hotspot QR code generator in the bar.

## Solution
Installs a themed Omarchy bar widget (`afnan.hotspot`) on the left side of the Bluetooth icon (`omarchy.bluetooth`):
- **Left-click**: Opens the Mobile Hotspot popup card (themed with `Commons.Color` and `Commons.Style`).
- **Right-click** (or the header toggle switch): Turns the Mobile Hotspot ON or OFF. Uses a virtual AP interface (`ap0`) with `hostapd`, `dnsmasq`, and NAT so your existing Wi-Fi connection stays online and shares internet concurrently.
- **Edit network properties**: Change **Network name (SSID)**, **Password** (with **Show/Hide** and a **Generate New** random password button), and **Network band** (`Auto`, `2.4 GHz`, `5 GHz`). *(When already connected to Wi-Fi, the hotspot automatically matches your Wi-Fi's channel for concurrent AP+STA.)*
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
