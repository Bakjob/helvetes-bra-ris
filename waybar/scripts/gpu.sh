#!/bin/bash
# Intel-GPU för waybar: hur stor del av tiden grafikkretsen varit vaken sedan
# förra körningen (waybar kör skriptet var 15:e sekund).
#
# Räknas på kärnans vilotid (RC6), en fil alla får läsa:
#   vaken % = 100 - vilotid / förfluten tid
# Fram till 2026-12-24 användes intel_gpu_top, men den kräver CAP_PERFMON och
# visade "N/A" utan den. Den väckte dessutom GPU:n i 2 s per mätning.
# "Vaken" är något högre än "belastning", se vault/01-appar/waybar.md.

STATE="${XDG_RUNTIME_DIR:-/tmp}/waybar-gpu-rc6"

# gt0 = 3D/render. i915 först, sedan motsvarigheten i xe-drivrutinen.
for f in /sys/class/drm/card*/gt/gt0/rc6_residency_ms \
         /sys/class/drm/card*/device/tile0/gt0/gtidle/idle_residency_ms; do
    [ -r "$f" ] && { FILE=$f; break; }
done
if [ -z "${FILE:-}" ]; then
    echo '{"text": "N/A", "tooltip": "Hittar inte GPU:ns vilotid i /sys/class/drm"}'
    exit 0
fi

sample() { rc6=$(<"$FILE"); now=$(date +%s%3N); }

t0=0; r0=0
[ -r "$STATE" ] && read -r t0 r0 < "$STATE"
sample
dt=$((now - t0)); dr=$((rc6 - r0))

# Första körningen, efter vila/omstart eller orimliga värden: mät en sekund nu.
if [ "$dt" -lt 500 ] || [ "$dt" -gt 60000 ] || [ "$dr" -lt 0 ]; then
    t0=$now; r0=$rc6
    sleep 1
    sample
    dt=$((now - t0)); dr=$((rc6 - r0))
fi
echo "$now $rc6" > "$STATE"

pct=$((100 - 100 * dr / dt))
[ "$pct" -lt 0 ] && pct=0
[ "$pct" -gt 100 ] && pct=100

printf '{"text": "%d%%", "tooltip": "Grafikkretsen vaken: %d%% av de senaste %d sekunderna\\n\\nKlicka för detaljerad vy"}\n' \
    "$pct" "$pct" "$(((dt + 500) / 1000))"
