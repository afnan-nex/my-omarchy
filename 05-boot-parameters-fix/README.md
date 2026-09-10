# 05 - Boot Parameters for Keyboard & Touchpad Fix

## Problem
On various laptop architectures and motherboards, the internal PS/2 / i8042 keyboard and trackpad controller fails to initialize during early boot kernel handoff. Symptoms include:
- Built-in keyboard not responding after bootloader handoff.
- Touchpad dead or intermittent on startup.
- Having to reboot repeatedly or manually edit the boot entry each time in Limine/GRUB edit mode.

## Solution
Passing kernel parameters to the Linux kernel stabilizes the i8042 controller:
- `i8042.noloop=1`: Disables the controller's internal loopback test mode during probing, preventing controller lockups.
- `i8042.nomux=1`: Disables active multiplexing support on the PS/2 controller, which bypasses broken ACPI multiplexing implementations.

In Omarchy (which uses the Limine bootloader), these parameters are permanently persisted by placing a drop-in file into `/etc/limine-entry-tool.d/i8042.conf` and updating `/etc/kernel/cmdline`.

---

## ⚡ Quick Shortcut (One-Command)

Run from the repository root:
```bash
./05-boot-parameters-fix/apply.sh
```

To revert:
```bash
./05-boot-parameters-fix/revert.sh
```

---

## 🛠️ Manual Instructions

1. Create `/etc/limine-entry-tool.d/i8042.conf`:
   ```bash
   sudo mkdir -p /etc/limine-entry-tool.d
   echo 'KERNEL_CMDLINE[default]+=" i8042.noloop=1 i8042.nomux=1"' | sudo tee /etc/limine-entry-tool.d/i8042.conf
   ```

2. Add to `/etc/kernel/cmdline`:
   Append `i8042.noloop=1 i8042.nomux=1` to the end of the cmdline in `/etc/kernel/cmdline`.

3. Reboot your system and verify active parameters:
   ```bash
   cat /proc/cmdline
   ```
