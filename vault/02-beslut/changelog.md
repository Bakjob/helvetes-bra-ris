# Changelog

Nyast överst.

## 2026-12-26 — Fyra nya Quickshell-paneler

- Media, kalender, Bluetooth och strömmeny, se [[../01-appar/quickshell]]. wlogout är kvar som reserv.

## 2026-12-26 — Kontroll efter omstarten

- Kärna 7.3.10 kör och alla sessionstjänster kom upp via systemd utan omstarter.
- Skärmsläckningen körs efter 15 min, och låsning/upplåsning fungerar (hypridle-loggen).
- Spotify-temat är borttaget: Jakob körde `spicetify restore`. Lägg inte på det igen oombedd.
- Sessionen dödades 24/12 av minnesbrist, se [[../03-felsokning/oomd-dodade-sessionen]].

## 2026-12-24 — Strömmeny, låsskärm, rofi, prompt och btop i naturfärgerna; två trasiga kommandon

- `hyprctl dispatch dpms off` och `hyprctl dispatch exit` slutade fungera med
  Lua-configen, så skärmen släcktes aldrig och "Logga ut" gjorde inget. Se
  [[../03-felsokning/hyprctl-dispatch-lua]].
- Strömmenyn, låsskärmen, rofi, prompten och btop har fått panelernas stil och
  mossgrönt/bark i stället för bärnsten.
- Ljussvepet i batteripanelen pausar mellan svepen: cirka 2 % av en kärna i
  stället för 5–7 % medan panelen är öppen och datorn laddar.
- Även fastfetch, cava och Spotify-temat har lövgrönt, moss och bark. Spotify hade
  uppdaterats och tappat temat, så `spicetify backup apply` kördes om (Jakobs ja).
  Samma kommando behövs när en Spotify-uppdatering tar bort temat igen. Kittys `color3` är kvar: det är terminalens gula färg.

## 2026-12-24 — eww borttaget; ny volym-/ljusstapel; lövgröna ikoner

- Jakob bad om att ta bort eww direkt i stället för efter en provvecka. Tjänsten,
  filerna, färgmallen, Hyprland-regeln och `effects.sh sync` är borta.
- Stapeln för volym och ljusstyrka ritas i Quickshell, wob är reserv, se
  [[../01-appar/quickshell]].
- Naturliga färger i stället för gult: lövgröna ikoner, mossgrön accent och
  barkbrun glans, oavsett bakgrund, se [[../04-tema/dynamiskt-tema]].

## 2026-12-24 — Notiser och waybar i panelernas stil; volym, wifi och effekter i Quickshell

- Jakob gillar Quickshell-stilen ("allt ser väldigt bra ut") och ville ha
  notiserna i samma stil, se [[../01-appar/swaync]].
- waybar: ikoner i brickor, billigare skript och mjukare musikstaplar, se
  [[../01-appar/waybar]].
- Alla Quickshell-paneler (volym, wifi, effekter, system, inställningar) är
  granskade och inkopplade. Kvar är att ta bort eww, se
  [[../01-appar/quickshell]].

## 2026-12-24 — GPU-status i waybar fungerar igen; fyra Quickshell-paneler parallellt

- `gpu.sh` visade "N/A" (`intel_gpu_top` saknade `CAP_PERFMON`). Räknar nu på
  kärnans vilotid i stället, se [[../01-appar/waybar]]. GPU:n ska även in i den
  nya systemmenyn.
- Jakob ville få Quickshell-bytet snabbare. Volym, wifi, system/inställningar
  och effektgalleriet byggs samtidigt i fyra sessioner som bara skriver i egna
  panelfiler. Huvudsessionen kopplar in dem i `shell.qml` och waybar.

## 2026-12-24 — Quickshell fas 1: batterimenyn

- `quickshell/panels/BatteryMenu.qml` ersätter eww:s batterimeny: samma innehåll
  plus tid till full, energi i Wh och batterihälsa. Allt kommer händelsestyrt
  från UPower, inga poll-skript. 0 % CPU både stängd och öppen vid urladdning.
- Ny komponent `Segments` (val av läge med en guldbricka som glider), tänkt att
  återanvändas i inställningarna i fas 4.
- Batteriets klick i waybar går till Quickshell. eww-menyn ligger kvar till fas 5.
- Laddningsläget är bara sett med påhittade värden, se [[../01-appar/quickshell]].

## 2026-12-24 — Quickshell körs live, fas 1 startad

Jakob sa att vi kan fortsätta. Quickshell startades, demo-panelen kontrollerades
med skärmdump och mättes live: 0 % CPU i vila, 121–154 MB minne, se
[[../01-appar/quickshell]]. Fas 1 (batterimenyn) startad i egen session.

## 2026-12-19 — cava bara när musik spelas; waybar behålls

- Jakob värderar batteri högt. Mätningen (se [[../01-appar/waybar]]) visade
  waybar ≈0,1 % CPU men cava ≈1 % hela tiden. cava körs nu bara medan en
  mediaspelare spelar, se [[../01-appar/cava]].
- **Beslut:** waybar behålls, eftersom den är så billig. Quickshell-projektet
  byter bara eww-panelerna.

## 2026-12-19 — Quickshell fas 0: grund och designkomponenter

- Jakob installerade quickshell 0.3.2. `quickshell/` finns nu i repot,
  symlinkad till `~/.config/quickshell`, med panelramen (`MenuPanel`), kort,
  bricka, reglage, stapel, rubrik, listrad och `Theme`/`Colors`/`Menus`
  som singletons, en IPC-ingång för alla paneler (`qs ipc call menus toggle <namn>`)
  och en demo-panel. Se [[../01-appar/quickshell]].
- Färgerna kommer från wallust: en ny mall som skriver `quickshell/colors.json`
  och ett nytt ankare, och `wallpaper-cycle.sh` kopierar ankaret. Quickshell
  bevakar filen och tonar över live.
- "Stäng när man klickar utanför" görs med `HyprlandFocusGrab` i stället för en
  helskärmsyta, så att blur inte täcker hela skärmen. Ett tidsfönster på 350 ms
  hindrar att ett klick på waybar-ikonen stänger och direkt öppnar panelen igen.
- Ny `quickshell.service`, i `ALL` i `session-ctl.sh`, och en layer-regel med
  blur (`ignore_alpha = 0.5`, för skuggkanten) och `no_anim` i `hypr/rules.lua`.
- `scripts/check.sh` kör nu Qt6:s qmllint på QML-filerna. `/usr/bin/qmllint` är
  Qt5:s och godkänner allt. Ett riktigt fel syntes först när configen provkördes
  headless, så en provkörning behövs utöver qmllint.
- Quickshell är inte startat i sessionen än. Det väntar på Jakobs ok.
- Resursmätning headless: 77–86 MB RSS och 0 % CPU i vila. Mätningen hittade
  att ljussvepet i `ProgressBar` animerade i stängda paneler (≈0,5 % CPU
  hela tiden), rättat. Livemätningen väntar på att Quickshell får köras.

## 2026-12-19 — Urklippshistoriken igång; Quickshell ska ersätta eww

- Jakob installerade cliphist. `cliphist.service` startades med `session-ctl.sh
  start cliphist` och sparar redan. Super+V var redan aktiv tack vare den automatiska omladdningen.
- **Beslut:** alla eww-paneler ska bytas mot Quickshell, som ska bli standard.
  Händelsestyrt i stället för nio poll-skript, och QML passar Jakobs Vue-vana.
  Plan i faser och ett exempel i [[../05-todo/quickshell-projekt]].
