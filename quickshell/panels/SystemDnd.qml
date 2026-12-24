import Quickshell
import Quickshell.Io

// Stör ej (swaync), delas av systemmenyn och inställningspanelen:
//   SystemDnd { id: dnd; active: menu.visible }
// Medan `active` är sant ligger `swaync-client -s` igång. Den skriver läget
// direkt och sedan vid varje ändring, så ingen pollning behövs.
Scope {
    id: root

    property bool active: false
    property bool on: false

    function toggle(): void {
        on = !on;
        Quickshell.execDetached(["swaync-client", "--skip-wait", on ? "--dnd-on" : "--dnd-off"]);
    }

    Process {
        running: root.active
        command: ["swaync-client", "--subscribe"]
        stdout: SplitParser {
            onRead: line => {
                if (line.trim() === "")
                    return;
                try {
                    root.on = JSON.parse(line).dnd === true;
                } catch (e) {
                    console.warn("Oväntat svar från swaync-client:", line);
                }
            }
        }
    }
}
