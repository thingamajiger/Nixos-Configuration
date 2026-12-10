
#!/usr/bin/env bash

dir="$HOME/.config/rofi/launchers/type-3"
theme="style-3"

# Remember the current workspace
previous_workspace=$(hyprctl -j activeworkspace | grep -o '"id":[[:space:]]*[-0-9]*' | head -n1 | cut -d: -f2 | tr -d ' ')

# Restore everything when Rofi closes
restore() {
    hyprctl dispatch workspace "$previous_workspace" >/dev/null
    pkill -USR1 -x waybar 2>/dev/null || true
}

trap restore EXIT

# Switch to the empty launcher workspace
hyprctl dispatch workspace name:rofi >/dev/null

# Hide Waybar
pkill -USR1 -x waybar 2>/dev/null || true

# Launch Rofi
rofi -show drun -theme "${dir}/${theme}.rasi"
