#!/usr/bin/env bash
set -euo pipefail

get_dev() {
    local d
    for d in /sys/class/backlight/*; do
        [ -d "$d" ] && { echo "$d"; return 0; }
    done
    return 1
}

get_pct() {
    if command -v brightnessctl >/dev/null 2>&1; then
        brightnessctl -m | awk -F, '{gsub(/%/,""); print $4}'
        return 0
    fi
    local dev cur max
    dev=$(get_dev) || { echo 100; return 0; }
    cur=$(cat "$dev/brightness" 2>/dev/null || echo 100)
    max=$(cat "$dev/max_brightness" 2>/dev/null || echo 100)
    [ "$max" -le 0 ] && max=100
    awk -v c="$cur" -v m="$max" 'BEGIN { printf "%.0f\n", (c / m) * 100 }'
}

set_pct() {
    local pct="$1"
    [ "$pct" -lt 1 ] && pct=1
    [ "$pct" -gt 100 ] && pct=100
    if command -v brightnessctl >/dev/null 2>&1; then
        brightnessctl -e4 -n2 set "${pct}%" >/dev/null 2>&1 || brightnessctl set "${pct}%" >/dev/null 2>&1
        return 0
    fi
    local dev name max val
    dev=$(get_dev) || return 0
    name=$(basename "$dev")
    max=$(cat "$dev/max_brightness" 2>/dev/null || echo 100)
    val=$(awk -v p="$pct" -v m="$max" 'BEGIN { v = int((p * m / 100) + 0.5); if (v < 1) v = 1; if (v > m) v = m; print v }')
    busctl call org.freedesktop.login1 /org/freedesktop/login1/session/auto \
        org.freedesktop.login1.Session SetBrightness ssu backlight "$name" "$val" >/dev/null 2>&1 || true
}

case "${1:-get}" in
    get)
        get_pct
        ;;
    set)
        set_pct "${2:-50}"
        ;;
    up)
        cur=$(get_pct)
        step="${2:-5}"
        set_pct $((cur + step))
        ;;
    down)
        cur=$(get_pct)
        step="${2:-5}"
        set_pct $((cur - step))
        ;;
esac