- Panelerna ska behålla temat men få "mer pizzazz" (animationer, hover, skuggor).
  Varje fas körs i en egen session, en i taget.

## 2026-12-19 — Fusklapp på Super+H; Hyprland laddar om sig själv

Jakob har svårt att komma ihåg kortkommandon och kommandon. Nu visar Super+H en
sökbar fusklapp i rofi, byggd från bindernas `description` och en
kommandolista, se [[../01-appar/hyprland]]. **Upptäckt på vägen:** Hyprland laddar
om configen automatiskt när en fil sparas (`misc:disable_autoreload = false`).
Tidigare ändringar i `hypr/` (t.ex. rofi-blur och pekplattan) gällde alltså redan
när filen sparades, och `hyprctl reload` behövdes inte. Står nu i CLAUDE.md.

## 2026-12-19 — Urklippshistorik på Super+V

Jakob ville ha urklippshistorik från analysen. Gjort med cliphist + rofi och en
systemd-tjänst via `session-ctl.sh`, se [[../01-appar/hyprland]]. Väntar på
`sudo pacman -S cliphist`.

## 2026-12-19 — Pekplattan fungerar medan tangenter hålls in

I Minecraft låste sig kameran när Jakob höll in WASD och tittade runt med
pekplattan. Orsaken var `disable_while_typing`, som tolkar en intryckt tangent som
skrivande och stänger av pekplattan. Jakob valde att stänga av den helt (i stället
för ett kortkommando som slår av och på). Den är avstängd i `hypr/input.lua` och
live via `hyprctl eval`, utan reload. libinputs handflatedetektering finns kvar.

## 2026-12-19 — Systemuppgradering (76 paket), kärna 7.3.9

Jakob körde `yay`. 76 paket uppgraderades utan fel, bland andra `linux-surface`
7.3.6 → 7.3.9-arch1-2, `linux` 7.3.8 → 7.3.9, Hyprland 0.57.2-4 → -5 och
claude-desktop. Initramfs byggdes om för båda kärnorna, inga uppdateringar
kvar (`checkupdates`, `yay -Qua`), `checkrebuild` tom. Den körande kärnan
(7.3.6) saknar nu sina moduler på disk, så omstart krävs.
`/etc/pacman.d/endeavouros-mirrorlist.pacnew` (från 15 dec) skiljer sig bara i spegelordningen.
`lua54` behövs inte: Hyprland länkar mot `liblua.so.5.5` från paketet `lua`.

## 2026-12-19 — Robusthet: config-kontroll, systemd-tjänster, pre-commit, paccache

Jakob valde punkt 1–4 från robusthetsgenomgången (se [[../05-todo/wishlist]]):
1. `wallpaper-cycle.sh` kör `Hyprland --verify-config` före den timvisa
   reloaden och lägger tillbaka ankarfärgerna om configen är trasig. `hyprland.lua`
   laddar `colors.lua` med `pcall`. Se [[../04-tema/dynamiskt-tema]].
2. Sessionens bakgrundsprogram körs som systemd --user-tjänster med automatisk
   omstart, och direktstart finns kvar som reserv. Allt går via `hypr/scripts/session-ctl.sh`,
   se [[../01-appar/hyprland]]. Gäller fullt ut från nästa inloggning. Fram till dess
   körs programmen som förut, utom hyprpaper, som går över till systemd vid nästa
   bakgrundsbyte (den startas ändå om varje timme).
3. `scripts/check.sh` och en pre-commit-hook.
4. `paccache.timer` påslagen (Jakob körde `sudo systemctl enable --now paccache.timer`).

Punkt 5: **beslutat att införa Timeshift** (rsync-läge, ext4) med
`timeshift-autosnap`, så att en kopia tas före varje pacman-uppdatering. Inga
schemalagda kopior till att börja med. Installationen kräver sudo, se
[[../05-todo/vantar-pa-jakob]].

## 2026-12-19 — Rofi-blur, Stör ej-synk; vila på laddare behålls

Från genomgången 2026-12-18 (se [[../05-todo/wishlist]]):
- Den döda rofi-regeln (window_rule på `class Rofi`) är ersatt av en
  layer_rule med blur, se [[../01-appar/rofi]].
- Stör ej-brickan i systemmenyn läser nu swayncs faktiska läge, se [[../01-appar/eww]].
- **Beslut:** hypridle ska fortsätta försätta datorn i vila efter 20 min även
  på laddare. Jakob vill ha det så.
- Kärnversionen i vaulten uppdaterad till 7.3.6.

## 2026-12-07 — Nya fönster tilas igen i stället för att maximeras

Super+Enter öppnade kitty ovanpå Claude-fönstret. Orsak: kitty bad om att bli
maximerad, och Hyprland gjorde som den sa. Lade tillbaka standardregeln
`suppress_event = "maximize"` för alla fönster i `hypr/rules.lua`, se
[[../01-appar/hyprland]]. Testat: kitty hamnar på höger halva.

## 2026-10-09 — Skärmeffekter med galleri

Jakob ville ha alla föreslagna shaders som inställningar med förhandsvisning.
Byggt som en gemensam mall (`effects.glsl`) och ett skript (`effects.sh`), så att
effekterna kan kombineras och damage tracking bara stängs av när något rörligt är
på. Galleri i eww med renderade förhandsbilder. Regnet ingår, och
`toggle-rain.sh`/`rain.glsl` är borttagna. Se [[../04-tema/skarmeffekter]].

## 2026-10-09 — Responsivare inställningspanel, stillastående regn som standard

- Inställningspanelen byter läge direkt vid klick, se [[../01-appar/eww]].
- Regnet: mätt ~1,9 W extra när det är animerat. Super+Shift+W ger nu
  stillastående regn (i princip gratis) och Super+Alt+W animerat, se
  [[../04-tema/regn-shader]].

## 2026-10-09 — Egen inställningspanel i eww

Jakob ville ha "massor med inställningar". Ny `settings-menu` med ljusstyrka,
nattljus, håll vaken, mikrofon, Stör ej, Bluetooth, regn, energiprofil och byte
av bakgrund, plus en genväg till GNOME-inställningarna för resten. Se
[[../01-appar/eww]]. waybar laddades om (SIGUSR2) med Jakobs ok, så wifi-knappen
syns.

## 2026-10-09 — Regn v2, wifi-knapp i waybar, Inställningar fungerar

- Regn-shadern omgjord (mjuk dis, tydliga linsdroppar, rinnande droppar), se
  [[../04-tema/regn-shader]].
- Ny wifi-knapp i waybar som öppnar wifi-listan och visar VPN, se
  [[../01-appar/waybar]].
- "Inställningar" gjorde ingenting: gnome-control-center startar inte utanför
  GNOME. Fixat med `XDG_CURRENT_DESKTOP=GNOME`, se [[../01-appar/eww]].

## 2026-10-09 — Menyerna: svenska, wifi-lista, ljudenhet, wlogout-text

- Regn-togglen: första försöket med `hyprctl eval` stoppades av Hyprland
  ("uniform time requires debug damage tracking to be switched off"). Nu stängs
  damage tracking av medan regnet är på, se [[../04-tema/regn-shader]].
- All menytext på svenska, wifi-listan har signalstaplar och "Ansluten", och
  volymmenyn har val av ljudenhet. Se [[../01-appar/eww]].
- wlogout: text under ikonerna och guldkant vid hover, se [[../01-appar/wlogout]].

## 2026-10-09 — Åtgärder efter genomgången av repot

