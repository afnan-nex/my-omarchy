#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
THEME_NAME="Elegant-Dark"
CURSOR_SIZE=24
ICONS_DIR="$HOME/.local/share/icons"
TARGET_THEME_DIR="$ICONS_DIR/$THEME_NAME"
DEFAULT_ICON_DIR="$HOME/.icons/default"
LOOKNFEEL_FILE="$HOME/.config/hypr/looknfeel.lua"
BEGIN_MARKER="-- BEGIN my-omarchy 09-elegant-cursor"
END_MARKER="-- END my-omarchy 09-elegant-cursor"

echo "==> Installing $THEME_NAME cursor theme to $TARGET_THEME_DIR..."
mkdir -p "$ICONS_DIR"
rm -rf "$TARGET_THEME_DIR"
cp -a "$SCRIPT_DIR/$THEME_NAME" "$TARGET_THEME_DIR"

echo "==> Setting fallback default cursor theme in $DEFAULT_ICON_DIR/index.theme..."
mkdir -p "$DEFAULT_ICON_DIR"
if [ -f "$DEFAULT_ICON_DIR/index.theme" ] && ! grep -q "Inherits=$THEME_NAME" "$DEFAULT_ICON_DIR/index.theme"; then
  cp "$DEFAULT_ICON_DIR/index.theme" "$DEFAULT_ICON_DIR/index.theme.bak.$(date +%s)"
fi
cat << EOF > "$DEFAULT_ICON_DIR/index.theme"
[Icon Theme]
Inherits=$THEME_NAME
EOF

update_gtk_ini() {
  local ini_file="$1"
  mkdir -p "$(dirname "$ini_file")"
  if [ ! -f "$ini_file" ]; then
    cat << EOF > "$ini_file"
[Settings]
gtk-cursor-theme-name=$THEME_NAME
gtk-cursor-theme-size=$CURSOR_SIZE
EOF
    return
  fi

  cp "$ini_file" "${ini_file}.bak.$(date +%s)"
  if ! grep -q '^\[Settings\]' "$ini_file"; then
    printf '\n[Settings]\n' >> "$ini_file"
  fi
  if grep -q '^gtk-cursor-theme-name=' "$ini_file"; then
    sed -i "s/^gtk-cursor-theme-name=.*/gtk-cursor-theme-name=$THEME_NAME/" "$ini_file"
  else
    sed -i "/^\[Settings\]/a gtk-cursor-theme-name=$THEME_NAME" "$ini_file"
  fi
  if grep -q '^gtk-cursor-theme-size=' "$ini_file"; then
    sed -i "s/^gtk-cursor-theme-size=.*/gtk-cursor-theme-size=$CURSOR_SIZE/" "$ini_file"
  else
    sed -i "/^\[Settings\]/a gtk-cursor-theme-size=$CURSOR_SIZE" "$ini_file"
  fi
}

echo "==> Updating GTK cursor settings..."
update_gtk_ini "$HOME/.config/gtk-3.0/settings.ini"
update_gtk_ini "$HOME/.config/gtk-4.0/settings.ini"

if command -v gsettings >/dev/null 2>&1; then
  echo "==> Updating GNOME/GTK gsettings cursor theme..."
  gsettings set org.gnome.desktop.interface cursor-theme "$THEME_NAME" >/dev/null 2>&1 || true
  gsettings set org.gnome.desktop.interface cursor-size "$CURSOR_SIZE" >/dev/null 2>&1 || true
fi

mkdir -p "$HOME/.config/hypr"
if [ ! -f "$LOOKNFEEL_FILE" ]; then
  if [ -f "/usr/share/omarchy/config/hypr/looknfeel.lua" ]; then
    cp "/usr/share/omarchy/config/hypr/looknfeel.lua" "$LOOKNFEEL_FILE"
  else
    touch "$LOOKNFEEL_FILE"
  fi
fi

echo "==> Updating Hyprland cursor environment in $LOOKNFEEL_FILE..."
cp "$LOOKNFEEL_FILE" "${LOOKNFEEL_FILE}.bak.$(date +%s)"
if grep -qF -- "$BEGIN_MARKER" "$LOOKNFEEL_FILE"; then
  sed -i "/^${BEGIN_MARKER}$/,/^${END_MARKER}$/d" "$LOOKNFEEL_FILE"
fi

cat << EOF >> "$LOOKNFEEL_FILE"

$BEGIN_MARKER
hl.env("XCURSOR_THEME", "$THEME_NAME")
hl.env("HYPRCURSOR_THEME", "$THEME_NAME")
hl.env("XCURSOR_SIZE", "$CURSOR_SIZE")
hl.env("HYPRCURSOR_SIZE", "$CURSOR_SIZE")
$END_MARKER
EOF

if command -v hyprctl >/dev/null 2>&1; then
  echo "==> Reloading Hyprland and applying cursor live..."
  hyprctl reload >/dev/null 2>&1 || true
  hyprctl setcursor "$THEME_NAME" "$CURSOR_SIZE" >/dev/null 2>&1 || true
fi

echo "✅ $THEME_NAME cursor theme applied successfully!"
