#!/usr/bin/env python3
"""Generate a LightDM GTK Greeter theme matching the current Hyprland/pywal theme."""

import json
import os
import shutil
import sys
from pathlib import Path


def hex_to_rgb(hex_color: str, fallback: tuple[int, int, int]) -> tuple[int, int, int]:
    s = (hex_color or "").strip().lstrip("#")
    if len(s) == 6:
        try:
            return int(s[0:2], 16), int(s[2:4], 16), int(s[4:6], 16)
        except ValueError:
            pass
    return fallback


def rgba(rgb: tuple[int, int, int], alpha: float) -> str:
    return f"rgba({rgb[0]}, {rgb[1]}, {rgb[2]}, {alpha:.2f})"


def load_wal_colors(wal_json: Path) -> dict[str, str]:
    defaults = {
        "bg": "#090404",
        "fg": "#c1c0c0",
        "color0": "#090404",
        "color1": "#685B50",
        "color2": "#726456",
        "color5": "#958777",
        "color6": "#AC9D8B",
        "color8": "#665353",
    }
    if not wal_json.is_file():
        return defaults
    try:
        data = json.loads(wal_json.read_text(encoding="utf-8"))
        special = data.get("special", {})
        colors = data.get("colors", {})
        return {
            "bg": special.get("background", defaults["bg"]),
            "fg": special.get("foreground", defaults["fg"]),
            "color0": colors.get("color0", defaults["color0"]),
            "color1": colors.get("color1", defaults["color1"]),
            "color2": colors.get("color2", defaults["color2"]),
            "color5": colors.get("color5", defaults["color5"]),
            "color6": colors.get("color6", defaults["color6"]),
            "color8": colors.get("color8", defaults["color8"]),
        }
    except Exception:
        return defaults


def build_gtk_css(c: dict[str, str]) -> str:
    bg_rgb = hex_to_rgb(c["bg"], (9, 4, 4))
    c2_rgb = hex_to_rgb(c["color2"], (114, 100, 86))
    c5_rgb = hex_to_rgb(c["color5"], (149, 135, 119))
    c1_rgb = hex_to_rgb(c["color1"], (104, 91, 80))

    return f"""@import url("/usr/share/themes/Breeze-Dark/gtk-3.0/gtk.css");

/* HyprWal LightDM GTK Greeter theme (generated from ~/.cache/wal/colors.json) */
@define-color hypr_bg {c["bg"]};
@define-color hypr_fg {c["fg"]};
@define-color hypr_accent {c["color5"]};
@define-color hypr_accent_dim {c["color2"]};
@define-color hypr_accent_bright {c["color6"]};
@define-color hypr_muted {c["color8"]};
@define-color hypr_fail {c["color1"]};

.lightdm-gtk-greeter {{
    background-color: {c["bg"]};
    color: {c["fg"]};
    font-family: "JetBrainsMono Nerd Font", "JetBrains Mono", monospace;
}}

/* Top bar styled after Quickshell Bar.qml */
#panel_window {{
    background-color: rgba(0, 0, 0, 0.58);
    color: {c["fg"]};
    border-bottom: 1px solid {rgba(c5_rgb, 0.25)};
    box-shadow: none;
    padding: 2px 10px;
    font-family: "JetBrainsMono Nerd Font", "JetBrains Mono", monospace;
    font-size: 12px;
}}

#panel_window menubar,
#panel_window menubar > menuitem {{
    background-color: transparent;
    color: {c["fg"]};
    padding: 3px 8px;
    border-radius: 3px;
}}

#panel_window menubar > menuitem:hover {{
    background-color: {rgba(c5_rgb, 0.20)};
    color: {c["color6"]};
}}

#panel_window menu,
#login_window menu {{
    background-color: {rgba(bg_rgb, 0.94)};
    color: {c["fg"]};
    border: 1px solid {rgba(c5_rgb, 0.35)};
    border-radius: 4px;
    padding: 4px;
}}

#panel_window menu menuitem,
#login_window menu menuitem {{
    padding: 5px 10px;
    border-radius: 3px;
}}

#panel_window menu menuitem:hover,
#login_window menu menuitem:hover {{
    background-color: {rgba(c2_rgb, 0.45)};
    color: #ffffff;
}}

/* Centered login card matching Quickshell panels & Hyprland rounding */
#login_window,
#shutdown_dialog,
#restart_dialog {{
    background-color: {rgba(bg_rgb, 0.80)};
    color: {c["fg"]};
    border-radius: 6px;
    border: 1px solid {rgba(c5_rgb, 0.35)};
    box-shadow: 0 12px 32px rgba(0, 0, 0, 0.55);
    padding: 12px;
}}

#content_frame {{
    padding: 12px 16px 10px 16px;
}}

#buttonbox_frame {{
    padding: 8px 16px 12px 16px;
    background-color: transparent;
    background-image: none;
    border: none;
    box-shadow: none;
}}

#user_image_border {{
    background: transparent;
    box-shadow: none;
    border: none;
}}

#user_image {{
    border-radius: 999px;
    border: 2px solid {c["color5"]};
    padding: 2px;
    background-color: {rgba(bg_rgb, 0.65)};
}}

#login_window #user_combobox,
#login_window #user_combobox button {{
    background-color: transparent;
    background-image: none;
    border: none;
    box-shadow: none;
    color: {c["fg"]};
    font-size: 15px;
    font-weight: 600;
}}

/* Password & username entries matching hyprlock.conf */
#login_window entry {{
    background-color: {rgba(bg_rgb, 0.90)};
    background-image: none;
    color: {c["fg"]};
    caret-color: {c["color6"]};
    border: 2px solid {rgba(c2_rgb, 0.75)};
    border-radius: 2px;
    padding: 8px 12px;
    min-height: 22px;
    box-shadow: none;
    transition: all 150ms ease-out;
}}

#login_window entry:focus,
#login_window entry:hover {{
    border-color: {c["color5"]};
    box-shadow: 0 0 0 1px {rgba(c5_rgb, 0.35)};
}}

/* Buttons */
#login_window button,
#shutdown_dialog button,
#restart_dialog button {{
    background-color: {rgba(c2_rgb, 0.35)};
    background-image: none;
    color: {c["fg"]};
    border: 1px solid {rgba(c5_rgb, 0.40)};
    border-radius: 3px;
    padding: 6px 16px;
    box-shadow: none;
    transition: all 150ms ease-out;
}}

#login_window button:hover,
#shutdown_dialog button:hover,
#restart_dialog button:hover {{
    background-color: {rgba(c5_rgb, 0.45)};
    color: #ffffff;
}}

#login_window button.suggested-action,
#login_window #login_button {{
    background-color: {c["color2"]};
    color: {c["color0"]};
    border: 1px solid {c["color5"]};
    font-weight: 700;
}}

#login_window button.suggested-action:hover,
#login_window #login_button:hover {{
    background-color: {c["color5"]};
    color: {c["color0"]};
}}

#greeter_infobar {{
    background-color: {rgba(c1_rgb, 0.35)};
    color: {c["fg"]};
    border: 1px solid {rgba(c1_rgb, 0.80)};
    border-radius: 3px;
    padding: 4px 8px;
}}
"""


