#!/usr/bin/env bash
# Startar, startar om och laddar om sessionens bakgrundsprogram (waybar,
# swaync, eww, quickshell, hypridle, hyprpaper, hyprsunset, wob,
# ac-sound-watch, cliphist).
#
# Sedan 2026-12-19 körs de som systemd --user-tjänster, så att systemd
# startar om dem om de kraschar (Restart=on-failure). Paketens egna enheter
# används där de finns; eww, quickshell, ac-sound-watch och cliphist har egna i
# dotfiles/systemd/user/. Ingen är "enabled" - de startas härifrån när
# Hyprland har startat, så att Wayland-miljön garanterat finns.
#
# Reserv: om en tjänst inte kommer upp startas programmet direkt via
# Hyprland som förut, och en notis talar om vilken. Alla kommandon fungerar
# också mot program som körs utanför systemd (som innan första inloggningen
# efter bytet). Se vault/01-appar/hyprland.md.
#
#   session-ctl.sh start               allt (anropas av autostart.lua)
#   session-ctl.sh start <namn>        ett program
#   session-ctl.sh stop <namn>
#   session-ctl.sh restart <namn>
#   session-ctl.sh reload <namn>       waybar (SIGUSR2) eller swaync (CSS)
set -u

ALL="hyprpaper hypridle hyprsunset swaync waybar eww quickshell wob ac-sound-watch cliphist"

unit() {
    case "$1" in
        wob) echo "wob.socket" ;;   # wob är socket-aktiverad (paketets enhet)
        *) echo "$1.service" ;;
    esac
}

direct_cmd() {
    case "$1" in
        eww) echo "eww daemon" ;;
        quickshell) echo "quickshell -n" ;;
        wob) echo "$HOME/.config/hypr/scripts/wob-init.sh" ;;
        ac-sound-watch) echo "$HOME/.config/hypr/scripts/ac-sound-watch.sh" ;;
        cliphist) echo "wl-paste --watch cliphist store" ;;
        *) echo "$1" ;;
    esac
}

# Valfria program som kanske inte är installerade hoppas över tyst.
installed() {
    case "$1" in
        cliphist) command -v cliphist >/dev/null ;;
        quickshell) command -v quickshell >/dev/null ;;
        *) return 0 ;;
    esac
}

proc_pattern() {
    case "$1" in
        ac-sound-watch) echo "-f ac-sound-watch.sh" ;;
        cliphist) echo "-f watch.*cliphist.store" ;;   # inga mellanslag: mönstret delas på ord
        *) echo "-x $1" ;;
    esac
}

unit_active() { systemctl --user is-active --quiet "$(unit "$1")"; }
# shellcheck disable=SC2046
proc_running() { pgrep $(proc_pattern "$1") >/dev/null; }

# Via Hyprland, så att processen hamnar i sessionen och inte i anroparens
# cgroup (t.ex. wallpaper-cycle.service).
spawn_direct() {
    hyprctl dispatch "hl.dsp.exec_cmd(\"$(direct_cmd "$1")\")" >/dev/null 2>&1
}

start_one() {
    local n="$1"
    installed "$n" || return 0
    unit_active "$n" && return 0
    if systemctl --user start "$(unit "$n")" 2>/dev/null; then
        sleep 0.5
        unit_active "$n" && return 0
    fi
    # Tjänsten kom inte upp - kör programmet direkt som förut.
    systemctl --user stop "$(unit "$n")" 2>/dev/null
    proc_running "$n" || spawn_direct "$n"
    return 1
}

stop_one() {
    local n="$1"
    unit_active "$n" && systemctl --user stop "$(unit "$n")"
    # shellcheck disable=SC2046
    proc_running "$n" && pkill $(proc_pattern "$n")
    return 0
}

restart_one() {
    local n="$1"
    if unit_active "$n"; then
        systemctl --user restart "$(unit "$n")"
    else
        stop_one "$n"
        sleep 0.3
        start_one "$n"
    fi
}

reload_one() {
    case "$1" in
        waybar)
            if unit_active waybar; then systemctl --user reload waybar.service
            elif proc_running waybar; then pkill -SIGUSR2 -x waybar
            else start_one waybar; fi
            ;;
        swaync)
            # Bara CSS: en omstart stänger av Stör ej och tömmer notishistoriken.
            if proc_running swaync; then swaync-client --reload-css >/dev/null 2>&1
            else start_one swaync; fi
            ;;
        *) restart_one "$1" ;;
    esac
}

start_all() {
    systemctl --user import-environment WAYLAND_DISPLAY HYPRLAND_INSTANCE_SIGNATURE \
        XDG_CURRENT_DESKTOP XDG_SESSION_TYPE 2>/dev/null
    local failed=()
    for n in $ALL; do
        start_one "$n" || failed+=("$n")
    done
    if [ ${#failed[@]} -gt 0 ]; then
        sleep 2   # låt swaync komma upp innan notisen
        notify-send -u critical "Sessionstart" \
            "Startade direkt i stället för via systemd: ${failed[*]}. Se journalctl --user -b" 2>/dev/null
    fi
}

case "${1:-}" in
    start) if [ -n "${2:-}" ]; then start_one "$2"; else start_all; fi ;;
    stop) stop_one "${2:?namn}" ;;
    restart) restart_one "${2:?namn}" ;;
    reload) reload_one "${2:?namn}" ;;
    *) echo "Användning: $0 start [namn] | stop|restart|reload <namn>" >&2; exit 2 ;;
esac
