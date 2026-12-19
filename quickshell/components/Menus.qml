pragma Singleton
import QtQuick
import Quickshell

// Vilken panel som är öppen. Bara en i taget: att öppna en stänger den
// förra. Panelerna (MenuPanel) registrerar sitt namn här och visar sig när
// `current` är deras namn. Styrs utifrån med
//   qs ipc call menus toggle <namn>
// (se MenuIpc.qml), t.ex. från ett on-click i waybar.
Singleton {
    id: root

    property string current: ""
    property var names: []

    // Klick-utanför-skydd: när man klickar på waybar-ikonen för en öppen
    // panel stänger först fokusgreppet panelen (klicket hamnar utanför), och
    // direkt efter kommer waybars `toggle`, som annars skulle öppna den igen.
    // En toggle av samma panel strax efter en sådan stängning ignoreras.
    property string lastOutside: ""
    property double lastOutsideAt: 0
    readonly property int outsideGuardMs: 350

    function register(name: string): void {
        if (names.indexOf(name) < 0)
            names = names.concat([name]);
    }

    function known(name: string): bool {
        if (names.indexOf(name) >= 0)
            return true;
        console.warn("Okänd panel:", name, "(finns:", names.join(", ") + ")");
        return false;
    }

    function open(name: string): void {
        if (known(name))
            current = name;
    }

    function close(): void {
        current = "";
    }

    function toggle(name: string): void {
        if (!known(name))
            return;
        if (current === name) {
            current = "";
        } else if (name === lastOutside && Date.now() - lastOutsideAt < outsideGuardMs) {
            lastOutside = "";
        } else {
            current = name;
        }
    }

    // Anropas av MenuPanel när man klickat utanför panelen.
    function closedOutside(name: string): void {
        if (current !== name)
            return;
        lastOutside = name;
        lastOutsideAt = Date.now();
        current = "";
    }
}
