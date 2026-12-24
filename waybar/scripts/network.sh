#!/bin/bash
# Wifi + VPN för waybar: signalstaplar (och sköld om VPN är på) som text,
# nätets namn, signal och VPN i tooltipen. Klick öppnar wifi-menyn.
#
# Med --watch körs det hela tiden: `nmcli monitor` väcker skriptet när något händer, så ikonen
# byts direkt. Signalstyrkan ger ingen händelse och läses var 30:e sekund.
# Fram till 2026-12-24 kördes nmcli och python om var 5:e sekund.
export LC_ALL=C.UTF-8

json() { local s=${1//\\/\\\\}; printf '%s' "${s//\"/\\\"}"; }

status() {
    local radio line ssid signal=0 vpn icon tip cls text
    radio=$(nmcli radio wifi 2>/dev/null)
    # --rescan no: läs bara det kortet redan vet, sök inte efter nya nät
    line=$(nmcli -t -f ACTIVE,SIGNAL,SSID device wifi list --rescan no 2>/dev/null | grep -m1 '^yes:')
    vpn=$(nmcli -t -f TYPE,NAME connection show --active 2>/dev/null \
        | sed -nE 's/^(vpn|wireguard|tun)://p' | paste -sd, -)
    if [ -n "$line" ]; then
        line=${line#yes:}; signal=${line%%:*}; ssid=${line#*:}; ssid=${ssid//\\:/:}
    fi

    if [ "$radio" != enabled ]; then icon=󰤭 tip="Wi-Fi av" cls=off
    elif [ -z "${ssid:-}" ]; then icon=󰤮 tip="Inte ansluten" cls=disconnected
    else
        if [ "$signal" -ge 75 ]; then icon=󰤨
        elif [ "$signal" -ge 50 ]; then icon=󰤥
        elif [ "$signal" -ge 25 ]; then icon=󰤢
        else icon=󰤟; fi
        tip="$(json "$ssid") · signal $signal%" cls=connected
    fi
    text=$icon
    if [ -n "$vpn" ]; then
        text="$icon 󰦝"; tip="$tip\\nVPN: $(json "${vpn//\\:/:}")"; cls="$cls\", \"vpn"
    fi
    printf '{"text": "%s", "tooltip": "%s\\n\\nKlicka för nätverk", "class": ["%s"]}\n' "$text" "$tip" "$cls"
}

last=""
update() {
    local now; now=$(status)
    [ "$now" = "$last" ] && return
    last=$now
    printf '%s\n' "$now"
}

# Utan --watch: skriv läget en gång och avsluta.
[ "${1:-}" = --watch ] || { status; exit; }

parent=$PPID
# pdeathsig: monitorn dör med skriptet även om waybar dödar det med SIGKILL.
coproc MONITOR { exec setpriv --pdeathsig TERM nmcli monitor 2>/dev/null; }
monitor=$MONITOR_PID
trap 'kill "$monitor" 2>/dev/null' EXIT
trap 'exit 0' TERM INT HUP PIPE

update
while kill -0 "$parent" 2>/dev/null; do
    if read -r -t 30 -u "${MONITOR[0]}" _ 2>/dev/null; then
        # Flera rader brukar komma tätt: vänta in dem och läs läget en gång.
        while read -r -t 0.3 -u "${MONITOR[0]}" _ 2>/dev/null; do :; done
    elif ! kill -0 "$monitor" 2>/dev/null; then
        # NetworkManager startades om. Waybar startar skriptet igen
        # (restart-interval i config.jsonc).
        exit 0
    fi
    update
done
