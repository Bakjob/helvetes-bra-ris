# Väntar på Jakob

Saker jag inte kan eller inte ska göra själv — kräver sudo, ett beslut bara
Jakob kan ta, eller en handling utanför den här maskinens config (t.ex. testa
något live och bekräfta). Håll den här listan aktuell: ta bort raden när
punkten är klar, eller flytta den till [[../02-beslut/changelog]] med datum.

## Aktivt öppna

- **Quickshell: ok att starta och titta på demo-panelen** (2026-12-19), se
  [[../01-appar/quickshell]]. Fas 0 är klar men inte startad. Två steg:
  1. `~/.config/hypr/scripts/session-ctl.sh start quickshell` startar tjänsten.
     Inget syns, för alla paneler är stängda från början, och eww och waybar
     påverkas inte. Startar den inte av någon anledning är den annars igång
     efter nästa inloggning, eftersom den nu ingår i sessionsstarten.
  2. `qs ipc call menus toggle demo` öppnar demo-panelen uppe till höger.
     Kolla läget under waybar, blur, skugga, animationerna och hover, och att
     den stänger vid klick utanför och med Esc. Därefter mäter Claude minne och
     CPU live (se [[../01-appar/quickshell]]), som underlag för valet mellan waybar och en Quickshell-bar.

- **Testa fusklappen: Super+H** (2026-12-19). Den är redan aktiv. Kolla att
  bredden och texten ser bra ut. Claude har bara sett listan som text, inte i rofi.

- **Testa urklippshistoriken: kopiera några saker och tryck Super+V** (2026-12-19).
  Tjänsten kör och sparar. Claude har inte sett rofi-listan.
- **Minecraft-LAN: öppna brandväggen och bekräfta att det fungerar** (2026-12-19),
  se [[../03-felsokning/minecraft-lan-brandvagg]].

- **Starta om datorn** (2026-12-19). Kärnan uppgraderades till 7.3.9, och den
  körande 7.3.6 saknar sina moduler på disk. Omstarten är också första
  inloggningen där sessionens program startas som systemd-tjänster, se punkten nedan.
- **Ta bort föräldralösa paket (frivilligt)** (2026-12-19):
  `sudo pacman -Rns granite7 hyprwayland-scanner lua54 rust`. Inget använder dem,
  `lua54` inräknat.

- **Kolla sessionen efter nästa inloggning** (2026-12-19). Då startas waybar,
  swaync, eww m.fl. för första gången som systemd-tjänster. Allt ska se ut som
  vanligt. En kritisk notis "Sessionstart" betyder att någon tjänst inte kom upp
  och startades direkt i stället (`journalctl --user -b` visar varför).
- **Installera Timeshift** (2026-12-19, Jakob sa ja). Tre steg, i ordning:
  1. `sudo pacman -S timeshift` (officiella `extra`, drar in `cronie`).
  2. `yay -S timeshift-autosnap` (AUR). PKGBUILD är granskad av Claude: den
     installerar bara en pacman-hook, `/etc/timeshift-autosnap.conf` och skriptet.
  3. `sudo timeshift --create --rsync --snapshot-device /dev/nvme0n1p2 --comments "Första ögonblicksbilden"`.
     Den första kopian är cirka 25 GB (`/home` ingår inte) och hamnar i `/timeshift` på samma partition.
  Säg till när det är klart, så kollar Claude configen (t.ex. `updateGrub`, som
  bara behövs med btrfs) och dokumenterar i vaulten.

- **Titta på rofi med blur** (2026-12-19). `hyprctl reload` är kört (inga
  configfel), så regeln gäller nu. Öppna rofi och kolla att det ser bra ut med blur bakom.
- **Testa Stör ej i systemmenyn** (2026-12-19): slå på Stör ej i swaync eller
  i inställningspanelen och öppna systemmenyn. Brickan ska visa samma läge.

- **Titta på eww-menyerna** (2026-10-09). Färgerna kommer nu från det dynamiska
  temat, wifi-listan och volymmenyn (val av ljudenhet) är omgjorda, och det
  finns nya genvägar längst ner. Claude har inte sett resultatet (inga skärmdumpar av menyerna).
