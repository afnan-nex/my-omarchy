# my-omarchy

Curated system optimizations, workflow enhancements, and hardware fixes for **[Omarchy Linux](https://omarchy.org/)** (Arch Linux + Hyprland).

Each modification is isolated into its own dedicated folder containing the source configuration, explanation docs, an automated `apply.sh` one-line shortcut, and an undo `revert.sh` script.

---

## 🚀 Quick Start: Single Command Shortcuts

### 1. Apply All Modifications at Once
```bash
git clone https://github.com/afnan-nex/my-omarchy.git ~/my-omarchy && cd ~/my-omarchy && ./apply-all.sh
```

### 2. Apply Specific Modifications Individually
| # | Modification | Shortcut Command |
|---|--------------|------------------|
| **01** | **[Chrome Fullscreen Tab Bar Fix](./01-chrome-fullscreen-fix/)** | `./01-chrome-fullscreen-fix/apply.sh` |
| **02** | **[Chrome GPU Flags & Acceleration](./02-chrome-gpu-acceleration/)** | `./02-chrome-gpu-acceleration/apply.sh` |
| **03** | **[Touchpad Natural Scroll & Gestures](./03-touchpad-settings/)** | `./03-touchpad-settings/apply.sh` |
| **04** | **[Native 1x Display Scaling](./04-display-scaling/)** | `./04-display-scaling/apply.sh` |
| **05** | **[Boot Parameters (Keyboard & Touchpad Fix)](./05-boot-parameters-fix/)** | `./05-boot-parameters-fix/apply.sh` |
| **06** | **[RAM Usage Bar Widget](./06-ram-usage-bar-widget/)** | `./06-ram-usage-bar-widget/apply.sh` |
| **07** | **[Num Lock OFF by Default on Boot](./07-numlock-off-by-default/)** | `./07-numlock-off-by-default/apply.sh` |
| **08** | **[Mobile Hotspot Bar Widget](./08-mobile-hotspot/)** | `./08-mobile-hotspot/apply.sh` |
| **09** | **[Elegant Dark Cursor Theme](./09-elegant-cursor/)** | `./09-elegant-cursor/apply.sh` |
| **10** | **[Print Screen Double-Tap for OCR](./10-print-doubletap-ocr/)** | `./10-print-doubletap-ocr/apply.sh` |
| **11** | **[Low Battery Red Strip (<= 30%)](./11-low-battery-strip/)** | `./11-low-battery-strip/apply.sh` |
| **12** | **[Enable Gemini in Chrome (`Alt+G`)](./12-chrome-gemini/)** | `./12-chrome-gemini/apply.sh` |

---

## 📂 Included Modifications

### [01. Chrome / Chromium Fullscreen Tab Bar Fix](./01-chrome-fullscreen-fix/)
* **Problem:** In Hyprland, standard fullscreen (`Super+F`) tells Chrome to enter client fullscreen mode, hiding your tabs and URL bar.
* **Fix:** Replaces standard fullscreen with `omarchy-fullscreen-toggle` dispatching Hyprland's `fullscreenstate 2 0` (`internal = 2, client = 0`), which expands the window across the screen while keeping the tab strip and omnibox visible.
* **Key Files:**
  * `omarchy-fullscreen-toggle` -> `~/.local/bin/omarchy-fullscreen-toggle`
  * `bindings-snippet.lua` -> `~/.config/hypr/bindings.lua`

### [02. Chrome & Chromium GPU Acceleration](./02-chrome-gpu-acceleration/)
* **Problem:** Browsers on Linux/Wayland frequently run in software-rasterization mode with high CPU consumption during video playback.
* **Fix:** Deploys optimized Wayland flags with Vulkan ANGLE backend, zero-copy, GPU rasterization, and VA-API hardware video decode & encode.
* **Key Files:**
  * `chrome-flags.conf` -> `~/.config/chrome-flags.conf` & `~/.config/chromium-flags.conf`
  * Symlinks for `google-chrome-flags.conf` & `google-chrome-stable-flags.conf`

### [03. Touchpad Natural Scrolling & 3/4-Finger Gestures](./03-touchpad-settings/)
* **Problem:** Default touchpad scrolling feels inverted, and default 3/4-finger gestures don't match natural workspace switching, UI-preserving fullscreen, or Windows-style continuous volume control.
* **Fix:** Injects `touchpad.natural_scroll = true`, `touchpad.drag_lock = 0`, `sensitivity = 1.0`, live-sliding 3-finger workspace swipes, 3-finger up/down fullscreen toggle (keeping app UI), 3-finger tap copy (`Super+C`), 3-finger hold select all (`Super+A`), 4-finger tap paste (`Super+V`), 5-finger tap Omarchy menu (`Super+Space`), 1-finger hold + 2-finger double-tap close window (`Super+W`), 3-finger pinch-in clipboard history, 4-finger vertical continuous volume control, and 5-finger vertical continuous brightness control into Hyprland input configuration.
* **Key Files:**
  * `input-snippet.lua` -> `~/.config/hypr/input.lua`

### [04. Native 1x Display Scaling](./04-display-scaling/)
* **Problem:** Omarchy defaults to `omarchy_gdk_scale = 2` and monitor scale `"auto"`, causing apps on 1080p, 1366x768, and 1440p screens to look blown up at 200%.
* **Fix:** Sets `omarchy_gdk_scale = 1` and `omarchy_monitor_scale = 1` for crisp, native 1:1 pixel rendering.
* **Key Files:**
  * `monitors-snippet.lua` -> `~/.config/hypr/monitors.lua`

### [05. Boot Parameters for Keyboard & Touchpad Fix](./05-boot-parameters-fix/)
* **Problem:** Built-in laptop keyboards and touchpads failing to respond after bootloader handoff due to i8042 controller handshake issues.
* **Fix:** Adds `i8042.noloop=1 i8042.nomux=1` kernel boot arguments to `/etc/limine-entry-tool.d/i8042.conf`, `/etc/kernel/cmdline`, and `/boot/limine.conf`.
* **Key Files:**
  * `i8042.conf` -> `/etc/limine-entry-tool.d/i8042.conf`

### [06. RAM Usage Bar Widget](./06-ram-usage-bar-widget/)
* **Problem:** No live RAM percentage indicator in the top bar.
* **Fix:** Installs an Omarchy bar widget plugin (`afnan.ram-usage`) on the top-left after `omarchy.workspaces` showing a clean live RAM fill bar (turning red at `>= 80%`) and opening `btop` (Activity) on click.
* **Key Files:**
  * `afnan.ram-usage/` -> `~/.config/omarchy/plugins/afnan.ram-usage/`

### [07. Num Lock OFF by Default on Boot](./07-numlock-off-by-default/)
* **Problem:** Omarchy enables Num Lock on boot by default (`numlock_by_default = true`), which forces laptop keyboards without separate numeric keypads to type numbers instead of letters.
* **Fix:** Sets `numlock_by_default = false` in `~/.config/hypr/input.lua` so Num Lock stays off after booting.
* **Key Files:**
  * `numlock-snippet.lua` -> `~/.config/hypr/input.lua`

### [08. Windows-Style Mobile Hotspot Bar Widget](./08-mobile-hotspot/)
* **Problem:** Omarchy has no built-in Wi-Fi hotspot toggle, SSID/password/band editor, or hotspot QR code sharing in the bar.
* **Fix:** Installs a themed Omarchy bar widget (`afnan.hotspot`) to the left of the Bluetooth icon with ON/OFF toggle, network name/password/band editing, connected device list, and live Wi-Fi QR code generation.
* **Key Files:**
  * `afnan.hotspot/` -> `~/.config/omarchy/plugins/afnan.hotspot/`

### [09. Elegant Dark Cursor Theme](./09-elegant-cursor/)
* **Problem:** Uses the default Adwaita cursor instead of the custom [Elegant Dark](https://github.com/afnan-nex/Elegant) cursor pack.
* **Fix:** Installs `Elegant-Dark` (built in both Hyprcursor and XCursor formats, including animated `busy`/`work` cursors) and configures Hyprland, GTK 3/4, `gsettings`, and `~/.icons/default`.
* **Key Files:**
  * `Elegant-Dark/` -> `~/.local/share/icons/Elegant-Dark/`
  * `looknfeel.lua` env vars -> `~/.config/hypr/looknfeel.lua`

### [10. Print Screen: Single-Tap for Screenshot, Double-Tap for OCR](./10-print-doubletap-ocr/)
* **Problem:** `Print` only takes screenshots, while OCR requires `Super+Ctrl+Print` (and many laptop `PrtSc` keys send instant press+release pulses, preventing hold detection).
* **Fix:** Rebinds `Print` with a 300ms `hl.timer` so a single tap takes a screenshot and a quick double-tap launches screen OCR (`omarchy-capture-text`).
* **Key Files:**
  * `bindings.lua` -> `~/.config/hypr/bindings.lua`

### [11. Low Battery Red Strip (<= 30%)](./11-low-battery-strip/)
* **Problem:** Low battery notifications are easy to miss while focused or fullscreen.
* **Fix:** Adds an Omarchy shell service plugin (`afnan.low-battery-strip`) that displays a click-through 2px red border strip around all four edges of the screen when discharging at `<= 30%` (steady at `21%–30%`, slow fade at `11%–20%`, fast flashing at `0%–10%`), disappearing immediately when plugged in or above 30%.
* **Key Files:**
  * `afnan.low-battery-strip/` -> `~/.config/omarchy/plugins/afnan.low-battery-strip/`

### [12. Enable Gemini in Chrome (`Alt + G`)](./12-chrome-gemini/)
* **Problem:** Gemini in Chrome (Glic) is disabled on Linux / unsupported regions by default.
* **Fix:** Adds `Glic,GlicSidePanel` to `~/.config/chrome-flags.conf` and patches `~/.config/google-chrome/Local State` (`variations_country = "us"`, `is_glic_eligible = true`, `glic.launcher_enabled = true`) so you can press `Alt + G` in Chrome.
* **Key Files:**
  * `chrome-flags.conf` -> `~/.config/chrome-flags.conf`
  * `Local State` -> `~/.config/google-chrome/Local State`

### [13. Media Player Bar Widget (`omarchy.media`)](./13-media-bar-widget/)
* **Problem:** Omarchy's built-in `omarchy.media` widget is disabled by default.
* **Fix:** Enables `omarchy.media` and places it on the right side of the workspaces/tabs (after `afnan.ram-usage` / `omarchy.workspaces`) for play/pause, next/previous, and popup media controls.

---

## 🔄 How to Revert
Every directory includes an automated `revert.sh` script to cleanly undo changes:
```bash
./01-chrome-fullscreen-fix/revert.sh
./02-chrome-gpu-acceleration/revert.sh
./03-touchpad-settings/revert.sh
./04-display-scaling/revert.sh
./05-boot-parameters-fix/revert.sh
./06-ram-usage-bar-widget/revert.sh
./07-numlock-off-by-default/revert.sh
./08-mobile-hotspot/revert.sh
./09-elegant-cursor/revert.sh
./10-print-doubletap-ocr/revert.sh
./11-low-battery-strip/revert.sh
./12-chrome-gemini/revert.sh
./13-media-bar-widget/revert.sh
```