Jakob valde punkterna 1–5, 8 (bara eww), 9–14 och 15 från genomgången (se
[[../05-todo/wishlist]]):
- Bakgrundsbytet laddar om waybar och swaync i stället för att starta om dem
  (Stör ej och notiserna försvann varje timme), och hyprpaper startas via
  Hyprland. Se [[../04-tema/dynamiskt-tema]].
- Regn-togglen använder `hyprctl eval`, eftersom `hyprctl keyword` inte fungerar
  med lua-config. Den slås på igen efter den timvisa reloaden. Se
  [[../04-tema/regn-shader]].
- De sista gamla gröna tonerna är bytta till mossgrönt (swaync-ankare, wlogout,
  hyprlock, där bara ett färgvärde ändrades).
- eww-menyerna följer det dynamiska temat (`eww/colors.scss`), stängs när man
  väljer något, och har fått genvägar till inställningar. Volymmenyn visar rätt
  ljudenhet, och ett `'` i wifi-lösenordet förstör inte längre kommandot. Se
  [[../01-appar/eww]].
- Inaktuella kommentarer och dokument rättade, README kompletterad, GPU-modulen
  mäter mer sällan.

## 2026-10-09 — Repot flyttat till Bakjob/helvetes-bra-ris

GitHub-repot flyttades från `HexagogoGames` till `Bakjob`. Den lokala mappen
ligger kvar i `~/dotfiles`, så alla symlinkar är orörda. Remote och `CLAUDE.md`
är uppdaterade till den nya adressen.

## 2026-10-09 — Rofi: ett klick startar appen

Ikonerna i app-menyn (Super + Space) gick inte att klicka på. Rofi kräver
dubbelklick som standard, nu räcker ett klick. Se [[vault/01-appar/rofi]].

## 2026-10-09 — VPN-status i wifi-menyn

Jakob körde VPN (eduVPN) men inget i riggen visade det. Lade till en VPN-rad
i eww-wifi-menyn och "· VPN" i systemmenyns nät-rad/waybar-tooltipen, se
[[vault/01-appar/eww]].

Första versionen hade å/ä/ö i en scss-kommentar, vilket slog ut all eww-styling.
Fixat samma dag, se [[vault/03-felsokning/eww-locale-och-scss-quirks]].

## 2026-09-19 — Alla gröna toner omräknade till "moss green"-familjen

Jakob: "om något är i färgen grön kan du ändra det till moss green. men
vill fortfarande att temat ska följa bakgrundsbilden. åtminstone löst."

**Statiska/anchor-värden:** räknade fram en sammanhängande familj i
HLS-rymden utifrån referensen `#8A9A5B` (samma hue/mättnad, olika
ljushet per roll) och bytte ut de gamla värdena
(`#7fa66b`→`#8a9a5b`, `#8fbf6f`→`#adbc80`, `#2c3a2e`→`#333724`,
`#3f5c42`→`#404437`) i **alla** filer som hade dem: `cava/config`,
`btop/themes/forest.theme`, `fastfetch/config.jsonc`,
`wallust/anchor/*` (4 filer), `spicetify/Themes/SvenskSkog/color.ini`,
`wlogout/style.css`, `starship.toml`, `eww/eww.scss`, `wob/wob.ini` —
grep:ade igenom hela repot för att inte missa någon (lärdom från tidigare
"tre filer missades i första omgången"-incidenten, se [[../04-tema/design]]).

**Dynamiskt tema:** för att fortfarande "löst följa bakgrundsbilden" utan
att låsa fast en enda grön ton, lade jag till wallusts `blend()`-filter
på `green`-rollen i alla fyra `wallust/templates/*`-mallar — blandar
bildens egna extraherade grönton 50/50 med moss green-referensen.
Testat live mot den faktiskt aktuella bakgrunden (`höst-utsikt-3.jpg`):
alla appar (waybar/kitty/rofi/swaync) fick samma konsekventa, mossgröna
ton (`#6B9A68`) för just den bilden. Se [[../04-tema/svensk-skog-palett]].

Startade om waybar/swaync för att visa det live direkt.
## 2026-09-19 — Namngiven grön identitet: "Moss green"

Jakob: "inte bara grönt skogstema. utan 'moss green' är den korrekta
gröna färgen." Verifierade referenshex mot flera oberoende källor:
`#8A9A5B` (dämpad, gulaktig grön). Dokumenterat i
[[../04-tema/svensk-skog-palett]] som den officiella gröna identiteten.
De befintliga gröna tonerna (`#2c3a2e`, `#7fa66b`) lutar mer mot
blågrön/klar lövgrön än den nya referensen — **inte ändrade än**, väntar
på om Jakob vill justera befintliga hex-värden eller bara använda "moss
green" som riktlinje framåt (t.ex. wallust-mappningen).

## 2026-09-18 — Skärmdumps-annotering (satty) + blåljusfilter (hyprsunset)

Efter internet-researchen om vanliga rice-verktyg (se wishlisten) valde
Jakob två: skärmdumpsannotering med en klickbar "Redigera"-notis, och
`hyprsunset`. Båda finns i officiella `extra`-förrådet.

- `hypr/scripts/screenshot.sh` (ny): tar skärmdump (område eller helskärm),
  kopierar till urklipp, visar en notis med en "Redigera"-knapp
  (`notify-send -A`, `--wait` implicit) som öppnar bilden i `satty` om man
  klickar den. `keybinds.lua` uppdaterad att peka hit istället för de gamla
  inline `grim`/`slurp`-kommandona.
- `hypr/hyprsunset.conf` (ny): två profiler, normal från 07:30, 4500K från
  20:00. Verifierade det faktiska configformatet direkt mot Hyprland-wikins
  HTML (en tidigare WebFetch-sammanfattning av samma sida hittade på ett
  felaktigt, "för perfekt" format som inte stämde - dubbelkollade rådata
  istället). Tillagd i `autostart.lua`.

**Inte installerat än** — `satty`/`hyprsunset` kräver `sudo pacman -S`, se
[[../05-todo/vantar-pa-jakob]]. Ingetdera fungerar förrän paketen finns.

## 2026-09-16 — Full rutingenomgång: allt friskt, ett medvetet obeslutat GRUB-val

Gick igenom hela riggen på begäran (processer/läckor, git-status,
diskutrymme, misslyckade tjänster, journal-storlek, pacman-orphans,
kärnfel/ACPI, batteri/temp). Allt friskt. Städade samtidigt två rejält
föråldrade vault-noter (`kitty.md`, `hyprland.md` — gammalt
placeholder-tema, `swaybg`, saknat wallust-system) och la till
`wallust/`/`systemd/` i CLAUDE.md:s filtabell.

**Fynd:** `linux-surface` (6.19.8) har lägre versionsnummer än vanliga
`linux` (7.2.4) — GRUB föredrar högst versionsnummer som förval, så
`linux` startar sannolikt automatiskt om Jakob inte aktivt väljer
`linux-surface` i menyn vid varje omstart. Erbjöd en ofarlig fix
(`GRUB_DEFAULT=saved`+`GRUB_SAVEDEFAULT=true`, rör inte aktiv session).
**Jakob valde att hålla koll själv istället** — inte ett problem, ett
medvetet val. Inget att åtgärda här om han inte ändrar sig.

Mindre kvarstående (ej brådskande, inte åtgärdat): `libwacom-surface`
(pennstöd) aldrig installerad, två föräldralösa paket (`rust`,
`hyprwayland-scanner`) kvar sen wallust-bygget.

## 2026-09-16 — s2idle-viloläget verkar löst av linux-surface (kontrollerat test lyckades)

