#!/bin/bash
set -euo pipefail

run_root() {
  if [ "$(id -u)" -eq 0 ]; then
    "$@"
  elif command -v sudo >/dev/null 2>&1 && [ -t 0 ]; then
    sudo "$@"
  elif command -v pkexec >/dev/null 2>&1; then
    pkexec "$@"
  else
    echo "Error: Need root privileges." >&2
    exit 1
  fi
}

echo "==> Removing /etc/limine-entry-tool.d/i8042.conf..."
run_root rm -f /etc/limine-entry-tool.d/i8042.conf

if [ -f /etc/kernel/cmdline ]; then
  echo "==> Removing parameters from /etc/kernel/cmdline..."
  run_root sed -i 's/ i8042\.noloop=1 i8042\.nomux=1//g' /etc/kernel/cmdline
fi

echo "✅ Boot parameters reverted."
