import QtQuick
import "../components"

// Demo av alla designkomponenter (fas 0). Bevisar att grunden fungerar:
//   qs ipc call menus toggle demo
// Tas bort i fas 5, när riktiga paneler finns. Värdena är påhittade och
// lever bara här.
MenuPanel {
    id: demo
    name: "demo"
    rightOffset: 16

    property bool wifi: true
    property bool dnd: false
    property real volume: 0.45
    property real brightness: 0.7
    property real battery: 0.62
    property bool charging: true

    Header {
        glyph: "󰏘"
        title: "Svensk skog"
        subtitle: "Quickshell, fas 0"

        Text {
            text: Math.round(demo.battery * 100) + "%"
            color: Colors.accent
            font.family: Theme.font
            font.pixelSize: Theme.textBig
            font.weight: Font.Bold
        }
    }

    Row {
        width: parent.width
        spacing: Theme.sm

        Tile {
            width: (parent.width - parent.spacing) / 2
            glyph: demo.wifi ? "󰖩" : "󰖪"
            title: "Wifi"
            subtitle: demo.wifi ? "Ansluten" : "Av"
            checked: demo.wifi
            onToggled: demo.wifi = !demo.wifi
        }
        Tile {
            width: (parent.width - parent.spacing) / 2
            glyph: demo.dnd ? "󰂛" : "󰂚"
            title: "Stör ej"
            subtitle: demo.dnd ? "På" : "Av"
            checked: demo.dnd
            onToggled: demo.dnd = !demo.dnd
        }
    }

    Card {
        Slider {
            glyph: demo.volume === 0 ? "󰖁" : "󰕾"
            value: demo.volume
            onMoved: v => demo.volume = v
            onIconClicked: demo.volume = demo.volume > 0 ? 0 : 0.45
        }
        Slider {
            glyph: "󰃟"
            value: demo.brightness
            onMoved: v => demo.brightness = v
        }
    }

    Card {
        interactive: true
        onClicked: demo.charging = !demo.charging

        Text {
            text: demo.charging ? "Laddar (klicka för att växla)" : "Urladdning (klicka för att växla)"
            color: Colors.fgDim
            font.family: Theme.font
            font.pixelSize: Theme.textSmall
        }
        ProgressBar {
            value: demo.battery
            barColor: demo.charging ? Colors.green : Colors.accent
            shimmer: demo.charging
            warnBelow: 0.15
        }
        ProgressBar {
            value: demo.volume
            barColor: Colors.accent2
            thickness: 5
        }
    }

    Column {
        width: parent.width
        spacing: 2

        IconRow {
            glyph: "󰓃"; text: "Högtalare"; value: "󰄬"
            active: true; interactive: true
        }
        IconRow {
            glyph: "󰋋"; text: "Hörlurar"
            interactive: true
        }
        IconRow {
            glyph: "󰍛"; text: "Bara text, ingen hover"; value: "12 %"
        }
    }
}