Körde ett medvetet, övervakat test: `systemctl suspend` medan Jakob var
redo att väcka datorn. Skärmen släcktes på riktigt och Jakob kom tillbaka
in själv — första lyckade suspend/resume-cykeln sedan problemet
upptäcktes. Kärnloggen bekräftar: `PM: suspend entry (s2idle)` 21:54:54 →
`PM: suspend exit` 21:55:30. Hela riggen frisk efteråt. Se
[[../03-felsokning/s2idle-vaknar-aldrig]] för detaljer och reservationen
(kort test, inte samma sak som en lång vila/lock-stängning över natten —
håll ett öga på det några dagar). Strök sista öppna punkten i
[[../05-todo/vantar-pa-jakob]].

## 2026-09-16 — Längre hypridle-tider (dimma/lås/skärm-av/vila)

Jakob ville ha längre tid innan skärmen dimmas/låses/somnar. Ändrade
`hypr/hypridle.conf`: dimma 5→5 min (oförändrad), lås 5,5→10 min,
skärm av 6→15 min, vila 15→20 min. Startade om `hypridle` live (lågriskigt,
det är bara en idle-bevakare utan sessionsansvar, inte samma sak som
`systemd-logind`) — alla fyra regler bekräftat registrerade om i loggen,
inga fel. `systemctl suspend`-regeln (nu 20 min) är fortfarande samma
otestade `s2idle`-anrop, se [[../03-felsokning/s2idle-vaknar-aldrig]].

## 2026-09-16 — `linux-surface` installerad, strömknappen bekräftat löst

Jakob installerade `linux-surface` själv (research/checklista fanns redan
i [[../05-todo/linux-surface-installation]]). Kör nu
`6.19.8-arch1-3-surface`, `surface_aggregator`+HID/batteri/fan-moduler
laddade, `acpi_osi="Windows 2022"` + `pci=hpiosize=0` bekräftat i
`/proc/cmdline`, Secure Boot fortfarande avstängt (inget MOK-steg
behövdes). Hela dotfiles-riggen (Hyprland/waybar/hyprpaper/
wallpaper-cycle.timer) överlevde kärnbytet utan problem.

**Strömknappen fungerar nu** — bekräftat live av Jakob. En ny `gpio-keys`-
enhet med `KEY_POWER` dök upp (fanns inte med den vanliga kärnan, se
[[../03-felsokning/strömknapp-syns-inte]]), `systemd-logind` bevakar den,
och den redan befintliga `hypr/keybinds.lua`/`logind.conf.d`-configen
(gjord 2026-09-15, overifierbar då) fungerar nu i praktiken: kort tryck
öppnar wlogout-menyn.

**Suspend/vila (`s2idle`) är INTE verifierat löst** — Jakob har uttryckligen
inte rört det problemet. `hypridle`s auto-vila efter 15 min inaktivitet är
fortfarande aktiv utan bekräftad fungerande uppvakning. Se
[[../03-felsokning/s2idle-vaknar-aldrig]] och
[[../05-todo/vantar-pa-jakob]] — rör inte vila oövervakat tills det är
testat.

## 2026-09-15 — Rättelse: strömknappsfixen fungerar inte alls, tidigare diagnos ofullständig

Jakob testade med ett kort tryck efter gårdagens (samma dags) fix —
ingenting hände. Grävde vidare: `PNP0C0C` (ACPI:s standard-ID för en
strömknapp) finns inte alls i `/sys/bus/acpi/devices/`, bara locket
(`PNP0C0D`). Strömknappen ger alltså **ingen input-händelse
överhuvudtaget** som `systemd-logind` eller Hyprland kan se — varken
`hypr/keybinds.lua`s `XF86PowerOff`-bind eller
`logind.conf.d/power-button.conf` kan trigga på något som aldrig når dem.
Se [[../03-felsokning/strömknapp-syns-inte]].

Det betyder att min tidigare diagnos ("logind vinner racet mot Hyprland",
se posten nedan) var ofullständig — om logind aldrig såg knappen via en
normal input-enhet kan den inte ha varit mekanismen som stängde av datorn
direkt. Det skedde troligen i firmware/EC, under OS-nivå, samma lager som
`s2idle`-uppvaknandeproblemet. Båda problemen pekar nu mot samma fix:
`linux-surface`-kärnan (Surface-specifika drivrutiner för att exponera
knappen alls) — se [[../05-todo/vantar-pa-jakob]], inte påbörjat, Jakob
vill vänta.

`hypr/keybinds.lua`- och `logind.conf.d`-ändringarna ligger kvar (tekniskt
korrekta, ofarliga), men gör ingenting förrän kärnan är bytt.

## 2026-09-15 — Strömknappsfixen klar (efter en läskig svart skärm på vägen)

**Rättad ovan 2026-09-15 — fixen fungerar inte, se posten överst.**

Jakob körde de tre kommandona för `logind.conf.d/power-button.conf`. Det
sista (`sudo systemctl restart systemd-logind`) gav en svart skärm med
blinkande markör — jag hade felaktigt sagt att det brukar vara ofarligt.
Orsak (bekräftat i journalctl): omstart av logind river sönder den aktiva
grafiska sessionen (GDM-greetern startade om, drog med sig Hyprland-
sessionen). Jakob loggade in via TTY och körde `reboot` själv — en ren,
avsiktlig omstart, ingen krasch, ingen dataförlust. Se
[[../03-felsokning/logind-omstart-svart-skarm]] för fullständig logg och
lärdom (framöver: be alltid om en vanlig omstart istället för att döda
logind-processen live).

Efter omstarten: config bekräftat på plats, `systemd-logind` stabil
(`NRestarts=0`), Hyprland/waybar/swaync/hyprpaper alla friska,
`wallpaper-cycle.timer` överlevde och siktar fortfarande rätt. Strömknappen
fungerar nu som tänkt: kort tryck öppnar wlogout-menyn, långt tryck stänger
av på riktigt. Struken från [[../05-todo/vantar-pa-jakob]].

## 2026-09-15 — Uppstartsproblem (s2idle) + bakgrunden gick sönder igen efter tvingad omstart

Jakob stängde locket, datorn gick i `s2idle`-viloläge (`systemd-logind`-logg:
"Lid closed. Suspending..." kl 06:40:45) och vaknade aldrig — helt dött,
inga lampor/fläktar, krävde 20-30 sek intryckt strömknapp utan laddare för
att hård-resetta. Kör vanlig `linux`-kärna utan Surface-specifika
EC-patchar - troligen ett känt `s2idle`/EC-låsningsproblem på Surface-
hårdvara. Inte relaterat till dotfiles-configen. Rekommenderad fix
(`linux-surface`-kärnan) och statusen på detta ligger i
[[../05-todo/vantar-pa-jakob]] — stort systembeslut, inte påbörjat.

Samma omstart avslöjade en separat, självförvållad bugg: `hyprpaper.conf`
pekade sedan tidigare samma dag på `.current.jpg`, en symlink som
`wallpaper-cycle.sh` skulle skapa vid sin första körning — men skriptet hade
bara committats, aldrig körts (väntade på Jakobs OK, se
[[../04-tema/dynamiskt-tema]]). Efter omstarten fanns alltså ingen giltig
bildväg → svart bakgrund. Se
[[../03-felsokning/hyprpaper-current-symlink-saknades]]. Fix: skapade
symlinken manuellt mot ankarbilden och startade om hyprpaper — inget av det
dynamiska temasystemet aktiverades i samband med detta.

Lade även till `vault/05-todo/vantar-pa-jakob.md` (och en regel om den i
`CLAUDE.md`) — en samlad lista över allt som väntar på en åtgärd från Jakob
själv, så det inte försvinner i löpande text.

