pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Networking
import "../components"

// Wifi-menyn, ersätter eww:s wifi-menu och wifi-connect:
//   qs ipc call menus toggle wifi
// Nät, signal och anslutning kommer händelsestyrt från NetworkManager via
// Quickshell.Networking. Sökning efter nät (var 10:e sekund) och nmcli-monitorn
// för VPN går bara medan panelen är öppen.
//
// Lösenordet skickas över D-Bus till NetworkManager (connectWithPsk). Det
// hamnar aldrig i ett kommando, en logg eller en fil härifrån.
MenuPanel {
    id: menu
    name: "wifi"
    rightOffset: 256

    readonly property var dev: Networking.devices.values.find(d => d.type === DeviceType.Wifi) ?? null
    readonly property bool wifiOn: Networking.wifiEnabled && Networking.wifiHardwareEnabled

    // Näten i listan: det anslutna först, sedan sparade, sedan efter antal
    // staplar. Sorteringen går på staplar och namn, inte på procent, så att
    // raderna inte hoppar runt under musen. Tom när panelen är stängd.
    readonly property var nets: {
        if (!visible || !wifiOn || !dev)
            return [];
        return dev.networks.values
            .filter(n => n.name !== "" && (n.connected || n.signalStrength > 0 || n === target))
            .sort((a, b) => (b.connected - a.connected) || (isSaved(b) - isSaved(a))
                || (bars(b.signalStrength) - bars(a.signalStrength)) || a.name.localeCompare(b.name));
    }
    readonly property var current: nets.find(n => n.connected) ?? null
    readonly property var connecting: nets.find(n => isBusy(n)) ?? null

    // Nätet man har klickat på, och hur långt det har kommit:
    // "" | "ask" (lådan är öppen) | "connecting" | "done" | "error"
    property var target: null
    property string phase: ""
    property string message: ""
    property bool needsPassword: false  // visa fältet även för ett sparat nät
    property bool triedPassword: false
    property bool fresh: false          // nätet var inte sparat före försöket
    property bool started: false        // NetworkManager har börjat ansluta

    property var vpn: []                // namn på aktiva VPN-anslutningar

    function bars(s: real): int {
        return s >= 0.75 ? 4 : (s >= 0.5 ? 3 : (s >= 0.25 ? 2 : 1));
    }
    function signalGlyph(s: real): string {
        return ["󰤟", "󰤢", "󰤥", "󰤨"][bars(s) - 1];
    }
    // "psk" = lösenord, "open" = utan lösenord, "other" = t.ex. 802.1X och WEP,
    // som kräver mer än ett lösenord och görs i GNOME:s inställningar.
    function kind(net: var): string {
        switch (net.security) {
        case WifiSecurityType.Sae:
        case WifiSecurityType.Wpa2Psk:
        case WifiSecurityType.WpaPsk:
            return "psk";
        case WifiSecurityType.Open:
        case WifiSecurityType.Owe:
            return "open";
        default:
            return "other";
        }
    }
    // Ett nytt nät blir sparat redan när försöket börjar. Det räknas inte
    // förrän det är anslutet, annars byter raden plats mitt i försöket.
    function isSaved(net: var): bool {
        return net.known && !(net === target && fresh);
    }
    function isBusy(net: var): bool {
        return net.state === ConnectionState.Connecting || (net === target && phase === "connecting");
    }
    function statusOf(net: var): string {
        if (isBusy(net)) return "Ansluter …";
        if (net === target && phase === "error") return "Kunde inte ansluta";
        if (net.connected) return net === target && phase === "done" ? "Ansluten!" : "Ansluten";
        if (net.known) return "Sparat";
        return net.security === WifiSecurityType.Open ? "Öppet nät" : "";
    }

    function reset(): void {
        target = null;
        phase = "";
        message = "";
        needsPassword = false;
        triedPassword = false;
        fresh = false;
        started = false;
    }
    function pick(net: var): void {
        if (net.connected || isBusy(net))
            return;
        if (net === target && phase !== "") {
            reset();
            body.forceActiveFocus();
            return;
        }
        reset();
        target = net;
        if (net.known) {
            attempt("");
            return;
        }
        phase = "ask";
        if (net.security === WifiSecurityType.Open)
            message = "Nätet är öppet. Trafiken krypteras inte.";
        else if (kind(net) === "other")
            message = "Nätet kräver mer än ett lösenord. Anslut via nätverksinställningarna.";
    }
    function submit(password: string): void {
        if (!target)
            reset();
        else if (kind(target) === "other")
            openSettings();
        else
            attempt(password);
    }
    function attempt(password: string): void {
        message = "";
        started = false;
        triedPassword = password !== "";
        fresh = !target.known;
        phase = "connecting";
        if (triedPassword)
            target.connectWithPsk(password);
        else
            target.connect();
    }
    function succeed(): void {
        phase = "done";
        message = "";
        needsPassword = false;
        body.forceActiveFocus();
        if (!shown)
            reset();
    }
    function fail(text: string, askAgain: bool): void {
        // Ett nytt nät som inte gick att ansluta till ska inte ligga kvar
        // som sparat med fel lösenord. Redan sparade nät rörs inte.
        if (target && fresh && target.known)
            target.forget();
        if (!target || !shown) {
            reset();
            return;
        }
        message = text;
        needsPassword = askAgain && kind(target) === "psk";
        phase = "error";
    }
    function openSettings(): void {
        Menus.close();
        // Genom systemd-run, av samma skäl som i BatteryMenu.
        Quickshell.execDetached(["systemd-run", "--user", "--collect", "--quiet",
            "--setenv=XDG_CURRENT_DESKTOP=GNOME", "gnome-control-center", "wifi"]);
    }

    // Sök efter nät bara medan panelen är öppen.
    function updateScanner(): void {
        if (dev)
            dev.scannerEnabled = shown;
    }
    onDevChanged: updateScanner()
    onWifiOnChanged: if (!wifiOn) reset()
    onShownChanged: {
        updateScanner();
        if (shown) {
            body.forceActiveFocus();
            refreshVpn();
        } else if (phase !== "connecting") {
            // Ett pågående försök får fortsätta även om panelen stängs.
            reset();
        }
    }

    Connections {
        target: menu.target
        ignoreUnknownSignals: true

        function onConnectedChanged(): void {
            if (menu.phase === "connecting" && menu.target.connected)
                menu.succeed();
        }
        function onStateChanged(): void {
            if (menu.phase === "connecting" && menu.target.state === ConnectionState.Connecting)
                menu.started = true;
        }
        function onConnectionFailed(reason: int): void {
            if (menu.phase !== "connecting")
                return;
            if (reason === ConnectionFailReason.WifiNetworkLost)
                menu.fail("Nätet hittades inte. Är det för långt bort?", false);
            else if (reason === ConnectionFailReason.NoSecrets)
                menu.fail(menu.triedPassword ? "Fel lösenord. Försök igen."
                    : "Det sparade lösenordet fungerar inte. Skriv det igen.", true);
            else if (reason === ConnectionFailReason.Unknown)
                menu.fail("Anslutningen misslyckades.", false);
            else
                menu.fail("Nätet nekade anslutningen. Stämmer lösenordet?", true);
        }
    }

    // Vissa fel ger ingen signal (t.ex. ingen IP-adress, eller att
    // NetworkManager avvisar försöket direkt). Då syns de på att nätet slutar
    // ansluta, eller aldrig börjar.
    Timer {
        running: menu.visible && menu.phase === "connecting"
            && menu.target?.state !== ConnectionState.Connecting
        interval: menu.started ? 1500 : 10000
        onTriggered: menu.fail(menu.started ? "Anslutningen bröts innan den blev klar."
            : "Nätet svarade inte.", true)
    }
    Timer {
        running: menu.visible && menu.phase === "done"
        interval: 2500
        onTriggered: menu.reset()
    }

    // VPN: Quickshell.Networking känner bara till wifi och kabel, så det
    // läses med nmcli när panelen öppnas och när nmcli-monitorn säger till.
    function refreshVpn(): void {
        if (vpnRead.running)
            vpnRead.again = true;
        else
            vpnRead.running = true;
    }
    Process {
        id: vpnRead
        property bool again: false
        command: ["env", "LC_ALL=C.UTF-8", "nmcli", "-t", "-f", "TYPE,NAME", "connection", "show", "--active"]
        stdout: StdioCollector {
            onStreamFinished: menu.vpn = text.split("\n")
                .map(l => /^(vpn|wireguard|tun):(.*)$/.exec(l))
                .filter(m => m)
                .map(m => m[2].replace(/\\(.)/g, "$1"))
        }
        onExited: {
            if (again) {
                again = false;
                Qt.callLater(menu.refreshVpn);
            }
        }
    }
    Process {
        running: menu.shown
        command: ["nmcli", "monitor"]
        stdout: SplitParser { onRead: vpnDelay.restart() }
    }
    Timer {
        id: vpnDelay
        interval: 200
        onTriggered: if (menu.shown) menu.refreshVpn()
    }

    // En strömbrytare till rubriken.
    component Switch: Rectangle {
        id: sw
        property bool checked: false
        signal toggled()

        width: 46
        height: 26
        radius: 13
        color: checked ? Colors.accent : Qt.alpha(Colors.fg, swMouse.containsMouse ? 0.18 : 0.12)
        opacity: enabled ? 1 : 0.5
        Behavior on color { ColorAnimation { duration: Theme.normal } }

        Rectangle {
            width: swMouse.pressed ? 24 : 20
            height: 20
            radius: 10
            y: 3
            x: sw.checked ? sw.width - width - 3 : 3
            color: sw.checked ? Colors.bg : Colors.fg
            Behavior on x { NumberAnimation { duration: Theme.normal; easing.type: Easing.OutBack } }
            Behavior on width { NumberAnimation { duration: Theme.fast } }
            Behavior on color { ColorAnimation { duration: Theme.normal } }
        }
        MouseArea {
            id: swMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: sw.toggled()
        }
    }

    Column {
        id: body
        width: parent.width
        spacing: Theme.md
        focus: true
        Keys.onEscapePressed: Menus.close()

        Header {
            glyph: !menu.wifiOn ? "󰤭" : (menu.current ? menu.signalGlyph(menu.current.signalStrength) : "󰤯")
            title: "Wi-Fi"
            subtitle: {
                if (!Networking.wifiHardwareEnabled) return "Avstängt med knapp eller flygplansläge";
                if (!Networking.wifiEnabled) return "Av";
                if (!menu.dev) return "Inget wifi-kort hittat";
                if (menu.connecting) return "Ansluter …";
                if (!menu.current) return "Inte ansluten";
                switch (Networking.connectivity) {
                case NetworkConnectivity.Portal: return "Kräver inloggning i webbläsaren";
                case NetworkConnectivity.Limited:
                case NetworkConnectivity.None: return "Ansluten, men inget internet";
                default: return "Ansluten";
                }
            }

            Switch {
                enabled: Networking.wifiHardwareEnabled
                checked: menu.wifiOn
                onToggled: {
                    menu.reset();
                    Networking.wifiEnabled = !Networking.wifiEnabled;
                }
            }
        }

        IconRow {
            readonly property bool on: menu.vpn.length > 0
            glyph: on ? "󰦝" : "󰦞"
            text: on ? menu.vpn.join(", ") : "VPN"
            value: on ? "VPN på" : "Av"
            active: on
        }

        Rectangle {
            width: parent.width
            height: 1
            color: Qt.alpha(Colors.fg, 0.07)
        }

        Item {
            visible: menu.nets.length > 0
            width: parent.width
            height: scroller.height

            Flickable {
                id: scroller
                width: parent.width
                height: Math.min(contentHeight, 322)
                contentHeight: list.height
                clip: true
                interactive: contentHeight > height
                boundsBehavior: Flickable.StopAtBounds

                // Håll den utfällda raden i bild medan lådan växer.
                function keepVisible(item: Item): void {
                    const bottom = item.y + item.height;
                    if (bottom > contentY + height)
                        contentY = bottom - height;
                    else if (item.y < contentY)
                        contentY = item.y;
                }

                Column {
                    id: list
                    width: parent.width
                    spacing: 2
                    move: Transition {
                        NumberAnimation { properties: "y"; duration: Theme.normal; easing.type: Theme.easeMove }
                    }
                    add: Transition {
                        NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Theme.normal }
                    }

                    Repeater {
                        // Skillnaderna räknas ut, så att raderna (och ett halvskrivet
                        // lösenord) lever kvar när listan uppdateras.
                        model: ScriptModel { values: menu.nets }

                        WifiRow {
                            id: row
                            required property var modelData
                            readonly property bool mine: modelData === menu.target
                            readonly property string kind: menu.kind(modelData)

                            width: list.width
                            name: modelData.name
                            strength: modelData.signalStrength
                            glyph: menu.signalGlyph(strength)
                            status: menu.statusOf(modelData)
                            active: modelData.connected
                            busy: menu.isBusy(modelData)
                            failed: mine && menu.phase === "error"
                            locked: kind !== "open"

                            // Lådan är kvar under försöket om man skrev något i den.
                            open: mine && (menu.phase === "ask" || menu.phase === "error"
                                || (menu.phase === "connecting" && (menu.triedPassword || menu.fresh)))
                            askPassword: mine && kind === "psk" && (!modelData.known || menu.needsPassword || menu.triedPassword)
                            minLength: modelData.security === WifiSecurityType.Sae ? 1 : 8
                            message: mine ? menu.message : ""
                            buttonText: kind === "other" ? "Öppna inställningar"
                                : (failed ? "Försök igen" : "Anslut")

                            onClicked: menu.pick(modelData)
                            onSubmitted: password => menu.submit(password)
                            onCancelled: {
                                menu.reset();
                                body.forceActiveFocus();
                            }
                            onHeightChanged: if (open) scroller.keepVisible(row)
                        }
                    }
                }
            }

            // Tunn rullningslist i panelens marginal, syns bara när listan
            // inte får plats.
            Rectangle {
                visible: scroller.interactive
                x: parent.width + 6
                y: scroller.visibleArea.yPosition * scroller.height
                width: 3
                height: scroller.visibleArea.heightRatio * scroller.height
                radius: 2
                color: Qt.alpha(Colors.fg, scroller.moving ? 0.35 : 0.15)
                Behavior on color { ColorAnimation { duration: Theme.normal } }
            }
        }

        // Tomt läge: av, eller inga nät än.
        Column {
            visible: menu.nets.length === 0
            width: parent.width
            topPadding: Theme.lg
            bottomPadding: Theme.lg
            spacing: Theme.sm

            Icon {
                width: parent.width
                glyph: menu.wifiOn ? "󱛇" : "󰤭"
                size: 34
                color: Colors.fgDim
            }
            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: menu.wifiOn ? "Söker efter nät …" : "Slå på Wi-Fi för att se nät"
                color: Colors.fgDim
                font.family: Theme.font
                font.pixelSize: Theme.textNormal
            }
        }

        IconRow {
            glyph: "󰒓"
            text: "Nätverksinställningar"
            value: "󰅂"
            interactive: true
            onClicked: menu.openSettings()
        }
    }
}
