#!/bin/bash
set -euo pipefail

INPUT_FILE="$HOME/.config/hypr/input.lua"
BEGIN_MARKER="-- BEGIN my-omarchy 03-touchpad-gestures"
END_MARKER="-- END my-omarchy 03-touchpad-gestures"

mkdir -p "$HOME/.config/hypr"
if [ ! -f "$INPUT_FILE" ]; then
  if [ -f "/usr/share/omarchy/config/hypr/input.lua" ]; then
    cp "/usr/share/omarchy/config/hypr/input.lua" "$INPUT_FILE"
  else
    touch "$INPUT_FILE"
  fi
fi

echo "==> Backing up $INPUT_FILE..."
cp "$INPUT_FILE" "${INPUT_FILE}.bak.$(date +%s)"

if grep -q "natural_scroll" "$INPUT_FILE"; then
  echo "==> Updating natural_scroll in $INPUT_FILE..."
  sed -i 's/natural_scroll = false/natural_scroll = true/g' "$INPUT_FILE"
else
  echo "==> Inserting touchpad natural scroll override..."
  cat << 'SNIPPET' >> "$INPUT_FILE"

hl.config({
  input = {
    sensitivity = 1.0,
    touchpad = {
      natural_scroll = true,
      drag_lock = 0,
    },
  },
})
SNIPPET
fi

