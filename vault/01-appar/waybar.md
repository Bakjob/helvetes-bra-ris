# waybar

Statusbar. Config: `waybar/config.jsonc` + `waybar/style.css`.

## Utseende och ikoner (2026-12-24)

Jakob tyckte att baren såg halvgammal ut och hackade, och ville ha ikoner som är
billiga men snygga. Baren har nu samma stil som Quickshell-panelerna: mörkt
glas, guldglans upptill och ikoner i färgade brickor. Ikonerna är alltid mörkt
lövgröna (`@leaf`, Jakobs val), resten följer bakgrunden. Arbetsytorna är prickar, den aktiva ett guldpiller.

- Ikon och siffra är två moduler i en grupp (`group/cpu` osv.), för en modul har
  bara en textfärg. Allt är text och CSS, inget animeras av sig självt.
- `transition` låg på `*` och animerade varje textbyte. Den finns nu bara på
  korten och prickarna.
- `network.sh --watch` körs hela tiden och väcks av `nmcli monitor`, så ikonen
  byts direkt. Förut startades nmcli och python var 5:e sekund. Utan `--watch`
  skriver skriptet läget en gång.
- `systemstats-tooltip.sh` läser kärnans filer direkt: ~4 ms i stället för ~80 ms.
  Nätverksraden är borttagen där, den finns i wifi-ikonens tooltip.
- De gamla skripten drog ungefär 4 % av en kärna. Live efter omladdningen
  (2026-12-24 16:12, ingen musik): skripten ~0,4 % och waybar självt ~0,4 %.
  Program som startas med klick i baren räknas in i waybars barnprocesser, så ta
  bort dem ur en mätning (VS Code gav en topp på 19 ticks).
- cava ritar 30 bilder/s i stället för 15: 1,8 % av en kärna i stället för 1,4 %,
  bara medan musik spelas.
- **Prova en ändring utan att röra baren:** starta en andra waybar med en kopia av
  configen (`"exclusive": false`, `"position": "bottom"`, utan `custom/cava`,
  eftersom det skriptet dödar andra kopior av sig självt).

## Moduler (custom, vänster→höger ordning i bar)

- **`custom/dotfiles`** (Arch-loggan) — öppnar `~/dotfiles` i VS Code (`code --new-window ~/dotfiles`).
  Bytte namn från `custom/hyprland-config` och slutade peka på `rice.code-workspace`
  2026-09-14 — workspace-filen togs bort, onödigt lager när mappen kan öppnas direkt.
- **`custom/gpu`** — kör `scripts/gpu.sh`, klick öppnar `intel_gpu_top` i ett flytande
  kitty-fönster (`--class btop-float`).
- **`custom/cava`** — ljudvisualisering, kör `scripts/cava-waybar.sh` som i sin tur
  startar `cava -p ~/.config/cava/waybar.conf` (se [[cava]]).
- **`custom/power-profile`** — klick kör `scripts/power-profile-cycle.sh`.
- Batteriet öppnar Quickshell-panelen (`qs ipc call menus toggle battery`, sedan
  2026-12-24, se [[quickshell]]). Wifi och volym gör likadant
  (`wifi`, `volume`), liksom systemmenyn (`system`).
- Flera moduler öppnar `btop` i ett flytande kitty-fönster (`--class btop-float`) för
  snabb systemvy.

## scripts/

`cava-waybar.sh`, `gpu.sh`, `power-profile.sh`, `power-profile-cycle.sh`.

## Relaterat

[[cava]], [[btop]], [[quickshell]]

## GPU-modulen

**Sedan 2026-12-24** visar `custom/gpu` hur stor del av de senaste 15 sekunderna
grafikkretsen varit vaken, räknat på `/sys/class/drm/card*/gt/gt0/rc6_residency_ms`
(kärnans vilotid, läsbar för alla). Den visade "N/A" eftersom `intel_gpu_top`
saknade `CAP_PERFMON`. Det nya skriptet kräver ingen behörighet och tar ~6 ms i
stället för ~2 s. "Vaken" är något högre än "belastning", så siffran är inte
direkt jämförbar med den gamla. Förra läsningen sparas i
`$XDG_RUNTIME_DIR/waybar-gpu-rc6`.

Klicket öppnar fortfarande `intel_gpu_top`, som behöver
`sudo setcap cap_perfmon+ep /usr/bin/intel_gpu_top`. Den behörigheten sitter på
filen och försvinner när paketet uppdateras.

Tidigare togs fyra prov över ~2 s (`intel_gpu_top -n 4`). Fram till 2026-10-09 var det åtta prov (~4 s) var
8:e sekund, alltså mätning halva tiden.

## Wifi-knappen `custom/network` (2026-10-09)

`scripts/network.sh` visar signalstaplar och en sköld 󰦝 när VPN är på, och
tooltipen visar SSID, signal och VPN-namn. Klick öppnade då eww-`wifi-menu`. Den
ligger före `pulseaudio`, vilket matchar `.align-wifi` (margin-right 256px) i
`eww.scss`. Förut gick wifi-listan bara att nå via "Nätverk"-raden i
systemmenyn, och Jakob hittade den inte.

## Resursmätning (2026-12-19), inför frågan om Quickshell-bar

Mätt med `ps` på den körande riggen:
- `waybar` själv: 47 MB RSS, 82 s CPU-tid på ~21 timmar (≈0,1 % CPU i snitt).
  Baren i sig kostar nästan inget.
- `cava` (visualiseringen): 27 s CPU på 43 min, **≈1 % CPU hela tiden**. Det är
  den största kostnaden i baren, trots vila vid tystnad.
- Skriptmoduler som pollar: `gpu.sh` var 15 s, `systemstats-tooltip.sh` var 6 s,
  `network.sh` (strömmande) och en modul med intervall 6 s.
- Som jämförelse: `eww`-daemonen har bara 1 s CPU på 26 timmar. Det som kostar
  i eww är poll-skripten den startar, inte daemonen.

Slutsats: en Quickshell-bar sparar inte batteri jämfört med waybar självt, och
Qt tar troligen mer minne. Vinsten vore att ersätta poll-skripten med inbyggda
tjänster. cava behövs ändå för visualiseringen. Mät Quickshell på riktigt när
fas 0 kör, innan det avgörs, se [[../05-todo/quickshell-projekt]].
