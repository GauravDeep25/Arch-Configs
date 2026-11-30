#!/usr/bin/env bash
set -euo pipefail

REPO_URL="https://github.com/GauravDeep25/Arch-Configs.git"
REPO_BRANCH="main"
DEFAULT_WALLPAPER="wallhaven-5yyj69_1920x1080.png"

DO_DEPS=1
DO_CONFIGS=1
DO_THEME=1
DO_BACKUP=1
WITH_LOGIN_THEME=0
TMP_CLONE_DIR=""

log()  { printf '\033[1;34m[Arch-Configs]\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[Warning]\033[0m %s\n' "$*" >&2; }
err()  { printf '\033[1;31m[Error]\033[0m %s\n' "$*" >&2; }

cleanup() {
  if [[ -n "$TMP_CLONE_DIR" && -d "$TMP_CLONE_DIR" ]]; then
    rm -rf "$TMP_CLONE_DIR"
  fi
}
trap cleanup EXIT

usage() {
  cat <<'EOF'
Usage: install.sh [OPTIONS]

Options:
  --deps-only         Only install Arch + AUR packages and enable services
  --configs-only      Only backup & install ~/.config and wallpapers
  --theme-only        Only generate pywal16 palette, blurred lockscreen, and reload theme
  --with-login-theme  Also apply HyprWal theme to LightDM GTK Greeter (requires LightDM)
  --no-backup         Skip backing up existing ~/.config directories
  -h, --help          Show this help message
EOF
}

for arg in "$@"; do
  case "$arg" in
    --deps-only)        DO_DEPS=1; DO_CONFIGS=0; DO_THEME=0 ;;
    --configs-only)     DO_DEPS=0; DO_CONFIGS=1; DO_THEME=0 ;;
    --theme-only)       DO_DEPS=0; DO_CONFIGS=0; DO_THEME=1 ;;
    --with-login-theme) WITH_LOGIN_THEME=1 ;;
    --no-backup)        DO_BACKUP=0 ;;
    -h|--help)          usage; exit 0 ;;
    *)                  err "Unknown option: $arg"; usage; exit 1 ;;
  esac
done

if [[ ! -f /etc/arch-release ]]; then
  err "This installer supports Arch Linux (or Arch-based distributions with pacman)."
  exit 1
fi

if [[ "$EUID" -eq 0 ]]; then
  err "Do not run this script as root. Run as your normal user (sudo will be used where needed)."
  exit 1
fi

resolve_source_dir() {
  local script_path="${BASH_SOURCE[0]:-}"
  if [[ -n "$script_path" && -f "$script_path" ]]; then
    local candidate
    candidate="$(cd "$(dirname "$script_path")" && pwd)"
    if [[ -d "$candidate/config" && -d "$candidate/wallpapers" ]]; then
      echo "$candidate"
      return 0
    fi
  fi

  if [[ -d "$PWD/config" && -d "$PWD/wallpapers" ]]; then
    echo "$PWD"
    return 0
  fi

  log "Bootstrapping repository from $REPO_URL..."
  if ! command -v git >/dev/null 2>&1; then
    sudo pacman -S --needed --noconfirm git
  fi
  TMP_CLONE_DIR="$(mktemp -d)"
  git clone --depth 1 --branch "$REPO_BRANCH" "$REPO_URL" "$TMP_CLONE_DIR"
  echo "$TMP_CLONE_DIR"
}

ensure_aur_helper() {
  if command -v yay >/dev/null 2>&1; then
    echo "yay"
    return 0
  fi
  if command -v paru >/dev/null 2>&1; then
    echo "paru"
    return 0
  fi

  log "No AUR helper found; installing yay-bin..."
  local aur_tmp
  aur_tmp="$(mktemp -d)"
  git clone --depth 1 https://aur.archlinux.org/yay-bin.git "$aur_tmp/yay-bin"
  (cd "$aur_tmp/yay-bin" && makepkg -si --noconfirm)
  rm -rf "$aur_tmp"
  echo "yay"
}

install_deps() {
  log "Refreshing package database and installing official Arch packages..."
  sudo pacman -Syu --needed --noconfirm \
    hyprland \
    hyprlock \
    hypridle \
    xdg-desktop-portal-hyprland \
    polkit-kde-agent \
    qt5-wayland \
    qt6-wayland \
    kvantum \
    uwsm \
    quickshell \
    waybar \
    rofi \
    dunst \
    kitty \
    dolphin \
    cava \
    fastfetch \
    btop \
    imagemagick \
    grim \
    slurp \
    playerctl \
    upower \
    power-profiles-daemon \
    brightnessctl \
    networkmanager \
    network-manager-applet \
    bluez \
    bluez-utils \
    pipewire \
    pipewire-alsa \
    pipewire-jack \
    pipewire-pulse \
    wireplumber \
    ttf-jetbrains-mono-nerd \
    ttf-jetbrains-mono \
    otf-atkinsonhyperlegiblemono-nerd \
    otf-font-awesome \
    woff2-font-awesome \
    papirus-icon-theme \
    noto-fonts \
    noto-fonts-emoji \
    git \
    base-devel \
    curl \
    wget \
    unzip \
    python

  local aur_helper
  aur_helper="$(ensure_aur_helper)"
  log "Installing AUR packages via $aur_helper (awww-git, python-pywal16, bibata-cursor-theme)..."
  "$aur_helper" -S --needed --noconfirm awww-git python-pywal16 bibata-cursor-theme

  log "Enabling core system services (NetworkManager, bluetooth, power-profiles-daemon)..."
  sudo systemctl enable --now NetworkManager 2>/dev/null || true
  sudo systemctl enable --now bluetooth 2>/dev/null || true
  sudo systemctl enable --now power-profiles-daemon 2>/dev/null || true
}

