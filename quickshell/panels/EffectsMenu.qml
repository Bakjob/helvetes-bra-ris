pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io
import "../components"

// Effektgalleriet, ersätter eww:s effects-menu:
//   qs ipc call menus toggle effects
// Ett kort per skärmeffekt. Klick kör hypr/scripts/effects.sh, som skriver
// de valda effekterna till ~/.cache/hypr-effects. Filen bevakas, så korten
// visar alltid det sparade läget, även när en snabbtangent ändrar det.
// Ingen poll. Se vault/04-tema/skarmeffekter.md.
MenuPanel {
    id: menu
    name: "effects"

    readonly property string home: Quickshell.env("HOME")
    readonly property string script: home + "/.config/hypr/scripts/effects.sh"
    readonly property string stateFile: home + "/.cache/hypr-effects"
    // Renderas av hypr/scripts/render-effect-previews.py (360×240).
    readonly property string previews: "file://" + home + "/dotfiles/images/effect-previews/"

    // Mitt på skärmen, som i eww. Sektionerna ligger bredvid varandra om de
    // får plats, annars under varandra, och kortytan rullar om den är för hög.
    readonly property int screenWidth: screen?.width ?? 1440
    readonly property int screenHeight: screen?.height ?? 960
    readonly property bool wide: screenWidth >= 1240
    contentWidth: Math.min(wide ? 1320 : 680, screenWidth - 2 * Theme.shadowPad)
    rightOffset: Math.round((screenWidth - contentWidth) / 2)
    margins.top: Math.max(marginTop, Math.round((screenHeight - implicitHeight) / 2))

    readonly property var still: [
        { id: "grade", name: "Höstljus", desc: "Varma skuggor, mossgröna mellantoner, mjuk vinjett." },
        { id: "evening", name: "Kvällsläge", desc: "Mörkare och kallare toner för kvällen." },
        { id: "groundfog", name: "Markdimma", desc: "Dimma som ligger tät längs nederkanten." },
        { id: "grain", name: "Filmkorn", desc: "Fint, stilla korn som på analog film." },
        { id: "frost", name: "Frost", desc: "Iskristaller som växer in från hörnen." },
        { id: "rain", name: "Regn", desc: "Stilla droppar och dis på rutan.", keys: "Super+Shift+W" }
    ]
    readonly property var moving: [
        { id: "rain_anim", name: "Rinnande regn", desc: "Droppar som rinner ner och lämnar spår.", keys: "Super+Alt+W" },
        { id: "driftfog", name: "Drivande dimma", desc: "Dimma som långsamt driver förbi." },
        { id: "leaves", name: "Fallande löv", desc: "Höstlöv i guld och rost som singlar ner." },
        { id: "fireflies", name: "Eldflugor", desc: "Små guldljus som glöder och driver." },
        { id: "snow", name: "Snö", desc: "Stilla snöfall i tre djup." }
    ]

    // Sparade effekter (id). Tom lista om filen saknas eller är tom.
    property var active: []
    readonly property var activeStill: still.filter(e => active.includes(e.id))
    readonly property var activeMoving: moving.filter(e => active.includes(e.id))
    readonly property int activeCount: activeStill.length + activeMoving.length

    FileView {
        id: state
        path: menu.stateFile
        watchChanges: true
        printErrors: false
        // Skriptet tömmer filen innan den skrivs om. Vänta in skrivningen så
        // att korten inte blinkar till.
        onFileChanged: settle.restart()
        onLoaded: menu.active = text().split(/\s+/).filter(id => id !== "")
        onLoadFailed: menu.active = []
    }
    Timer {
        id: settle
        interval: 40
        onTriggered: state.reload()
    }

    // En körning i taget: två samtidiga skulle kunna skriva över varandras val.
    property var queue: []
    function run(args: var): void {
        queue = queue.concat([args]);
        runNext();
    }
    function runNext(): void {
        if (runner.running || queue.length === 0)
            return;
        runner.command = [script].concat(queue[0]);
        queue = queue.slice(1);
        runner.running = true;
    }
    Process {
        id: runner
        onRunningChanged: if (!running) menu.runNext()
    }

    component Label: Text {
        color: Colors.fgDim
        font.family: Theme.font
        font.pixelSize: Theme.textSmall
    }

    // Liten rundad etikett.
    component Pill: Rectangle {
        property alias text: pillText.text
        property color ink: Colors.green
        implicitWidth: pillText.implicitWidth + 2 * Theme.sm
        implicitHeight: 18
        radius: 9
        color: Qt.alpha(ink, 0.15)
        Label {
            id: pillText
            anchors.centerIn: parent
            color: parent.ink
            font.pixelSize: 10
            font.weight: Font.DemiBold
        }
    }

    component RoundButton: Rectangle {
        id: button
        property string glyph: ""
        property string label: ""
        signal clicked()
        implicitWidth: buttonRow.implicitWidth + 2 * Theme.md
        implicitHeight: 34
        radius: 17
        color: buttonMouse.containsMouse ? Qt.alpha(Colors.hover, 0.7) : Qt.alpha(Colors.surface, 0.55)
        border.width: 1
        border.color: Qt.alpha(Colors.fg, buttonMouse.containsMouse ? 0.10 : 0.05)
        scale: buttonMouse.pressed ? 0.95 : 1
        Behavior on color { ColorAnimation { duration: Theme.fast } }
        Behavior on scale { NumberAnimation { duration: Theme.fast; easing.type: Theme.easeMove } }

        Row {
            id: buttonRow
            anchors.centerIn: parent
            spacing: Theme.sm
            Icon {
                anchors.verticalCenter: parent.verticalCenter
                glyph: button.glyph
                size: 14
                color: buttonMouse.containsMouse ? Colors.accent : Colors.fgDim
            }
            Label {
                anchors.verticalCenter: parent.verticalCenter
                visible: text !== ""
                text: button.label
                color: Colors.fg
            }
        }
        MouseArea {
            id: buttonMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: button.clicked()
        }
    }

    component EffectCard: Card {
        id: fx
        property string effect: ""
        property string title: ""
        property string desc: ""
        property string keys: ""
        property string badge: ""
        property color badgeColor: Colors.green
        property bool checked: false
        property int order: 0   // korten längre bort glider lite längre in

        interactive: true
        padding: Theme.sm
        color: checked ? Qt.alpha(Colors.accent, hovered ? 0.24 : 0.16)
            : (hovered ? Qt.alpha(Colors.hover, 0.55) : Qt.alpha(Colors.surface, 0.50))
        border.color: checked ? Colors.accent
            : (hovered ? Qt.alpha(Colors.accent, 0.45) : Qt.alpha(Colors.fg, 0.05))
        transform: Translate { y: (1 - Math.min(1, menu.progress)) * (6 + 5 * fx.order) }

        Item {
            width: parent.width
            height: Math.round(width * 2 / 3)

            // Yta bakom bilden medan den laddas.
            Rectangle {
                anchors.fill: parent
                radius: 12
                color: Qt.alpha(Colors.bg, 0.5)
                visible: picture.opacity < 1
            }
            // Bilden finns bara i minnet medan galleriet syns. Hörnen är
            // redan rundade i filen.
            Image {
                id: picture
                anchors.fill: parent
                source: menu.visible ? menu.previews + fx.effect + ".png" : ""
                asynchronous: true
                cache: false
                smooth: true
                opacity: status === Image.Ready ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: Theme.normal } }
            }
            // Bocken studsar fram när effekten slås på.
            Rectangle {
                anchors { right: parent.right; top: parent.top; margins: 6 }
                width: 26; height: 26; radius: 13
                color: Colors.accent
                scale: fx.checked ? 1 : 0
                visible: scale > 0
                Behavior on scale { NumberAnimation { duration: Theme.normal; easing.type: Easing.OutBack; easing.overshoot: 2 } }
                Icon {
                    anchors.centerIn: parent
                    glyph: "󰄬"
                    size: 16
                    color: Colors.bg
                }
            }
            Rectangle {
                anchors { left: parent.left; bottom: parent.bottom; margins: 6 }
                visible: fx.keys !== ""
                width: keysText.implicitWidth + 12
                height: 18
                radius: 6
                color: Qt.alpha(Colors.bg, 0.78)
                Label {
                    id: keysText
                    anchors.centerIn: parent
                    text: fx.keys
                    color: Colors.fg
                    font.pixelSize: 10
                }
            }
        }

        Item {
            width: parent.width
            height: 18
            Label {
                anchors { left: parent.left; right: pill.left; rightMargin: Theme.xs; verticalCenter: parent.verticalCenter }
                text: fx.title
                elide: Text.ElideRight
                color: fx.checked ? Colors.accent : Colors.fg
                font.pixelSize: Theme.textNormal
                font.weight: Font.Bold
                Behavior on color { ColorAnimation { duration: Theme.normal } }
            }
            Pill {
                id: pill
                anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                visible: fx.badge !== ""
                width: visible ? implicitWidth : 0
                text: fx.badge
                ink: fx.badgeColor
            }
        }

        // Alltid två rader hög, så att alla kort blir lika höga.
        Label {
            width: parent.width
            height: Math.ceil(lineProbe.lineSpacing) * 2 + 2
            text: fx.desc
            color: fx.checked ? Qt.alpha(Colors.fg, 0.8) : Colors.fgDim
            Behavior on color { ColorAnimation { duration: Theme.normal } }
            wrapMode: Text.WordWrap
            maximumLineCount: 2
            elide: Text.ElideRight
        }
    }

    FontMetrics {
        id: lineProbe
        font.family: Theme.font
        font.pixelSize: Theme.textSmall
    }

    component Section: Column {
        id: section
        property string glyph: ""
        property string title: ""
        property string note: ""
        property color tint: Colors.green
        property var effects: []
        property bool animated: false
        property int firstOrder: 0
        default property alias extra: grid.data
        readonly property real cardWidth: Math.floor((width - 2 * grid.spacing) / 3)
        spacing: Theme.sm

        Row {
            spacing: Theme.sm
            leftPadding: Theme.xs
            Icon {
                anchors.verticalCenter: parent.verticalCenter
                glyph: section.glyph
                size: 15
                color: section.tint
            }
            Label {
                anchors.verticalCenter: parent.verticalCenter
                text: section.title
                color: Colors.fg
                font.pixelSize: Theme.textNormal
                font.weight: Font.DemiBold
            }
            Label {
                anchors.verticalCenter: parent.verticalCenter
                text: section.note
            }
        }
        Grid {
            id: grid
            columns: 3
            spacing: Theme.sm
            Repeater {
                model: section.effects
                EffectCard {
                    required property var modelData
                    required property int index
                    width: section.cardWidth
                    order: section.firstOrder + index % 3 + Math.floor(index / 3)
                    effect: modelData.id
                    title: modelData.name
                    desc: modelData.desc
                    keys: modelData.keys ?? ""
                    badge: section.animated ? "~2 W" : "Gratis"
                    badgeColor: section.animated ? Colors.red : Colors.green
                    checked: menu.active.includes(modelData.id)
                    onClicked: menu.run(["toggle", modelData.id])
                }
            }
        }
    }

    Header {
        glyph: "󰸌"
        title: "Effekter"
        subtitle: "Klicka för att slå på eller av. Effekterna kan kombineras."

        RoundButton {
            visible: Menus.names.includes("settings")
            glyph: "󰁍"
            label: "Inställningar"
            onClicked: Menus.open("settings")
        }
        RoundButton {
            glyph: "󰅖"
            onClicked: Menus.close()
        }
    }

    Flickable {
        id: body
        // Det som är kvar av skärmen under waybar när rubrik, statusrad,
        // mellanrum och luft nedtill är borträknade.
        readonly property int room: menu.screenHeight - 2 * Theme.barGap - 2 * Theme.lg - 44 - 34 - 2 * Theme.md
        width: parent.width
        height: Math.min(sections.implicitHeight, room)
        contentHeight: sections.implicitHeight
        interactive: contentHeight > height
        boundsBehavior: Flickable.StopAtBounds
        clip: interactive

        Grid {
            id: sections
            width: parent.width
            columns: menu.wide ? 2 : 1
            columnSpacing: Theme.xl
            rowSpacing: Theme.lg
            readonly property real sectionWidth: menu.wide ? (width - columnSpacing) / 2 : width

            Section {
                width: sections.sectionWidth
                glyph: "󰌪"
                title: "Stillastående"
                note: "kostar ingen extra ström"
                effects: menu.still
            }
            Section {
                id: movingSection
                width: sections.sectionWidth
                glyph: "󱐋"
                tint: Colors.red
                title: "Rörliga"
                note: "ritar om skärmen hela tiden"
                animated: true
                effects: menu.moving
                firstOrder: menu.wide ? 3 : 2

                EffectCard {
                    width: movingSection.cardWidth
                    order: (menu.wide ? 3 : 2) + 3
                    effect: "none"
                    title: "Inga effekter"
                    desc: "Stäng av alla. Skärmen som vanligt."
                    checked: menu.activeCount === 0
                    onClicked: if (menu.activeCount > 0) menu.run(["off"])
                }
            }
        }
    }

    // Vad som är på, och vad det kostar.
    Rectangle {
        id: statusBar
        readonly property bool costly: menu.activeMoving.length > 0
        readonly property color ink: costly ? Colors.red : Colors.green
        width: parent.width
        height: 34
        radius: Theme.radiusSmall + 2
        color: Qt.alpha(ink, 0.10)
        Behavior on color { ColorAnimation { duration: Theme.normal } }

        Icon {
            id: statusIcon
            x: Theme.md
            anchors.verticalCenter: parent.verticalCenter
            glyph: statusBar.costly ? "󱐋" : "󰌪"
            size: 15
            color: statusBar.ink
        }
        Label {
            anchors { left: statusIcon.right; leftMargin: Theme.sm; right: parent.right; rightMargin: Theme.md; verticalCenter: parent.verticalCenter }
            elide: Text.ElideRight
            color: Colors.fg
            text: {
                if (menu.activeCount === 0)
                    return "Inga effekter på.";
                const names = list => list.map(e => e.name).join(", ");
                if (!statusBar.costly)
                    return "På: " + names(menu.activeStill) + ". Ingen extra energiförbrukning.";
                return "Drar ström: " + names(menu.activeMoving) + ". Hela skärmen ritas om 60 ggr/s, ca 2 W extra."
                    + (menu.activeStill.length > 0 ? " Också på: " + names(menu.activeStill) + "." : "");
            }
        }
    }
}
