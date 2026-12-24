pragma ComponentBehavior: Bound
import QtQuick

// Ett val av flera lägen, sida vid sida, med en guldbricka som glider till
// det valda läget (energiprofil, senare t.ex. fler lägen i inställningarna):
//   Segments { current: "a"; options: [{ key: "a", glyph: "󰌪", title: "Spara", subtitle: "4 h" }]
//              onSelected: key => ... }
// Ändrar inte `current` själv, precis som Tile: sätt läget från källan.
Rectangle {
    id: seg

    property var options: []
    property var current
    signal selected(key: var)

    readonly property int inset: 4
    readonly property int index: options.findIndex(o => o.key === current)
    readonly property real cellWidth: options.length > 0 ? (width - 2 * inset) / options.length : 0

    width: parent ? parent.width : 300
    implicitHeight: 78
    radius: Theme.radiusCard
    color: Qt.alpha(Colors.surface, 0.50)
    border.width: 1
    border.color: Qt.alpha(Colors.fg, 0.05)

    // Guldbrickan bakom det valda läget.
    Rectangle {
        x: seg.inset + Math.max(0, seg.index) * seg.cellWidth
        y: seg.inset
        width: seg.cellWidth
        height: parent.height - 2 * seg.inset
        radius: Theme.radiusCard - seg.inset
        color: Colors.accent
        opacity: seg.index >= 0 ? 1 : 0
        Behavior on x { NumberAnimation { duration: Theme.slow; easing.type: Easing.OutBack; easing.overshoot: 0.9 } }
        Behavior on opacity { NumberAnimation { duration: Theme.normal } }
    }

    Row {
        x: seg.inset
        y: seg.inset

        // Modellen är antalet, inte listan: annars byggs raderna om (och hover
        // och animationer nollställs) varje gång en undertext ändras.
        Repeater {
            model: seg.options.length

            Item {
                id: cell
                required property int index
                readonly property var option: seg.options[index] ?? ({})
                readonly property bool active: seg.index === index
                readonly property color ink: active ? Colors.bg : Colors.fg

                width: seg.cellWidth
                height: seg.height - 2 * seg.inset
                scale: mouse.pressed ? 0.94 : 1
                Behavior on scale { NumberAnimation { duration: Theme.fast; easing.type: Theme.easeMove } }

                Rectangle {
                    anchors.fill: parent
                    radius: Theme.radiusCard - seg.inset
                    color: Qt.alpha(Colors.fg, mouse.containsMouse && !cell.active ? 0.07 : 0)
                    Behavior on color { ColorAnimation { duration: Theme.fast } }
                }

                Column {
                    anchors.centerIn: parent
                    width: parent.width - Theme.xs
                    spacing: 2

                    Icon {
                        width: parent.width
                        glyph: cell.option.glyph ?? ""
                        size: 18
                        color: cell.active ? Colors.bg : Colors.accent
                        scale: mouse.containsMouse ? 1.12 : 1
                        Behavior on scale { NumberAnimation { duration: Theme.normal; easing.type: Easing.OutBack } }
                    }
                    Text {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        text: cell.option.title ?? ""
                        elide: Text.ElideRight
                        color: cell.ink
                        font.family: Theme.font
                        font.pixelSize: Theme.textNormal
                        font.weight: Font.DemiBold
                        Behavior on color { ColorAnimation { duration: Theme.normal } }
                    }
                    Text {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        visible: text !== ""
                        text: cell.option.subtitle ?? ""
                        elide: Text.ElideRight
                        color: cell.active ? Qt.alpha(Colors.bg, 0.75) : Colors.fgDim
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
                    onClicked: seg.selected(cell.option.key)
                }
            }
        }
    }
}
