import QtQuick
import Quickshell
import Quickshell.Services.UPower
import "../components"

// Batterimenyn (fas 1), ersätter eww:s battery-menu:
//   qs ipc call menus toggle battery
// All data kommer händelsestyrt från UPower och power-profiles-daemon,
// inga poll-skript. Se vault/01-appar/quickshell.md.
MenuPanel {
    id: menu
    name: "battery"
    rightOffset: 96

    // Det riktiga batteriet. UPower.displayDevice är en sammanslagning som
    // saknar batterihälsa, så den används bara om inget batteri hittas.
    readonly property UPowerDevice bat: UPower.devices.values.find(d => d.isLaptopBattery) ?? UPower.displayDevice
    readonly property bool present: bat.ready && bat.isPresent
    readonly property bool charging: bat.state === UPowerDeviceState.Charging
    readonly property bool discharging: bat.state === UPowerDeviceState.Discharging
    readonly property bool full: bat.state === UPowerDeviceState.FullyCharged
    readonly property bool low: present && !charging && bat.percentage < lowLimit
    readonly property real lowLimit: 0.15
    readonly property real watts: Math.abs(bat.changeRate)
    readonly property color levelColor: low ? Colors.red : (charging || full ? Colors.green : Colors.accent)

    readonly property string stateText: {
        if (!present) return "Inget batteri hittat";
        switch (bat.state) {
        case UPowerDeviceState.Charging: return "Laddar";
        case UPowerDeviceState.Discharging: return "Laddar ur";
        case UPowerDeviceState.FullyCharged: return "Fulladdat";
        case UPowerDeviceState.PendingCharge: return "Väntar på laddning";
        case UPowerDeviceState.PendingDischarge: return "Väntar";
        case UPowerDeviceState.Empty: return "Tomt";
        default: return "Okänt läge";
        }
    }
    // UPower ger 0 tills den har hunnit räkna ut en tid (t.ex. precis när
    // laddaren kopplats i eller ur).
    readonly property string timeText: {
        if (charging)
            return bat.timeToFull > 0 ? duration(bat.timeToFull) + " till full" : "Beräknar tid …";
        if (discharging)
            return bat.timeToEmpty > 0 ? duration(bat.timeToEmpty) + " kvar" : "Beräknar tid …";
        return UPower.onBattery ? "På batteri" : "Laddaren är i";
    }

    // Gissad förbrukning per profil jämfört med Balans, samma tal som i eww.
    function drain(profile: int): real {
        return profile === PowerProfile.PowerSaver ? 0.8 : (profile === PowerProfile.Performance ? 1.3 : 1.0);
    }
    function estimate(profile: int): string {
        if (!discharging || watts <= 0)
            return "";
        const w = watts / drain(PowerProfiles.profile) * drain(profile);
        return "≈" + duration(bat.energy / w * 3600);
    }
    function duration(seconds: real): string {
        const min = Math.round(seconds / 60);
        return min < 60 ? min + " min" : Math.floor(min / 60) + " h " + (min % 60) + " min";
    }
    function dec(v: real): string {
        return v.toFixed(1).replace(".", ",");
    }
    function batteryGlyph(): string {
        if (!present) return "󰂑";
        if (charging) return "󰂄";
        const steps = ["󰂎", "󰁺", "󰁻", "󰁼", "󰁽", "󰁾", "󰁿", "󰂀", "󰂁", "󰂂", "󰁹"];
        return steps[Math.max(0, Math.min(10, Math.round(bat.percentage * 10)))];
    }

    component Label: Text {
        color: Colors.fgDim
        font.family: Theme.font
        font.pixelSize: Theme.textSmall
    }

    // Ett litet värdekort: ikon, stort värde och en förklaring under.
    component Stat: Card {
        id: stat
        property string glyph: ""
        property string value: ""
        property string label: ""

        Row {
            spacing: Theme.md
            Icon {
                anchors.verticalCenter: parent.verticalCenter
                glyph: stat.glyph
                size: 20
                color: Colors.accent
            }
            Column {
                spacing: 1
                Label {
                    text: stat.value
                    color: Colors.fg
                    font.pixelSize: Theme.textTitle
                    font.weight: Font.Bold
                }
                Label { text: stat.label }
            }
        }
    }

    Header {
        glyph: menu.batteryGlyph()
        title: "Batteri"
        subtitle: menu.stateText

        Text {
            visible: menu.present
            text: Math.round(menu.bat.percentage * 100) + " %"
            color: menu.levelColor
            font.family: Theme.font
            font.pixelSize: Theme.textBig
            font.weight: Font.Bold
            Behavior on color { ColorAnimation { duration: Theme.normal } }
        }
    }

    Card {
        visible: menu.present

        ProgressBar {
            thickness: 12
            value: menu.bat.percentage
            barColor: menu.levelColor
            shimmer: menu.charging
        }
        Item {
            width: parent.width
            implicitHeight: timeLabel.implicitHeight
            Label {
                id: timeLabel
                text: menu.timeText
                color: Colors.fg
                font.pixelSize: Theme.textNormal
            }
            Label {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                visible: menu.bat.energyCapacity > 0
                text: menu.dec(menu.bat.energy) + " av " + menu.dec(menu.bat.energyCapacity) + " Wh"
            }
        }
    }

    Row {
        visible: menu.present
        width: parent.width
        spacing: Theme.sm

        Stat {
            width: health.visible ? (parent.width - parent.spacing) / 2 : parent.width
            glyph: "󱐋"
            value: menu.dec(menu.watts) + " W"
            label: menu.charging ? "Laddeffekt" : "Förbrukning"
        }
        Stat {
            id: health
            visible: menu.bat.healthSupported
            width: (parent.width - parent.spacing) / 2
            glyph: "󰗶"
            value: Math.round(menu.bat.healthPercentage) + " %"
            label: "Batterihälsa"
        }
    }

    Segments {
        current: PowerProfiles.profile
        options: {
            const all = [
                { key: PowerProfile.PowerSaver, glyph: "󰌪", title: "Spara" },
                { key: PowerProfile.Balanced, glyph: "󰗑", title: "Balans" }
            ];
            if (PowerProfiles.hasPerformanceProfile)
                all.push({ key: PowerProfile.Performance, glyph: "󰓅", title: "Prestanda" });
            return all.map(o => Object.assign(o, { subtitle: menu.estimate(o.key) }));
        }
        onSelected: key => PowerProfiles.profile = key
    }

    IconRow {
        glyph: "󰒓"
        text: "Energiinställningar"
        value: "󰅂"
        interactive: true
        // Genom systemd-run, så att fönstret inte ligger i quickshell.service
        // och dör när tjänsten startas om. GNOME-läget krävs för att
        // gnome-control-center ska starta utanför GNOME.
        onClicked: {
            Menus.close();
            Quickshell.execDetached(["systemd-run", "--user", "--collect", "--quiet",
                "--setenv=XDG_CURRENT_DESKTOP=GNOME", "gnome-control-center", "power"]);
        }
    }
}
