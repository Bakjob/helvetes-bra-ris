pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Networking
import Quickshell.Services.Pipewire
import "../components"

// Systemmenyn, ersätter eww:s system-menu:
//   qs ipc call menus toggle system
// Nät, ljud och Stör ej är händelsestyrda. Minne, GPU, temperatur och
// drifttid läses ur /proc och /sys var tredje sekund, men bara medan panelen syns.
// Se vault/01-appar/quickshell.md.
MenuPanel {
    id: menu
    name: "system"
    rightOffset: 16

    // --- Minne, GPU, temperatur, drifttid ---
    property real memUsed: 0        // 0-1
    property real memTotalGb: 0
    property real gpuBusy: -1       // 0-1, -1 = inget värde än
    property int gpuMhz: 0          // 0 = vilar
    property real temp: 0           // °C
    property real uptime: 0         // sekunder

    // --- Nät ---
    readonly property var wifiDevice: Networking.devices.values.find(d => d.type === DeviceType.Wifi) ?? null
    readonly property var wifiNetwork: wifiDevice ? (wifiDevice.networks.values.find(n => n.connected) ?? null) : null
    readonly property bool online: Networking.devices.values.some(d => d.connected)
    property bool vpn: false

    // --- Ljud ---
    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property string volumeText: {
        if (!sink || !sink.ready || !sink.audio)
            return "";
        return sink.audio.muted ? "Tyst" : Math.round(sink.audio.volume * 100) + " %";
    }

    // Vilken strömknapp som väntar på sitt bekräftande klick ("" = ingen).
    property string armed: ""
    property double armedAt: 0
    readonly property int armedMs: 4000
    // Ett vanligt dubbelklick ska inte räknas som en bekräftelse.
    readonly property int doubleClickMs: 450

    onShownChanged: armed = ""
    // En gammal läsning ska inte räknas med: då blir värdet ett medel över
    // hela tiden som panelen har varit stängd.
    onVisibleChanged: {
        gpuIdleFile.lastAt = 0;
        gpuBusy = -1;
    }

    function duration(seconds: real): string {
        const min = Math.floor(seconds / 60);
        if (min < 60) return min + " min";
        const h = Math.floor(min / 60);
        return h < 24 ? h + " h " + (min % 60) + " min" : Math.floor(h / 24) + " d " + (h % 24) + " h";
    }

    // Genom systemd-run, så att programmet inte ligger i quickshell.service
    // och dör när tjänsten startas om.
    function launch(command: var): void {
        Menus.close();
        Quickshell.execDetached(["systemd-run", "--user", "--collect", "--quiet"].concat(command));
    }

    function confirm(key: string, command: var): void {
        const now = Date.now();
        if (armed !== key) {
            armed = key;
            armedAt = now;
            disarm.restart();
        } else if (now - armedAt > doubleClickMs) {
            armed = "";
            Menus.close();
            Quickshell.execDetached(command);
        }
    }

    Timer {
        id: disarm
        interval: menu.armedMs
        running: false
        onTriggered: menu.armed = ""
    }

    function readGpu(): void {
        if (gpuIdleFile.path == "")
            return;
        gpuIdleFile.reload();
        gpuFreqFile.reload();
    }

    // Håller volymen uppdaterad, bara medan panelen syns.
    PwObjectTracker { objects: menu.visible && menu.sink ? [menu.sink] : [] }

    SystemDnd { id: dnd; active: menu.visible }

    Timer {
        interval: 3000
        running: menu.visible
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            meminfo.reload();
            uptimeFile.reload();
            if (tempFile.path != "")
                tempFile.reload();
            menu.readGpu();
        }
    }
    // GPU-värdet kräver två läsningar. Den andra görs tidigt, så att kortet
    // inte står tomt i tre sekunder.
    Timer {
        interval: 800
        running: menu.visible
        onTriggered: menu.readGpu()
    }
    FileView {
        id: meminfo
        path: "/proc/meminfo"
        onLoaded: {
            const kb = key => Number((text().match(new RegExp("^" + key + ":\\s+(\\d+)", "m")) ?? [0, 0])[1]);
            const total = kb("MemTotal");
            if (total <= 0)
                return;
            menu.memTotalGb = total / 1048576;
            menu.memUsed = 1 - kb("MemAvailable") / total;
        }
    }
    FileView {
        id: uptimeFile
        path: "/proc/uptime"
        onLoaded: menu.uptime = parseFloat(text())
    }
    FileView {
        id: tempFile
        onLoaded: menu.temp = parseInt(text()) / 1000
    }
    // Hur länge GPU:n har vilat (RC6), räknat av kärnan och läsbart för alla.
    // Vaken tid = det som inte är vila. intel_gpu_top kräver CAP_PERFMON.
    FileView {
        id: gpuIdleFile
        property real lastMs: 0
        property double lastAt: 0
        onLoaded: {
            const ms = Number(text());
            const now = Date.now();
            if (lastAt > 0 && now - lastAt < 300)
                return;             // för tätt för ett rättvisande värde
            if (lastAt > 0)
                menu.gpuBusy = Math.max(0, Math.min(1, 1 - (ms - lastMs) / (now - lastAt)));
            lastMs = ms;
            lastAt = now;
        }
    }
    FileView {
        id: gpuFreqFile
        onLoaded: menu.gpuMhz = parseInt(text())
    }
    // Numren på termozonen och grafikkortet kan ändras mellan omstarter, så
    // filerna letas upp en gång: processorns zon efter typ, kortet efter RC6.
    Process {
        running: true
        command: ["sh", "-c", "grep -lx x86_pkg_temp /sys/class/thermal/thermal_zone*/type | head -n 1; "
            + "ls /sys/class/drm/card*/gt/gt0/rc6_residency_ms 2>/dev/null | head -n 1"]
        stdout: StdioCollector {
            onStreamFinished: {
                for (const path of text.split("\n")) {
                    if (path.endsWith("/type")) {
                        tempFile.path = path.replace(/type$/, "temp");
                    } else if (path.endsWith("/rc6_residency_ms")) {
                        gpuIdleFile.path = path;
                        gpuFreqFile.path = path.replace(/rc6_residency_ms$/, "rps_act_freq_mhz");
                    }
                }
            }
        }
    }

    // VPN syns inte i Quickshells nätverksmodul.
    Timer {
        interval: 10000
        running: menu.visible
        repeat: true
        triggeredOnStart: true
        onTriggered: vpnProbe.running = true
    }
    Process {
        id: vpnProbe
        command: ["env", "LC_ALL=C", "nmcli", "-t", "-f", "TYPE", "connection", "show", "--active"]
        stdout: StdioCollector {
            onStreamFinished: menu.vpn = /^(vpn|wireguard|tun)$/m.test(text)
        }
    }

    component Label: Text {
        color: Colors.fgDim
        font.family: Theme.font
        font.pixelSize: Theme.textSmall
    }

    // Ett värdekort med stapel.
    component Meter: Card {
        id: meter
        property string glyph: ""
        property string label: ""
        property string value: ""
        property string note: ""
        property alias level: bar.value
        property alias warnAbove: bar.warnAbove

        Row {
            spacing: Theme.sm
            Icon {
                anchors.verticalCenter: parent.verticalCenter
                glyph: meter.glyph
                size: 16
                color: bar.warn ? Colors.red : Colors.leaf
            }
            Label {
                anchors.verticalCenter: parent.verticalCenter
                text: meter.label
            }
        }
        Label {
            text: meter.value
            color: bar.warn ? Colors.red : Colors.fg
            font.pixelSize: Theme.textTitle
            font.weight: Font.Bold
            font.features: { "tnum": 1 }
        }
        ProgressBar { id: bar; thickness: 6 }
        Label { text: meter.note }
    }

    // En rund-kantad knapp för lås, vila, omstart och avstängning. Med
    // `guarded` krävs ett andra klick: knappen blir röd och tiden rinner ut.
    component PowerButton: Rectangle {
        id: button
        property string key: ""
        property string glyph: ""
        property string label: ""
        property bool guarded: false
        readonly property bool armed: menu.armed === key
        signal clicked()

        implicitHeight: 72
        radius: Theme.radiusTile
        color: armed ? Colors.red
            : (area.containsMouse ? Qt.alpha(guarded ? Colors.red : Colors.hover, guarded ? 0.28 : 0.70)
                                  : Qt.alpha(Colors.surface, 0.55))
        border.width: 1
        border.color: Qt.alpha(guarded ? Colors.red : Colors.fg, area.containsMouse || armed ? 0.45 : (guarded ? 0.20 : 0.05))
        scale: area.pressed ? 0.94 : 1
        Behavior on color { ColorAnimation { duration: Theme.normal } }
        Behavior on border.color { ColorAnimation { duration: Theme.normal } }
        Behavior on scale { NumberAnimation { duration: Theme.fast; easing.type: Theme.easeMove } }

        Column {
            anchors.centerIn: parent
            width: parent.width
            spacing: Theme.xs
            Icon {
                width: parent.width
                glyph: button.glyph
                size: 20
                color: button.armed ? Colors.fg : (button.guarded ? Colors.red : Colors.leaf)
                scale: area.containsMouse ? 1.12 : 1
                Behavior on scale { NumberAnimation { duration: Theme.normal; easing.type: Easing.OutBack } }
            }
            Label {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: button.armed ? "Säker?" : button.label
                color: Colors.fg
                font.weight: button.armed ? Font.Bold : Font.Normal
            }
        }

        // Tiden som är kvar att bekräfta.
        Rectangle {
            id: countdown
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 6
            visible: button.armed
            height: 3
            radius: 2
            color: Colors.fg
            NumberAnimation on width {
                running: button.armed && menu.visible
                from: button.width - 2 * Theme.md
                to: 0
                duration: menu.armedMs
            }
        }

        MouseArea {
            id: area
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: button.clicked()
        }
    }

    Header {
        glyph: "󰍛"
        title: "System"
        subtitle: "Igång " + menu.duration(menu.uptime)
    }

    Row {
        id: meters
        width: parent.width
        spacing: Theme.sm
        readonly property real cell: (width - 2 * spacing) / 3

        Meter {
            width: meters.cell
            glyph: "󰘚"
            label: "Minne"
            value: Math.round(menu.memUsed * 100) + " %"
            note: (menu.memUsed * menu.memTotalGb).toFixed(1).replace(".", ",") + " GB"
            level: menu.memUsed
            warnAbove: 0.9
        }
        // Panelen håller själv GPU:n lite vaken, så värdet är något högre
        // än när den är stängd.
        Meter {
            width: meters.cell
            glyph: "󰢮"
            label: "GPU"
            value: menu.gpuBusy < 0 ? "–" : Math.round(menu.gpuBusy * 100) + " %"
            note: menu.gpuBusy < 0 ? " " : (menu.gpuMhz > 0 ? menu.gpuMhz + " MHz" : "Vilar nu")
            level: Math.max(0, menu.gpuBusy)
        }
        Meter {
            width: meters.cell
            glyph: "󰔏"
            label: "Temp"
            value: tempFile.path != "" ? Math.round(menu.temp) + " °C" : "–"
            note: menu.temp > 85 ? "Het" : (menu.temp > 65 ? "Varm" : "Normal")
            level: menu.temp / 100
            warnAbove: 0.85
        }
    }

    Row {
        width: parent.width
        spacing: Theme.sm

        Tile {
            width: (parent.width - parent.spacing) / 2
            glyph: checked ? "󰖩" : "󰖪"
            title: "Wi-Fi"
            subtitle: !checked ? "Av" : (menu.wifiNetwork ? menu.wifiNetwork.name : "På")
            checked: Networking.wifiEnabled
            onToggled: Networking.wifiEnabled = !Networking.wifiEnabled
        }
        Tile {
            width: (parent.width - parent.spacing) / 2
            glyph: checked ? "󰂛" : "󰂚"
            title: "Stör ej"
            subtitle: checked ? "På" : "Av"
            checked: dnd.on
            onToggled: dnd.toggle()
        }
    }

    Card {
        padding: Theme.xs

        Column {
            width: parent.width

            IconRow {
                glyph: "󰛳"
                text: "Nätverk"
                value: (menu.online ? "Ansluten" : "Frånkopplad") + (menu.online && menu.vpn ? " · VPN" : "") + "  󰅂"
                interactive: true
                onClicked: Menus.open("wifi")
            }
            IconRow {
                glyph: menu.volumeText === "Tyst" ? "󰝟" : "󰕾"
                text: "Volym"
                value: menu.volumeText + "  󰅂"
                interactive: true
                onClicked: Menus.open("volume")
            }
            IconRow {
                glyph: "󰂯"
                text: "Bluetooth"
                value: "󰅂"
                interactive: true
                onClicked: Menus.open("bluetooth")
            }
            IconRow {
                glyph: "󰓃"
                text: "Ljudinställningar"
                value: "󰏌"
                interactive: true
                onClicked: menu.launch(["pavucontrol"])
            }
            IconRow {
                glyph: "󰒓"
                text: "Inställningar"
                value: "󰅂"
                interactive: true
                onClicked: Menus.open("settings")
            }
        }
    }

    Row {
        id: power
        width: parent.width
        spacing: Theme.sm
        readonly property real cell: (width - 3 * spacing) / 4

        PowerButton {
            width: power.cell
            key: "lock"; glyph: "󰌾"; label: "Lås"
            onClicked: menu.launch(["sh", "-c", "pidof hyprlock || exec hyprlock"])
        }
        PowerButton {
            width: power.cell
            key: "suspend"; glyph: "󰒲"; label: "Vila"
            onClicked: {
                Menus.close();
                Quickshell.execDetached(["systemctl", "suspend"]);
            }
        }
        PowerButton {
            width: power.cell
            key: "reboot"; glyph: "󰜉"; label: "Starta om"
            guarded: true
            onClicked: menu.confirm(key, ["systemctl", "reboot"])
        }
        PowerButton {
            width: power.cell
            key: "poweroff"; glyph: "󰐥"; label: "Stäng av"
            guarded: true
            onClicked: menu.confirm(key, ["systemctl", "poweroff"])
        }
    }
}