install_configs() {
  local src_dir="$1"
  local backup_dir="$HOME/.dotfiles-backup-$(date +%Y%m%d-%H%M%S)"

  mkdir -p "$HOME/.config" "$HOME/Pictures/Wallpapers" "$HOME/Pictures/Screenshots"

  if [[ "$DO_BACKUP" -eq 1 ]]; then
    local backed_up=0
    for item in "$src_dir"/config/*; do
      local name
      name="$(basename "$item")"
      if [[ -e "$HOME/.config/$name" ]]; then
        if [[ "$backed_up" -eq 0 ]]; then
          mkdir -p "$backup_dir"
          backed_up=1
          log "Backing up existing ~/.config entries to $backup_dir"
        fi
        mv "$HOME/.config/$name" "$backup_dir/$name"
      fi
    done
  fi

  log "Installing configuration files into ~/.config..."
  for item in "$src_dir"/config/*; do
    local name
    name="$(basename "$item")"
    rm -rf "$HOME/.config/$name"
    cp -a "$item" "$HOME/.config/$name"
  done

  log "Installing wallpapers into ~/Pictures/Wallpapers..."
  cp -a "$src_dir"/wallpapers/* "$HOME/Pictures/Wallpapers/"

  chmod +x "$HOME/.config/hypr/scripts/"*.sh \
           "$HOME/.config/hypr/scripts/"*.py \
           "$HOME/.config/hypr/scripts/walset_"* \
           "$HOME/.config/scripts/"*.sh 2>/dev/null || true
}

apply_theme() {
  local wall_dir="$HOME/Pictures/Wallpapers"
  local target_wall="$wall_dir/$DEFAULT_WALLPAPER"

  if [[ ! -f "$target_wall" ]]; then
    target_wall="$(find "$wall_dir" -maxdepth 1 -type f \( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.webp' \) ! -name '.*' | head -n 1 || true)"
  fi

  if [[ -z "$target_wall" || ! -f "$target_wall" ]]; then
    warn "No wallpaper found in $wall_dir; skipping wallpaper/pywal initialization."
    return 0
  fi

  ln -sfn "$target_wall" "$wall_dir/current"

  if command -v wal >/dev/null 2>&1; then
    log "Generating dynamic pywal16 color scheme from $(basename "$target_wall")..."
    wal -i "$target_wall" -n -q || warn "wal failed to generate colors."
  else
    warn "'wal' not found; skipping pywal16 color generation."
  fi

  local img_cmd=""
  if command -v magick >/dev/null 2>&1; then
    img_cmd="magick"
  elif command -v convert >/dev/null 2>&1; then
    img_cmd="convert"
  fi

  if [[ -n "$img_cmd" ]]; then
    log "Generating blurred lockscreen wallpaper for hyprlock..."
    "$img_cmd" "$target_wall" -resize 1920x -blur 0x8 -quality 85 "$wall_dir/.current-blurred.jpg" || true
  fi

  if [[ "$WITH_LOGIN_THEME" -eq 1 && -x "$HOME/.config/hypr/scripts/apply-login-theme.sh" ]]; then
    log "Applying HyprWal theme to LightDM GTK Greeter..."
    "$HOME/.config/hypr/scripts/apply-login-theme.sh" || warn "LightDM theme sync skipped/failed."
  fi

  if [[ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]]; then
    log "Active Hyprland session detected; applying theme live..."
    hyprctl reload >/dev/null 2>&1 || true
    if command -v awww-daemon >/dev/null 2>&1; then
      pgrep -x awww-daemon >/dev/null 2>&1 || nohup awww-daemon >/dev/null 2>&1 &
      sleep 0.5
      awww img "$target_wall" --transition-type any --transition-duration 2 >/dev/null 2>&1 || true
    fi
    if command -v quickshell >/dev/null 2>&1; then
      pkill -x quickshell >/dev/null 2>&1 || true
      nohup quickshell >/dev/null 2>&1 &
    fi
    pkill -SIGUSR1 kitty >/dev/null 2>&1 || true
  else
    log "Not inside a Hyprland session; theme will start automatically when you launch Hyprland."
  fi
}

main() {
  local src_dir
  src_dir="$(resolve_source_dir)"

  if [[ "$DO_DEPS" -eq 1 ]]; then
    install_deps
  fi
  if [[ "$DO_CONFIGS" -eq 1 ]]; then
    install_configs "$src_dir"
  fi
  if [[ "$DO_THEME" -eq 1 ]]; then
    apply_theme
  fi

  echo ""
  log "Setup complete!"
  echo "  - Start Hyprland from your display manager or TTY (Hyprland / uwsm start hyprland-uwsm.desktop)."
  echo "  - Press SUPER + SHIFT + P to open the Quickshell wallpaper & pywal16 theme switcher."
  echo "  - Optional: run '~/.config/hypr/scripts/apply-login-theme.sh' to sync LightDM with your theme."
}

main "$@"
