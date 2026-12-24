# Hyprland

Version 0.56.2. Config skrivs i **Lua** (nytt system, ersätter det gamla `.conf`/hyprlang-
formatet) — se [[../03-felsokning/hyprland-lua-migration]] för status och kända hål.

## Filer i `hypr/`

- `hyprland.lua` — huvudentry: animationer (`hl.curve`, `hl.animation`), allmänna
  inställningar via `hl.config({...})` (gaps_in 4 / gaps_out 6, border_size 1,
  rounding 18, dwindle-layout, blur, vrr på, xwayland force_zero_scaling),
  och `require()` av modulerna nedan — inklusive `colors` (se nedan).
- `colors.lua` — **ny 2026-09-15**, kantfärger (`active_border`/`inactive_border`)
  i en egen fil, `require("colors")`:ad från `hyprland.lua`. Skrivs om av
  `wallust` vid varje bakgrundsbyte eller kopieras från `wallust/anchor/` för
  ankarbilden — inte gitspårad längre, se [[../04-tema/dynamiskt-tema]].
- `monitors.lua` — monitor-setup. **Tom just nu**, se felsökningsnoten.
- `input.lua` — tangentbord/mus-inställningar. `disable_while_typing = false`
  sedan 2026-12-19: med den på ignorerades pekplattan så länge en tangent hölls
  in, så det gick inte att titta runt med pekplattan medan WASD hölls in i Minecraft.
- `keybinds.lua` — alla keybindings, inkl. `XF86PowerOff` → `power-button.sh`
  (2026-09-15/18, se [[../02-beslut/changelog]]) och skärmdump →
  `screenshot.sh` (2026-09-18).
- `rules.lua` — fönsterregler. Överst `suppress-maximize-events` (2026-12-07):
  ignorerar maximize-önskemål från appar, annars öppnas kitty maximerad och täcker
  grannen i stället för att tilas bredvid. Fanns i standardconfigen, föll bort i
  Lua-flytten.
- `autostart.lua` — vad som startar vid `hyprland.start`:
  `hyprctl setcursor Adwaita 24`, `scripts/session-ctl.sh start` (se nedan),
  polkit-agent, samt `ssh-add` av `id_ed25519` mot
  `$XDG_RUNTIME_DIR/ssh-agent.socket`.
- `hyprland.lua` laddar `colors.lua` med `pcall`. Är den genererade filen
  trasig används ankarfärgerna, så att resten av configen (keybinds m.m.) inte går förlorad.

## Sessionens bakgrundsprogram under systemd (2026-12-19)

hyprpaper, hypridle, hyprsunset, swaync, waybar, quickshell, wob och ac-sound-watch
körs som systemd --user-tjänster med `Restart=on-failure`, så att de startas
om om de kraschar. Före 2026-12-19 startades de en gång med `exec_cmd` och var
borta om de dog.
- Paketens egna enheter används (`/usr/lib/systemd/user/`; wob via `wob.socket`).
  quickshell, ac-sound-watch och cliphist har egna i `systemd/user/`, symlinkade en och en till
  `~/.config/systemd/user/`.
- Ingen enhet är **enabled**. `scripts/session-ctl.sh start` startar dem från
  `autostart.lua`, efter att Hyprland är uppe, och importerar Wayland-miljön först.
  `graphical-session.target` och `hyprland-session.target` är aktiva i sessionen
  (start-hyprland), så `PartOf=` stoppar tjänsterna vid utloggning.
- **Reserv:** kommer en tjänst inte upp startar `session-ctl.sh` programmet
  direkt via Hyprland som förut och skickar en kritisk notis med namnet.
- Allt som startar eller stoppar programmen går via `session-ctl.sh`
  (`start|stop|restart|reload <namn>`): `wallpaper-cycle.sh`, Håll vaken i
  inställningspanelen och Super+Shift+R. Kommandona fungerar också mot program
  som körs utanför systemd.
- Loggar: `journalctl --user -u waybar` osv.

## Automatisk omladdning (upptäckt 2026-12-19)

`misc:disable_autoreload` är `false`, så Hyprland läser om configen av sig själv
när en fil under `hypr/` sparas. Varje ändring där gäller alltså **direkt**, utan
`hyprctl reload`, och nollställer runtime-inställningar på samma sätt. Det
upptäcktes när nya `description` på binds syntes live utan reload. Därför: kör
`scripts/check.sh` innan en hypr-fil sparas, eller redigera en kopia först om
ändringen är osäker.

