import QtQuick

// Ett rundat kort, lagret ovanpå panelen. Innehållet läggs i en kolumn:
//   Card { Text { ... } ProgressBar { ... } }
// `interactive: true` ger hover (ljusare yta, lyfter lite) och clicked().
Rectangle {
    id: card

    default property alias content: inner.data
    property int padding: Theme.md
    property bool interactive: false
    readonly property bool hovered: mouse.containsMouse
    signal clicked()

    width: parent ? parent.width : 200
    implicitHeight: inner.implicitHeight + 2 * padding
    radius: Theme.radiusCard
    color: hovered ? Qt.alpha(Colors.hover, 0.55) : Qt.alpha(Colors.surface, 0.50)
    border.width: 1
    border.color: Qt.alpha(Colors.fg, hovered ? 0.10 : 0.05)
    scale: mouse.pressed ? 0.985 : 1

    Behavior on color { ColorAnimation { duration: Theme.fast } }
    Behavior on border.color { ColorAnimation { duration: Theme.fast } }
    Behavior on scale { NumberAnimation { duration: Theme.fast; easing.type: Theme.easeMove } }

    MouseArea {
        id: mouse
        anchors.fill: parent
        enabled: card.interactive
        hoverEnabled: card.interactive
        cursorShape: card.interactive ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: card.clicked()
    }

    Column {
        id: inner
        x: card.padding
        y: card.padding
        width: card.width - 2 * card.padding
        spacing: Theme.sm
    }
}
