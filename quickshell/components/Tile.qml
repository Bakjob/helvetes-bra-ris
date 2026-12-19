import QtQuick

// En bricka (toggle), som i kontrollcentret på en mobil:
//   Tile { glyph: "󰂯"; title: "Bluetooth"; subtitle: "Av"
//          checked: ...; onToggled: ... }
// Fylls guld när den är på (färgen tonar över), ikonen studsar vid byte,
// ljusnar vid hover och trycks ihop lite vid klick. Brickan ändrar inte
// `checked` själv: lyssna på toggled() och sätt läget från källan, så
// visar den alltid sanningen. Lägg två i en Row för halva bredden.
Rectangle {
    id: tile

    property string glyph: ""
    property string title: ""
    property string subtitle: ""
    property bool checked: false
    readonly property bool hovered: mouse.containsMouse
    signal toggled()

    implicitWidth: 150
    implicitHeight: 64
    radius: Theme.radiusTile

    color: checked
        ? (hovered ? Qt.lighter(Colors.accent, 1.08) : Colors.accent)
        : (hovered ? Qt.alpha(Colors.hover, 0.70) : Qt.alpha(Colors.surface, 0.55))
    border.width: 1
    border.color: checked ? Qt.alpha(Colors.accent, 0.9) : Qt.alpha(Colors.fg, hovered ? 0.10 : 0.05)
    scale: mouse.pressed ? 0.95 : (hovered ? 1.02 : 1)

    Behavior on color { ColorAnimation { duration: Theme.normal } }
    Behavior on border.color { ColorAnimation { duration: Theme.normal } }
    Behavior on scale { NumberAnimation { duration: Theme.fast; easing.type: Easing.OutBack; easing.overshoot: 2 } }

    readonly property color ink: checked ? Colors.bg : Colors.fg

    onCheckedChanged: bounce.restart()

    // Ikon i en rund bubbla.
    Rectangle {
        id: bubble
        x: Theme.md
        anchors.verticalCenter: parent.verticalCenter
        width: 36; height: 36; radius: 18
        color: tile.checked ? Qt.alpha(Colors.bg, 0.14) : Qt.alpha(Colors.fg, 0.07)
        Behavior on color { ColorAnimation { duration: Theme.normal } }

        Icon {
            id: icon
            anchors.centerIn: parent
            glyph: tile.glyph
            size: 18
            color: tile.checked ? Colors.bg : Colors.accent
        }

        SequentialAnimation {
            id: bounce
            NumberAnimation { target: icon; property: "scale"; to: 1.3; duration: Theme.fast; easing.type: Easing.OutQuad }
            NumberAnimation { target: icon; property: "scale"; to: 1.0; duration: Theme.normal; easing.type: Easing.OutBack; easing.overshoot: 3 }
        }
    }

    Column {
        anchors.left: bubble.right
        anchors.leftMargin: Theme.sm + 2
        anchors.right: parent.right
        anchors.rightMargin: Theme.sm
        anchors.verticalCenter: parent.verticalCenter
        spacing: 1

        Text {
            width: parent.width
            text: tile.title
            elide: Text.ElideRight
            color: tile.ink
            font.family: Theme.font
            font.pixelSize: Theme.textNormal
            font.weight: Font.DemiBold
            Behavior on color { ColorAnimation { duration: Theme.normal } }
        }
        Text {
            width: parent.width
            visible: text !== ""
            text: tile.subtitle
            elide: Text.ElideRight
            color: tile.checked ? Qt.alpha(Colors.bg, 0.75) : Colors.fgDim
            font.family: Theme.font
            font.pixelSize: Theme.textSmall
            Behavior on color { ColorAnimation { duration: Theme.normal } }
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: tile.toggled()
    }
}
