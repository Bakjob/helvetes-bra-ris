import QtQuick
import Quickshell
import "../components"

// Ett nät i wifi-menyn: signalstaplar, namn, läge och lås. Lådan under raden
// fälls ut för lösenord, felmeddelanden och knappen "Anslut". Raden visar bara
// det WifiMenu säger, all logik ligger där.
Rectangle {
    id: row

    property string name: ""
    property real strength: 0        // 0-1
    property string glyph: ""
    property string status: ""       // liten rad under namnet
    property bool active: false      // anslutet
    property bool busy: false        // ansluter
    property bool failed: false      // senaste försöket misslyckades
    property bool locked: false

    property bool open: false        // lådan är utfälld
    property bool askPassword: false
    property int minLength: 1
    property string message: ""      // text i lådan (fel eller förklaring)
    property string buttonText: "Anslut"

    signal clicked()
    signal submitted(password: string)
    signal cancelled()

    readonly property bool windowShown: QsWindow.window ? QsWindow.window.visible : false
    readonly property bool canSubmit: !busy && (!askPassword || field.text.length >= minLength)

    // Lösenordet finns bara i fältet. Det töms så fort lådan stängs.
    function clear(): void {
        field.clear();
        reveal.on = false;
    }
    function submit(): void {
        if (canSubmit)
            submitted(askPassword ? field.text : "");
    }
    function focusField(): void {
        if (open && askPassword)
            field.forceActiveFocus();
    }

    // callLater: fältet måste hinna bli synligt innan det kan få fokus.
    onOpenChanged: open ? Qt.callLater(focusField) : clear()
    onAskPasswordChanged: askPassword ? Qt.callLater(focusField) : clear()
    onFailedChanged: {
        if (!failed)
            return;
        Qt.callLater(focusField);
        field.selectAll();
        shake.restart();
    }
    Component.onCompleted: focusField()

    width: parent ? parent.width : 300
    implicitHeight: 46 + drawer.height
    radius: Theme.radiusTile
    color: active ? Qt.alpha(Colors.accent, 0.14)
        : (open ? Qt.alpha(Colors.surface, 0.60)
        : (mouse.containsMouse ? Qt.alpha(Colors.fg, 0.06) : Qt.alpha(Colors.fg, 0)))
    border.width: 1
    border.color: active ? Qt.alpha(Colors.accent, 0.35) : Qt.alpha(Colors.fg, open ? 0.08 : 0)
    clip: true
    Behavior on color { ColorAnimation { duration: Theme.fast } }
    Behavior on border.color { ColorAnimation { duration: Theme.normal } }

    // En liten skakning när nätet säger nej.
    transform: Translate { id: nudge }
    SequentialAnimation {
        id: shake
        NumberAnimation { target: nudge; property: "x"; to: -6; duration: 50 }
        NumberAnimation { target: nudge; property: "x"; to: 5; duration: 70 }
        NumberAnimation { target: nudge; property: "x"; to: -3; duration: 70 }
        NumberAnimation { target: nudge; property: "x"; to: 0; duration: 90; easing.type: Easing.OutQuad }
    }

    Item {
        id: face
        width: parent.width
        height: 46

        // Guldmarkering, som i IconRow.
        Rectangle {
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            width: 3
            radius: 2
            height: row.active || row.open ? parent.height - 18 : (mouse.containsMouse ? parent.height - 26 : 0)
            color: row.failed ? Colors.red : Colors.accent
            Behavior on height { NumberAnimation { duration: Theme.normal; easing.type: Easing.OutBack } }
            Behavior on color { ColorAnimation { duration: Theme.normal } }
        }

        Icon {
            id: signal
            x: Theme.md
            width: 22
            anchors.verticalCenter: parent.verticalCenter
            glyph: row.glyph
            size: 18
            color: row.active || row.busy || row.open || mouse.containsMouse ? Colors.accent : Colors.fgDim
        }

        Column {
            anchors.left: signal.right
            anchors.leftMargin: Theme.md
            anchors.right: side.left
            anchors.rightMargin: Theme.sm
            anchors.verticalCenter: parent.verticalCenter
            spacing: 1
            transform: Translate {
                x: mouse.containsMouse && !row.active ? 3 : 0
                Behavior on x { NumberAnimation { duration: Theme.fast; easing.type: Theme.easeMove } }
            }

            Text {
                width: parent.width
                text: row.name
                textFormat: Text.PlainText   // namnet kommer utifrån
                elide: Text.ElideRight
                color: Colors.fg
                font.family: Theme.font
                font.pixelSize: Theme.textNormal
                font.weight: row.active || row.open ? Font.DemiBold : Font.Normal
            }
            Text {
                width: parent.width
                visible: text !== ""
                text: row.status
                elide: Text.ElideRight
                color: row.failed ? Colors.red : (row.active ? Colors.green : Colors.fgDim)
                font.family: Theme.font
                font.pixelSize: Theme.textSmall
                Behavior on color { ColorAnimation { duration: Theme.normal } }
            }
        }

        Row {
            id: side
            anchors.right: parent.right
            anchors.rightMargin: Theme.md
            anchors.verticalCenter: parent.verticalCenter
            spacing: Theme.sm

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: Math.round(row.strength * 100) + " %"
                color: Colors.fgDim
                font.family: Theme.font
                font.pixelSize: Theme.textSmall
                opacity: mouse.containsMouse || row.active ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: Theme.fast } }
            }
            Icon {
                id: mark
                width: 16
                anchors.verticalCenter: parent.verticalCenter
                glyph: row.busy ? "󰝲" : (row.active ? "󰄬" : (row.locked ? "󰌾" : ""))
                size: 15
                color: row.busy || row.active ? Colors.accent : Colors.fgDim

                // Snurran går bara medan raden syns.
                RotationAnimation on rotation {
                    running: row.busy && row.visible && row.windowShown
                    loops: Animation.Infinite
                    from: 0
                    to: 360
                    duration: 900
                    onRunningChanged: if (!running) mark.rotation = 0
                }
                // Bocken studsar in när nätet är anslutet.
                NumberAnimation on scale {
                    id: pop
                    running: false
                    from: 0.3
                    to: 1
                    duration: Theme.slow
                    easing.type: Easing.OutBack
                    easing.overshoot: 3
                }
            }
        }

        MouseArea {
            id: mouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: row.active ? Qt.ArrowCursor : Qt.PointingHandCursor
            onClicked: row.clicked()
        }
    }

    onActiveChanged: if (active) pop.restart()

    Item {
        id: drawer
        anchors.top: face.bottom
        width: parent.width
        height: row.open ? inner.implicitHeight + Theme.md : 0
        opacity: row.open ? 1 : 0
        visible: row.open || height > 0
        enabled: row.open
        Behavior on height { NumberAnimation { duration: Theme.normal; easing.type: Theme.easeMove } }
        Behavior on opacity { NumberAnimation { duration: Theme.normal } }

        Column {
            id: inner
            x: Theme.md
            width: parent.width - 2 * Theme.md
            spacing: Theme.sm

            Text {
                width: parent.width
                visible: text !== ""
                text: row.message
                wrapMode: Text.WordWrap
                color: row.failed ? Colors.red : Colors.fgDim
                font.family: Theme.font
                font.pixelSize: Theme.textSmall
            }

            Rectangle {
                visible: row.askPassword
                width: parent.width
                height: 38
                radius: Theme.radiusSmall + 2
                color: Qt.alpha(Colors.bg, 0.55)
                border.width: 1
                border.color: field.activeFocus ? Colors.accent : Qt.alpha(Colors.fg, 0.10)
                opacity: row.busy ? 0.5 : 1
                Behavior on border.color { ColorAnimation { duration: Theme.fast } }
                Behavior on opacity { NumberAnimation { duration: Theme.fast } }

                TextInput {
                    id: field
                    anchors.left: parent.left
                    anchors.leftMargin: Theme.md
                    anchors.right: eye.left
                    anchors.rightMargin: Theme.sm
                    anchors.verticalCenter: parent.verticalCenter
                    clip: true
                    readOnly: row.busy
                    echoMode: reveal.on ? TextInput.Normal : TextInput.Password
                    passwordCharacter: "•"
                    inputMethodHints: Qt.ImhSensitiveData | Qt.ImhNoPredictiveText | Qt.ImhNoAutoUppercase
                    maximumLength: 128
                    selectByMouse: true
                    color: Colors.fg
                    selectionColor: Colors.accent
                    selectedTextColor: Colors.bg
                    font.family: Theme.font
                    font.pixelSize: Theme.textNormal
                    onAccepted: row.submit()
                    Keys.onEscapePressed: row.cancelled()

                    Text {
                        visible: field.text === ""
                        text: "Lösenord"
                        color: Qt.alpha(Colors.fgDim, 0.7)
                        font: field.font
                    }
                }
                Icon {
                    id: eye
                    anchors.right: parent.right
                    anchors.rightMargin: Theme.md
                    anchors.verticalCenter: parent.verticalCenter
                    glyph: reveal.on ? "󰈉" : "󰈈"
                    size: 16
                    color: reveal.containsMouse || reveal.on ? Colors.accent : Colors.fgDim

                    MouseArea {
                        id: reveal
                        property bool on: false
                        anchors.fill: parent
                        anchors.margins: -8
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: on = !on
                    }
                }
            }

            Rectangle {
                width: parent.width
                height: 34
                radius: Theme.radiusSmall + 2
                color: row.canSubmit
                    ? (press.containsMouse ? Qt.lighter(Colors.accent, 1.08) : Colors.accent)
                    : Qt.alpha(Colors.fg, 0.08)
                scale: press.pressed ? 0.97 : 1
                Behavior on color { ColorAnimation { duration: Theme.normal } }
                Behavior on scale { NumberAnimation { duration: Theme.fast; easing.type: Theme.easeMove } }

                Text {
                    anchors.centerIn: parent
                    text: row.busy ? "Ansluter …" : row.buttonText
                    color: row.canSubmit ? Colors.bg : Colors.fgDim
                    font.family: Theme.font
                    font.pixelSize: Theme.textNormal
                    font.weight: Font.DemiBold
                    Behavior on color { ColorAnimation { duration: Theme.normal } }
                }
                MouseArea {
                    id: press
                    anchors.fill: parent
                    enabled: row.canSubmit
                    hoverEnabled: true
                    cursorShape: row.canSubmit ? Qt.PointingHandCursor : Qt.ArrowCursor
                    onClicked: row.submit()
                }
            }
        }
    }
}
