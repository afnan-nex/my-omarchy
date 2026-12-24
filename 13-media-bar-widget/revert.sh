#!/bin/bash
set -euo pipefail

echo "==> Disabling omarchy.media plugin..."
omarchy plugin disable omarchy.media >/dev/null 2>&1 || true

echo "✅ Media bar widget disabled."
