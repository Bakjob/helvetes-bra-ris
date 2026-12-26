import QtQuick

// En rund knapp med bara en ikon:
//   RoundButton { glyph: "󰒭"; onClicked: ... }
// `filled` ger en mossgrön knapp (huvudvalet), `active` en grön ikon (ett
// läge som är på). `enabled: false` tonar ner den och stänger av klicket.
Rectangle {
    id: button

    property string glyph: ""
    property int size: 32
    property int iconSize: Math.round(size * 0.5)
    property bool filled: false
    property bool active: false
    signal clicked()

    implicitWidth: size
    implicitHeight: size
    radius: size / 2
    color: filled ? (mouse.containsMouse ? Qt.lighter(Colors.accent, 1.12) : Colors.accent)
                  : Qt.alpha(Colors.fg, mouse.containsMouse ? 0.12 : 0.05)
    opacity: enabled ? 1 : 0.35
    scale: mouse.pressed ? 0.9 : (mouse.containsMouse ? 1.06 : 1)
    Behavior on color { ColorAnimation { duration: Theme.fast } }
    Behavior on opacity { NumberAnimation { duration: Theme.fast } }
    Behavior on scale { NumberAnimation { duration: Theme.fast; easing.type: Theme.easeMove } }

    Icon {
        anchors.centerIn: parent
        glyph: button.glyph
        size: button.iconSize
        color: button.filled ? Colors.fg : (button.active || mouse.containsMouse ? Colors.leaf : Colors.fgDim)
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: button.clicked()
    }
}
