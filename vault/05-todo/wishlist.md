# Todo / wishlist

- [x] ~~eww "systemmeny"~~ — **byggd och live 2026-09-15.** Fristående 4:e meny
      (`system-menu` i `eww.yuck`), öppnas via en ny 📊-modul i waybar
      (`custom/systemstats`). Visar Minne/Temperatur/Nätverk + snabbåtgärder
      (Wifi på/av, Stör ej, Ljudinställningar → pavucontrol, Lås skärm).
      **CPU och GPU flyttades INTE in** — Jakob ville ha dem kvar synliga direkt
      i waybar (egna moduler, klick öppnar btop/intel_gpu_top som förut). Ingen
      utökad vy/grafer byggd (bedömdes som "hålla det enkelt", jfr swaync-
      beslutet). Datakälla: `eww/scripts/system-stats.sh` (delad med waybars
      tooltip via `waybar/scripts/systemstats-tooltip.sh`). De befintliga
      `wifi-menu`/`volume-menu`/`battery-menu` rördes inte, finns kvar separat.
- [x] ~~Testa en *riktig* `hyprctl reload`~~ — gjort via full omstart 2026-09-14,
      lua-configen verifierad fungerande i praktiken. Se
      [[../03-felsokning/hyprland-lua-migration]].
- [x] ~~Extrahera och dokumentera `rofi/colors.rasi`-paletten~~ — **överspelad
      och sedan klar ändå**: hela paletten gjordes om till "Svensk skog" (se
      [[../04-tema/svensk-skog-palett]]), `rofi/colors.rasi` är redan
      omskriven till den.
- [x] ~~Bestäm när `hypr.conf-backup-20260913/` kan arkiveras/tas bort~~ — borttagen
      2026-09-14, se changelog.
- [ ] Ta ställning till om `~/.gitconfig` ska in i dotfiles-repot.
- [ ] **Kärnfelsökningsprojekt: fixa touchscreen-buggen på riktigt, PR mot
      upstream.** Se [[../03-felsokning/touchscreen-slutade-fungera]] för
      full diagnos — felet sitter i mainline Linux (`drivers/hid/
      intel-thc-hid/intel-quickspi/quickspi-protocol.c`, funktionen
      `quickspi_handle_input_data`, "Wrong input report length"), inte i
      `linux-surface`s egen kod. Jakob tyckte det lät kul men ville inte
      börja direkt (2026-09-18) — kräver flera timmar iterativ felsökning
      (lägga till loggning, bygga om modulen, testa, upprepa) plus att
      skicka en riktig kärnpatch via mejl till en underhållarlista (inte
      en vanlig GitHub-PR, eftersom det är mainline-kärnan) om en fix
      hittas. Börja med: lägg till loggning av både deklarerad
      (`input_len`) och faktisk (`buf_len`) buffertstorlek i
      `quickspi_handle_input_data`, bygg om modulen, reproducera felet,
      läs loggen.
- [x] ~~Skapa GitHub-repo och pusha~~ — `HexagogoGames/helvetes-bra-ris`, klart
      2026-09-14.
- [x] ~~Spotify + Spicetify~~ — **klart och live 2026-09-15.** Jakob
      installerade `spotify-launcher` (finns i officiella `extra`-repot,
      ingen AUR behövdes för Spotify självt) + `yay -S spicetify-cli`.
      Claude laddade ner/startade klienten (`spotify-launcher --no-exec`
      för att inte tvinga fram GUI-fönstret i onödan, sen en riktig start
      för att skapa prefs-filen), Jakob loggade in själv. Byggde ett eget
      tema `~/.config/spicetify/Themes/SvenskSkog/` (`color.ini` mot
      [[../04-tema/svensk-skog-palett]], `user.css` baserad på
      spicetifys egen `SpicetifyDefault`-mall) — verifierat mot den
      riktiga referensmallen i `/opt/spicetify-cli/Themes/SpicetifyDefault/`
      istället för att gissa color.ini-formatet. `spicetify backup apply`
      kört, bekräftat live med skärmdump (mörkgrön bakgrund, guld
      progressbar). **Flyttad in i dotfiles-repot** (`spicetify/Themes/
      SvenskSkog/`, symlinkad tillbaka till `~/.config/spicetify/Themes/
      SvenskSkog`) — bara själva temat, inte `CustomApps`/`Extensions`/
      `config-xpui.ini` (maskinspecifikt/nedladdad tredjepartskod, inte
      värt att versionera).

## Genomgång 2026-10-09 (Opus) — inte åtgärdat än

Hittat vid en genomgång av hela repot. Jakob valde vilka punkter som skulle göras, se changelog 2026-10-09.

