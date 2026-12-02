#!/bin/sh
# Launch waybar with the laptop module set (adds the backlight control)
# only on machines that actually expose a backlight device. Desktops
# with no /sys/class/backlight entries get the plain config.
dir="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"

if [ -n "$(ls -A /sys/class/backlight 2>/dev/null)" ]; then
    exec waybar -c "$dir/config-laptop" -s "$dir/style.css"
else
    exec waybar -c "$dir/config" -s "$dir/style.css"
fi
