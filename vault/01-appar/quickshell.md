# Quickshell

Paneler i QML som ersätter eww-panelerna en i taget. Projektet, faserna och
skälen finns i [[../05-todo/quickshell-projekt]]. Version 0.3.2 (`extra`).
`quickshell/` är symlinkad till `~/.config/quickshell`, så `qs` utan argument
kör den.

## Struktur

```
quickshell/
  shell.qml          en rad per panel + MenuIpc
  colors.json        från wallust (gitignorerad)
  components/        Theme, Colors, Menus (singletons) och designkomponenterna
    qmldir           en rad per komponent
  panels/            en fil per panel (Battery-, Volume-, Wifi-, Effects-, System-, SettingsMenu, Demo)
    qmldir           en rad per panel
```

**Ny panel:** skapa `panels/Namn.qml` med `MenuPanel` som rot, lägg till
`Namn 1.0 Namn.qml` i `panels/qmldir` och `Namn {}` i `shell.qml`. Öppnas med
`qs ipc call menus toggle <name>`. Explicita `qmldir`-filer behövs. Utan dem
genererar Quickshell egna, men då hittar qmllint inte våra singletons.

## Starta, stoppa, styra

- Tjänst: `systemd/user/quickshell.service` (`quickshell -n`, `Restart=on-failure`),
  symlinkad till `~/.config/systemd/user/`. Den startas av
  `hypr/scripts/session-ctl.sh` som de andra tjänsterna (`start|stop|restart quickshell`) och
  hoppas över om Quickshell inte är installerat. Se [[hyprland]].
- IPC (`components/MenuIpc.qml`):
  - `qs ipc call menus toggle <namn>`, `open <namn>`, `close`
  - `qs ipc call menus current` ger namnet på den öppna panelen (tomt om ingen)
  - `qs ipc call menus list` listar registrerade paneler
  En okänd panel ger en varning i loggen och inget annat.
- IPC går per Wayland-display: `qs ipc` hittar bara instanser på samma
  `WAYLAND_DISPLAY`. Från waybar och skript i sessionen är det automatiskt rätt.
- Loggar: `journalctl --user -u quickshell` eller `qs log`.

## Färger

`components/Colors.qml` (singleton) läser `quickshell/colors.json` med
`FileView` + `watchChanges` och tonar över till nya färger på 700 ms när temat
byts. Filen skrivs av wallust från `wallust/templates/quickshell-colors.json`, eller
kopieras från `wallust/anchor/quickshell-colors.json` för ankarbilden av
`wallpaper-cycle.sh`, se [[../04-tema/dynamiskt-tema]]. Om filen saknas eller
är trasig gäller Svensk skog-värdena som står i `Colors.qml`, och ogiltiga
värden (inte `#rrggbb`) hoppas över ett och ett.

Roller: `bg`, `surface` (Yta), `fg`, `fgDim`, `accent` (guld), `accent2`
(mossgrön), `green`, `red`, `border` (bara kanter), `hover`. Samma mappning som
eww plus `surface` och `accent2`, se [[../04-tema/svensk-skog-palett]].

## Design: komponenterna (fas 0)

Jakob ville ha "mer pizzazz" än eww men samma tema. Alla paneler byggs av de
här komponenterna, så de får samma känsla. Mått och tider ändras på ett ställe:
`Theme.qml`.

| Komponent | Vad | Viktigaste API |
|---|---|---|
| `Theme` (singleton) | tider, easing, radier, mellanrum, typsnitt | `fast` 140, `normal` 240, `slow` 420, `themeFade` 700; `radiusPanel/Card/Tile/Small`; `xs sm md lg xl`; `panelWidth` 340; `barGap` 44; `font`, `iconFont`; `textSmall/Normal/Title/Big` |
| `Colors` (singleton) | dynamiska färger, se ovan | `Colors.accent` osv. |
| `Menus` (singleton) | vilken panel som är öppen (en i taget) | `current`, `names`, `open(n)`, `close()`, `toggle(n)` |
| `MenuIpc` | `IpcHandler` med target `menus` | läggs en gång i `shell.qml` |
| `MenuPanel` | panelramen (rot i varje panel) | `name` (krävs), `rightOffset` (avstånd från högerkanten), `contentWidth`; barnen läggs i en kolumn, `width: parent.width` |
| `Card` | rundat kort, barnen i en kolumn | `padding`, `interactive`, `hovered`, `clicked()` |
| `Tile` | bricka/toggle | `glyph`, `title`, `subtitle`, `checked`, `toggled()` |
| `Slider` | reglage 0–1 med procent | `value`, `glyph`, `showValue`, `step`, `moved(v)`, `iconClicked()` |
| `ProgressBar` | stapel 0–1 | `value`, `barColor`, `shimmer`, `warnBelow`, `warnAbove`, `thickness` |
| `Header` | panelrubrik med ikonbubbla | `glyph`, `title`, `subtitle`; barn läggs till höger |
| `IconRow` | listrad | `glyph`, `text`, `value`, `active`, `interactive`, `clicked()` |
| `Segments` | val av flera lägen, guldbrickan glider till det valda | `options` (`[{key, glyph, title, subtitle}]`), `current` (en `key`), `selected(key)` |
| `Icon` | Nerd Font-glyf | `glyph`, `size`, `color` |

