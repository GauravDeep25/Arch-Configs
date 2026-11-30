# Arch-Configs

Complete Arch Linux + Hyprland desktop configuration featuring a custom **Quickshell** desktop shell, dynamic **Pywal16** theming (`awww-git`), **Hyprlock / Hypridle**, **Rofi**, **Kitty**, **Cava**, **Btop**, **Fastfetch**, **Waybar** (optional fallback), and GTK3/4 styling.

> **Previous version:** The legacy Lua-based Hyprland setup from `hypr` and initial `main` has been merged and archived under git tag [`v1-legacy`](https://github.com/GauravDeep25/Arch-Configs/tree/v1-legacy).

---

## One-Line Install (Arch Linux)

```bash
curl -fsSL https://raw.githubusercontent.com/GauravDeep25/Arch-Configs/main/install.sh | bash
```

To also sync the LightDM login greeter theme (`HyprWal`), pass `--with-login-theme`:

```bash
curl -fsSL https://raw.githubusercontent.com/GauravDeep25/Arch-Configs/main/install.sh | bash -s -- --with-login-theme
```

### What `install.sh` Does
1. Installs Hyprland and all required official Arch dependencies (`quickshell`, `waybar`, `rofi`, `kitty`, `cava`, `btop`, `fastfetch`, `imagemagick`, `grim`, `slurp`, `playerctl`, `upower`, `power-profiles-daemon`, `brightnessctl`, `networkmanager`, `bluez`, PipeWire/WirePlumber, Nerd/Awesome fonts, Papirus icons, etc.).
2. Installs `yay` (if neither `yay` nor `paru` is present) and AUR dependencies (`awww-git`, `python-pywal16`, `bibata-cursor-theme`).
3. Backs up any existing `~/.config/*` directories to `~/.dotfiles-backup-<timestamp>/` and installs the configs and wallpapers.
4. Generates the initial `pywal16` color scheme (`~/.cache/wal/`) and blurred `hyprlock` background from `~/Pictures/Wallpapers/wallhaven-5yyj69_1920x1080.png`, enables core services, and reloads the theme live if you are already inside Hyprland.

### Local / Partial Usage
```bash
git clone https://github.com/GauravDeep25/Arch-Configs.git
cd Arch-Configs
./install.sh --help
```

Supported flags:
- `--deps-only` — install official + AUR dependencies and enable services
- `--configs-only` — backup and copy `~/.config` and `~/Pictures/Wallpapers`
- `--theme-only` — regenerate `pywal16` colors, blurred lockscreen wallpaper, and reload Hyprland/Quickshell
- `--with-login-theme` — sync LightDM GTK Greeter using `~/.config/hypr/scripts/apply-login-theme.sh`
- `--no-backup` — skip backing up existing `~/.config` directories

---

## Repository Structure

```text
Arch-Configs/
├── install.sh                 # One-line curl + local installer
├── config/                    # Deployed to ~/.config/
│   ├── hypr/                  # hyprland.conf, hyprlock.conf, hypridle.conf, scripts/
│   ├── quickshell/            # Custom QtQuick shell (Bar, Dashboard, Music, Wifi, BT, Launcher, OSD)
│   ├── waybar/                # Optional Waybar config & stylesheet
│   ├── rofi/                  # Rofi themes & pywal integration
│   ├── kitty/                 # Kitty terminal config (sources ~/.cache/wal/colors-kitty.conf)
│   ├── cava/                  # Audio visualizer config (used by Quickshell bar)
│   ├── btop/                  # System monitor config & themes
│   ├── fastfetch/             # Fastfetch config
│   ├── scripts/               # Brightness helper script
│   ├── wal/                   # Pywal colorschemes & templates
│   ├── gtk-3.0/               # GTK 3 styling
│   └── gtk-4.0/               # GTK 4 styling
└── wallpapers/                # Deployed to ~/Pictures/Wallpapers/
```

---

## Key Shortcuts (Default `SUPER` Mod)

| Shortcut | Action |
| :--- | :--- |
| `SUPER + Return` / `SUPER + C` | Open Kitty terminal |
| `SUPER + P` | App launcher (`rofi -show drun`) |
| `SUPER + SHIFT + P` | Open Quickshell wallpaper & pywal16 theme picker |
| `SUPER + ALT + P` | Apply random wallpaper & theme |
| `SUPER + A` | Toggle Quickshell Dashboard |
| `SUPER + M` | Toggle Music Panel |
| `SUPER + N` / `SUPER + B` | Toggle Wi-Fi / Bluetooth Panels |
| `SUPER + L` | Lock screen (`hyprlock`) |
| `SUPER + S` / `SUPER + SHIFT + S` | Full / area screenshot (`grim` + `slurp`) |
