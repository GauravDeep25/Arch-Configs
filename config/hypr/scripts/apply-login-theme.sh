#!/usr/bin/env bash
set -euo pipefail

# Resolve the target user's home directory even when invoked via sudo
TARGET_USER="${SUDO_USER:-$USER}"
TARGET_HOME="$(getent passwd "$TARGET_USER" | cut -d: -f6)"
BUNDLE_DIR="$TARGET_HOME/.local/share/hypr-login"

if [ "$EUID" -ne 0 ]; then
    python3 "$TARGET_HOME/.config/hypr/scripts/sync-login-theme.py"
    exec sudo "$0" "$@"
fi

# Refresh bundle as the user first so latest wal colors & wallpaper are included
sudo -u "$TARGET_USER" python3 "$TARGET_HOME/.config/hypr/scripts/sync-login-theme.py"

install -d -m 755 /usr/share/themes/HyprWal /usr/share/themes/HyprWal/gtk-3.0 /usr/share/backgrounds /usr/share/pixmaps
install -m 644 "$BUNDLE_DIR/HyprWal/gtk-3.0/gtk.css" /usr/share/themes/HyprWal/gtk-3.0/gtk.css

if [ -f "$BUNDLE_DIR/wallpaper.jpg" ]; then
    install -m 644 "$BUNDLE_DIR/wallpaper.jpg" /usr/share/backgrounds/hypr-login.jpg
fi

if [ -f "$BUNDLE_DIR/avatar.jpg" ]; then
    install -m 644 "$BUNDLE_DIR/avatar.jpg" /usr/share/pixmaps/hypr-login-avatar.jpg
fi

if [ -f /etc/lightdm/lightdm-gtk-greeter.conf ] && [ ! -f /etc/lightdm/lightdm-gtk-greeter.conf.bak ]; then
    cp -a /etc/lightdm/lightdm-gtk-greeter.conf /etc/lightdm/lightdm-gtk-greeter.conf.bak
fi

install -m 644 "$BUNDLE_DIR/lightdm-gtk-greeter.conf" /etc/lightdm/lightdm-gtk-greeter.conf
echo "Applied HyprWal theme to LightDM GTK Greeter."
