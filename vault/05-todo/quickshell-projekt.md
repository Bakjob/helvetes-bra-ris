# Projekt: byt eww mot Quickshell

> ✅ **Klart 2026-12-24.** eww är borttaget, se [[../01-appar/quickshell]].

Beslutat 2026-12-19: Jakob vill byta ut alla eww-paneler mot Quickshell och köra
Quickshell som standard.

## Design (Jakob 2026-12-19)

Temat (Svensk skog, dynamiska wallust-färger) är bra och ska behållas. Panelerna
känns däremot "primitiva" och ska få **mer pizzazz**: mjuka in- och
utanimationer (glid och skala), hover-effekter, animerade reglage och staplar,
mjuka skuggor och blur bakom, ikoner och rundade kort i lager. Det ska kännas
polerat, ungefär som kontrollcentret på en mobil, men utan att bli plottrigt.
Fas 0 bygger gemensamma komponenter (kort, bricka, reglage, stapel, rubrik,
animationstider) så att alla paneler får samma känsla.

## Hur arbetet körs

**Läge 2026-12-24:** alla paneler är inkopplade och waybar öppnar bara
Quickshell. Fas 2-4 kördes parallellt. Kvar är fas 5 (ta bort eww och demo-panelen),
när Jakob har använt panelerna och är nöjd.

Varje fas körs i en egen Claude-session (Jakobs önskan). Huvudsessionen startar
dem **en i taget**, eftersom faserna delar filer (`quickshell/shell.qml`,
`waybar/config.jsonc`, `session-ctl.sh`) och bygger på varandra. Alla jobbar
direkt i `~/dotfiles` (inget worktree), eftersom repot är den levande configen.
Varje fas avslutas med commit och push och en rad i changelogen, och bockas av nedan.

## Varför

- **Händelsestyrt i stället för att polla.** eww kör i dag nio `defpoll`-skript var
  2–6 sekund (batteri, volym, wifi, ljudenheter, VPN, systemstatistik,
  effekter, inställningar). Quickshell har inbyggda tjänster för Hyprland,
  PipeWire, UPower (batteri), MPRIS, notiser och systemfältet, och uppdaterar
  bara när något faktiskt ändras.
- **Ett riktigt språk.** QML med JavaScript-logik i stället för yuck och
  skal-strängar. Det passar Jakobs Vue-bakgrund: komponenter, bindningar och
  reaktiva egenskaper.
- **Mer att bygga med.** Animationer, riktiga listor, popups och IPC
  (`qs ipc call …`) för att styra panelerna från waybar och skript.

## Vad som finns i eww i dag (att ersätta)

| eww-fönster | Öppnas från | Datakälla i dag |
|---|---|---|
| `battery-menu` | waybar, batteri | `battery` poll 3 s |
| `volume-menu` | waybar, volym | `volume_info` 2 s, `audio_sinks` 3 s |
| `wifi-menu` + `wifi-connect` | waybar, wifi | `wifi_status` 4 s, `wifi_list` 6 s, `vpn_status` 4 s |
| `system-menu` | waybar, 📊 | `system_stats` 5 s |
| `settings-menu` | systemmenyn | `settings_tick` 3 s |
| `effects-menu` | inställningar | `fx_tick` 5 s, `effects.sh sync` |

Kopplingar som måste flyttas: fyra `on-click` i `waybar/config.jsonc`,
`eww update` i `hypr/scripts/effects.sh`, eww i `session-ctl.sh` och
`systemd/user/eww.service`, och färgerna (`eww/colors.scss` från wallust).

## Faser

eww och Quickshell körs parallellt tills en panel är ersatt. Varje fas byter
bara de waybar-klick som hör till den.

0. ✅ **Klar 2026-12-19, se [[../01-appar/quickshell]]. Grund och designkomponenter.** Komponenterna enligt Design ovan. `sudo pacman -S quickshell` (`extra`, 0.3.2). Lägg till `quickshell/`
   i dotfiles, symlinkad till `~/.config/quickshell`. Gör en wallust-template som
   skriver `quickshell/colors.json`, och läs den med `FileView` med
   `watchChanges`, så att det dynamiska temat följer med. Lägg till
   `quickshell.service` i `session-ctl.sh`. En gemensam `IpcHandler`
   (`qs ipc call menus toggle <namn>`) öppnar och stänger panelerna.
1. ✅ **Klar 2026-12-24, se [[../01-appar/quickshell]]. Batterimenyn.** Den är enklast (UPower) och fungerar som bevis på att grunden håller.
2. **Volymmenyn.** PipeWire-tjänsten ger volym och val av ljudenhet direkt.
3. **Wifi + anslutning.** Börja med de befintliga `nmcli`-skripten via `Process`.
   Kolla om Quickshells nätverksmodul räcker innan skripten byts.
4. **Systemmenyn, inställningarna och effektgalleriet.** Den största fasen.
   `effects.sh sync` byter `eww update` mot `qs ipc call`.
5. **Byte.** Ta bort eww ur `session-ctl.sh` och waybar och avinstallera det. Ta bort
   `eww/` ur repot efter en vecka utan problem.

## Öppna frågor till Jakob

- ~~Samma utseende eller nytt?~~ Besvarat 2026-12-19: samma tema, mer pizzazz (se Design).
- ~~Ska waybar också bytas?~~ Besvarat 2026-12-19: **nej, waybar behålls** (≈0,1 % CPU, se [[../01-appar/waybar]]). Quickshell ersätter bara eww-panelerna.

## Exempel: batterimenyn i Quickshell

**Ersatt:** den riktiga panelen är `quickshell/panels/BatteryMenu.qml` (fas 1).
Det här är en skiss från innan fas 0, inte testad. Den visar idén: inga
poll-skript, värdena uppdateras när UPower säger till. Den riktiga panelen
byggs på `MenuPanel`, `Header`, `ProgressBar` m.fl. från fas 0 (API i
[[../01-appar/quickshell]]) och öppnas med `qs ipc call menus toggle battery`.

```qml
// quickshell/BatteryMenu.qml
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower

PanelWindow {
    id: menu
    visible: false
    anchors { top: true; right: true }
    margins { top: 40; right: 8 }
    implicitWidth: 260
    implicitHeight: 110
    color: "transparent"

    // `qs ipc call battery toggle` från waybar öppnar och stänger menyn
    IpcHandler {
        target: "battery"
        function toggle(): void { menu.visible = !menu.visible }
    }

    property var bat: UPower.displayDevice
    property bool charging: bat.state === UPowerDeviceState.Charging

    Rectangle {
        anchors.fill: parent
        radius: 12
        color: Colors.bg          // från wallust, se fas 0
        border.color: Colors.accent

        Column {
            anchors.centerIn: parent
            spacing: 6
            Text {
                text: Math.round(menu.bat.percentage * 100) + " %"
                font.pixelSize: 28
                color: Colors.fg
            }
            Text {
                text: menu.charging
                    ? "Laddar"
                    : "Ca " + Math.round(menu.bat.timeToEmpty / 60) + " min kvar"
                color: Colors.fgDim
            }
            // Mjuk animation när procenten ändras - svårt i eww
            Rectangle {
                width: 220; height: 6; radius: 3
                color: Colors.bgAlt
                Rectangle {
                    width: parent.width * menu.bat.percentage
                    height: parent.height; radius: 3
                    color: menu.charging ? Colors.good : Colors.accent
                    Behavior on width { NumberAnimation { duration: 400 } }
                }
            }
        }
    }
}
```

I waybar blir klicket `"on-click": "qs ipc call battery toggle"`.