def build_greeter_conf(has_avatar: bool) -> str:
    avatar_line = (
        "default-user-image=/usr/share/pixmaps/hypr-login-avatar.jpg\n"
        if has_avatar
        else ""
    )
    return f"""# Generated by sync-login-theme.py to match Hyprland theme
[greeter]
background=/usr/share/backgrounds/hypr-login.jpg
user-background=false
theme-name=HyprWal
icon-theme-name=breeze-dark
cursor-theme-name=breeze_cursors
cursor-theme-size=24
font-name=JetBrainsMono Nerd Font 10
xft-antialias=true
xft-hintstyle=hintslight
xft-rgba=rgb
active-monitor=#cursor
position=50%,center 50%,center
{avatar_line}hide-user-image=false
round-user-image=true
highlight-logged-user=true
panel-position=top
clock-format=%H:%M  ·  %a, %d %b
indicators=~host;~spacer;~clock;~spacer;~session;~power
default-session=hyprland-uwsm
"""


def validate_css(css_path: Path) -> None:
    try:
        import gi
        gi.require_version("Gtk", "3.0")
        from gi.repository import Gtk

        provider = Gtk.CssProvider()
        errors: list[str] = []

        def on_parsing_error(_provider, section, error):
            errors.append(
                f"line {section.get_start_line() + 1}: {error.message}"
            )

        provider.connect("parsing-error", on_parsing_error)
        provider.load_from_path(str(css_path))
        if errors:
            print("GTK CSS warnings/errors:", file=sys.stderr)
            for err in errors:
                print(" ", err, file=sys.stderr)
            sys.exit(1)
    except ImportError:
        pass


def main() -> None:
    home = Path.home()
    out_dir = home / ".local/share/hypr-login"
    theme_dir = out_dir / "HyprWal/gtk-3.0"
    theme_dir.mkdir(parents=True, exist_ok=True)

    colors = load_wal_colors(home / ".cache/wal/colors.json")
    css_path = theme_dir / "gtk.css"
    css_path.write_text(build_gtk_css(colors), encoding="utf-8")
    validate_css(css_path)

    # Pick blurred wallpaper (matches hyprlock) with fallback to current wallpaper
    wall_blurred = home / "Pictures/Wallpapers/.current-blurred.jpg"
    wall_current = home / "Pictures/Wallpapers/current"
    wall_src = wall_blurred if wall_blurred.is_file() else wall_current
    if wall_src.exists():
        shutil.copy2(wall_src.resolve(), out_dir / "wallpaper.jpg")

    pfp_src = home / ".config/quickshell/assets/pfps/pfp.jpg"
    has_avatar = pfp_src.is_file()
    if has_avatar:
        shutil.copy2(pfp_src, out_dir / "avatar.jpg")

    conf_path = out_dir / "lightdm-gtk-greeter.conf"
    conf_path.write_text(build_greeter_conf(has_avatar), encoding="utf-8")

    print(f"Generated login theme bundle in {out_dir}")


if __name__ == "__main__":
    main()
