import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland

// Panelramen som alla paneler bygger på. En panel är:
//
//   MenuPanel {
//       name: "battery"          // qs ipc call menus toggle battery
//       rightOffset: 96          // avstånd från skärmens högerkant (under ikonen)
//       // eller side: "left" + leftOffset, eller side: "center"
//       Header { ... }
//       Card { ... }
//   }
//
// Innehållet läggs i en kolumn (bredd: parent.width). Ramen sköter
// in- och utanimationen (glid, skala och toning, med lite fjädring in),
// den mjuka skuggan, kanten, guldglansen upptill, Esc och
// "stäng när man klickar utanför" (HyprlandFocusGrab). Blur bakom kommer
// från layer-regeln för namnrymden "quickshell-menu" i hypr/rules.lua.
PanelWindow {
    id: win

    required property string name
    property string side: "right"   // "right", "left" eller "center"
    property int rightOffset: 16
    property int leftOffset: 16
    property int contentWidth: Theme.panelWidth
    default property alias content: column.data

    readonly property bool shown: Menus.current === name
    // 0 = stängd, 1 = öppen. Går över 1 en kort stund när den öppnas (fjädring).
    property real progress: 0
    property double openedAt: 0
    property bool regrab: false

    // Fönstret är större än panelen för att få plats med skuggan. Marginalerna
    // mot skärmen får inte bli negativa, så det som inte ryms i marginalen
    // läggs som luft inne i fönstret.
    readonly property int marginTop: Math.max(0, Theme.barGap - Theme.shadowPad)
    readonly property int sideOffset: side === "left" ? leftOffset : rightOffset
    readonly property int marginSide: side === "center" ? 0 : Math.max(0, sideOffset - Theme.shadowPad)
    readonly property int padTop: Theme.barGap - marginTop
    readonly property int padSide: side === "center" ? Theme.shadowPad : sideOffset - marginSide

    visible: false
    color: "transparent"
    // Utan sidoankare centrerar Hyprland fönstret.
    anchors { top: true; right: win.side === "right"; left: win.side === "left" }
    margins { top: marginTop; right: marginSide; left: marginSide }
    exclusionMode: ExclusionMode.Ignore
    implicitWidth: Theme.shadowPad + contentWidth + padSide
    implicitHeight: padTop + frame.height + Theme.shadowPad

    WlrLayershell.namespace: "quickshell-menu"
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: shown ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

    // Klick i skuggkanten går igenom till det som ligger under.
    mask: Region { item: frame }

    Component.onCompleted: Menus.register(name)

    onShownChanged: {
        if (shown) {
            outAnim.stop();
            openedAt = Date.now();
            visible = true;
            inAnim.start();
        } else {
            inAnim.stop();
            outAnim.start();
        }
    }

    NumberAnimation {
        id: inAnim
        target: win; property: "progress"; to: 1
        duration: Theme.slow
        easing.type: Theme.easeIn
        easing.overshoot: Theme.overshoot
    }
    NumberAnimation {
        id: outAnim
        target: win; property: "progress"; to: 0
        duration: Theme.normal - 60
        easing.type: Theme.easeOut
        onFinished: win.visible = false
    }

    HyprlandFocusGrab {
        windows: [win]
        active: win.shown && win.visible && !win.regrab
        // Direkt efter öppningen kan greppet släppas av att den förra panelen
        // stängs. Då tas det om, i stället för att den nya panelen stängs.
        onCleared: {
            if (Date.now() - win.openedAt < 250) {
                win.regrab = true;
                Qt.callLater(() => win.regrab = false);
            } else {
                Menus.closedOutside(win.name);
            }
        }
    }

    Item {
        id: frame
        x: win.side === "left" ? win.padSide : Theme.shadowPad
        y: win.padTop
        width: win.contentWidth
        height: column.implicitHeight + 2 * Theme.lg

        focus: true
        Keys.onEscapePressed: Menus.close()

        opacity: Math.min(1, win.progress)
        scale: 0.94 + 0.06 * win.progress
        transformOrigin: win.side === "left" ? Item.TopLeft : (win.side === "center" ? Item.Top : Item.TopRight)
        transform: Translate { y: -14 * (1 - win.progress) }

        RectangularShadow {
            anchors.fill: parent
            radius: Theme.radiusPanel
            offset: Qt.vector2d(0, 8)
            blur: 26
            spread: -2
            color: Qt.rgba(0, 0, 0, 0.42)
        }

        Rectangle {
            id: bg
            anchors.fill: parent
            radius: Theme.radiusPanel
            color: Qt.alpha(Colors.bg, 0.80)
            border.width: 1
            border.color: Qt.alpha(Colors.border, 0.9)

            // Svag ljusning uppifrån, som ljus genom lövverk.
            Rectangle {
                anchors.fill: parent
                anchors.margins: 1
                radius: parent.radius - 1
                gradient: Gradient {
                    GradientStop { position: 0.0; color: Qt.alpha(Colors.fg, 0.06) }
                    GradientStop { position: 0.35; color: "transparent" }
                }
            }

            // Guldglans längs överkanten.
            Rectangle {
                anchors.top: parent.top
                anchors.topMargin: 1
                anchors.horizontalCenter: parent.horizontalCenter
                width: parent.width * 0.6
                height: 1
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0.0; color: "transparent" }
                    GradientStop { position: 0.5; color: Qt.alpha(Colors.accent2, 0.65) }
                    GradientStop { position: 1.0; color: "transparent" }
                }
            }
        }

        Column {
            id: column
            x: Theme.lg
            y: Theme.lg
            width: parent.width - 2 * Theme.lg
            spacing: Theme.md
        }
    }
}
