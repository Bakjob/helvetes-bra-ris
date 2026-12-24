#!/usr/bin/env bash
# Urklippshistorik (Super+V): visar det senast kopierade i rofi, och det
# valda läggs tillbaka i urklippet. Historiken sparas av cliphist.service
# (wl-paste --watch cliphist store). Se vault/01-appar/hyprland.md.
#
#   clipboard.sh          välj ur historiken
#   clipboard.sh clear    töm hela historiken
set -u

if ! command -v cliphist >/dev/null; then
    notify-send "Urklippshistorik" "cliphist är inte installerat: sudo pacman -S cliphist"
    exit 1
fi

if [ "${1:-}" = "clear" ]; then
    cliphist wipe && notify-send "Urklippshistorik" "Historiken är tömd"
    exit 0
fi

# -display-columns 2: visa bara texten, inte cliphists interna id-nummer
choice=$(cliphist list | rofi -config ~/.config/rofi/list.rasi -dmenu -p "󰅌 " -display-columns 2) || exit 0
[ -n "$choice" ] && printf '%s' "$choice" | cliphist decode | wl-copy
