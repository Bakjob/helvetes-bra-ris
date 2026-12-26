#!/usr/bin/env bash
# Strömmenyn. Quickshell ritar den (quickshell/panels/PowerMenu.qml). Kör inte
# Quickshell används wlogout i stället, så att menyn alltid går att öppna.
if [ $# -eq 0 ] && timeout 2 qs ipc call menus toggle power 2>/dev/null; then
    exit 0
fi

# Reserven (wlogout): fem kort på rad mitt på skärmen. wlogout fyller annars
# hela skärmen, så marginalerna räknas ut från den aktiva skärmens storlek.
# Används av Super+Shift+E och strömknappen (power-button.sh).
#   power-menu.sh [layoutfil]
layout="${1:-$HOME/.config/wlogout/layout.json}"
read -r w h < <(hyprctl monitors -j | python3 -c '
import json, sys
m = next(m for m in json.load(sys.stdin) if m["focused"])
print(int(m["width"] / m["scale"]), int(m["height"] / m["scale"]))' 2>/dev/null)
w=${w:-1440}; h=${h:-960}
side=$(( w > 1000 ? (w - 940) / 2 : 30 ))
top=$(( h > 260 ? (h - 190) / 2 : 30 ))
exec wlogout -b 5 -c 14 -L "$side" -R "$side" -T "$top" -B "$top" \
    -l "$layout" -C "$HOME/.config/wlogout/style.css"
