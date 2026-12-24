#!/bin/bash
# Mätar-ikonen längst till höger i waybar: minne och temperatur i tooltipen,
# klick öppnar systemmenyn. Läser kärnans filer direkt, utan free, nmcli
# eller python (~2 ms i stället för ~80 ms, var 10:e sekund). Nätverket syns
# i wifi-ikonens tooltip.
while read -r key value _; do
    case $key in
        MemTotal:) total=$value ;;
        MemAvailable:) free=$value; break ;;
    esac
done < /proc/meminfo
mem=$(( (100 * (total - free) + total / 2) / total ))
read -r temp < /sys/class/thermal/thermal_zone1/temp 2>/dev/null
printf '{"text": "󰓅", "tooltip": "Minne %d%%\\nTemperatur %d°C\\n\\nKlicka för systemmeny"}\n' \
    "$mem" "$(( ${temp:-0} / 1000 ))"
