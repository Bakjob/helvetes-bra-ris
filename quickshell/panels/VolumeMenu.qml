pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Services.Pipewire
import "../components"

// Volymmenyn (fas 2), ersätter eww:s volume-menu:
//   qs ipc call menus toggle volume
// All data kommer händelsestyrt från PipeWire, inga poll-skript.
// Se vault/01-appar/quickshell.md.
MenuPanel {
    id: menu
    name: "volume"
    rightOffset: 176

    // Samma tak som hypr/scripts/osd-volume.sh (wpctl set-volume -l 1.5).
    readonly property real maxVolume: 1.5

    // Tjänsten är tom de första sekunderna, så allt nedan tål null.
    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property PwNode source: Pipewire.defaultAudioSource
    readonly property var nodes: Pipewire.nodes.values.filter(n => n.audio)
    readonly property var sinks: nodes.filter(n => n.isSink && !n.isStream)
    readonly property var sources: nodes.filter(n => !n.isSink && !n.isStream)
    readonly property var streams: nodes.filter(n => n.type === PwNodeType.AudioOutStream)
    // Ett program har ofta flera strömmar (en per flik i Firefox), så de
    // visas och styrs som en rad per program (högst fem, så panelen får plats).
    readonly property var apps: [...new Set(streams.filter(n => n.ready).map(n => appName(n)))].sort().slice(0, 5)

    readonly property real volume: volumeOf(sink)
    readonly property bool muted: mutedOf(sink)

    // Volym och ljud av går bara att läsa och skriva på noder som spåras.
    PwObjectTracker {
        objects: menu.nodes
    }

    function usable(node: PwNode): bool { return node !== null && node.ready && node.audio !== null; }
    function volumeOf(node: PwNode): real { return usable(node) ? node.audio.volume : 0; }
    function mutedOf(node: PwNode): bool { return usable(node) && node.audio.muted; }
    function setVolume(node: PwNode, v: real): void {
        if (usable(node))
            node.audio.volume = v;
    }
    function setMuted(node: PwNode, m: bool): void {
        if (usable(node))
            node.audio.muted = m;
    }

    function percent(v: real): string { return Math.round(v * 100) + " %"; }
    function label(node: PwNode): string {
        return node ? (node.description || node.nickname || node.name) : "";
    }
    function appName(node: PwNode): string {
        if (!node) return "";
        return node.properties["application.name"] || node.description || node.name;
    }
    function volumeGlyph(v: real, off: bool): string {
        if (off) return "󰝟";
        return v < 0.01 ? "󰕿" : (v < 0.5 ? "󰖀" : "󰕾");
    }
    function sinkGlyph(node: PwNode): string {
        if (!node) return "";    // enheten kan försvinna medan raden tas bort
        const s = (node.name + " " + node.description).toLowerCase();
        if (/bluez|headphone|headset|hörlur/.test(s)) return "󰋋";
        if (/hdmi|displayport/.test(s)) return "󰍹";
        return "󰓃";
    }

    component Label: Text {
        color: Colors.fgDim
        font.family: Theme.font
        font.pixelSize: Theme.textSmall
    }

    // Tonas ner när ljudet är av.
    component LevelSlider: Slider {
        property bool off: false
        opacity: off ? 0.5 : 1
        Behavior on opacity { NumberAnimation { duration: Theme.normal } }
    }

    // Val av enhet: en rad per enhet, den valda markerad.
    component DeviceList: Column {
        id: list
        property string title: ""
        property var devices: []
        property PwNode current: null
        property var glyphFor: () => ""
        signal picked(node: PwNode)

        width: parent ? parent.width : 300
        spacing: 2

        Label {
            text: list.title
            leftPadding: Theme.xs
            bottomPadding: Theme.xs
        }
        Repeater {
            // ScriptModel behåller raderna när listan ändras.
            model: ScriptModel { values: list.devices }

            IconRow {
                required property PwNode modelData
                glyph: list.glyphFor(modelData)
                text: menu.label(modelData)
                active: modelData !== null && modelData === list.current
                value: active ? "󰄬" : ""
                interactive: !active
                onClicked: list.picked(modelData)
            }
        }
    }

    Header {
        glyph: menu.volumeGlyph(menu.volume, menu.muted)
        title: "Ljud"
        subtitle: menu.sink ? menu.label(menu.sink) : "Ingen ljudenhet hittad"

        Text {
            visible: menu.usable(menu.sink)
            text: menu.muted ? "Av" : menu.percent(menu.volume)
            // Rött över 100 %, där ljudet förstärks och kan förvrängas.
            color: menu.muted ? Colors.fgDim : (menu.volume > 1.005 ? Colors.red : Colors.accent)
            font.family: Theme.font
            font.pixelSize: Theme.textBig
            font.weight: Font.Bold
            Behavior on color { ColorAnimation { duration: Theme.normal } }
        }
    }

    Card {
        visible: menu.usable(menu.sink)

        LevelSlider {
            id: main
            glyph: menu.volumeGlyph(menu.volume, menu.muted)
            showValue: false     // står stort i rubriken
            off: menu.muted
            // Reglaget går 0-1, volymen 0-1,5.
            value: Math.min(1, menu.volume / menu.maxVolume)
            step: 0.05 / menu.maxVolume
            onMoved: v => menu.setVolume(menu.sink, v * menu.maxVolume)
            onIconClicked: menu.setMuted(menu.sink, !menu.muted)

            // Streck vid 100 %, mitt under knoppen (som ligger 4 px in på
            // fyllningen). Spåret börjar efter ikonen (28 + Theme.sm).
            Rectangle {
                readonly property int trackX: 28 + Theme.sm
                x: trackX + (main.width - trackX) / menu.maxVolume - 4 - width / 2
                anchors.bottom: parent.bottom
                anchors.bottomMargin: -2
                width: 2
                height: 5
                radius: 1
                color: Qt.alpha(Colors.fg, 0.35)
            }
        }
    }

    DeviceList {
        visible: menu.sinks.length > 0
        title: "Utgång"
        devices: menu.sinks
        current: menu.sink
        glyphFor: menu.sinkGlyph
        onPicked: node => Pipewire.preferredDefaultAudioSink = node
    }

    Card {
        visible: menu.apps.length > 0

        Label { text: "Program" }
        Repeater {
            model: ScriptModel { values: menu.apps }

            Column {
                id: app
                required property string modelData
                readonly property var nodes: menu.streams.filter(n => n.ready && menu.appName(n) === modelData)
                readonly property real volume: Math.max(0, ...nodes.map(n => menu.volumeOf(n)))
                readonly property bool muted: nodes.length > 0 && nodes.every(n => menu.mutedOf(n))

                width: parent ? parent.width : 300

                Label {
                    width: parent.width
                    text: app.modelData
                    elide: Text.ElideRight
                    color: Colors.fg
                    font.pixelSize: Theme.textNormal
                }
                LevelSlider {
                    glyph: menu.volumeGlyph(app.volume, app.muted)
                    off: app.muted
                    value: Math.min(1, app.volume)
                    onMoved: v => app.nodes.forEach(n => menu.setVolume(n, v))
                    onIconClicked: {
                        const mute = !app.muted;
                        app.nodes.forEach(n => menu.setMuted(n, mute));
                    }
                }
            }
        }
    }

    Card {
        visible: menu.usable(menu.source)

        Label { text: "Mikrofon" }
        LevelSlider {
            glyph: off ? "󰍭" : "󰍬"
            off: menu.mutedOf(menu.source)
            value: Math.min(1, menu.volumeOf(menu.source))
            onMoved: v => menu.setVolume(menu.source, v)
            onIconClicked: menu.setMuted(menu.source, !menu.mutedOf(menu.source))
        }
    }

    // Bara när det finns något att välja på.
    DeviceList {
        visible: menu.sources.length > 1
        title: "Ingång"
        devices: menu.sources
        current: menu.source
        glyphFor: () => "󰍬"
        onPicked: node => Pipewire.preferredDefaultAudioSource = node
    }

    IconRow {
        glyph: "󰒓"
        text: "Ljudinställningar"
        value: "󰅂"
        interactive: true
        // Genom systemd-run, så att fönstret inte ligger i quickshell.service
        // och dör när tjänsten startas om.
        onClicked: {
            Menus.close();
            Quickshell.execDetached(["systemd-run", "--user", "--collect", "--quiet", "pavucontrol"]);
        }
    }
}