GESTURES_SNIPPET=$(cat << 'SNIPPET'
-- BEGIN my-omarchy 03-touchpad-gestures
-- Enable sliding workspace animations so 3-finger swipes visually slide workspaces.
hl.animation({ leaf = "workspaces", enabled = true, speed = 3, bezier = "easeOutQuint", style = "slide" })
hl.config({
  gestures = {
    workspace_swipe_use_r = true, -- include empty workspaces (e.g. 1, 2, 3, 4, 5) instead of skipping them
  },
})

-- Three-finger horizontal swipe: live-slide between workspaces under your fingers.
hl.gesture({ fingers = 3, direction = "left", action = "unset" })
hl.gesture({ fingers = 3, direction = "right", action = "unset" })
hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

-- Three fingers up: full screen the window, exactly like SUPER + F (it fills
-- the screen over the bar and gaps, while the window keeps its own UI).
-- Three fingers down: leave full screen.
hl.gesture({ fingers = 3, direction = "up", action = "unset" })
hl.gesture({ fingers = 3, direction = "down", action = "unset" })
hl.gesture({ fingers = 3, direction = "up", action = function()
  hl.dispatch(hl.dsp.window.fullscreen_state({ internal = 2, client = 0 }))
end })
hl.gesture({ fingers = 3, direction = "down", action = function()
  hl.dispatch(hl.dsp.window.fullscreen_state({ internal = 0, client = 0 }))
end })

-- Three-finger tap (copy, SUPER + C), four-finger tap (paste, SUPER + V via EdgeMotion daemon),
-- and three-finger pinch in (clipboard history).
do
  local function universal_clipboard(key)
    local mods = "CTRL"
    local win = hl.get_active_window()
    for _, tag in ipairs((win and win.tags) or {}) do
      if tag:gsub("%*$", "") == "terminal" then
        mods = "CTRL SHIFT"
        break
      end
    end
    hl.dispatch(hl.dsp.send_key_state({ mods = mods, key = key, state = "down" }))
    hl.timer(function()
      hl.dispatch(hl.dsp.send_key_state({ mods = mods, key = key, state = "up" }))
    end, { timeout = 50, type = "oneshot" })
  end

  local touchpads = {}
  for _, dev in ipairs(hl.get_devices()) do
    local name = (dev.name or ""):lower()
    if name:find("touchpad", 1, true) or name:find("trackpad", 1, true) then
      table.insert(touchpads, dev.name)
    end
  end
  if #touchpads > 0 then
    hl.bind("mouse:274", function() universal_clipboard("C") end, {
      device = { inclusive = true, list = touchpads },
    })
  end

  local paste = (o and o.universal_paste) or function() universal_clipboard("V") end
  hl.bind("mouse:279", paste, {
    device = { inclusive = true, list = { "touchpad-edgemotion-virtual-mouse" } },
  })

  -- One finger resting + two other fingers double-tap -> close window (SUPER + W).
  hl.bind("mouse:276", hl.dsp.window.close(), {
    device = { inclusive = true, list = { "touchpad-edgemotion-virtual-mouse" } },
  })

  -- Five-finger tap -> open Omarchy menu (SUPER + SPACE).
  hl.bind("mouse:275", function() hl.dispatch(hl.dsp.global("omarchy:menu.root")) end, {
    device = { inclusive = true, list = { "touchpad-edgemotion-virtual-mouse" } },
  })

  -- Three-finger hold (600ms) -> Select all (SUPER + A / CTRL + A).
  hl.bind("mouse:277", function()
    hl.dispatch(hl.dsp.send_key_state({ mods = "CTRL", key = "A", state = "down" }))
    hl.timer(function()
      hl.dispatch(hl.dsp.send_key_state({ mods = "CTRL", key = "A", state = "up" }))
    end, { timeout = 50, type = "oneshot" })
  end, {
    device = { inclusive = true, list = { "touchpad-edgemotion-virtual-mouse" } },
  })

  hl.gesture({ fingers = 3, direction = "pinchin", action = function() hl.dispatch(hl.dsp.global("omarchy:panel.omarchy.clipboard")) end })
end

-- Four fingers up and down: continuous Windows-style volume control with the Omarchy OSD.
hl.gesture({ fingers = 4, direction = "down", action = "unset" })
do
  local volume_acc = 0
  local step_px = 15 -- pixels of vertical drag per 5% volume step (~300px for 0-100%)

  hl.gesture({
    fingers = 4,
    direction = "vertical",
    action = {
      start = function()
        volume_acc = 0
      end,
      update = function(ev)
        if not ev or not ev.delta then return end
        volume_acc = volume_acc + ev.delta.y
        local steps = 0
        while volume_acc <= -step_px and steps < 5 do
          hl.dispatch(hl.dsp.global("omarchy:audio.raise"))
          volume_acc = volume_acc + step_px
          steps = steps + 1
        end
        while volume_acc >= step_px and steps < 5 do
          hl.dispatch(hl.dsp.global("omarchy:audio.lower"))
          volume_acc = volume_acc - step_px
          steps = steps + 1
        end
      end,
      finish = function()
        volume_acc = 0
      end,
    },
  })
end

-- Five fingers up and down: continuous brightness control with the Omarchy OSD.
do
  local brightness_acc = 0
  local step_px = 15 -- pixels of vertical drag per 5% brightness step (~300px for 0-100%)

  hl.gesture({
    fingers = 5,
    direction = "vertical",
    action = {
      start = function()
        brightness_acc = 0
      end,
      update = function(ev)
        if not ev or not ev.delta then return end
        brightness_acc = brightness_acc + ev.delta.y
        local steps = 0
        while brightness_acc <= -step_px and steps < 5 do
          hl.dispatch(hl.dsp.global("omarchy:brightness.raise"))
          brightness_acc = brightness_acc + step_px
          steps = steps + 1
        end
        while brightness_acc >= step_px and steps < 5 do
          hl.dispatch(hl.dsp.global("omarchy:brightness.lower"))
          brightness_acc = brightness_acc - step_px
          steps = steps + 1
        end
      end,
      finish = function()
        brightness_acc = 0
      end,
    },
  })
end
-- END my-omarchy 03-touchpad-gestures
SNIPPET
)

if grep -qF -- "$BEGIN_MARKER" "$INPUT_FILE"; then
  echo "==> Updating existing 3 & 4 finger gesture block in $INPUT_FILE..."
  sed -i "/^${BEGIN_MARKER}$/,/^${END_MARKER}$/d" "$INPUT_FILE"
  printf '\n%s\n' "$GESTURES_SNIPPET" >> "$INPUT_FILE"
elif grep -q 'omarchy:audio\.raise' "$INPUT_FILE" || grep -q 'omarchy:menu\.root' "$INPUT_FILE"; then
  echo "==> Custom 3 & 4 finger gestures already present in $INPUT_FILE. Skipping append to avoid duplicates."
else
  echo "==> Appending 3 & 4 finger gestures to $INPUT_FILE..."
  printf '\n%s\n' "$GESTURES_SNIPPET" >> "$INPUT_FILE"
fi

if command -v hyprctl >/dev/null 2>&1; then
  echo "==> Reloading Hyprland..."
  hyprctl reload >/dev/null 2>&1 || true
fi

echo "✅ Touchpad natural scroll and 3 & 4 finger gestures applied successfully!"