**Principer:**
- `Tile`, `Slider` och `Segments` ändrar inte sitt eget värde. De skickar
  `toggled()` / `moved(v)` / `selected(key)`, och panelen sätter värdet från källan (UPower, PipeWire …), så
  att de alltid visar sanningen. Undantag: medan man drar följer reglaget musen.
- Panelramen: glider ner 14 px, skalas från 0,94 och tonas in med lite
  fjädring (`OutBack`). Ut går snabbare och rakt (`InCubic`). Mjuk skugga
  (`RectangularShadow`), en svag ljusning uppifrån och en guldglans längs
  överkanten. Kort: ljusare vid hover och trycks ihop lite. Bricka: guldfylld när
  den är på, ikonen studsar vid byte. Reglage: spåret blir tjockare och knoppen
  växer vid hover, med en gloria när man drar. Stapel: glider till nytt värde,
  med ett ljussvep om `shimmer` (t.ex. när batteriet laddar). Listrad: en
  guldmarkering växer fram från vänster.

## Stäng när man klickar utanför

`MenuPanel` har en `HyprlandFocusGrab` på panelfönstret. Ett klick utanför
släpper greppet, och panelen stänger sig (`Menus.closedOutside`). Esc stänger
också. Det behövs ingen helskärmsyta som fångar klick, vilket är bra, eftersom
blur på en sådan yta täcker hela skärmen (samma problem som swaync-notiserna,
se `hypr/rules.lua`).

**Waybar-fällan:** klickar man på waybar-ikonen för en öppen panel stänger
greppet panelen först, och direkt efter kommer waybars `toggle`, som skulle
öppna den igen. `Menus.toggle` ignorerar därför en toggle av samma panel inom
350 ms efter en sådan stängning. Det är inte testat live än.

## Hyprland

`hypr/rules.lua` har en layer-regel för namnrymden `quickshell-menu`:
`blur = true`, `ignore_alpha = 0.5` (fönstret är större än panelen för att
få plats med skuggan, och utan gränsen blurras hela rektangeln, även
skuggkanten) och `no_anim = true` (panelerna har egna animationer). Fälten är
kontrollerade med `--verify-config`, och ett påhittat fält ger fel, så de är
riktiga.

## Hur det är testat (fas 0)

- `scripts/check.sh` kör Qt6:s qmllint (`/usr/lib/qt6/bin/qmllint`) på all QML.
  **Obs:** `/usr/bin/qmllint` är Qt5:s och säger "ok" till allt. Qmllint ger
  kvarvarande varningar om `PanelWindow`, `margins` och `Quickshell.Hyprland`.
  De beror på att qmllint inte förstår Quickshells typer, inte på fel i configen.
  qmllint fångar bara syntaxfel. Ett riktigt fel (Behavior på en `readonly`-egenskap)
  syntes först när Quickshell körde configen.
- Configen provkördes headless: en kopia i scratch, `QT_QPA_PLATFORM=offscreen`,
  utan `WAYLAND_DISPLAY`/`HYPRLAND_INSTANCE_SIGNATURE`, så att den inte kunde
  nå skärmen. `PanelWindow` kräver Wayland, så kopian hade `FloatingWindow`
  i stället. Allt laddade utan fel. IPC (`list`, `toggle`, `open`, `close`,
  `current`, okänd panel) fungerade, och colors.json byttes live (ogiltigt värde
  hoppades över). Demo-panelen renderades till PNG och såg rätt ut.
- **Inte testat:** den riktiga `PanelWindow` på skärmen (läge, blur, skugga,
  mask), `HyprlandFocusGrab` och waybar-fällan, hover/drag med riktig mus.

## Resursanvändning (för valet waybar eller Quickshell-bar)

Jakob värderar batteri högt. Som jämförelse har waybar 47 MB och ≈0,1 % CPU, se [[waybar]].

**Headless-mätning 2026-12-19** (inte live, se nedan). Den gjordes på en kopia av fas 0-configen
med `QT_QPA_PLATFORM=offscreen` och `FloatingWindow` i stället för `PanelWindow`.
RSS från `ps`, CPU-tid från `/proc/<pid>/stat` (utime+stime, 100 ticks/s):

