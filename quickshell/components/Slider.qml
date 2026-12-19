import QtQuick

// Ett reglage (t.ex. volym, ljusstyrka):
//   Slider { glyph: "󰕾"; value: 0.4; onMoved: v => ...; onIconClicked: ... }
// `value` är 0-1. Reglaget ändrar inte `value` själv (samma princip som
// Tile): moved(v) skickas när man drar, klickar eller scrollar, och sedan
// sätter man value från källan. Under dragningen följer det fingret direkt;
// annars glider fyllningen mjukt till nytt värde. Spåret blir tjockare och
// knoppen växer vid hover, och procenten visas till höger.
Item {
    id: slider

    property real value: 0
    property string glyph: ""
    property bool showValue: true
    property real step: 0.05
    signal moved(real value)
    signal iconClicked()

    readonly property bool active: area.containsMouse || area.pressed
    readonly property real shown: area.pressed ? dragValue : value
    property real dragValue: 0

    width: parent ? parent.width : 260
    implicitHeight: 32

    function clamp(v: real): real { return Math.max(0, Math.min(1, v)); }
    function emit(v: real): void { dragValue = clamp(v); moved(dragValue); }

    Icon {
        id: icon
        visible: slider.glyph !== ""
        width: visible ? 28 : 0
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        glyph: slider.glyph
        size: 18
        color: iconMouse.containsMouse ? Colors.accent : Colors.fg
        scale: iconMouse.pressed ? 0.85 : 1
        Behavior on scale { NumberAnimation { duration: Theme.fast } }

        MouseArea {
            id: iconMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: slider.iconClicked()
        }
    }

    Text {
        id: label
        visible: slider.showValue
        width: visible ? 42 : 0
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        horizontalAlignment: Text.AlignRight
        text: Math.round(slider.shown * 100) + "%"
        color: slider.active ? Colors.accent : Colors.fgDim
        font.family: Theme.font
        font.pixelSize: Theme.textSmall
        font.features: { "tnum": 1 }
        Behavior on color { ColorAnimation { duration: Theme.fast } }
    }

    Item {
        id: trackArea
        anchors.left: icon.right
        anchors.leftMargin: icon.visible ? Theme.sm : 0
        anchors.right: label.left
        anchors.rightMargin: label.visible ? Theme.sm : 0
        anchors.verticalCenter: parent.verticalCenter
        height: parent.height

        Rectangle {
            id: track
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width
            height: slider.active ? 12 : 8
            radius: height / 2
            color: Qt.alpha(Colors.fg, 0.08)
            Behavior on height { NumberAnimation { duration: Theme.fast; easing.type: Theme.easeMove } }

            Rectangle {
                id: fill
                height: parent.height
                radius: parent.radius
                width: Math.max(height, parent.width * slider.shown)
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0.0; color: Qt.darker(Colors.accent, 1.25) }
                    GradientStop { position: 1.0; color: Colors.accent }
                }
                Behavior on width {
                    enabled: !area.pressed
                    NumberAnimation { duration: Theme.normal; easing.type: Theme.easeMove }
                }
            }
        }

        Rectangle {
            id: knob
            property real size: area.pressed ? 20 : (slider.active ? 18 : 14)
            width: size; height: size; radius: size / 2
            anchors.verticalCenter: parent.verticalCenter
            x: Math.max(0, Math.min(track.width - width, fill.width - width / 2 - track.height / 2))
            color: Colors.fg
            border.width: 2
            border.color: Colors.accent
            Behavior on size { NumberAnimation { duration: Theme.fast; easing.type: Easing.OutBack; easing.overshoot: 2 } }

            // Glorian runt knoppen när man drar.
            Rectangle {
                anchors.centerIn: parent
                width: parent.width + 12; height: width; radius: width / 2
                color: Qt.alpha(Colors.accent, 0.22)
                opacity: area.pressed ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: Theme.fast } }
            }
        }

        MouseArea {
            id: area
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            preventStealing: true
            onPressed: mouse => slider.emit(mouse.x / width)
            onPositionChanged: mouse => { if (pressed) slider.emit(mouse.x / width); }
            onWheel: wheel => {
                slider.dragValue = slider.value;
                slider.emit(slider.value + (wheel.angleDelta.y > 0 ? slider.step : -slider.step));
            }
        }
    }
}
