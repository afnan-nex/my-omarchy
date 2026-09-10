#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Helper for privileged commands
run_root() {
  if [ "$(id -u)" -eq 0 ]; then
    "$@"
  elif command -v sudo >/dev/null 2>&1 && [ -t 0 ]; then
    sudo "$@"
  elif command -v pkexec >/dev/null 2>&1; then
    pkexec "$@"
  else
    echo "Error: Need root privileges to apply kernel boot parameters." >&2
    exit 1
  fi
}

echo "==> Creating drop-in config in /etc/limine-entry-tool.d/..."
run_root mkdir -p /etc/limine-entry-tool.d
run_root cp "$SCRIPT_DIR/i8042.conf" /etc/limine-entry-tool.d/i8042.conf

if [ -f /etc/kernel/cmdline ]; then
  if ! grep -q "i8042.noloop=1" /etc/kernel/cmdline; then
    echo "==> Appending parameters to /etc/kernel/cmdline..."
    run_root bash -c 'echo -n " i8042.noloop=1 i8042.nomux=1" >> /etc/kernel/cmdline'
  fi
fi

if [ -f /boot/limine.conf ]; then
  echo "==> Updating /boot/limine.conf if needed..."
  run_root python3 -c '
with open("/boot/limine.conf", "r") as f:
    content = f.read()
if "i8042.noloop=1" not in content:
    content = content.replace("splash loglevel=0", "splash i8042.noloop=1 i8042.nomux=1 loglevel=0")
    with open("/boot/limine.conf", "w") as f:
        f.write(content)
' 2>/dev/null || true
fi

echo "✅ Boot parameters configured successfully!"
echo "👉 After next reboot, verify with: cat /proc/cmdline"
