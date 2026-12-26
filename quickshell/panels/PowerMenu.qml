pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import "../components"

// Strömmenyn i helskärm (Super+Shift+E och strömknappen):
//   qs ipc call menus toggle power
// Startas genom hypr/scripts/power-menu.sh, som faller tillbaka på wlogout om
// Quickshell inte kör. Styrs med mus, piltangenter och Enter, eller
// bokstaven på kortet. Logga ut, starta om och stäng av kräver ett andra tryck.
// Se vault/01-appar/quickshell.md.
PanelWindow {
    id: win

    readonly property string name: "power"
    readonly property bool shown: Menus.current === name
    property real progress: 0       // 0 = borta, 1 = framme
    property int index: 0
    property string armed: ""
    property double armedAt: 0
    readonly property int armedMs: 4000

    readonly property var actions: [
        { key: "l", glyph: "󰌾", title: "Lås", guarded: false, launch: true, command: ["sh", "-c", "pidof hyprlock || exec hyprlock"] },
        { key: "s", glyph: "󰒲", title: "Vila", guarded: false, launch: false, command: ["systemctl", "suspend"] },
        { key: "e", glyph: "󰍃", title: "Logga ut", guarded: true, launch: false, command: ["hyprctl", "dispatch", "hl.dsp.exit()"] },
        { key: "r", glyph: "󰜉", title: "Starta om", guarded: true, launch: false, command: ["systemctl", "reboot"] },
        { key: "p", glyph: "󰐥", title: "Stäng av", guarded: true, launch: false, command: ["systemctl", "poweroff"] }
    ]

    function press(i: int): void {
        if (!shown || i < 0 || i >= actions.length)
            return;
        const a = actions[i];
        index = i;
        if (a.guarded && armed !== a.key) {
            armed = a.key;
            armedAt = Date.now();
            disarm.restart();
            return;
        }
        // Ett dubbelklick ska inte räknas som en bekräftelse.
        if (a.guarded && Date.now() - armedAt < 450)
            return;
        Menus.close();
        // Genom systemd-run, så att låset inte ligger i quickshell.service och
        // dör när tjänsten startas om.
        Quickshell.execDetached(a.launch ? ["systemd-run", "--user", "--collect", "--quiet"].concat(a.command) : a.command);
    }
    // Var musen stod när menyn öppnades. Ett kort som dyker upp under en
    // stillastående mus ska inte bli valt (det kan vara "Starta om").
    property var mouseStart: null
    function mouseMoved(p: point): bool {
        if (mouseStart === null)
            mouseStart = p;
        else if (mouseStart !== true && Math.hypot(p.x - mouseStart.x, p.y - mouseStart.y) > 4)
            mouseStart = true;
        return mouseStart === true;
    }
    function move(n: int): void {
        index = (index + n + actions.length) % actions.length;
        armed = "";
    }

    Timer { id: disarm; interval: win.armedMs; onTriggered: win.armed = "" }

    screen: Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0]
    visible: false
    color: "transparent"
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "quickshell-power"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: shown ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    Component.onCompleted: Menus.register(name)

    onShownChanged: {
        armed = "";
        if (shown) {
            index = 0;
            mouseStart = null;
            outAnim.stop();
            visible = true;
            inAnim.start();
            keys.forceActiveFocus();
        } else {
            inAnim.stop();
            outAnim.start();
        }
    }
    NumberAnimation { id: inAnim; target: win; property: "progress"; to: 1; duration: 520; easing.type: Easing.Linear }
    NumberAnimation {
        id: outAnim
        target: win; property: "progress"; to: 0
        duration: Theme.normal - 60
        onFinished: win.visible = false
    }

    Rectangle {
        anchors.fill: parent
        color: Qt.alpha(Colors.bg, 0.68)
        opacity: Math.min(1, win.progress * 2)
        MouseArea { anchors.fill: parent; onClicked: Menus.close() }
    }

    Item {
        id: keys
        anchors.fill: parent
        focus: true
        Keys.onPressed: event => {
            event.accepted = true;
            switch (event.key) {
            case Qt.Key_Escape: Menus.close(); return;
            case Qt.Key_Left: case Qt.Key_Backtab: win.move(-1); return;
            case Qt.Key_Right: case Qt.Key_Tab: win.move(1); return;
            }
            // En nedhållen tangent får inte både välja och bekräfta.
            if (event.isAutoRepeat)
                return;
            if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space)
                win.press(win.index);
            else
                win.press(win.actions.findIndex(a => a.key === event.text.toLowerCase()));
        }

        Row {
            id: cards
            anchors.centerIn: parent
            spacing: Theme.lg

            Repeater {
                model: win.actions.length

                Item {
                    id: card
                    required property int index
                    readonly property var action: win.actions[index]
                    readonly property bool selected: win.index === index
                    readonly property bool armed: win.armed === action.key
                    readonly property color tint: action.guarded ? Colors.red : Colors.accent
                    // Korten kommer in ett efter ett.
                    readonly property real t: Math.max(0, Math.min(1, win.progress * 2 - index * 0.2))
                    readonly property real eased: 1 - Math.pow(1 - t, 3)

                    width: 160
                    height: 184
                    opacity: eased
                    transform: Translate { y: 36 * (1 - card.eased) }
                    scale: area.pressed ? 0.95 : (selected ? 1.05 : 1)
                    Behavior on scale { NumberAnimation { duration: Theme.normal; easing.type: Easing.OutBack; easing.overshoot: 2 } }

                    RectangularShadow {
                        anchors.fill: parent
                        radius: Theme.radiusPanel
                        offset: Qt.vector2d(0, 8)
                        blur: 26
                        color: Qt.rgba(0, 0, 0, 0.38)
                    }
                    Rectangle {
                        anchors.fill: parent
                        radius: Theme.radiusPanel
                        color: card.armed ? Colors.red : Colors.bg
                        border.width: card.selected ? 2 : 1
                        border.color: card.selected ? card.tint : Qt.alpha(Colors.border, 0.9)
                        Behavior on color { ColorAnimation { duration: Theme.normal } }
                        Behavior on border.color { ColorAnimation { duration: Theme.fast } }

                        Rectangle {
                            anchors.fill: parent
                            anchors.margins: parent.border.width
                            radius: parent.radius - parent.border.width
                            visible: !card.armed
                            gradient: Gradient {
                                GradientStop { position: 0.0; color: Qt.alpha(card.selected ? card.tint : Colors.fg, card.selected ? 0.26 : 0.06) }
                                GradientStop { position: 0.9; color: "transparent" }
                            }
                        }
                    }

                    Column {
                        anchors.centerIn: parent
                        width: parent.width
                        spacing: Theme.md

                        Icon {
                            width: parent.width
                            glyph: card.action.glyph
                            size: 46
                            color: card.armed ? Colors.fg : (card.action.guarded ? Colors.red : Colors.leaf)
                        }
                        Text {
                            width: parent.width
                            horizontalAlignment: Text.AlignHCenter
                            text: card.armed ? "Säker?" : card.action.title
                            color: Colors.fg
                            font.family: Theme.font
                            font.pixelSize: Theme.textTitle
                            font.weight: Font.Bold
                        }
                        Rectangle {
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: 24; height: 22; radius: 7
                            color: Qt.alpha(Colors.fg, 0.10)
                            Text {
                                anchors.centerIn: parent
                                text: card.action.key.toUpperCase()
                                color: card.armed ? Colors.fg : Colors.fgDim
                                font.family: Theme.font
                                font.pixelSize: Theme.textSmall
                            }
                        }
                    }

                    // Tiden som är kvar att bekräfta.
                    Rectangle {
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: 10
                        visible: card.armed
                        height: 3
                        radius: 2
                        color: Colors.fg
                        NumberAnimation on width {
                            running: card.armed && win.visible
                            from: card.width - 40
                            to: 0
                            duration: win.armedMs
                        }
                    }

                    MouseArea {
                        id: area
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onPositionChanged: mouse => {
                            if (win.mouseMoved(mapToItem(keys, mouse.x, mouse.y)) && win.index !== card.index) {
                                win.index = card.index;
                                win.armed = "";
                            }
                        }
                        onClicked: win.press(card.index)
                    }
                }
            }
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: cards.bottom
            anchors.topMargin: 36
            opacity: Math.max(0, win.progress * 2 - 1)
            text: win.armed !== "" ? "Tryck en gång till för att bekräfta" : "Pilar och Enter, eller bokstaven. Esc stänger."
            color: Colors.fg
            font.family: Theme.font
            font.pixelSize: Theme.textNormal
        }
    }
}