- [x] (klart 2026-10-09) `wallpaper-cycle.sh` startar om swaync varje timme. Då stängs Stör ej av och
      notishistoriken försvinner. waybar/swaync/hyprpaper hamnar dessutom i
      tjänstens cgroup. Förslag: ladda om waybar med `SIGUSR2` och swaync med
      `swaync-client -rs`, och starta hyprpaper via `hyprctl dispatch exec`.
- [x] (klart 2026-10-09) Varje timme körs `hyprctl reload`, som stänger av regn-shadern. Markörfilen
      står kvar, så nästa Super+Shift+W gör ingenting synligt.
- [x] (klart 2026-10-09) Gamla gröna (före mossgrönt) finns kvar i `eww.scss`, `hyprlock.conf`,
      `wlogout/style.css` och `wallust/anchor/swaync-colors.css`.
- [x] (klart 2026-10-09) Rubriken i eww-volymmenyn visar första ljudenhetens namn, inte standardenheten.
- [x] (klart 2026-10-09) Wifi-lösenordet skickas via en skal-sträng. Ett `'` i lösenordet förstör
      kommandot, och lösenordet syns i processlistan.
- [x] (klart 2026-12-19, se nedan) Rofi-regeln (`class Rofi`, opacitet) gäller troligen inte. Rofi 2.0 körs
      som layer på Wayland.
- [x] (eww klart 2026-10-09) eww, hyprlock och wlogout följer inte det dynamiska temat (hårdkodade färger). Hyprlock lämnas medvetet statisk, wlogout är kvar.
- [x] (klart 2026-10-09) Inaktuella kommentarer och dokument: "var 20:e minut" (timern kör varje
      heltimme), satty-kommentaren i keybinds, hyprlang2lua-TODO-rubriker,
      swaybg i `00-oversikt/system.md`, trasig länk `suspend-s2idle-uppstartsfel`,
      README saknar spicetify/wallust/systemd.
- [x] (klart 2026-12-19) Stör ej-brickan i eww synkas aldrig mot swayncs faktiska läge.
- [x] (klart 2026-10-09) `gpu.sh` kör `intel_gpu_top` i 4 s av varje 8 s-intervall.

## Genomgång 2026-12-18 (Opus) — förslag, inte åtgärdat än

- [x] (klart 2026-12-19) Rofi-regeln i `hypr/rules.lua` (`class Rofi`, opacitet 0.82) är död:
      rofi 2.1.2 är en layer-yta, inte ett fönster. Byt till en layer-regel
      på namnrymden `rofi`, eller ta bort den.
- [x] (klart 2026-12-19) Stör ej-brickan i systemmenyn (`dnd_active`) läses aldrig från swaync.
      Inställningspanelen (`s_dnd`) läser rätt läge. Låt båda använda samma variabel.
- [x] ~~hypridle: vila bara på batteri~~. Avböjt 2026-12-19: Jakob vill att
      datorn går i vila efter 20 min även på laddare.
- [x] waybar, swaync, eww och hypridle startades en gång i `autostart.lua` och
      startas inte om om de kraschar. Löst 2026-12-19, se robusthetsgenomgången nedan.
- [ ] Touchscreen: inga "Wrong input report length" under kärna 7.3.6 (0 träffar
      2026-12-18). Felet kan vara fixat uppströms. Testa pekskärmen innan
      kärnprojektet ovan påbörjas.
- [x] (klart 2026-12-19) Vaulten sade kärna `6.19.8-arch1-3-surface`, men datorn kör `7.3.6-arch1-1-surface`.
- [x] (uppgraderat 2026-12-19; föräldralösa kvar, se [[vantar-pa-jakob]]) 71 paketuppdateringar väntade och det finns 4 föräldralösa paket (granite7,
      hyprwayland-scanner, lua54, rust). Kollat 2026-12-19: lua54 behövs inte (Hyprland använder `lua` 5.5).

## Robusthet, genomgång 2026-12-19 — förslag, inte åtgärdat än

Redan bra: GRUB har vanliga `linux` (7.3.8) som reservkärna bredvid
`linux-surface`. zram, systemd-oomd och fstrim är på. Dotfiles ligger i git med remote.

- [x] (klart 2026-12-19) **Kontrollera Hyprland-configen före varje timvis reload.** `wallpaper-cycle.sh`
      kör `hyprctl reload` varje timme på en `hypr/colors.lua` som wallust genererar.
      Blir filen trasig kan reloaden ge en config utan keybinds. Testat 2026-12-19:
      `Hyprland --config … --verify-config` ger rc=1 på en trasig `colors.lua`.
      Förslag: kontrollera först, och vid fel kopiera tillbaka ankarfilen innan
      reload. Gör dessutom `require("colors")` i `hyprland.lua` till ett `pcall`
      med ankarfärgerna som reserv.