## 2026-09-15 — Strömknappen stänger inte längre av direkt vid kort tryck

Jakob råkade klicka på strömknappen och datorn stängdes av direkt. Orsak:
`systemd-logind` hanterar strömknappen (`HandlePowerKey=poweroff`, aldrig
ändrat från förvalet) helt utanför Hyprland — Hyprland ser aldrig
knapptrycket, så ingen keybind kunde fånga det tidigare.

Fix (systemd 261 stödjer att skilja kort/lång tryckning nativt):
- `hypr/keybinds.lua`: `XF86PowerOff` bunden till samma wlogout-kommando som
  `Super+Shift+E`.
- Jakob skapar själv `/etc/systemd/logind.conf.d/power-button.conf`
  (`HandlePowerKey=ignore`, `HandlePowerKeyLongPress=poweroff`) och kör
  `sudo systemctl restart systemd-logind` (eller väntar till nästa omstart -
  känslig tjänst, inte något jag kör live åt honom).

Resultat: kort tryck öppnar power-menyn, långt tryck stänger av på riktigt.

## 2026-09-15 — Wallpaper loopar nu genom alla bilder (hyprpaper stödjer det nativt)

Jakob tog bort `forrest-background1.png` själv (inte hans egen bild) och
frågade om de kvarvarande bilderna kan loopa som bakgrund. Kollade
källkoden (`src/ui/UI.cpp`) istället för att gissa: den installerade
hyprpaper-versionen har **inbyggt bildspel** — om `path` i `wallpaper { }`
pekar på en **mapp** istället för en fil skapas en timer
(`CImagesData`/`onRepeatTimer`) som växlar bild var `timeout`-sekund.

Ändrade `hyprpaper.conf`: `path` pekar nu på hela
`images/backgrounds/`-mappen (de 7 kvarvarande höstskog-/höst-utsikt-bilderna),
`timeout = 1200` (20 min), `order = default` (filnamnsordning). Verifierat
live: dödade och startade om hyprpaper, skärmdump bekräftar en av
höstskog-bilderna visas fint fylld.

## 2026-09-15 — Rättat felnamngivning: bilderna är höst, inte vår

Jag gissade att de fyra översvämmade skogsbilderna (fotograferade 2024-04-14,
döpta `vårskog-1.jpg`…`vårskog-4.jpg`) var vårbilder utifrån EXIF-datumet, och
skrev det i [[../04-tema/design|design.md]]. Jakob rättade: de är faktiskt
höstbilder. Döpte om till `höstskog-1.jpg`…`höstskog-4.jpg` och fixade
referensen i `hypr/colors.lua` (ankarbild-kommentaren) och texten i
`design.md`. Lärdom: fråga hellre än att lita på EXIF-datum för att gissa
årstid/motiv i egna foton.

## 2026-09-15 — Sorterade Jakobs mobilfoton i images/, på rätt kriterium andra försöket

Jakob lade in 15 egna mobilfoton (Samsung) i `images/backgrounds/` och bad om
en sortering: ta bort de som inte passar som bakgrund, döp om de som blir kvar.

**Första försöket var fel typ av bedömning** — sorterade estetiskt (mulen
stämning, om en person syntes i bild, om motivet var "skog nog"). Jakob
rättade: han gillade alla bilderna estetiskt, och var ute efter en **ren
teknisk bedömning** av vilka som faktiskt passar den här skärmens upplösning/
proportioner (2256×1504, liggande, 3:2). Återställde allt till original
(inklusive de 10 som redan flyttats till papperskorgen) och gjorde om.

**Den tekniska bedömningen:** med `fit_mode = cover` (hyprpaper) skalas bilden
så den fyller skärmen utan kanter, och förlusten beror på käll-bildens
orientering/proportion relativt skärmens 3:2:
- **Liggande** (4032×3024, 4:3) → cover-fit beskär bara **~11%** av bilden.
- **Stående** (3024×4032 eller 2208×2944) → cover-fit beskär hela **~50%** —
  antingen toppen eller botten av motivet försvinner helt.
Upplösningen var gott och väl tillräcklig på alla bilder oavsett — ingen
behöver skalas upp, bara ren orientering avgjorde.

**Borttagna (8, liggande→stående, flyttade till papperskorgen — inte
permanent raderade, eget fotomaterial är oersättligt):** de 8 stående
bilderna (3 från 2024-04-14, alla 5 kvarvarande från 2025-02-16 inkl. de
fyra som första försöket kallade "vinterskog").

**Behållna och omdöpta (7, alla liggande, ~11% beskärning):**
- `20240414_18{2049,5239,5241,5553}.jpg` → `vårskog-{1,2,3,4}.jpg`
  (kronologisk ordning, våröversvämmad skog).
- `20251028_0926{35,42,47}.jpg` → `höst-utsikt-{1,2,3}.jpg` (kronologisk
  ordning, höstutsikt).

## 2026-09-15 — Spotify + eget Spicetify-tema (Svensk skog) live

Jakob installerade `spotify-launcher` (officiella `extra`-repot) och
`spicetify-cli` (AUR via yay) själv. Claude laddade ner Spotify-klienten
(`spotify-launcher --no-exec` för att inte öppna ett onödigt GUI-fönster),
startade den sedan på riktigt för att skapa prefs-filen, och byggde ett eget
tema i `~/.config/spicetify/Themes/SvenskSkog/` mot den riktiga
referensmallen i `/opt/spicetify-cli/Themes/SpicetifyDefault/` (inte gissat
color.ini-format) — `color.ini` mot exakt
[[../04-tema/svensk-skog-palett]]-paletten, `user.css` baserad på spicetifys
egna sensible defaults. Jakob loggade in själv, `spicetify backup apply`
kört, bekräftat live med skärmdump (mörkgrön bakgrund, guld progressbar,
musik spelar). Flyttade sedan in temat i dotfiles-repot
(`spicetify/Themes/SvenskSkog/`, symlinkad till `~/.config/spicetify/Themes/
SvenskSkog`) på Jakobs begäran — bara själva temat, inte `CustomApps`/
`Extensions`/`config-xpui.ini`. Tillagd i CLAUDE.md:s mappningstabell.

## 2026-09-15 — Paletten officiellt döpt "Svensk skog", Spotify-plan i wishlist

Jakob döpte färgschemat till **"Svensk skog"** och ville ha det formaliserat
i vault. Skapade [[../04-tema/svensk-skog-palett]] som den nya kanoniska
referensen (hex-tabell inkl. border-färgen som saknades i den gamla tabellen,
border-regeln, var den används) — `design.md` länkar dit istället för att
duplicera. Städade två föråldrade referenser till "Gruvbox Dark" i
`wishlist.md` som blivit fel sedan färgbytet till Svensk skog.

Jakob vill installera Spotify + Spicetify (kräver `sudo`/AUR, körs av honom
själv) och få ett eget spicetify-tema i exakt Svensk skog-paletten senare —
lagt i [[../05-todo/wishlist]].

## 2026-09-15 — Full resursgenomgång: wob var död, ac-sound-watch sårbar

Jakob bad om en fullständig genomgång efter cava-läckan. Hittade två till
strömmande skript med samma sårbarhetsmönster: `wob-init.sh` (samma
`tail -f | wob`-pipe som cava hade — och visade sig vara **helt död**, ingen
läste längre från pipen, så volym-/ljusstyrke-OSD:n visade ingenting) och
`ac-sound-watch.sh` (oändlig `while true` för laddar-ljud, bara en instans
men samma latenta risk). Båda fick samma self-cleanup-tillägg som
`cava-waybar.sh`. Startade om `wob` och verifierade OSD-stapeln fungerar
igen med en skärmdump.

