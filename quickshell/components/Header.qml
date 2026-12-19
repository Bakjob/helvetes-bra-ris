import QtQuick

// Panelens rubrik: ikon i en guldtonad bubbla, titel och undertitel, och
// valfritt innehåll till höger (t.ex. en stor procentsiffra):
//   Header { glyph: "󰁹"; title: "Batteri"; subtitle: "Laddar"
//            Text { text: "82 %" } }
Item {
    id: header

    property string glyph: ""
    property string title: ""
    property string subtitle: ""
    default property alias trailing: trailingRow.data

    width: parent ? parent.width : 300
    implicitHeight: 44

    Rectangle {
        id: bubble
        width: 40; height: 40; radius: 13
        anchors.verticalCenter: parent.verticalCenter
        gradient: Gradient {
            GradientStop { position: 0.0; color: Qt.alpha(Colors.accent, 0.30) }
            GradientStop { position: 1.0; color: Qt.alpha(Colors.accent, 0.12) }
        }
        border.width: 1
        border.color: Qt.alpha(Colors.accent, 0.35)

        Icon {
            anchors.centerIn: parent
            glyph: header.glyph
            size: 20
            color: Colors.accent
        }
    }

    Column {
        anchors.left: bubble.right
        anchors.leftMargin: Theme.md
        anchors.right: trailingRow.left
        anchors.rightMargin: Theme.sm
        anchors.verticalCenter: parent.verticalCenter
        spacing: 2

        Text {
            width: parent.width
            text: header.title
            elide: Text.ElideRight
            color: Colors.fg
            font.family: Theme.font
            font.pixelSize: Theme.textTitle
            font.weight: Font.Bold
        }
        Text {
            width: parent.width
            visible: text !== ""
            text: header.subtitle
            elide: Text.ElideRight
            color: Colors.fgDim
            font.family: Theme.font
            font.pixelSize: Theme.textSmall
        }
    }

    Row {
        id: trailingRow
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        spacing: Theme.sm
    }
}
