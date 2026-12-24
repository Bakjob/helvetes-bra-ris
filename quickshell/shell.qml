import Quickshell
import "components"
import "panels"

// Quickshell för riggen. Ersätter eww-panelerna en i taget, se
// vault/05-todo/quickshell-projekt.md och vault/01-appar/quickshell.md.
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
    Demo {}       // fas 0, tas bort i fas 5
}
