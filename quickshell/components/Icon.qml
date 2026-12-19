import QtQuick

// En Nerd Font-ikon (glyf), t.ex. Icon { glyph: "󰂄" }. Färgen tonar mjukt
// när den byts.
Text {
    property string glyph: ""
    property int size: 18

    text: glyph
    color: Colors.fg
    font.family: Theme.iconFont
    font.pixelSize: size
    horizontalAlignment: Text.AlignHCenter
    verticalAlignment: Text.AlignVCenter
    Behavior on color { ColorAnimation { duration: Theme.normal } }
}
