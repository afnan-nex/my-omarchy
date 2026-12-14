#!/bin/bash
set -euo pipefail

THEME_NAME="Elegant-Dark"
DEFAULT_THEME="Adwaita"
CURSOR_SIZE=24
TARGET_THEME_DIR="$HOME/.local/share/icons/$THEME_NAME"
DEFAULT_ICON_FILE="$HOME/.icons/default/index.theme"
LOOKNFEEL_FILE="$HOME/.config/hypr/looknfeel.lua"
BEGIN_MARKER="-- BEGIN my-omarchy 09-elegant-cursor"
END_MARKER="-- END my-omarchy 09-elegant-cursor"

echo "==> Removing $TARGET_THEME_DIR..."
rm -rf "$TARGET_THEME_DIR"

if [ -f "$DEFAULT_ICON_FILE" ] && grep -q "Inherits=$THEME_NAME" "$DEFAULT_ICON_FILE"; then
  echo "==> Reverting $DEFAULT_ICON_FILE..."
  rm -f "$DEFAULT_ICON_FILE"
fi

for ini_file in "$HOME/.config/gtk-3.0/settings.ini" "$HOME/.config/gtk-4.0/settings.ini"; do
  if [ -f "$ini_file" ] && grep -q "gtk-cursor-theme-name=$THEME_NAME" "$ini_file"; then
    cp "$ini_file" "${ini_file}.bak.$(date +%s)"
    sed -i "/^gtk-cursor-theme-name=$THEME_NAME$/d" "$ini_file"
  fi
done

if command -v gsettings >/dev/null 2>&1; then
  echo "==> Resetting GNOME/GTK gsettings cursor theme..."
  gsettings reset org.gnome.desktop.interface cursor-theme >/dev/null 2>&1 || true
  gsettings reset org.gnome.desktop.interface cursor-size >/dev/null 2>&1 || true
fi

if [ -f "$LOOKNFEEL_FILE" ] && grep -qF -- "$BEGIN_MARKER" "$LOOKNFEEL_FILE"; then
  echo "==> Removing cursor environment block from $LOOKNFEEL_FILE..."
  cp "$LOOKNFEEL_FILE" "${LOOKNFEEL_FILE}.bak.$(date +%s)"
  sed -i "/^${BEGIN_MARKER}$/,/^${END_MARKER}$/d" "$LOOKNFEEL_FILE"
fi

if command -v hyprctl >/dev/null 2>&1; then
  echo "==> Reloading Hyprland and restoring $DEFAULT_THEME cursor..."
  hyprctl reload >/dev/null 2>&1 || true
  hyprctl setcursor "$DEFAULT_THEME" "$CURSOR_SIZE" >/dev/null 2>&1 || true
fi

echo "✅ Reverted cursor theme to $DEFAULT_THEME."
