pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Services.Mpris
import Quickshell.Widgets
import "../components"

// Mediepanelen, öppnas från låten i waybar:
//   qs ipc call menus toggle media
// Allt kommer händelsestyrt från MPRIS. Bara tiden i låten läses varje
// sekund, och bara medan panelen syns och något spelas.
// Se vault/01-appar/quickshell.md.
MenuPanel {
    id: menu
    name: "media"
    side: "left"
    leftOffset: 88

    // playerctld är bara en spegling av de andra spelarna.
    readonly property var players: Mpris.players.values.filter(p => !p.dbusName.endsWith(".playerctld"))
    // Den man valt i listan, annars den som spelar, annars den första.
    property MprisPlayer picked: null
    readonly property MprisPlayer player: players.includes(picked) ? picked
        : (players.find(p => p.isPlaying) ?? players[0] ?? null)

    readonly property bool seekable: player !== null && player.positionSupported && player.lengthSupported && player.length > 0
    // Medan man drar i reglaget (och strax efter) visas målet, inte läget.
    property real pendingSeek: -1
    readonly property real position: !seekable ? 0 : (pendingSeek >= 0 ? pendingSeek * player.length : Math.min(player.position, player.length))

    onVisibleChanged: if (!visible) picked = null
    onPlayerChanged: pendingSeek = -1

    function time(seconds: real): string {
        const s = Math.max(0, Math.floor(seconds));
        const h = Math.floor(s / 3600);
        const mm = Math.floor(s / 60) % 60;
        return (h > 0 ? h + ":" + String(mm).padStart(2, "0") : mm) + ":" + String(s % 60).padStart(2, "0");
    }
    function playerGlyph(p: MprisPlayer): string {
        const n = p ? (p.identity + " " + p.desktopEntry).toLowerCase() : "";
        return n.includes("spotify") ? "󰓇" : (n.includes("firefox") ? "󰈹" : "󰎈");
    }

    Timer {
        interval: 1000
        repeat: true
        running: menu.visible && menu.seekable && menu.player.isPlaying
        onTriggered: menu.player.positionChanged()
    }
    // Hoppar när handen stannat till, inte för varje pixel man drar.
    Timer {
        id: seekLater
        interval: 160
        onTriggered: {
            if (menu.seekable && menu.pendingSeek >= 0)
                menu.player.position = menu.pendingSeek * menu.player.length;
            seekDone.restart();
        }
    }
    Timer { id: seekDone; interval: 400; onTriggered: menu.pendingSeek = -1 }

    component Label: Text {
        color: Colors.fgDim
        font.family: Theme.font
        font.pixelSize: Theme.textSmall
        elide: Text.ElideRight
    }

    Header {
        glyph: menu.playerGlyph(menu.player)
        title: menu.player ? menu.player.identity : "Musik"
        subtitle: !menu.player ? "Inget spelas" : (menu.player.isPlaying ? "Spelar nu" : "Pausad")

        RoundButton {
            visible: menu.player !== null && menu.player.canRaise
            glyph: "󰏌"
            onClicked: {
                menu.player.raise();
                Menus.close();
            }
        }
    }

    // Omslaget suddigt i bakgrunden, skarpt till vänster.
    ClippingRectangle {
        visible: menu.player !== null
        width: parent.width
        height: 128
        radius: Theme.radiusCard
        color: Qt.alpha(Colors.surface, 0.50)

        Image {
            id: backdrop
            anchors.fill: parent
            source: cover.source
            sourceSize: Qt.size(64, 64)
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            visible: false
        }
        MultiEffect {
            anchors.fill: backdrop
            source: backdrop
            visible: backdrop.status === Image.Ready
            blurEnabled: true
            blur: 1
            blurMax: 48
            autoPaddingEnabled: false
            opacity: 0.35
        }

        ClippingRectangle {
            id: art
            x: Theme.md
            anchors.verticalCenter: parent.verticalCenter
            width: 104; height: 104
            radius: Theme.radiusTile
            color: Qt.alpha(Colors.leaf, 0.16)
            // Omslaget krymper lite när det är pausat.
            scale: menu.player && menu.player.isPlaying ? 1 : 0.93
            Behavior on scale { NumberAnimation { duration: Theme.slow; easing.type: Easing.OutBack } }

            Icon {
                anchors.centerIn: parent
                visible: cover.status !== Image.Ready
                glyph: "󰎈"
                size: 42
                color: Colors.leaf
            }
            Image {
                id: cover
                anchors.fill: parent
                source: menu.player ? menu.player.trackArtUrl : ""
                sourceSize: Qt.size(220, 220)
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                opacity: status === Image.Ready ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: Theme.normal } }
            }
        }

        Column {
            anchors.left: art.right
            anchors.leftMargin: Theme.md
            anchors.right: parent.right
            anchors.rightMargin: Theme.md
            anchors.verticalCenter: parent.verticalCenter
            spacing: Theme.xs

            Label {
                width: parent.width
                text: menu.player && menu.player.trackTitle ? menu.player.trackTitle : "Okänd titel"
                color: Colors.fg
                font.pixelSize: Theme.textTitle
                font.weight: Font.Bold
                wrapMode: Text.Wrap
                maximumLineCount: 2
            }
            Label {
                width: parent.width
                visible: text !== ""
                text: menu.player ? menu.player.trackArtist : ""
                color: Colors.fg
                font.pixelSize: Theme.textNormal
            }
            Label {
                width: parent.width
                visible: text !== ""
                text: menu.player ? menu.player.trackAlbum : ""
            }
        }
    }

    Column {
        visible: menu.seekable
        width: parent.width

        Slider {
            enabled: menu.player !== null && menu.player.canSeek
            showValue: false
            step: menu.seekable ? 5 / menu.player.length : 0.05
            value: menu.seekable ? menu.position / menu.player.length : 0
            onMoved: v => {
                seekDone.stop();
                menu.pendingSeek = v;
                seekLater.restart();
            }
        }
        Item {
            width: parent.width
            implicitHeight: now.implicitHeight
            Label { id: now; text: menu.time(menu.position); font.features: { "tnum": 1 } }
            Label {
                anchors.right: parent.right
                text: menu.seekable ? menu.time(menu.player.length) : ""
                font.features: { "tnum": 1 }
            }
        }
    }

    Row {
        visible: menu.player !== null
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: Theme.md

        RoundButton {
            anchors.verticalCenter: parent.verticalCenter
            visible: menu.player !== null && menu.player.shuffleSupported
            glyph: "󰒟"
            active: menu.player !== null && menu.player.shuffle
            onClicked: menu.player.shuffle = !menu.player.shuffle
        }
        RoundButton {
            anchors.verticalCenter: parent.verticalCenter
            size: 42
            glyph: "󰒮"
            enabled: menu.player !== null && menu.player.canGoPrevious
            onClicked: menu.player.previous()
        }
        RoundButton {
            size: 56
            filled: true
            glyph: menu.player && menu.player.isPlaying ? "󰏤" : "󰐊"
            enabled: menu.player !== null && menu.player.canTogglePlaying
            onClicked: menu.player.togglePlaying()
        }
        RoundButton {
            anchors.verticalCenter: parent.verticalCenter
            size: 42
            glyph: "󰒭"
            enabled: menu.player !== null && menu.player.canGoNext
            onClicked: menu.player.next()
        }
        RoundButton {
            anchors.verticalCenter: parent.verticalCenter
            visible: menu.player !== null && menu.player.loopSupported
            glyph: menu.player && menu.player.loopState === MprisLoopState.Track ? "󰑘" : "󰑖"
            active: menu.player !== null && menu.player.loopState !== MprisLoopState.None
            // Av -> hela listan -> en låt -> av
            onClicked: menu.player.loopState = menu.player.loopState === MprisLoopState.None ? MprisLoopState.Playlist
                : (menu.player.loopState === MprisLoopState.Playlist ? MprisLoopState.Track : MprisLoopState.None)
        }
    }

    // Bara när det finns fler än en att välja på.
    Column {
        visible: menu.players.length > 1
        width: parent.width
        spacing: 2

        Repeater {
            model: ScriptModel { values: menu.players }

            IconRow {
                required property MprisPlayer modelData
                glyph: menu.playerGlyph(modelData)
                text: modelData ? (modelData.trackTitle || modelData.identity) : ""
                active: modelData !== null && modelData === menu.player
                value: modelData && modelData.isPlaying ? "󰐊" : "󰏤"
                interactive: !active
                onClicked: menu.picked = modelData
            }
        }
    }
}