## Fusklapp (Super+H, 2026-12-19)

`scripts/cheatsheet.sh` visar alla kortkommandon och några användbara kommandon
i rofi, och listan är sökbar. Kortkommandona läses live med `hyprctl binds -j`, med
texten från `description` på varje `hl.bind` i `keybinds.lua`. Arbetsytorna 1–5
slås ihop till en rad. Kommandona kommer från `hypr/cheatsheet-commands.tsv`
(kommando, tabb, beskrivning), och Enter på ett kommando kopierar det.
`scripts/check.sh` felmarkerar binds utan `description`. Testat 2026-12-19:
`{ description = "…" }` som tredje argument till `hl.bind` fungerar (syns i
`hyprctl binds -j`), och `hl.unbind` tar bort en bind.

## Urklippshistorik (2026-12-19)

Super+V öppnar `scripts/clipboard.sh`, som visar historiken från `cliphist` i
rofi (`-dmenu`). Det valda läggs tillbaka i urklippet med `wl-copy`.
`clipboard.sh clear` tömmer historiken. Historiken sparas av
`systemd/user/cliphist.service` (`wl-paste --watch cliphist store`, text och
bilder), som startas av `session-ctl.sh` och hoppas över om cliphist inte är
installerat. Allt som kopieras sparas, även lösenord från en lösenordshanterare.

## Kontroll före commit (2026-12-19)

`scripts/check.sh` kontrollerar `Hyprland --verify-config`, `bash -n` på alla
skript, JSON i waybar/fastfetch/swaync/wlogout och `systemd-analyze --user verify`
på enheterna. Den startar inget. Körs automatiskt av `.githooks/pre-commit`
(`git config core.hooksPath .githooks`, lokalt i `.git/config`, så det måste
göras om vid en ny klon). Testad 2026-12-19 mot avsiktliga fel i lua, skript och JSON.
- `hyprlock.conf` / `hypridle.conf` — skärmlås/idle (fortfarande i klassiskt
  hyprlang-format, inte lua — separata program, inte del av migreringen).
  `hypridle.conf`-tider (uppdaterade 2026-09-16): dimma 5 min, lås 10 min,
  skärm av 15 min, `systemctl suspend` 20 min. `hyprlock.conf`s bakgrund
  pekar på samma `.current.jpg`-symlink som hyprpaper (fixat 2026-09-18, se
  [[../03-felsokning/hyprlock-svart-bakgrund]]).
- `hyprpaper.conf` — bakgrundsbild, pekar på en stabil symlink
  (`images/backgrounds/.current.jpg`) som `wallpaper-cycle.sh` uppdaterar,
  se [[../04-tema/dynamiskt-tema]].
- `hyprsunset.conf` — **ny 2026-09-18**, blåljusfilter. Två profiler: normal
  från 07:30, varmare (4500K) från 20:00. Se
  https://wiki.hypr.land/Hypr-Ecosystem/hyprsunset/ för formatet (`profile
  { time = HH:MM; temperature = N; identity = bool }`) — går även att styra
  live via `hyprctl hyprsunset temperature/gamma/identity/reset/profile`.
- `scripts/` — `ac-sound-watch.sh`, `osd-brightness.sh`, `osd-volume.sh`,
  `wob-init.sh`, `wallpaper-cycle.sh` (orkestrerar dynamiskt tema +
  bakgrundsbyte, körs av `systemd/user/wallpaper-cycle.timer` — inte av
  Hyprland/`autostart.lua`), `power-button.sh` (2026-09-18, filtrerar bort
  strömknappens "eko" efter vila, se
  [[../03-felsokning/strömknapp-ekar-efter-vila]]), `screenshot.sh`
  (2026-09-18, skärmdump + urklipp + notis med "Redigera"-knapp som öppnar
  `satty`).
- `sounds/` — ljudfiler för notiser/events.

## Relaterat

- [[../04-tema/design|Tema/färger]] — samma palett som kitty/starship (för
  ankarbilden; övriga bakgrunder får ett eget dynamiskt tema, se
  [[../04-tema/dynamiskt-tema]]).
- Gamla `hypr.conf-backup-20260913/` är borttagen (städat 2026-09-14),
  finns bara kvar i git-historiken.

## Låsskärmen 2026-12-24

Glaskort med klocka, datum, lösenord och batteri. Färgerna är fasta med flit, så
att en trasig genererad fil aldrig kan stoppa låset. Måtten är fysiska pixlar.
