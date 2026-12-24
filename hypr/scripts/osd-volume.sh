#!/bin/bash
# Ändrar volym och visar stapeln längst ner (quickshell/panels/Osd.qml).
# Kör inte Quickshell används wob i stället.
SINK=@DEFAULT_AUDIO_SINK@
case "$1" in
    up)   wpctl set-volume -l 1.5 $SINK 5%+ ;;
    down) wpctl set-volume $SINK 5%- ;;
    mute) wpctl set-mute $SINK toggle ;;
esac

state=$(wpctl get-volume $SINK 2>/dev/null)   # "Volume: 0.55 [MUTED]"
pct=$(awk '{printf "%.0f", $2 * 100}' <<< "$state")
pct=${pct:-0}
kind=volume
[[ $state == *MUTED* ]] && kind=muted

qs ipc call osd display "$kind" "$pct" >/dev/null 2>&1 && exit
[ "$kind" = muted ] && pct=0
[ "$pct" -gt 100 ] && pct=100
echo "$pct" > "$XDG_RUNTIME_DIR/wob.sock"