| Läge | RSS | CPU |
|---|---|---|
| Vila, demo-panelen stängd (30 s) | 77 MB | 0 ticks, alltså 0 % |
| Demo öppen 10 s, med ljussvep | 86 MB | 0,25 s, ≈2,5 % av en kärna |
| Öppna och stäng 5 gånger på 10 s | 86 MB | 0,63 s, ≈6 % av en kärna |
| Vila efteråt (30 s) | 86 MB | 0 % |

- I vila använder Quickshell ingen CPU alls. Den ritar bara när något animeras.
  Minnet ökar med cirka 8 MB första gången en panel öppnas och ligger sedan kvar.
- **Bugg hittad och rättad under mätningen:** ljussvepet i `ProgressBar`
  (`shimmer`) animerade även när panelen var stängd. Det gav ≈0,5 % CPU hela
  tiden (29 ticks/min). Nu går det bara när panelens fönster syns
  (`QsWindow.window.visible`). Regel för alla paneler: **oändliga animationer
  ska vara bundna till att fönstret syns.**
- **Förbehåll:** offscreen ritar med mjukvara (CPU), så CPU-siffrorna under
  animationer är troligen högre än live, där GPU:n ritar. Minnet blir troligen
  högre live, eftersom Wayland- och GPU-bibliotek (Mesa) laddas, men hur mycket
  är inte mätt. En livemätning med `ps -o rss,times -p $(pgrep -x quickshell)` görs när
  Quickshell får köras i sessionen (väntar på Jakobs ok).

## Kända saker

- Quickshell varnar vid start: paketet är byggt mot Qt 6.12.0 men systemet har
  6.12.1, "likely to cause crashes". Det är en paketeringsfråga i Arch (en
  ombyggnad kommer normalt snart). `Restart=on-failure` startar om tjänsten om
  den kraschar. Håll ett öga på `journalctl --user -u quickshell`.

## Batterimenyn (fas 1, 2026-12-24)

`panels/BatteryMenu.qml`, `qs ipc call menus toggle battery`, öppnas från
batteriet i waybar. Visar procent och läge, tid kvar eller till full, energi i
Wh, effekt i watt, batterihälsa, energiprofil (Spara/Balans/Prestanda) och en
rad till GNOME:s energiinställningar.

- **Allt är händelsestyrt** från `Quickshell.Services.UPower` (`UPower` och
  `PowerProfiles`). Inga skript, ingen timer.
- **Batteriet hämtas ur `UPower.devices`** (`isLaptopBattery`), inte
  `displayDevice`: den senare saknar batterihälsa.
- **Enheter i API:t:** `percentage` är 0–1 men `healthPercentage` 0–100. Tider är
  i sekunder, `energy`/`energyCapacity` i Wh. Tiderna är 0 tills UPower har
  räknat ut dem, då står det "Beräknar tid …".
- **Tiden per profil är en gissning** (`≈`), med samma tal som i eww: Spara
  drar 0,8 och Prestanda 1,3 gånger Balans. Den visas bara vid urladdning.
- Laddningscykler finns i UPower men inte i Quickshells API, så de visas inte.
- `gnome-control-center` startas genom `systemd-run --user`, så att fönstret
  inte ligger i `quickshell.service` och dör när tjänsten startas om.

**Testat live:** öppna och stänga via IPC, skärmdump vid urladdning, och att
panelen följer med när profilen byts utifrån (`powerprofilesctl`).
**Testat headless:** att skriva profilen från QML når power-profiles-daemon, och
utseendet vid laddning, fulladdat och 9 % med påhittade värden.
**Inte testat:** laddning på riktigt (datorn gick på batteri), ljussvepet live i
den här panelen, klick med riktig mus (profilbrickorna, inställningsraden,
waybar-ikonen och 350 ms-skyddet).

| Läge | RSS | CPU |
|---|---|---|
| Stängd (20 s) | 150 MB | 0 % |
| Öppen, urladdning (10 s) | 164 MB | 0 % |
| Stängd igen (20 s) | 147 MB | 0 % |

## Demo-panelen

`panels/Demo.qml` visar alla komponenter med påhittade värden:
`qs ipc call menus toggle demo`. Den tas bort i fas 5.

## Livemätning (2026-12-24)

Startad live första gången med `session-ctl.sh start quickshell`, demo-panelen
öppnad och skärmdumpad. Den ligger rätt under waybar, med skugga och rätt färger.

| Läge | RSS | CPU |
|---|---|---|
| Vila efter start (20 s) | 121 MB | 0 % |
| Demo öppen, med ljussvep | 154 MB | ≈6 % av en kärna |
| Stängd igen (10 s) | 138 MB | 0 % |

Vilan kostar alltså ingen CPU, men minnet är högre än headless (77–86 MB) och
ungefär tre gånger waybars 47 MB. CPU vid öppen panel är högre live än
headless, inte lägre som antogs: ljussvepet ritar om ytan varje bildruta.

