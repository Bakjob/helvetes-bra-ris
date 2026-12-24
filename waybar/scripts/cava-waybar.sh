#!/bin/bash
# Strömmande cava-visualiserare för waybar, byggd av block-tecken.
#
# Sedan 2026-12-19 körs cava bara medan en mediaspelare (MPRIS: Spotify,
# Firefox, mpv …) spelar. Annars visas stilla staplar och cava är stoppad.
# cava drog ~1 % CPU hela tiden även vid tystnad (sleep_timer stoppar bara
# utskriften, inte ljudinläsningen), se vault/01-appar/cava.md.
#
# Döda ev. gamla instanser av sig själv/cava först. Utan detta läcker en ny
# cava-process varje gång waybar startas om (t.ex. Super+Shift+R) - den gamla
# cava-waybar.sh dör inte med waybar (blir barn till init istället) och
# fortsätter köra i bakgrunden för evigt. Hittat 2026-09-15: 22 övergivna
# cava-processer efter en session med många waybar-omstarter, se
# vault/03-felsokning/cava-process-lacka.md.
#
# Mönstren är förankrade (^…$): ett oförankrat pgrep -f träffar alla
# processer vars kommandorad innehåller texten, t.ex. en editor som har den
# här filen öppen. Waybar startar skriptet via ~/.config-sökvägen, så matcha
# på filnamnet, inte på den upplösta sökvägen.
SELF_PATTERN='^(/usr)?/bin/bash [^ ]*/cava-waybar\.sh$'
for pid in $(pgrep -f "$SELF_PATTERN"); do
    [ "$pid" != "$$" ] && kill -9 "$pid" 2>/dev/null
done
CAVA_PATTERN='^cava -p [^ ]*/cava/waybar\.conf$'
pkill -9 -f "$CAVA_PATTERN" 2>/dev/null

BARS=18
FLAT=$(printf '▁%.0s' $(seq $BARS))
idle() { printf '{"text": "%s"}\n' "$FLAT"; }

start_cava() {
    pgrep -f "$CAVA_PATTERN" >/dev/null && return
    # sed i stället för bash-loop per tecken: mycket mindre CPU vid 30 bilder/s.
    # awk: skicka bara när raden ändrats (tyst = inga omritningar i waybar).
    { cava -p ~/.config/cava/waybar.conf 2>/dev/null \
        | sed -u 's/;//g; y/01234567/▁▂▃▄▅▆▇█/; s/.*/{"text": "&"}/' \
        | awk '$0 != prev { print; fflush(); prev = $0 }'; } &
}

stop_cava() {
    pgrep -f "$CAVA_PATTERN" >/dev/null || return
    pkill -f "$CAVA_PATTERN" 2>/dev/null
    sleep 0.1
    idle
}

playing() { playerctl -a status 2>/dev/null | grep -qx Playing; }

update() { if playing; then start_cava; else stop_cava; fi; }

trap 'pkill -f "$CAVA_PATTERN" 2>/dev/null' EXIT

idle
update
# Varje statusändring hos någon spelare. read -t 60: kolla ändå en gång i
# minuten, ifall en spelare försvinner utan att skicka någon händelse.
coproc PLAYERS { exec playerctl -a -F status 2>/dev/null; }
while true; do
    read -r -t 60 -u "${PLAYERS[0]}" _
    rc=$?
    # rc > 128 = timeout. Annars avslutades playerctl: vänta och starta om den.
    if [ $rc -ne 0 ] && [ $rc -le 128 ]; then
        sleep 5
        coproc PLAYERS { exec playerctl -a -F status 2>/dev/null; }
    fi
    update
done
