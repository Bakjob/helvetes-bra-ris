import QtQuick
import Quickshell.Io

// Den gemensamma IPC-ingången för alla paneler:
//   qs ipc call menus toggle <namn>
//   qs ipc call menus open <namn>
//   qs ipc call menus close
//   qs ipc call menus current      -> namnet på öppen panel ("" = ingen)
//   qs ipc call menus list         -> alla registrerade paneler
// Läggs en gång i shell.qml.
IpcHandler {
    target: "menus"

    function toggle(name: string): void { Menus.toggle(name); }
    function open(name: string): void { Menus.open(name); }
    function close(): void { Menus.close(); }
    function current(): string { return Menus.current; }
    function list(): string { return Menus.names.join(" "); }
}