**Qt-varning vid start:** paketet är byggt mot Qt 6.12.0 men systemet har 6.12.1,
och Quickshell varnar för krascher tills paketet är ombyggt. Inget nytt
`quickshell` fanns i `extra` 2026-12-24. Ingen krasch sedd. Tjänsten har
`Restart=on-failure`. Kraschar den: kolla efter ett nytt paket först.

## Panelerna volym, wifi och effekter (2026-12-24)

- **Volym** (`volume`): händelsestyrt från PipeWire. Reglaget går till 150 %,
  strecket markerar 100 % och siffran blir röd över det. Ett programs alla
  strömmar visas som en rad, högst fem program.
- **Wifi** (`wifi`, `WifiMenu` + `WifiRow`): nät och anslutning från
  `Quickshell.Networking`, sökning bara medan panelen är öppen. Lösenordet går
  över D-Bus och hamnar aldrig i ett kommando. (eww-skriptet lade det i
  `nmcli`-argumenten, synligt i processlistan.) VPN läses med `nmcli`. Nya
  802.1X-nät hänvisas till GNOME:s inställningar.
- **Effekter** (`effects`): läser `~/.cache/hypr-effects` direkt, och klick köar
  `effects.sh`. Bilderna ligger i `images/effect-previews/`. Från fas 5 behövs
  inte `effects.sh sync`.

Inte testat: riktiga musklick, en riktig wifi-anslutning med nytt lösenord,
aktiv VPN och hörlurar/HDMI.

## Systemmenyn och inställningarna (2026-12-24)

- **System** (`system`): minne, GPU och temperatur läses var tredje sekund, bara
  medan panelen syns. GPU = vaken tid ur kärnans vilotid (RC6). Frekvensen är en
  ögonblicksbild, så "Vilar nu" kan stå under t.ex. 18 %. Panelen håller själv
  GPU:n lite vaken. Omstart och avstängning kräver ett andra klick inom 4 s, och
  ett dubbelklick räknas inte.
- **Inställningar** (`settings`): öppnas från systemmenyn. Ljusstyrkan går aldrig
  under 5 %. Nattljus och Håll vaken läses var femte sekund, resten är händelsestyrt.
- `SystemDnd` delar Stör ej mellan panelerna via `swaync-client --subscribe`.

Mätt med alla paneler inkopplade: 0 % CPU stängd, ~1 % av en kärna med
systemmenyn öppen, 164 MB RSS. Inte testat: strömknapparna på riktigt.

## Volym- och ljusstapeln: `Osd.qml` (2026-12-24)

`qs ipc call osd display volume|muted|brightness <procent>`, från `osd-volume.sh` och
`osd-brightness.sh` (~70 ms per tryck). Röd över 100 %, grå när ljudet är av.
Fönstret finns bara medan stapeln syns och släpper igenom klick. Funktionen kan inte
heta `show`, det krockar med `qs ipc show`.

Demo-panelen (fas 0) och eww togs bort samma dag.

**Byte mellan paneler:** vid ett av 30 snabba byten stängdes den nya panelen. Troligen
släpptes fokusgreppet när den gamla stängdes, eller så var det ett klick. `MenuPanel`
tar nu om greppet om det släpps inom 250 ms efter öppning (30 av 30 lyckades efteråt).

## Media, kalender, Bluetooth och strömmeny (2026-12-26)

- **Media** (`media`, klick på låten i waybar, högerklick = spela/pausa): omslag, spolning,
  blanda/upprepa och val av spelare, från MPRIS. `playerctld` filtreras bort (den speglar
  bara de andra). Tiden läses varje sekund, bara medan panelen syns.
- **Kalender** (`calendar`, klick på klockan): ISO-veckor och svenska röda dagar, uträknade
  lokalt. Kontrollerat mot Python för 2020–2040.
- **Bluetooth** (`bluetooth`, från systemmenyn och inställningarna): anslut, koppla från,
  glöm (två klick) och sök. Sökningen stoppas efter 30 s eller när panelen stängs.
  Enheter som kräver en kod paras via "Fler inställningar" (GNOME).
- **Strömmeny** (`power`, helskärm): `hypr/scripts/power-menu.sh` öppnar den och faller
  tillbaka på wlogout om Quickshell inte svarar. Logga ut, starta om och stäng av kräver
  ett andra tryck inom 4 s. En stillastående mus väljer inget kort.
- `MenuPanel` har `side: "right" | "left" | "center"`. Ny komponent: `RoundButton`.
- CPU med panelen öppen: media ~2 % av en kärna, övriga 0 %.

Provat i en gömd Hyprland-instans med låtsasspelare och ofarliga strömkommandon. `qs ipc`
hittar bara instansen på samma `WAYLAND_DISPLAY`. Inte testat: att para en riktig
Bluetooth-enhet och de riktiga strömkommandona från den nya menyn.
