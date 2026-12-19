import QtQuick

// En rad i en lista: ikon, text och ett värde till höger. Med
// `interactive: true` får den hover (en guldkant glider fram från vänster)
// och clicked(). `active: true` markerar t.ex. vald ljudenhet eller ansluten wifi.
//   IconRow { glyph: "󰖩"; text: "Hemma"; value: "󰤨"; active: true
//             interactive: true; onClicked: ... }
Rectangle {
    id: row

    property string glyph: ""
    property string text: ""
    property string value: ""
    property bool active: false
    property bool interactive: false
    readonly property bool hovered: mouse.containsMouse
    signal clicked()

    width: parent ? parent.width : 300
    implicitHeight: 38
    radius: Theme.radiusSmall + 2
    color: active ? Qt.alpha(Colors.accent, 0.14)
        : (hovered ? Qt.alpha(Colors.fg, 0.06) : "transparent")
    Behavior on color { ColorAnimation { duration: Theme.fast } }

    // Markering till vänster: syns när raden är aktiv, växer fram vid hover.
    Rectangle {
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        width: 3
        radius: 2
        height: row.active ? parent.height - 14 : (row.hovered ? parent.height - 20 : 0)
        color: Colors.accent
        Behavior on height { NumberAnimation { duration: Theme.normal; easing.type: Easing.OutBack } }
    }

    Icon {
        id: icon
        x: Theme.md
        anchors.verticalCenter: parent.verticalCenter
        width: 20
        glyph: row.glyph
        size: 16
        color: row.active || row.hovered ? Colors.accent : Colors.fgDim
    }

    Text {
        anchors.left: icon.right
        anchors.leftMargin: Theme.md
        anchors.right: val.left
        anchors.rightMargin: Theme.sm
        anchors.verticalCenter: parent.verticalCenter
        text: row.text
        elide: Text.ElideRight
        color: Colors.fg
        font.family: Theme.font
        font.pixelSize: Theme.textNormal
        font.weight: row.active ? Font.DemiBold : Font.Normal
        // Glider lite åt höger vid hover.
        transform: Translate {
            x: row.hovered && row.interactive ? 3 : 0
            Behavior on x { NumberAnimation { duration: Theme.fast; easing.type: Theme.easeMove } }
        }
    }

    Text {
        id: val
        anchors.right: parent.right
        anchors.rightMargin: Theme.md
        anchors.verticalCenter: parent.verticalCenter
        text: row.value
        color: row.active ? Colors.accent : Colors.fgDim
        font.family: Theme.iconFont
        font.pixelSize: Theme.textSmall + 1
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        enabled: row.interactive
        hoverEnabled: row.interactive
        cursorShape: row.interactive ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: row.clicked()
    }
}