- [x] (klart 2026-12-19, gäller fullt ut från nästa inloggning) **Kraschtålighet via systemd.** Sessionen har redan `hyprland-session.target`
      och `graphical-session.target` aktiva, med Wayland-miljön importerad.
      waybar, swaync, hypridle, hyprpaper och hyprsunset har färdiga user-enheter
      med `Restart=on-failure`. eww, wob och ac-sound-watch behöver egna enheter.
      `wallpaper-cycle.sh` byter då `pkill`/`exec_cmd` mot
      `systemctl --user reload/restart`. Kräver en omstart av sessionen för att testas ordentligt.
- [x] (klart 2026-12-19) **Kontrollskript före commit** (`scripts/check.sh` eller git pre-commit-hook):
      `Hyprland --verify-config`, `bash -n`/shellcheck på skripten och en
      JSON-koll av waybar-configen. Fångar fel innan de körs live.
- [x] (klart 2026-12-19, Jakob körde kommandot) `paccache.timer` var avstängd och pacman-cachen är 9,2 GB.
      `sudo systemctl enable --now paccache.timer` behåller de tre senaste
      versionerna av varje paket, så nedgradering fortfarande går.
- [ ] (beslutat 2026-12-19: ja, timeshift + timeshift-autosnap, väntar på installation) Inga ögonblicksbilder av systemet: ext4, ingen timeshift eller snapper.
      Ett alternativ är timeshift i rsync-läge, men det kräver diskutrymme och att Jakob vill ha det.

## Analys "nytt och coolt" 2026-12-19 — förslag, inget beslutat

Saker som saknas eller kan bli bättre:
- [ ] **Ingen backup av `/home`** (62 GB). Bara dotfiles ligger i git. Förslag:
      restic eller borg mot extern disk eller moln. (Timeshift tar inte heller `/home`.)
- [ ] **Ingen diskkryptering** (ext4 utan LUKS på en bärbar dator). Kräver i
      praktiken ominstallation, så det är något att komma ihåg till nästa gång.
- [ ] Secure Boot avstängt (setup mode). Kan ordnas med `sbctl`, låg prioritet.
- [ ] Pekskärmen fungerar fortfarande bara ibland (Jakob 2026-12-19), se kärnprojektet ovan.

Nytt och roligt (alla i `extra` om inget annat står):
- [ ] **Prism Launcher + Fabric + Sodium** för Minecraft: mycket högre FPS på
      Intel-grafik, enkel modhantering. `gamemode` kan ge lite till.
- [x] (klart 2026-12-19) Urklippshistorik: `cliphist` + rofi-meny (Super+V), vanligt i Hyprland-riggar.
- [ ] `hyprpicker`, färgväljare för hela skärmen (passar temaarbetet).
- [ ] `yazi` (filhanterare i terminalen), `lazygit`, `atuin` (sökbar skalhistorik).
- [ ] LocalSend (AUR/flatpak) eller KDE Connect för att skicka filer till och från mobilen.
- [ ] Hyprland-pluginet `hyprexpo` (översikt över alla arbetsytor) via `hyprpm`.
- [ ] **Beslutat 2026-12-19, eget projekt:** [[quickshell-projekt]]. Quickshell: det nya stora inom Hyprland-ricing (QML-baserad bar och widgets,
      ersätter eww/ags i många riggar). Ett stort projekt, inget att göra i förbifarten.

- [ ] **Samma självdödar-mönster i `ac-sound-watch.sh` och `wob-init.sh`** (hittat
      2026-12-19): `pgrep -f "$self"` med den upplösta sökvägen följt av
      `kill -9` träffar alla processer vars kommandorad innehåller sökvägen, t.ex.
      en editor med filen öppen. `proc_pattern` för ac-sound-watch i
      `session-ctl.sh` är också oförankrad. Förankra som i `cava-waybar.sh`.

## Genomgång 2026-12-24 (status, utseende, optimering)

- [x] Skärmsläckning och "Logga ut", strömmeny, låsskärm, rofi, prompt, btop och
      batteripanelens förbrukning. Se changelogen.
- [x] Bärnsten borta även i fastfetch, cava (fristående) och Spotify-temats färgfil.

## Genomgång 2026-12-26 — förslag, inget beslutat

- [ ] Starta program i egna grupper, se [[../03-felsokning/oomd-dodade-sessionen]].
- [x] (klart 2026-12-26) Quickshell: mediepanel (omslag, låt, spola) från musiken i baren.
- [x] (klart 2026-12-26) Quickshell: kalender när man klickar på klockan.
- [x] (klart 2026-12-26) Quickshell: Bluetooth-panel med anslutna och parade enheter.
- [x] (klart 2026-12-26) Quickshell: strömmenyn i samma stil, i stället för wlogout.
- [ ] Space Clash: varje worktree får egen `target/` (tolv gav 90 GB på två dygn).
      Delad byggmapp eller mindre debuginfo minskar det.
