import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import "../components"

// Stapeln längst ner när volym eller ljusstyrka ändras med tangenterna:
//   qs ipc call osd display volume 55
//   qs ipc call osd display muted 55
//   qs ipc call osd display brightness 45
// Anropas av hypr/scripts/osd-volume.sh och osd-brightness.sh, som faller
// tillbaka på wob om Quickshell inte kör. Fönstret finns bara medan stapeln
// syns, tar inga klick och inget tangentbordsfokus.
PanelWindow {
    id: osd

    property string kind: "volume"
    property int percent: 0
    readonly property bool muted: kind === "muted"
    readonly property bool loud: kind === "volume" && percent > 100   // förstärkt ljud
    readonly property string glyph: {
        if (kind === "brightness")
            return percent < 34 ? "󰃞" : (percent < 67 ? "󰃟" : "󰃠");
        if (muted)
            return "󰝟";
        return percent < 1 ? "󰕿" : (percent < 50 ? "󰖀" : "󰕾");
    }

    property bool shown: false
    property real progress: 0       // 0 = borta, 1 = framme

    screen: Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0]
    visible: false
    color: "transparent"
    anchors.bottom: true
    margins.bottom: 90
    exclusionMode: ExclusionMode.Ignore
    implicitWidth: frame.width + 2 * Theme.shadowPad
    implicitHeight: frame.height + 2 * Theme.shadowPad
    mask: Region {}

    WlrLayershell.namespace: "quickshell-osd"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    IpcHandler {
        target: "osd"

        function display(kind: string, percent: int): void {
            osd.kind = kind;
            osd.percent = percent;
            osd.visible = true;
            osd.shown = true;
            pulse.restart();
            hide.restart();
        }
    }

    Timer {
        id: hide
        interval: 1400
        onTriggered: osd.shown = false
    }

    onShownChanged: {
        slide.stop();
        slide.to = shown ? 1 : 0;
        slide.duration = shown ? Theme.normal : Theme.normal - 60;
        slide.easing.type = shown ? Theme.easeIn : Theme.easeOut;
        slide.start();
    }
    NumberAnimation {
        id: slide
        target: osd
        property: "progress"
        easing.overshoot: Theme.overshoot
        onFinished: if (!osd.shown) osd.visible = false
    }

    Item {
        id: frame
        anchors.centerIn: parent
        width: 320
        height: 60
        opacity: Math.min(1, osd.progress)
        scale: 0.92 + 0.08 * osd.progress
        transform: Translate { y: 16 * (1 - osd.progress) }

        RectangularShadow {
            anchors.fill: parent
            radius: Theme.radiusPanel
            offset: Qt.vector2d(0, 6)
            blur: 24
            spread: -2
            color: Qt.rgba(0, 0, 0, 0.42)
        }

        // Samma glas som i MenuPanel.
        Rectangle {
            anchors.fill: parent
            radius: Theme.radiusPanel
            color: Qt.alpha(Colors.bg, 0.80)
            border.width: 1
            border.color: Qt.alpha(Colors.border, 0.9)

            Rectangle {
                anchors.fill: parent
                anchors.margins: 1
                radius: parent.radius - 1
                gradient: Gradient {
                    GradientStop { position: 0.0; color: Qt.alpha(Colors.fg, 0.07) }
                    GradientStop { position: 0.7; color: "transparent" }
                }
            }
            Rectangle {
                y: 1
                anchors.horizontalCenter: parent.horizontalCenter
                width: parent.width * 0.6
                height: 1
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0.0; color: "transparent" }
                    GradientStop { position: 0.5; color: Qt.alpha(Colors.accent2, 0.70) }
                    GradientStop { position: 1.0; color: "transparent" }
                }
            }
        }

        Rectangle {
            id: tile
            anchors.left: parent.left
            anchors.leftMargin: Theme.md
            anchors.verticalCenter: parent.verticalCenter
            width: 38
            height: 38
            radius: 12
            color: Qt.alpha(osd.muted ? Colors.fgDim : (osd.loud ? Colors.red : Colors.leaf), 0.20)
            Behavior on color { ColorAnimation { duration: Theme.fast } }

            Icon {
                anchors.centerIn: parent
                glyph: osd.glyph
                size: 21
                color: osd.muted ? Colors.fgDim : (osd.loud ? Colors.red : Colors.leaf)
            }
            // Ett litet hopp vid varje tryck.
            NumberAnimation {
                id: pulse
                target: tile
                property: "scale"
                from: 1.12
                to: 1
                duration: Theme.normal
                easing.type: Theme.easeMove
            }
        }

        ProgressBar {
            anchors.left: tile.right
            anchors.leftMargin: Theme.md
            anchors.right: number.left
            anchors.rightMargin: Theme.sm
            anchors.verticalCenter: parent.verticalCenter
            thickness: 10
            value: osd.percent / 100
            barColor: osd.loud ? Colors.red : Colors.accent
            opacity: osd.muted ? 0.35 : 1
            Behavior on opacity { NumberAnimation { duration: Theme.fast } }
        }

        Text {
            id: number
            anchors.right: parent.right
            anchors.rightMargin: Theme.lg
            anchors.verticalCenter: parent.verticalCenter
            width: 46
            horizontalAlignment: Text.AlignRight
            text: osd.muted ? "Av" : osd.percent + " %"
            color: osd.muted ? Colors.fgDim : (osd.loud ? Colors.red : Colors.fg)
            font.family: Theme.font
            font.pixelSize: Theme.textTitle
            font.weight: Font.Bold
        }
    }
}
