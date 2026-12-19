pragma Singleton
import QtQuick
import Quickshell

// Gemensamma mått för alla paneler: animationstider, radier, mellanrum och
// typsnitt. Färgerna ligger i Colors.qml (dynamiska, från wallust).
// Ändra här, inte i panelerna, så känns alla paneler likadana.
Singleton {
    // Animationstider (ms)
    readonly property int fast: 140       // hover, tryck
    readonly property int normal: 240     // lägesbyten, färger
    readonly property int slow: 420       // panel in, stapel fylls
    readonly property int themeFade: 700  // färgbyte vid nytt tema

    // Easing: in med lite fjädring, ut snabbt och rakt.
    readonly property int easeIn: Easing.OutBack
    readonly property real overshoot: 1.15
    readonly property int easeOut: Easing.InCubic
    readonly property int easeMove: Easing.OutCubic

    // Radier
    readonly property int radiusPanel: 22
    readonly property int radiusCard: 16
    readonly property int radiusTile: 14
    readonly property int radiusSmall: 8

    // Mellanrum
    readonly property int xs: 4
    readonly property int sm: 8
    readonly property int md: 12
    readonly property int lg: 16
    readonly property int xl: 20

    // Panelram
    readonly property int panelWidth: 340
    readonly property int shadowPad: 28   // genomskinlig kant runt panelen för skuggan
    readonly property int barGap: 44      // avstånd från skärmens överkant (under waybar)

    // Typsnitt (samma som eww)
    readonly property string font: "IBM Plex Mono"
    readonly property string iconFont: "JetBrainsMono Nerd Font"
    readonly property int textSmall: 11
    readonly property int textNormal: 13
    readonly property int textTitle: 15
    readonly property int textBig: 26
}