- **Starta Bluetooth om du vill använda det** (2026-10-09):
  `sudo systemctl enable --now bluetooth`. Tjänsten är avstängd, så
  Bluetooth-brickan i inställningspanelen visar "Bluetooth (av)" och gör inget.
- **Titta på inställningspanelen:** systemmenyn → Inställningar. Inte sedd av
  Claude.
- **Testa effektgalleriet** (2026-10-09): Inställningar → Effekter. Kolla att
  galleriet får plats på skärmen, att markdimman ligger *nere* (annars är
  y-axeln omvänd) och om det blir skarvar med stilla regn.
- **Titta på wlogout** (Super+Shift+E): text under ikonerna och guldkant vid
  hover. Inte sett av Claude.
- **Kolla efter nästa heltimme** att waybar och swaync fortfarande ser rätt ut,
  och att Stör ej ligger kvar om den var på. Det är första körningen där de
  laddas om i stället för att startas om.

## Löst (kvar som referens en kort tid)

- ~~Peka om git-remoten~~ — löst 2026-10-09. Repot flyttades till
  `Bakjob/helvetes-bra-ris`, och Jakob körde `git remote set-url`. Fetch och
  push fungerar mot den nya adressen.

- ~~Strömknapp-eko efter vila (försök 2, markörfil)~~ — **bekräftat
  fungerande 2026-09-18.** Jakob testade en riktig vila/väck-cykel:
  wlogout-menyn dök inte längre upp. Se
  [[../03-felsokning/strömknapp-ekar-efter-vila]] för hela historien
  (första försöket med en tidsstämpel hade en kapplöpning och fungerade
  inte i praktiken).

- ~~`satty`/`hyprsunset` inte installerade~~ — löst 2026-09-18, Jakob
  installerade båda (`sudo pacman -S satty hyprsunset`). `hyprsunset`
  startad live samma dag (låg direkt på kvällsprofilen, 4500K, eftersom
  klockan redan var efter 20:00). Skärmdumps-redigeringsflödet
  (`screenshot.sh` → notis → "Redigera" → `satty`) testat och bekräftat
  fungerande av Jakob.

- ~~`s2idle`-viloläget vaknar inte~~ — **verkar löst, bekräftat med ett
  kontrollerat test 2026-09-16.** Körde `systemctl suspend` medvetet;
  skärmen släcktes på riktigt och Jakob lyckades väcka den själv.
  Kärnloggen bekräftar en fullständig cykel: `PM: suspend entry (s2idle)`
  21:54:54 → `PM: suspend exit` 21:55:30 (36 sek). Hela riggen frisk
  efteråt (Hyprland/waybar/hyprpaper/hypridle, wifi återanslutet). **Enda
  reservationen:** det var ett kort, medvetet test — inte en lång
  vila/övernattning eller lock-stängning som de facto orsakade de
  ursprungliga låsningarna. Håll ett öga på det några dagar innan man
  litar på det helt. Se [[../03-felsokning/s2idle-vaknar-aldrig]].

- ~~Strömknappen syns inte/gör inget~~ — **löst och bekräftat 2026-09-16.**
  `linux-surface` exponerade en ny `gpio-keys`-enhet med `KEY_POWER` (se
  [[../03-felsokning/strömknapp-syns-inte]]), `systemd-logind` bevakar den
  nu, och Jakob bekräftade live: kort tryck fungerar. Hela kedjan
  (`hypr/keybinds.lua` → `XF86PowerOff` → wlogout, plus
  `logind.conf.d/power-button.conf` för kort/lång särskiljning) är nu
  verifierad i praktiken, inte bara i teorin.

- ~~wallust AUR-bygge (checksummefel)~~ — löst 2026-09-15,
  `updpkgsums && makepkg -si` i `~/.cache/yay/wallust`.
- ~~Dynamiskt wallust-tema inte aktiverat~~ — löst 2026-09-15, aktiverat live
  (`wallpaper-cycle.timer` kör nu, klockstyrt varje heltimme).
- ~~`linux-surface` inte installerad~~ — löst 2026-09-16, Jakob installerade
  själv. Körde då `6.19.8-arch1-3-surface` (nu 7.3.6), `surface_aggregator`+HID-moduler
  laddade, `acpi_osi="Windows 2022"` + `pci=hpiosize=0` i cmdline bekräftat.
  Se [[linux-surface-installation]] och [[../02-beslut/changelog]].
