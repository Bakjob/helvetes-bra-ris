# cava

Ljudvisualisering. Två configs:

- `config` — fristående/terminal-användning.
- `waybar.conf` — variant som körs inbäddad i [[waybar]] via `waybar/scripts/cava-waybar.sh`.

`shaders/` och `themes/` — extra visuella varianter.

## Bara när musik spelas (2026-12-19)

`cava-waybar.sh` kör cava bara medan någon MPRIS-spelare (Spotify, Firefox,
mpv …) har status `Playing`. Annars visas 18 stilla staplar och cava är stoppad.
Mätt före ändringen: ~1 % CPU hela tiden, även vid tystnad, eftersom
`sleep_timer` bara stoppar utskriften, inte ljudinläsningen från PipeWire.
Skriptet följer `playerctl -a -F status` och kollar dessutom en gång i minuten,
ifall en spelare försvinner utan att skicka någon händelse. Ljud som inte kommer
från en mediaspelare, t.ex. spel, ger alltså inga staplar.

Process-mönstren är förankrade (`^…$`). Det gamla `pgrep -f "$self"` med den
upplösta sökvägen matchade inte instansen som waybar startar (via `~/.config`),
men skulle ha träffat en editor som hade filen öppen. Testat 2026-12-19 med en
isolerad kopia och en låtsas-`playerctl`: stoppad, spelar, pausad och spelar igen
gav 0, 1, 0 och 1 cava-processer, och 0 efter avslut.
