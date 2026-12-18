#!/bin/bash
# Strömmande cava-visualiserare för waybar, byggd av block-tecken.
#
# Döda ev. gamla instanser av sig själv/cava först. Utan detta läcker en ny
# cava-process varje gång waybar startas om (t.ex. Super+Shift+R) - den gamla
# cava-waybar.sh dör inte med waybar (blir barn till init istället) och
# fortsätter köra i bakgrunden för evigt. Hittat 2026-09-15: 22 övergivna
# cava-processer efter en session med många waybar-omstarter, se
# vault/03-felsokning/cava-process-lacka.md.
self="$(readlink -f "$0")"
for pid in $(pgrep -f "$self"); do
    [ "$pid" != "$$" ] && kill -9 "$pid" 2>/dev/null
done
pkill -9 -f "cava -p .*cava/waybar.conf" 2>/dev/null

# sed i stället för bash-loop per tecken: mycket mindre CPU vid 15 bilder/s.
# awk: skicka bara när raden ändrats (tyst = inga omritningar i waybar).
cava -p ~/.config/cava/waybar.conf 2>/dev/null \
    | sed -u 's/;//g; y/01234567/▁▂▃▄▅▆▇█/; s/.*/{"text": "&"}/' \
    | awk '$0 != prev { print; fflush(); prev = $0 }'