Bredare koll utöver det: inga dubbla waybar/eww/swaync/hyprpaper-instanser,
inga zombie-processer, minnet dominerat av Firefox/VS Code/Claude (inte
riggen). Inget annat läcker just nu. Se
[[../03-felsokning/cava-process-lacka]] för allt i detalj.

## 2026-09-15 — Hittade och fixade en riktig resursläcka: 22 cava-processer

Jakob undrade om 12% GPU var mycket för idle desktop och bad om en generell
resurs-felsökning ("om något i min rice tar för mycket vill jag att det ska
ändras på"). Hittade **22 st körande `cava`-processer**, varav bara 2 hörde
till den faktiska waybar-instansen — resten föräldralösa efter upprepade
waybar-omstarter under kvällen. Orsak: `cava-waybar.sh` körs som en
strömmande modul som aldrig dör med waybar (blir barn till `init` istället)
— **händer vid varje waybar-omstart**, inklusive Jakobs egen
`Super+Shift+R`-genväg, inte bara under den här sessionen.

Fixat: skriptet dödar nu sina egna gamla instanser innan det startar en ny.
Testat med 3 omstarter i rad — exakt en ren instans kvar varje gång. Se
[[../03-felsokning/cava-process-lacka]] för detaljer.

## 2026-09-15 — GNOME quick-settings-layout i systemmenyn (egen palett)

Jakob ville låna layouten från GNOMEs quick-settings-panel för Wifi/Stör ej —
inte panelen bokstavligen (sitter hårdkodad i gnome-shell), utan mönstret:
fyrkantiga toggle-brickor sida vid sida istället för radlista, aktiv fylls
solid (i vår guld-palett, bekräftat med Jakob — inte GNOME:s blå/grå).
Implementerat som `.tile-grid`/`.tile` i `eww.scss`.

Hittade en genuin begränsning på vägen: **Nerd Font PUA-glyfer (U+E000–
U+F8FF) går inte att skriva direkt i mina svar** — blir tysta tomma strängar
i filen. Löst genom att injicera exakt codepoint via en liten `python3`-
engångskörning (`'\U0000XXXX'`-escape) istället, verifierat med hexdump att
rätt UTF-8-bytes faktiskt landade. Se [[../04-tema/design]] för detaljer.

## 2026-09-15 — Hittade den riktiga swaync-bulan (blur, inte storlek), bytte ikon

Jakob rapporterade att swaync-notiser fortfarande "sträckte sig över för stor
del av skärmen" trots gårdagens storleksfix. Testade live — notiskortet
självt var faktiskt redan litet (~340px), men den **suddiga (blurrade) ytan**
sträckte sig ända ner till skärmens botten. Orsak: Hyprlands
`layerrule = blur` täcker hela layer-surface-rektangeln, och swaync gör den
ytan hög (för att kunna stapla flera notiser), inte bara det synliga kortet.
Provade `ignorezero` (blurra bara där alpha > 0) men den lua-bindningen stödjer
inte det fältet ("unknown field") — enklaste fixen blev att stänga av blur
helt för `swaync-notification-window` (kontrollcentret behåller sin, det är en
fast liten yta utan samma problem). Verifierat med `--verify-config` och en
riktig testnotis.

Samtidigt: systemmeny-ikonen i waybar (📊-emoji) byttes mot en riktig Nerd
Font-glyf (tachometer/mätare, U+F0E4) — konsekvent med resten av barens
monokroma ikoner istället för en färgad emoji. Verifierade att glyfen faktiskt
finns i fonten först (`fc-list ":charset=F0E4"`) innan jag gissade.

## 2026-09-15 — Slog ihop dubbla power-profile-kontroller till en

Jakob påpekade att power-profile kunde ändras på två ställen: batteriets
högerklick (hårdkodad till power-saver) och en separat `custom/power-profile`-
modul (cyklar alla tre lägen). Battery-menyn (öppnas via vänsterklick på
batteriet) har redan en fullständig profilväljare med tidsuppskattningar per
läge — så den täcker samma behov bättre. Tog bort `custom/power-profile`-
modulen och dess två skript helt, samt batteriets `on-click-right`-genväg.
Kvar: **en** väg att ändra power-profile — klicka batteriet, välj i menyn.
Städade bort matchande död CSS (inklusive en kvarglömd `#network`-referens
sedan wifi-konsolideringen).

## 2026-09-15 — Power-knappar i systemmenyn (vila/starta om/stäng av)

La till Vila, Starta om, Stäng av i eww-systemmenyn (samma `systemctl`-kommandon
som wlogout redan använder) — Jakob ville ha dem åtkomliga där också, inte bara
via wlogout-overlayn. Starta om/Stäng av fick en röd varningsfärg (`.menu-item
danger`) för att skilja dem visuellt från de mindre drastiska knapparna, ingen
extra bekräftelsedialog (matchar wlogouts eget beteende — direkt vid klick).
Verifierat med skärmdump (klickade inte på dem, av uppenbara skäl).

## 2026-09-15 — Städade bort dubbel wifi, cava bredare och flyttad

Jakob påpekade att wifi fanns på två ställen: en egen `network`-ikon i waybar
(öppnade `wifi-menu`) och en toggle inne i den nya systemmenyn. Tog bort
`network`-modulen ur waybar helt — systemmenyns "Nätverk"-rad är nu klickbar
och öppnar `wifi-menu` (med den riktiga nätverkslistan) istället för att
duplicera logiken. Samtidigt: `custom/cava` flyttad till `modules-center`
(mellan mpris och klockan) och gjord bredare (`bars` 8→18). Städade också bort
kvarglömda `custom/sep1-3`-definitioner (redan overksamma sedan
kapsel-grupperingen). Verifierat live med skärmdump.

## 2026-09-15 — Eww-systemmenyn byggd och live, waybar-städning + dekor

Byggde den tidigare designade eww-systemmenyn på riktigt (inte bara Artifact-
mockup): ny `system-menu` i `eww.yuck` visar Minne/Temperatur/Nätverk +
snabbåtgärder (Wifi, Stör ej, Ljudinställningar, Lås skärm), öppnas via en ny
📊-modul (`custom/systemstats`) i waybar. Datakälla: nytt skript
`eww/scripts/system-stats.sh`, delat med waybars tooltip via
`waybar/scripts/systemstats-tooltip.sh`.

Jakob ville ha **CPU% och GPU% kvar synliga direkt i waybar** (inte gömda i
menyn) — så bara minne/temp/nätverk flyttades in, `cpu`/`custom/gpu`-modulerna
återställda med samma beteende som förut (klick öppnar btop/intel_gpu_top).

Två fällor på vägen, dokumenterade i
[[../03-felsokning/eww-locale-och-scss-quirks]]: systemet kör svensk locale så
`top`/`free` byter fältnamn och decimaltecken (måste tvinga `LC_ALL=C`), och en
svensk bokstav + emoji i en `eww.scss`-kommentar fick ewws SCSS-kompilator att
injicera en `@charset`-rad som eww sen inte kunde tolka.

Övrigt samtidigt:
- Waybar: mer dekorativ (diagonal gradient istället för platt yta, varm
  guld-underglöd), `margin-left`/`margin-right` 10→0 (ingen gap mot skärmkanten).
- Hyprland: `gaps_in`/`gaps_out` 8/14 → 4/6 (mindre mellanrum mellan fönster).
- Tog bort `waybar/scripts/gpu.sh` och la sen tillbaka den (kort felaktig
  borttagning under omstruktureringen).

Uppdaterad [[../05-todo/wishlist]] — eww-systemmenyn är nu avbockad.

## 2026-09-15 — Eww-systemmenyns designrunda påbörjad, animationer justerade

Byggde en fjärde provrums-Artifact, "Menysmedjan"
([[../05-todo/menysmedjan]]), för spinoff-projektet eww-systemmeny: struktur
(fristående vs. ihopslagen med wifi/volym/batteri), utlösarplats i waybar,
vilka snabbåtgärder/info som ska ingå, och om en utökad vy med sparklines ska
finnas. Låst mot det riktiga färdiga temat (mörkgrönt/guld) för korrekt förhandsvy.
Väntar på Jakobs val innan implementation.

Samtidigt: nytt-fönster-animationen gjord långsammare och lite bouncy (egen
`bouncy`-kurva, easeOutBack-stil), och fullscreen-övergången (`windowsMove`)
gjord långsammare med en mjuk `smooth`-kurva. Se [[../04-tema/design]].

## 2026-09-15 — swaync förenklad: bort med hover-expand, mindre storlek

Jakob gillade inte att swaycs kontrollcenter tog upp typ halva skärmen. Orsaken:
`fit-to-screen: true` gjorde att det sträckte sig oavsett satt höjd. Satt till
`false`, dragit ner `control-center-width/height` och
`notification-window-width` (400/600/400 → 340/420/340). Tog bort hela
hover-to-expand-CSS-hacket (avfärdat — GTK-CSS saknar en riktig
line-clamp-egenskap, och click-to-expand bedömdes inte vara "lätt" nog för att
vara värt det). Verifierat med riktiga skärmdumpar av både en testnotis och
kontrollcentret — kompakt nu.

## 2026-09-15 — Reload genomförd: hyprpaper-schemat var fel, waybar mer transparent

Körde `hyprctl reload` + omstart av waybar/wob/eww/swaync/wallpaper-daemon (godkänt
av Jakob). Upptäckte att `hyprpaper.conf` inte fungerade alls — den installerade
hyprpaper-versionen (byggd mot hyprtoolkit) använder ett helt nytt config-schema
(`wallpaper { monitor = ...; path = ...; fit_mode = cover }` istället för klassiska
`preload=`/`wallpaper=`-rader). Se [[../03-felsokning/hyprpaper-nytt-config-schema]]
för hur det spårades ner. Wallpapern syns nu bekräftat (skärmdump).

Hittade och fixade tre filer som missats helt i förra implementationsomgången:
`wob/wob.ini`, `cava/config`, `eww/eww.scss` (alla hade fortfarande hela den gamla
cyan/blå paletten). La till en blur-`layer_rule` för eww-dropdown-fönstren som
aldrig haft en.

Jakob bad om mörkgröna borders istället för guld (gäller bara kant-egenskaper,
inte fyllningar) — uppdaterat i Hyprland/kitty/rofi/swaync/wlogout/hyprlock/waybar.
Förstärkte waybars workspace-dots (lövgröna istället för grå, större
storleksskillnad aktiv/inaktiv, egen badge-bakgrund) efter att en zoomad
skärmdump visade att de fanns men var för subtila.

Verifierade `ttf-ibm-plex` installerat (Jakob körde själv) med en riktig
kitty-skärmdump — starship/font/rundade hörn renderar korrekt.

Sist: gjorde waybar mer transparent (0.6→0.38 alpha) och gav klickbara moduler
en tydlig "knapp"-look (egen chip med kant, hover-lyft) istället för bara text på
rad. Justerade `height` i config.jsonc 34→44 för att matcha den nya modulhöjden.

**eww-systemmenyn (GNOME quick-settings-stil)** sparas medvetet till en egen
designrunda efter att temat är klart — se [[../05-todo/wishlist]].

## 2026-09-14 — Temaomdesign implementerad: Glassy + egen "forest"-palett

Jakob bytte estetik Vibrant → Glassy, la in sin egen wallpaper
(`forrest background1.avif`, konverterad till PNG) och bad om en mörkgrön/
genomskinlig palett hämtad ur bilden istället för Gruvbox Dark. Extraherade
riktiga dominant-färger ur fotot med ImageMagick och byggde paletten på dem
(botten `#17211a`, guld-accent `#d4a24a`, löv-grön `#7fa66b`, se
[[../04-tema/design]] för fullständig tabell).

**Implementerade allt i skarpa config-filer** (inte bara beslutat): hyprland.lua
(gaps/rounding/blur/opacity/animationer/kantfärger), hyprpaper.conf (ny),
autostart.lua (swaybg→hyprpaper, cursor-setup), hyprlock.conf, kitty.conf (IBM
Plex Mono + symbol_map-fallback för ikoner), waybar config.jsonc+style.css
(mpris, punkt-workspaces, kapslar), rofi (grid-läge, recolor), swaync (recolor +
hover-expand-försök), wlogout (recolor + `-gtk-icontheme()`-ikoner), btop (eget
"forest"-tema, minimal layout), fastfetch, starship.toml.

Validerat: `Hyprland --verify-config` → `config ok`, Lua-syntax, JSON/JSONC.
**Inget laddat i den körande sessionen än** — väntar på godkännande för
reload/omstart. Kvarstår: `ttf-ibm-plex` måste installeras manuellt (kräver
sudo), swaync-hovern är en CSS-approximation att verifiera i praktiken.

## 2026-09-14 — Estetik ändrad Vibrant → Glassy, påbörjar implementation

Jakob bytte sista minuten-beslut: **Glassy** istället för Vibrant (rounding 18,
border_size 1, blur på/size 8/passes 3, active/inactive opacity 0.92/0.62, gaps
8/14). Allt annat i [[../04-tema/design]] oförändrat. Alla beslut är nu klara —
påbörjar faktisk implementation i config-filerna.

## 2026-09-14 — Temaomdesign klar: btop/fastfetch/starship + nytt spinoff-projekt

Sista rundan: **btop** befintligt Gruvbox-community-tema (inte eget hex-exakt tema),
**fastfetch** klassisk (logga + specs), **starship** medel (katalog + git-status).
Jakobs svar om btop-layout visade sig egentligen beskriva en helt annan sak — en
**GNOME quick-settings-stil eww-systemmeny** (kompakt + utökad vy, info + snabb-
åtgärder som wifi-toggle, inte btop-baserad). Flyttat till [[../05-todo/wishlist]]
som ett eget framtida projekt istället för att klämmas in här.

**Alla frågerundor för temaomdesignen är nu klara** — se [[../04-tema/design]] för
den fullständiga sammanställningen. Nästa steg är att faktiskt implementera
besluten i config-filerna (inte gjort än, bara beslutat).

## 2026-09-14 — Cursor, hyprlock, wlogout beslutade

Runda 6: **cursor** Adwaita 24px (medvetet inget custom-tema, noll extra
installation). **hyprlock** minimal — klocka + lösenordsfält, blurrad wallpaper,
inget mer. **wlogout** ikon-rad utan textetiketter. Enda kvarvarande punkten:
matcha btop/fastfetch/cava/starship mot Gruvbox-paletten. Detaljer i
[[../04-tema/design]].

## 2026-09-14 — Rofi + notiser beslutade

Runda 5: **rofi** blir `grid`-läge nära fullskärm, centrerad — live-filtrering medan
man skriver är rofis standardbeteende, ingen extra konfig krävs. **Notiser**
(swaync) topp-höger, kompakt som standard men ska expandera vid hover för
detaljerad vy — flaggat i [[../04-tema/design]] som osäkert (inte standard-swaync,
verifieras vid implementation). Ikonberoende för rofi grid också flaggat.

## 2026-09-14 — Animationer beslutade, gradient-kant avfärdad

Runda 4: fönster **popin** vid öppning/stängning, **slide** vid workspace-byte,
tempo **snabbt/snappy** (~150-200ms). Den roterande gradient-kanten från mockuparna
blir **inte** en skarp Hyprland-effekt — bara enkel solid accentkant
(`col.active_border = fe8019`, redan beslutad i runda 1). Detaljer i
[[../04-tema/design]].

## 2026-09-14 — Waybar-layout beslutad: topp, kapslar, punkter, + mpris

Runda 3 (Panelsmedjan) klar: panel i **toppen**, moduler grupperade i **kapslar**
(rundad bakgrund per zon), workspace-stil **punkter** (inga siffror). Ny modul:
**mpris** (media-widget) tillagd i center-zonen. Övriga moduler (cava, gpu, network,
battery, power-profile) oförändrade. `custom/tray`/väder inte tillagda. Färdig
`config.jsonc`/`style.css`-skiss i [[../04-tema/design]].

## 2026-09-14 — Typografi beslutad: IBM Plex Mono, medel, glyf-ikoner

Runda 2 (Bokstavssmedjan) klar: **IBM Plex Mono överallt** (UI + terminal), textstorlek
**medel** (waybar 13px, kitty 12.0pt), **inga ligaturer** (fonten saknar dem), **glyf-
ikoner** i waybar (befintlig konvention). Detaljer och färdiga config-snuttar i
[[../04-tema/design]].

## 2026-09-14 — Wallpaper: Jakobs eget beslut, verktyg blir hyprpaper

Jakob bestämmer wallpaper-bild och -konfiguration helt själv, inte via
frågerundorna. Bekräftat verktygsval: **hyprpaper** ersätter `swaybg` (som är vad
som faktiskt kör i autostart just nu). `hyprpaper 0.8.4-8` redan installerat.
Rör inte `autostart.lua` förrän Jakob är klar och ber om bytet. Byggde en andra
Artifact, "Bokstavssmedjan" ([[../05-todo/bokstavssmedjan]]), för runda 2:
typografi (fontparning/ligaturer/storlek/ikonstil) ovanpå det låsta
Vibrant/Gruvbox Dark-läget.

## 2026-09-14 — Temaomdesign påbörjad: Vibrant + Gruvbox Dark

Jakob beslutade att göra om hela tema/layout-designen från grunden — allt tidigare
var placeholder. Byggde en interaktiv Artifact ("Riggsmedjan",
[[../05-todo/temaverkstad]]) för att utforska estetik × färgschema × mättnad live.
Första beslutet: **estetik Vibrant, mörkt läge, Gruvbox Dark-palett** (accent
`#fe8019`, rounding 14, border_size 3, gaps 8/12, lätt blur, active/inactive
opacity 0.97/0.78). Detaljer i [[../04-tema/design]]. Fortsätter runda för runda
(typografi, waybar-layout, wallpaper, animationer, rofi/notiser, osv.).

## 2026-09-14 — Lade till `.gitignore`

Fanns ingen tidigare. Lade till `*.code-workspace` (fångar VS Codes tendens att
återskapa en tom `rice.code-workspace`, se raden nedan) samt vanligt editor-/OS-skräp
(`.vscode/`, swap-filer, `.DS_Store`).

## 2026-09-14 — Waybar-knappen öppnar dotfiles direkt, workspace-fil borttagen

`custom/hyprland-config`-modulen i waybar döpt om till `custom/dotfiles` och
`on-click` ändrad från `code --new-window ~/dotfiles/rice.code-workspace` till
`code --new-window ~/dotfiles` — öppnar repot direkt istället för via en separat
multi-root-workspace-fil. `rice.code-workspace` borttagen (innehöll bl.a. en
föråldrad referens till den redan borttagna `hypr.conf-backup-20260913/`, och hette
mappen `vault (anteckningar)` internt — därav döptes vault-rubrikerna om tidigare
idag). Uppdaterade CSS-selektorer i `waybar/style.css` och noterna i
[[../01-appar/waybar]] och [[../00-oversikt/dotfiles-struktur]] i samma veva.

Waybar körde fortfarande gamla configen i minnet efter redigeringen (startades vid
omstarten, innan filen ändrades) — knappen pekade tillfälligt på den redan borttagna
`rice.code-workspace` och gjorde inget vid klick. Jakob startade om waybar manuellt;
knappen bekräftat fungerande efteråt.

## 2026-09-14 — Hyprland lua-migrering klar, backup borttagen

Jakob startade om datorn. `hyprctl systeminfo` bekräftar `configProvider: lua`,
`hyprctl configerrors` tomt, och autostart (waybar/swaync/eww/swaybg/cava) kom upp
korrekt. Lua-configen är alltså verifierad i praktiken, inte bara syntaktiskt. Tog
bort `hypr.conf-backup-20260913/` (repo + symlink i `~/.config/`) — behövs inte
längre. Se [[../03-felsokning/hyprland-lua-migration]].

Samtidigt: gjorde vault-hanteringen i `CLAUDE.md` till en tydlig, obligatorisk rutin
(sköts automatiskt, utan att fråga om lov) istället för en rekommendation, och döpte
om vault-rubrikerna till bara "Vault"/`vault/` (utan undertitel).

## 2026-09-14 — Hyprland lua-config verifierad giltig

Körde `Hyprland --verify-config` mot `hypr/hyprland.lua` (riskfritt, startar ingen
compositor). Resultat: `config ok`, exit 0. Alla `.lua`-filer passerade även
`luac5.4 -p`. Se [[../03-felsokning/hyprland-lua-migration]] för detaljer — kvarstår
fortfarande att verifiera beteende i praktiken med en riktig reload.

## 2026-09-14 — Dotfiles-migrering till `~/dotfiles/`

- Flyttade all rice-config (`hypr`, `hypr.conf-backup-20260913`, `kitty`, `waybar`,
  `eww`, `rofi`, `swaync`, `wlogout`, `wob`, `cava`, `btop`, `fastfetch`,
  `starship.toml`, `~/.bashrc`, `rice.code-workspace`) från `~/.config`/`~` till
  `~/dotfiles/`, med symlinkar tillbaka på originalplatserna.
- **Varför:** köra Claude Code i hela `~/.config` exponerade orelaterade saker (gh-token,
  Firefox-profil, m.m.) — se resonemanget i chatthistoriken. Ett dedikerat
  git-versionerat dotfiles-repo med bara rice-relaterat innehåll är säkrare och ger
  historik/ångra.
- Verifierat: allt innehåll byte-identiskt efter flytt (md5sum, följt symlinkar med
  `-L`), inga trasiga symlinkar, alla körande processer (Hyprland, waybar, kitty, eww,
  swaync, cava) fortsatte köra opåverkade, `hyprctl configerrors` oförändrat tomt.
- Uppdaterade `rice.code-workspace` (flyttad in i repot) med alla mappar, inte bara de
  6 ursprungliga — samt waybar-knappen (`custom/hyprland-config`) som öppnar den.
- Upptäckte under tiden en pågående, ännu overifierad Hyprland lua-migrering — se
  [[../03-felsokning/hyprland-lua-migration]]. Rörde inget på WM-nivå.
- Skapade `CLAUDE.md` och den här `vault/`-strukturen.
- Git-repo initierat lokalt. **Ingen remote/push gjord** — Jakob gör det själv.
