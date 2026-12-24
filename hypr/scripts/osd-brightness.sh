#!/bin/bash
# Ändrar ljusstyrka och visar stapeln längst ner (quickshell/panels/Osd.qml).
# Kör inte Quickshell används wob i stället.
case "$1" in
    up)   brightnessctl -q set +5% ;;
    down) brightnessctl -q set 5%- ;;
esac

pct=$(brightnessctl -m -c backlight | awk -F, 'NR == 1 {print $4 + 0}')
pct=${pct:-0}
qs ipc call osd display brightness "$pct" >/dev/null 2>&1 && exit
echo "$pct" > "$XDG_RUNTIME_DIR/wob.sock"
