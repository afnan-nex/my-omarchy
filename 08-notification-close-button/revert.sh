#!/bin/bash
set -euo pipefail

USER_NAME="${USER:-$(id -un)}"
PLUGIN_ID="${USER_NAME}.notifications"

echo "==> Disabling $PLUGIN_ID and re-enabling default omarchy.notifications..."
omarchy plugin disable "$PLUGIN_ID" >/dev/null 2>&1 || true
omarchy plugin enable "omarchy.notifications" >/dev/null 2>&1 || true

echo "==> Restarting Omarchy shell..."
omarchy restart shell >/dev/null 2>&1 || true

echo "✅ Reverted to default Omarchy notifications."
