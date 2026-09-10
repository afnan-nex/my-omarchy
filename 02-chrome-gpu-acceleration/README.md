# 02 - Chrome & Chromium GPU Acceleration & Hardware Video Decode

## Problem
By default on Linux / Wayland, Chrome and Chromium often default to software rendering, software rasterization, and CPU-based video decoding. This leads to:
- High CPU usage when watching YouTube or high-resolution video streams.
- Dropped frames and stuttering during webpage scrolling.
- Laptop overheating and battery drain.

## Solution
This configuration enables full hardware GPU acceleration, Vulkan backend rendering, and VA-API hardware video decode/encode for Google Chrome and Chromium.

### Flags Explained:
- `--ozone-platform=wayland` & `--ozone-platform-hint=wayland`: Runs Chrome natively under Wayland without XWayland translation.
- `--ignore-gpu-blocklist`: Disables Chrome's internal GPU blacklist for Linux drivers.
- `--enable-gpu-rasterization`: Uses the GPU rather than CPU cores to rasterize 2D web content.
- `--enable-zero-copy`: Shares memory buffers directly between the compositor and video/graphics drivers to avoid costly memory copies.
- `--use-angle=vulkan`: Uses the Vulkan backend for ANGLE (Almost Native Graphics Layer Engine), providing high rendering performance on Wayland.
- `--enable-features=...,CanvasOopRasterization,VaapiVideoDecoder,VaapiVideoEncode,VaapiVideoDecodeLinuxGL`: Enables out-of-process 2D canvas rasterization and native Linux VA-API hardware video decode and encode.

---

## ⚡ Quick Shortcut (One-Command)

Run from the repository root:
```bash
./02-chrome-gpu-acceleration/apply.sh
```

To revert to Omarchy defaults:
```bash
./02-chrome-gpu-acceleration/revert.sh
```

---

## 🛠️ Manual Instructions

1. Copy `chrome-flags.conf` to `~/.config/chrome-flags.conf` and `~/.config/chromium-flags.conf`:
   ```bash
   cp chrome-flags.conf ~/.config/chrome-flags.conf
   cp chrome-flags.conf ~/.config/chromium-flags.conf
   ```

2. Symlink Google Chrome configuration:
   ```bash
   ln -sfn ~/.config/chrome-flags.conf ~/.config/google-chrome-flags.conf
   ln -sfn ~/.config/chrome-flags.conf ~/.config/google-chrome-stable-flags.conf
   ```

3. Restart your browser.

4. Open `chrome://gpu` in Chrome:
   - **Rasterization:** Hardware accelerated
   - **Video Decode:** Hardware accelerated
   - **Vulkan:** Enabled
