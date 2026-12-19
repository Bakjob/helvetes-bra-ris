#!/usr/bin/env bash
# Fusklapp (Super+H): alla kortkommandon och några användbara kommandon,
# sökbara i rofi. Kortkommandona läses live från Hyprland (hyprctl binds -j),
# med beskrivningen från description i hypr/keybinds.lua, så listan är alltid
# aktuell. Kommandona kommer från hypr/cheatsheet-commands.tsv. Enter på ett
# kommando kopierar det till urklippet. Se vault/01-appar/hyprland.md.
set -u
CMDS="$HOME/.config/hypr/cheatsheet-commands.tsv"

list=$(hyprctl binds -j | python3 -I -c '
import json, re, sys
binds = json.load(sys.stdin)
cmds_file = sys.argv[1]

MODS = [(64, "Super"), (4, "Ctrl"), (8, "Alt"), (1, "Shift")]
KEYS = {
    "RETURN": "Enter", "SPACE": "Mellanslag", "LEFT": "←", "RIGHT": "→",
    "UP": "↑", "DOWN": "↓", "mouse:272": "Vänster musknapp",
    "mouse:273": "Höger musknapp",
    "XF86AudioRaiseVolume": "Volym upp-tangenten",
    "XF86AudioLowerVolume": "Volym ned-tangenten",
    "XF86AudioMute": "Ljud av-tangenten", "XF86AudioMicMute": "Mikrofontangenten",
    "XF86MonBrightnessUp": "Ljusstyrka upp-tangenten",
    "XF86MonBrightnessDown": "Ljusstyrka ned-tangenten",
    "XF86PowerOff": "Strömknappen", "XF86AudioPlay": "Spela/pausa-tangenten",
    "XF86AudioNext": "Nästa-tangenten", "XF86AudioPrev": "Föregående-tangenten",
}

def combo(b):
    parts = [name for bit, name in MODS if b["modmask"] & bit]
    parts.append(KEYS.get(b["key"], b["key"]))
    return " + ".join(parts)

rows = []
for b in binds:
    desc = b.get("description") or "(beskrivning saknas i keybinds.lua)"
    rows.append([combo(b), desc])

# Slå ihop 1, 2, 3 … till 1–5 när bara siffran skiljer (arbetsytor)
merged = []
for keys, desc in rows:
    if merged:
        pk, pd = merged[-1]
        m1 = re.search(r"(\d+)(?:–(\d+))?$", pk); m2 = re.search(r"(\d+)$", keys)
        d1 = re.search(r"(\d+)(?:–(\d+))?$", pd); d2 = re.search(r"(\d+)$", desc)
        if m1 and m2 and d1 and d2 and pk[:m1.start()] == keys[:m2.start()] \
                and pd[:d1.start()] == desc[:d2.start()] \
                and int(m2.group(1)) == int(m1.group(2) or m1.group(1)) + 1:
            merged[-1] = [f"{pk[:m1.start()]}{m1.group(1)}–{m2.group(1)}",
                          f"{pd[:d1.start()]}{d1.group(1)}–{d2.group(1)}"]
            continue
    merged.append([keys, desc])

w = max(len(k) for k, _ in merged)
for keys, desc in merged:
    print(f"⌨  {keys.ljust(w)}   {desc}")

try:
    for line in open(cmds_file, encoding="utf-8"):
        line = line.rstrip("\n")
        if not line or line.startswith("#") or "\t" not in line:
            continue
        cmd, desc = line.split("\t", 1)
        print(f"$  {desc}   ⟶  {cmd}")
except FileNotFoundError:
    pass
' "$CMDS")

choice=$(printf '%s\n' "$list" | rofi -dmenu -i -p "Hjälp" \
    -mesg "Sök bland kortkommandon (⌨) och kommandon ($). Enter på ett kommando kopierar det." \
    -theme-str 'window { width: 60%; } listview { lines: 16; } element-text { font: "monospace 10"; }') || exit 0

# Kommando valt: kopiera det som står efter pilen
case "$choice" in
    '$  '*)
        cmd="${choice##*⟶  }"
        printf '%s' "$cmd" | wl-copy
        notify-send "Fusklapp" "Kopierat: $cmd"
        ;;
esac
