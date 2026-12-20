#!/bin/bash
set -euo pipefail

CHROME_DIR="$HOME/.config/google-chrome"
LOCAL_STATE="$CHROME_DIR/Local State"
FLAGS_FILE="$HOME/.config/chrome-flags.conf"
KILL_CHROME=0

if [ "${1:-}" = "--kill" ]; then
  KILL_CHROME=1
fi

if pgrep -x chrome >/dev/null 2>&1 || pgrep -f "/opt/google/chrome/chrome" >/dev/null 2>&1; then
  if [ "$KILL_CHROME" -eq 1 ]; then
    echo "==> Closing running Google Chrome instances..."
    pkill -TERM -x chrome 2>/dev/null || pkill -TERM -f "/opt/google/chrome/chrome" 2>/dev/null || true
    for _ in $(seq 1 20); do
      pgrep -x chrome >/dev/null 2>&1 || pgrep -f "/opt/google/chrome/chrome" >/dev/null 2>&1 || break
      sleep 0.25
    done
  else
    echo "⚠️  Google Chrome is currently running and will overwrite Local State on exit."
    echo "   Close Chrome first, then re-run this script (or pass --kill)."
    exit 1
  fi
fi

# Ensure Glic flag is present in chrome-flags.conf (idempotent)
if [ -f "$FLAGS_FILE" ]; then
  cp "$FLAGS_FILE" "${FLAGS_FILE}.bak.$(date +%s)"
  if grep -q '^--enable-features=' "$FLAGS_FILE"; then
    python3 - "$FLAGS_FILE" << 'PYEOF'
import sys
path = sys.argv[1]
lines = open(path, "r").read().splitlines()
out = []
for line in lines:
    if line.startswith("--enable-features="):
        feats = [f for f in line.split("=", 1)[1].split(",") if f]
        for needed in ("Glic", "GlicSidePanel"):
            if needed not in feats:
                feats.append(needed)
        out.append("--enable-features=" + ",".join(feats))
    else:
        out.append(line)
open(path, "w").write("\n".join(out) + "\n")
PYEOF
  else
    printf '\n--enable-features=Glic,GlicSidePanel\n' >> "$FLAGS_FILE"
  fi
else
  printf '%s\n' "--enable-features=Glic,GlicSidePanel" > "$FLAGS_FILE"
fi
echo "==> Updated $FLAGS_FILE with Glic,GlicSidePanel."

if [ ! -f "$LOCAL_STATE" ]; then
  echo "⚠️  $LOCAL_STATE not found. Launch Google Chrome once, close it, and re-run."
  exit 1
fi

BACKUP="${LOCAL_STATE}.bak.$(date +%s)"
cp "$LOCAL_STATE" "$BACKUP"
echo "==> Backed up Local State to $BACKUP"

python3 - "$LOCAL_STATE" << 'PYEOF'
import json, sys

path = sys.argv[1]
with open(path, "r", encoding="utf-8") as f:
    data = json.load(f)

data["variations_country"] = "us"
if "variations_safe_seed_session_consistency_country" in data:
    data["variations_safe_seed_session_consistency_country"] = "us"

perm = data.get("variations_permanent_consistency_country")
if isinstance(perm, list) and len(perm) >= 2:
    perm[1] = "us"
    data["variations_permanent_consistency_country"] = perm

cache = data.get("profile", {}).get("info_cache", {})
for prof, info in cache.items():
    if isinstance(info, dict):
        info["is_glic_eligible"] = True

browser = data.setdefault("browser", {})
labs = browser.get("enabled_labs_experiments")
if not isinstance(labs, list):
    labs = []
for exp in ("glic@1", "glic-side-panel@1"):
    if exp not in labs:
        labs.append(exp)
browser["enabled_labs_experiments"] = labs

glic = data.setdefault("glic", {})
glic.setdefault("default_hotkey_scope", 2)
glic["launcher_enabled"] = True

with open(path, "w", encoding="utf-8") as f:
    json.dump(data, f, separators=(",", ":"))
print("==> Updated Local State for Gemini in Chrome (Glic) across", len(cache), "profile(s).")
PYEOF

echo "✅ Gemini in Chrome enabled! Relaunch Chrome and press Alt+G (check chrome://settings/ai if needed)."
