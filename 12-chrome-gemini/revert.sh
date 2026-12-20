#!/bin/bash
set -euo pipefail

CHROME_DIR="$HOME/.config/google-chrome"
LOCAL_STATE="$CHROME_DIR/Local State"
FLAGS_FILE="$HOME/.config/chrome-flags.conf"

if pgrep -x chrome >/dev/null 2>&1 || pgrep -f "/opt/google/chrome/chrome" >/dev/null 2>&1; then
  echo "⚠️  Close Google Chrome first before reverting Local State."
  exit 1
fi

if [ -f "$FLAGS_FILE" ]; then
  cp "$FLAGS_FILE" "${FLAGS_FILE}.bak.$(date +%s)"
  python3 - "$FLAGS_FILE" << 'PYEOF'
import sys
path = sys.argv[1]
lines = open(path, "r").read().splitlines()
out = []
for line in lines:
    if line.startswith("--enable-features="):
        feats = [f for f in line.split("=", 1)[1].split(",") if f and f not in ("Glic", "GlicSidePanel")]
        if feats:
            out.append("--enable-features=" + ",".join(feats))
    else:
        out.append(line)
open(path, "w").write("\n".join(out) + "\n")
PYEOF
  echo "==> Removed Glic,GlicSidePanel from $FLAGS_FILE."
fi

if [ -f "$LOCAL_STATE" ]; then
  cp "$LOCAL_STATE" "${LOCAL_STATE}.bak.$(date +%s)"
  python3 - "$LOCAL_STATE" << 'PYEOF'
import json, sys

path = sys.argv[1]
with open(path, "r", encoding="utf-8") as f:
    data = json.load(f)

cache = data.get("profile", {}).get("info_cache", {})
for info in cache.values():
    if isinstance(info, dict) and "is_glic_eligible" in info:
        info["is_glic_eligible"] = False

browser = data.get("browser", {})
labs = browser.get("enabled_labs_experiments")
if isinstance(labs, list):
    labs = [e for e in labs if e not in ("glic@1", "glic-side-panel@1")]
    browser["enabled_labs_experiments"] = labs

glic = data.get("glic", {})
if isinstance(glic, dict):
    glic["launcher_enabled"] = False

with open(path, "w", encoding="utf-8") as f:
    json.dump(data, f, separators=(",", ":"))
PYEOF
  echo "==> Disabled Glic eligibility in $LOCAL_STATE."
fi

echo "✅ Reverted Gemini in Chrome (Glic) settings."
