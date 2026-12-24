import QtQuick
import Quickshell

// En framstegsstapel (batteri, CPU, minne, disk):
//   ProgressBar { value: 0.62; barColor: Colors.green; shimmer: laddar }
// `value` är 0-1 och fyllningen glider mjukt till nytt värde. `shimmer`
// låter ett ljusstråk svepa över fyllningen (t.ex. medan batteriet laddar).
// `warnBelow` / `warnAbove` gör stapeln röd under/över en gräns.
Item {
    id: bar

    property real value: 0
    property color barColor: Colors.accent
    property bool shimmer: false
    property real warnBelow: -1
    property real warnAbove: 2
    property int thickness: 8

    // Ljussvepet får bara gå när panelens fönster syns. En oändlig animation
    // i en stängd panel håller annars Qt:s animationsklocka igång hela tiden
    // (uppmätt ca 0,5 % CPU i vila, 2026-12-19).
    readonly property bool windowShown: QsWindow.window ? QsWindow.window.visible : false
    readonly property bool warn: value < warnBelow || value > warnAbove
    readonly property color effectiveColor: warn ? Colors.red : barColor

    width: parent ? parent.width : 200
    implicitHeight: thickness

    Rectangle {
        id: track
        anchors.fill: parent
        radius: height / 2
        color: Qt.alpha(Colors.fg, 0.08)
        clip: true

        Rectangle {
            id: fill
            height: parent.height
            radius: parent.radius
            width: Math.max(bar.value > 0 ? height : 0, parent.width * Math.max(0, Math.min(1, bar.value)))
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.0; color: Qt.darker(bar.effectiveColor, 1.3) }
                GradientStop { position: 1.0; color: bar.effectiveColor }
            }
            Behavior on width { NumberAnimation { duration: Theme.slow; easing.type: Theme.easeMove } }
            clip: true

            Rectangle {
                id: streak
                visible: bar.shimmer
                width: 40
                height: parent.height
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0.0; color: "transparent" }
                    GradientStop { position: 0.5; color: Qt.alpha(Colors.fg, 0.45) }
                    GradientStop { position: 1.0; color: "transparent" }
                }
                // Paus mellan svepen: varje bildruta med rörelse ritar om panelen.
                SequentialAnimation on x {
                    running: bar.shimmer && bar.visible && bar.windowShown
                    loops: Animation.Infinite
                    NumberAnimation {
                        from: -streak.width
                        to: fill.width
                        duration: 1400
                        easing.type: Easing.InOutQuad
                    }
                    PauseAnimation { duration: 3600 }
                }
            }
        }
    }
}
