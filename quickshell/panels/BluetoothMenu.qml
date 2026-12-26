pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Bluetooth
import "../components"

// Bluetooth-panelen, öppnas från systemmenyn och inställningarna:
//   qs ipc call menus toggle bluetooth
// Händelsestyrd från BlueZ. Sökning efter nya enheter drar ström, så den
// startas bara med knappen och stoppas efter 30 s eller när panelen stängs.
// Se vault/01-appar/quickshell.md.
MenuPanel {
    id: menu
    name: "bluetooth"
    rightOffset: 16

    readonly property BluetoothAdapter bt: Bluetooth.defaultAdapter
    readonly property bool on: bt !== null && bt.enabled
    readonly property bool searching: on && bt.discovering
    readonly property var all: on ? bt.devices.values : []
    // Anslutna först, sedan i bokstavsordning.
    readonly property var known: all.filter(d => d.paired || d.bonded).sort((a, b) =>
        (b.connected ? 1 : 0) - (a.connected ? 1 : 0) || a.name.localeCompare(b.name))
    // Enheter utan eget namn är oftast grannars prylar, så de göms.
    readonly property var found: all.filter(d => !d.paired && !d.bonded && d.deviceName !== "")
        .sort((a, b) => a.name.localeCompare(b.name)).slice(0, 6)
    readonly property int connectedCount: known.filter(d => d.connected).length

    // Enheten vars glöm-knapp väntar på ett andra klick.
    property string forgetting: ""

    // Sökningen vi själva startat. En sökning från ett annat program rörs inte.
    property bool mySearch: false
    function search(want: bool): void {
        if (!on || (!want && !mySearch))
            return;
        mySearch = want;
        bt.discovering = want;
        if (want) stopSearch.restart(); else stopSearch.stop();
    }
    onVisibleChanged: if (!visible) { search(false); forgetting = ""; }
    Timer { id: stopSearch; interval: 30000; onTriggered: menu.search(false) }
    Timer { id: disarm; interval: 4000; onTriggered: menu.forgetting = "" }

    function deviceGlyph(d: BluetoothDevice): string {
        const i = d ? d.icon : "";
        if (/headset|headphone/.test(i)) return "󰋋";
        if (/audio|speaker/.test(i)) return "󰓃";
        if (/mouse/.test(i)) return "󰍽";
        if (/keyboard/.test(i)) return "󰌌";
        if (/gaming/.test(i)) return "󰊴";
        if (/phone/.test(i)) return "󰄜";
        if (/computer/.test(i)) return "󰌢";
        return "󰂯";
    }
    function deviceState(d: BluetoothDevice): string {
        if (!d) return "";
        if (d.pairing) return "Parkopplar …";
        if (d.state === BluetoothDeviceState.Connecting) return "Ansluter …";
        if (d.state === BluetoothDeviceState.Disconnecting) return "Kopplar från …";
        if (d.connected) return "Ansluten" + (d.batteryAvailable ? " · " + Math.round(d.battery * 100) + " %" : "");
        return d.paired ? "Inte ansluten" : "Ny enhet";
    }

    component Label: Text {
        color: Colors.fgDim
        font.family: Theme.font
        font.pixelSize: Theme.textSmall
        elide: Text.ElideRight
    }

    component DeviceRow: Rectangle {
        id: row
        property BluetoothDevice device: null
        readonly property bool busy: device !== null && (device.pairing
            || device.state === BluetoothDeviceState.Connecting || device.state === BluetoothDeviceState.Disconnecting)
        readonly property bool saved: device !== null && device.paired
        // En ny enhet ska anslutas så fort parkopplingen är klar.
        property bool connectAfterPair: false
        onSavedChanged: if (saved && connectAfterPair) {
            connectAfterPair = false;
            device.trusted = true;
            device.connect();
        }

        width: parent ? parent.width : 300
        implicitHeight: 48
        radius: Theme.radiusSmall + 2
        color: device && device.connected ? Qt.alpha(Colors.accent, 0.14) : Qt.alpha(Colors.fg, area.containsMouse ? 0.06 : 0)
        Behavior on color { ColorAnimation { duration: Theme.fast } }

        MouseArea {
            id: area
            anchors.fill: parent
            hoverEnabled: true
            enabled: !row.busy
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                if (row.device.connected) {
                    row.device.disconnect();
                } else if (row.device.paired) {
                    row.device.connect();
                } else {
                    menu.search(false);     // parkoppling går säkrare utan sökning
                    row.connectAfterPair = true;
                    row.device.pair();
                }
            }
        }
        Icon {
            id: icon
            x: Theme.md
            width: 22
            anchors.verticalCenter: parent.verticalCenter
            glyph: menu.deviceGlyph(row.device)
            size: 18
            color: row.device && row.device.connected || area.containsMouse ? Colors.leaf : Colors.fgDim
        }
        Column {
            anchors.left: icon.right
            anchors.leftMargin: Theme.md
            anchors.right: forget.left
            anchors.rightMargin: Theme.sm
            anchors.verticalCenter: parent.verticalCenter
            spacing: 1
            Label {
                width: parent.width
                text: row.device ? row.device.name : ""
                color: Colors.fg
                font.pixelSize: Theme.textNormal
                font.weight: row.device && row.device.connected ? Font.DemiBold : Font.Normal
            }
            Label {
                width: parent.width
                text: forget.armed ? "Klicka igen för att glömma" : menu.deviceState(row.device)
                color: forget.armed ? Colors.red : Colors.fgDim
            }
        }
        RoundButton {
            id: forget
            readonly property bool armed: row.device !== null && menu.forgetting === row.device.address
            visible: row.saved && !row.busy
            anchors.right: parent.right
            anchors.rightMargin: Theme.sm
            anchors.verticalCenter: parent.verticalCenter
            size: 28
            glyph: "󰆴"
            onClicked: {
                if (armed) {
                    menu.forgetting = "";
                    row.device.forget();
                } else {
                    menu.forgetting = row.device.address;
                    disarm.restart();
                }
            }
        }
    }

    Header {
        glyph: menu.on ? "󰂯" : "󰂲"
        title: "Bluetooth"
        subtitle: !menu.bt ? "Tjänsten är inte igång" : (!menu.on ? "Av"
            : (menu.connectedCount > 0 ? menu.connectedCount + (menu.connectedCount === 1 ? " ansluten enhet" : " anslutna enheter") : "Inget anslutet"))

        RoundButton {
            visible: menu.bt !== null
            glyph: "󰐥"
            filled: menu.on
            onClicked: menu.bt.enabled = !menu.bt.enabled
        }
    }

    Card {
        visible: !menu.on
        Label {
            width: parent.width
            wrapMode: Text.Wrap
            text: menu.bt ? "Bluetooth är avstängt. Slå på det med knappen ovanför."
                : "Tjänsten körs inte. Starta den i en terminal med:\nsudo systemctl enable --now bluetooth"
        }
    }

    Card {
        visible: menu.on
        padding: Theme.sm
        Label { text: "Mina enheter"; leftPadding: Theme.xs }
        Label {
            visible: menu.known.length === 0
            text: "Inga parkopplade enheter än"
            leftPadding: Theme.xs
            bottomPadding: Theme.xs
        }
        Repeater {
            model: ScriptModel { values: menu.known }
            DeviceRow {
                required property BluetoothDevice modelData
                device: modelData
            }
        }
    }

    Card {
        visible: menu.on && (menu.searching || menu.found.length > 0)
        padding: Theme.sm
        Label { text: "Hittade enheter"; leftPadding: Theme.xs }
        Label {
            visible: menu.found.length === 0
            width: parent.width
            wrapMode: Text.Wrap
            text: "Letar … Sätt enheten i parkopplingsläge."
            leftPadding: Theme.xs
            bottomPadding: Theme.xs
        }
        Repeater {
            model: ScriptModel { values: menu.found }
            DeviceRow {
                required property BluetoothDevice modelData
                device: modelData
            }
        }
    }

    Column {
        width: parent.width

        IconRow {
            visible: menu.on
            glyph: "󰍉"
            text: menu.searching ? "Söker …" : "Sök efter nya enheter"
            value: menu.searching && menu.mySearch ? "Stoppa" : ""
            interactive: !menu.searching || menu.mySearch
            onClicked: menu.search(!menu.searching)
        }
        IconRow {
            glyph: "󰒓"
            text: "Fler inställningar"
            value: "󰏌"
            interactive: true
            // Behövs för enheter som kräver en kod. systemd-run, se SystemMenu.qml.
            onClicked: {
                Menus.close();
                Quickshell.execDetached(["systemd-run", "--user", "--collect", "--quiet",
                    "--setenv=XDG_CURRENT_DESKTOP=GNOME", "gnome-control-center", "bluetooth"]);
            }
        }
    }
}
