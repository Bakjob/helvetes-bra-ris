import QtQuick
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Io
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower
import "../components"

// Inställningspanelen, ersätter eww:s settings-menu:
//   qs ipc call menus toggle settings
// Ljusstyrka, mikrofon, Bluetooth, energiprofil, effekter och Stör ej är
// händelsestyrda. Nattljus (hyprsunset) och Håll vaken (hypridle) säger inte
// till själva, så de läses var femte sekund medan panelen syns.
// Se vault/01-appar/quickshell.md.
MenuPanel {
    id: menu
    name: "settings"
    rightOffset: 16

    readonly property string home: Quickshell.env("HOME")

    // --- Ljusstyrka ---
    property string backlight: ""
    property int backlightMax: 0
    property real brightness: 0
    property int pendingBrightness: -1
    // Skärmen får aldrig bli helt svart.
    readonly property real minBrightness: 0.05

    function setBrightness(v: real): void {
        brightness = Math.max(minBrightness, v);
        pendingBrightness = Math.round(brightness * 100);
        applyBrightness();
    }
    // En brightnessctl åt gången. Medan den kör sparas bara det senaste
    // värdet, så ett snabbt drag startar inte hundratals processer.
    function applyBrightness(): void {
        if (brightnessSetter.running || pendingBrightness < 0)
            return;
        brightnessSetter.command = ["brightnessctl", "-q", "-d", backlight, "set", pendingBrightness + "%"];
        pendingBrightness = -1;
        brightnessSetter.running = true;
    }

    // --- Nattljus och Håll vaken ---
    property bool nightlight: false
    property bool keepAwake: false
    readonly property bool switching: nightAction.running || awakeAction.running

    function toggleNightlight(): void {
        if (nightAction.running)
            return;
        nightlight = !nightlight;
        // Schemat i hypr/hyprsunset.conf tar över igen vid nästa profilbyte.
        nightAction.command = ["hyprctl", "hyprsunset"].concat(nightlight ? ["temperature", "4500"] : ["identity"]);
        nightAction.running = true;
    }
    // "Håll vaken" = hypridle stoppad (ingen dimning, låsning eller vila).
    function toggleKeepAwake(): void {
        if (awakeAction.running)
            return;
        keepAwake = !keepAwake;
        awakeAction.command = [home + "/.config/hypr/scripts/session-ctl.sh", keepAwake ? "stop" : "start", "hypridle"];
        awakeAction.running = true;
    }

    // --- Mikrofon, Bluetooth ---
    readonly property PwNode mic: Pipewire.defaultAudioSource
    readonly property bool micReady: mic !== null && mic.ready && mic.audio !== null
    readonly property bool micOn: micReady && !mic.audio.muted
    readonly property BluetoothAdapter bt: Bluetooth.defaultAdapter
    readonly property string btText: {
        if (!bt) return "Inte igång";
        switch (bt.state) {
        case BluetoothAdapterState.Enabling: return "Slås på …";
        case BluetoothAdapterState.Disabling: return "Slås av …";
        case BluetoothAdapterState.Blocked: return "Blockerad";
        }
        if (!bt.enabled) return "Av";
        const connected = bt.devices.values.filter(d => d.connected);
        return connected.length === 0 ? "På" : (connected.length === 1 ? connected[0].name : connected.length + " enheter");
    }
    function toggleBluetooth(): void {
        if (bt)
            bt.enabled = !bt.enabled;
        else
            Quickshell.execDetached(["notify-send", "Bluetooth är inte igång",
                "Tjänsten bluetooth.service körs inte. Starta den med: sudo systemctl enable --now bluetooth"]);
    }

    // --- Effekter ---
    property int effectCount: 0

    onVisibleChanged: {
        if (!visible)
            return;
        if (backlight === "")
            backlightProbe.running = true;
        effectsFile.reload();
    }

    PwObjectTracker { objects: menu.visible && menu.mic ? [menu.mic] : [] }

    SystemDnd { id: dnd; active: menu.visible }

    Process {
        id: backlightProbe
        command: ["brightnessctl", "-m", "-c", "backlight"]
        stdout: StdioCollector {
            // intel_backlight,backlight,86400,45%,192000
            onStreamFinished: {
                const f = text.split("\n")[0].split(",");
                if (f.length < 5)
                    return;
                menu.backlightMax = Number(f[4]);
                menu.brightness = Number(f[2]) / menu.backlightMax;
                menu.backlight = f[0];
            }
        }
    }
    Process {
        id: brightnessSetter
        onRunningChanged: if (!running) menu.applyBrightness()
    }
    FileView {
        id: brightnessFile
        path: menu.backlight !== "" ? "/sys/class/backlight/" + menu.backlight + "/brightness" : ""
        watchChanges: menu.visible
        onFileChanged: reload()
        onLoaded: {
            if (!brightnessSetter.running && menu.pendingBrightness < 0 && menu.backlightMax > 0)
                menu.brightness = Number(text()) / menu.backlightMax;
        }
    }

    // De valda effekterna, skrivs av hypr/scripts/effects.sh. Filen finns
    // inte förrän någon effekt har använts.
    FileView {
        id: effectsFile
        path: menu.home + "/.cache/hypr-effects"
        watchChanges: menu.visible
        printErrors: false
        onFileChanged: reload()
        onLoaded: menu.effectCount = text().split(/\s+/).filter(s => s !== "").length
        onLoadFailed: menu.effectCount = 0
    }

    Process { id: nightAction; onRunningChanged: if (!running) probe.running = true }
    Process { id: awakeAction; onRunningChanged: if (!running) probe.running = true }
    Timer {
        interval: 5000
        running: menu.visible
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            if (!menu.switching)
                probe.running = true;
            if (menu.backlight !== "")
                brightnessFile.reload();
        }
    }
    Process {
        id: probe
        // Läget avgörs av `identity get`: efter `identity` svarar
        // `temperature` fortfarande med det senaste värdet (4500).
        command: ["sh", "-c", "echo \"temp=$(timeout 2 hyprctl hyprsunset temperature 2>/dev/null)\"; "
            + "echo \"neutral=$(timeout 2 hyprctl hyprsunset identity get 2>/dev/null)\"; "
            + "if pgrep -x hypridle >/dev/null; then echo idle=1; else echo idle=0; fi"]
        stdout: StdioCollector {
            onStreamFinished: {
                // Ett svar från före ett klick får inte skriva över det nya läget.
                if (menu.switching)
                    return;
                const temp = text.match(/^temp=(\d+)/m);
                const idle = text.match(/^idle=([01])/m);
                menu.nightlight = /^neutral=false/m.test(text) && temp !== null && Number(temp[1]) < 6000;
                if (idle)
                    menu.keepAwake = idle[1] === "0";
            }
        }
    }
    // Väntar tills bytet är klart, så att raden kan visa det.
    Process {
        id: wallpaper
        command: ["systemctl", "--user", "start", "wallpaper-cycle.service"]
    }

    component Pair: Row {
        width: parent ? parent.width : 300
        spacing: Theme.sm
        readonly property real cell: (width - spacing) / 2
    }

    Header {
        glyph: "󰒓"
        title: "Inställningar"
        subtitle: "Skärm, ljud och energi"

        // Tillbaka till systemmenyn.
        Rectangle {
            width: 32; height: 32; radius: 16
            color: Qt.alpha(Colors.fg, back.containsMouse ? 0.12 : 0.05)
            scale: back.pressed ? 0.9 : 1
            Behavior on color { ColorAnimation { duration: Theme.fast } }
            Behavior on scale { NumberAnimation { duration: Theme.fast } }
            Icon {
                anchors.centerIn: parent
                glyph: "󰁍"
                size: 16
                color: back.containsMouse ? Colors.accent : Colors.fgDim
            }
            MouseArea {
                id: back
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: Menus.open("system")
            }
        }
    }

    Card {
        visible: menu.backlight !== ""
        Slider {
            glyph: menu.brightness < 0.34 ? "󰃞" : (menu.brightness < 0.67 ? "󰃟" : "󰃠")
            value: menu.brightness
            onMoved: v => menu.setBrightness(v)
        }
    }

    Column {
        width: parent.width
        spacing: Theme.sm

        Pair {
            Tile {
                width: parent.cell
                glyph: "󰖔"
                title: "Nattljus"
                subtitle: checked ? "Varm ton" : "Av"
                checked: menu.nightlight
                onToggled: menu.toggleNightlight()
            }
            Tile {
                width: parent.cell
                glyph: checked ? "󰅶" : "󰾪"
                title: "Håll vaken"
                subtitle: checked ? "Somnar inte" : "Av"
                checked: menu.keepAwake
                onToggled: menu.toggleKeepAwake()
            }
        }
        Pair {
            Tile {
                width: parent.cell
                glyph: checked ? "󰍬" : "󰍭"
                title: "Mikrofon"
                subtitle: !menu.micReady ? "Saknas" : (checked ? "På" : "Avstängd")
                checked: menu.micOn
                onToggled: if (menu.micReady) menu.mic.audio.muted = !menu.mic.audio.muted
            }
            Tile {
                width: parent.cell
                glyph: checked ? "󰂛" : "󰂚"
                title: "Stör ej"
                subtitle: checked ? "På" : "Av"
                checked: dnd.on
                onToggled: dnd.toggle()
            }
        }
        Pair {
            Tile {
                width: parent.cell
                glyph: checked ? "󰂯" : "󰂲"
                title: "Bluetooth"
                subtitle: menu.btText
                checked: menu.bt !== null && menu.bt.enabled
                onToggled: menu.toggleBluetooth()
            }
            Tile {
                width: parent.cell
                glyph: "󰸌"
                title: "Effekter"
                subtitle: menu.effectCount > 0 ? menu.effectCount + " på" : "Av"
                checked: menu.effectCount > 0
                onToggled: Menus.open("effects")
            }
        }
    }

    Segments {
        implicitHeight: 64
        current: PowerProfiles.profile
        options: {
            const all = [
                { key: PowerProfile.PowerSaver, glyph: "󰌪", title: "Spara" },
                { key: PowerProfile.Balanced, glyph: "󰗑", title: "Balans" }
            ];
            if (PowerProfiles.hasPerformanceProfile)
                all.push({ key: PowerProfile.Performance, glyph: "󰓅", title: "Prestanda" });
            return all;
        }
        onSelected: key => PowerProfiles.profile = key
    }

    Card {
        padding: Theme.xs

        Column {
            width: parent.width

            IconRow {
                glyph: "󰁹"
                text: "Batteri"
                value: (UPower.displayDevice.ready ? Math.round(UPower.displayDevice.percentage * 100) + " %" : "") + "  󰅂"
                interactive: true
                onClicked: Menus.open("battery")
            }
            IconRow {
                glyph: "󰸉"
                text: "Byt bakgrund nu"
                value: wallpaper.running ? "Byter …" : ""
                interactive: !wallpaper.running
                onClicked: wallpaper.running = true
            }
            IconRow {
                glyph: "󰒓"
                text: "Fler inställningar"
                value: "󰏌"
                interactive: true
                // GNOME-läget krävs för att gnome-control-center ska starta
                // utanför GNOME. systemd-run, se SystemMenu.qml.
                onClicked: {
                    Menus.close();
                    Quickshell.execDetached(["systemd-run", "--user", "--collect", "--quiet",
                        "--setenv=XDG_CURRENT_DESKTOP=GNOME", "gnome-control-center"]);
                }
            }
        }
    }
}
