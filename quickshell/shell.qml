import Quickshell
import "components"
import "panels"

// Quickshell för riggen. Ersatte eww 2026-12-24, se
// vault/01-appar/quickshell.md.
//
// Varje panel är en egen fil i panels/ (och en rad i panels/qmldir) och
// laddas här med en rad. Öppnas och stängs med
//   qs ipc call menus toggle <namn>
ShellRoot {
    MenuIpc {}

    // En rad per panel:
    BatteryMenu {}
    VolumeMenu {}
    WifiMenu {}
    EffectsMenu {}
    SystemMenu {}
    SettingsMenu {}
    MediaMenu {}
    CalendarMenu {}
    BluetoothMenu {}

    PowerMenu {}    // helskärm: lås, logga ut, vila, starta om, stäng av

    Osd {}      // stapeln för volym- och ljustangenterna
}
