pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import "../components"

// Kalendern, öppnas från klockan i waybar:
//   qs ipc call menus toggle calendar
// Månadsvy med veckonummer (ISO, som i Sverige) och röda dagar. Helgdagarna
// räknas ut här, så inget hämtas från nätet. Scrolla eller använd pilarna för
// att byta månad. Se vault/01-appar/quickshell.md.
MenuPanel {
    id: menu
    name: "calendar"
    side: "center"

    readonly property var sv: Qt.locale("sv_SE")
    readonly property date today: day(clock.date.getFullYear(), clock.date.getMonth(), clock.date.getDate())
    property int year: today.getFullYear()
    property int month: today.getMonth()        // 0-11
    property date hovered: today
    property bool hovering: false
    readonly property date focusDay: hovering ? hovered : today
    readonly property bool atToday: year === today.getFullYear() && month === today.getMonth()

    // Måndagen i den första raden.
    readonly property date first: {
        const d = day(year, month, 1);
        return addDays(d, -((d.getDay() + 6) % 7));
    }
    readonly property var next: nextHoliday(today)

    onShownChanged: if (shown) goToday()

    // Mitt på dagen, så att sommartiden inte kan flytta ett datum.
    function day(y: int, m: int, d: int): date { return new Date(y, m, d, 12); }
    function addDays(d: date, n: int): date { return day(d.getFullYear(), d.getMonth(), d.getDate() + n); }
    function same(a: date, b: date): bool {
        return a.getDate() === b.getDate() && a.getMonth() === b.getMonth() && a.getFullYear() === b.getFullYear();
    }
    function daysBetween(a: date, b: date): int { return Math.round((b.getTime() - a.getTime()) / 86400000); }
    function goToday(): void {
        year = today.getFullYear();
        month = today.getMonth();
        hovering = false;
    }
    function step(n: int): void {
        const d = day(year, month + n, 1);
        slide.from = n > 0 ? 18 : -18;
        year = d.getFullYear();
        month = d.getMonth();
        hovering = false;
        slide.restart();
        fade.restart();
    }
    function capital(s: string): string { return s.charAt(0).toUpperCase() + s.slice(1); }

    // Veckan hör till det år där dess torsdag ligger.
    function week(d: date): int {
        const thursday = addDays(d, 3 - (d.getDay() + 6) % 7);
        const w1 = day(thursday.getFullYear(), 0, 4);
        return 1 + Math.round((daysBetween(w1, thursday) - 3 + (w1.getDay() + 6) % 7) / 7);
    }
    function easter(y: int): date {
        const a = y % 19, b = Math.floor(y / 100), c = y % 100;
        const h = (19 * a + b - Math.floor(b / 4) - Math.floor((b - Math.floor((b + 8) / 25) + 1) / 3) + 15) % 30;
        const l = (32 + 2 * (b % 4) + 2 * Math.floor(c / 4) - h - c % 4) % 7;
        const m = Math.floor((a + 11 * h + 22 * l) / 451);
        const n = h + l - 7 * m + 114;
        return day(y, Math.floor(n / 31) - 1, n % 31 + 1);
    }
    // Namnet på en röd dag, annars "".
    function holiday(d: date): string {
        const fixed = { "0-1": "Nyårsdagen", "0-6": "Trettondedag jul", "4-1": "Första maj",
            "5-6": "Sveriges nationaldag", "11-25": "Juldagen", "11-26": "Annandag jul" };
        const m = d.getMonth(), n = d.getDate();
        const name = fixed[m + "-" + n];
        if (name)
            return name;
        switch (daysBetween(easter(d.getFullYear()), d)) {
        case -2: return "Långfredagen";
        case 0: return "Påskdagen";
        case 1: return "Annandag påsk";
        case 39: return "Kristi himmelsfärdsdag";
        case 49: return "Pingstdagen";
        }
        if (d.getDay() === 6) {
            if (m === 5 && n >= 20 && n <= 26) return "Midsommardagen";
            if ((m === 9 && n === 31) || (m === 10 && n <= 6)) return "Alla helgons dag";
        }
        return "";
    }
    // Aftnar som inte är röda men som man vill se.
    function eve(d: date): string {
        const m = d.getMonth(), n = d.getDate();
        if (m === 11 && n === 24) return "Julafton";
        if (m === 11 && n === 31) return "Nyårsafton";
        if (m === 5 && d.getDay() === 5 && n >= 19 && n <= 25) return "Midsommarafton";
        return "";
    }
    function nextHoliday(from: date): var {
        for (let i = 1; i < 200; i++) {
            const d = addDays(from, i);
            if (holiday(d) !== "")
                return { name: holiday(d), date: d, days: i };
        }
        return null;
    }
    function relative(n: int): string {
        return n === 0 ? "I dag" : (n === 1 ? "I morgon" : (n === -1 ? "I går" : (n > 0 ? "Om " + n + " dagar" : "För " + -n + " dagar sedan")));
    }

    SystemClock {
        id: clock
        enabled: menu.visible
        precision: SystemClock.Minutes
    }

    component Label: Text {
        color: Colors.fgDim
        font.family: Theme.font
        font.pixelSize: Theme.textSmall
        horizontalAlignment: Text.AlignHCenter
    }

    Header {
        glyph: "󰃭"
        title: menu.capital(menu.today.toLocaleDateString(menu.sv, "dddd d MMMM"))
        subtitle: "Vecka " + menu.week(menu.today) + " · " + menu.today.getFullYear()

        RoundButton {
            visible: !menu.atToday
            glyph: "󰃶"
            onClicked: menu.goToday()
        }
    }

    Card {
        Item {
            width: parent.width
            height: 32

            RoundButton { glyph: "󰅁"; onClicked: menu.step(-1) }
            Label {
                anchors.centerIn: parent
                text: menu.capital(menu.day(menu.year, menu.month, 1).toLocaleDateString(menu.sv, "MMMM yyyy"))
                color: Colors.fg
                font.pixelSize: Theme.textTitle
                font.weight: Font.Bold
            }
            RoundButton { anchors.right: parent.right; glyph: "󰅂"; onClicked: menu.step(1) }
        }

        Item {
            id: view
            width: parent.width
            height: sheet.implicitHeight
            readonly property real weekWidth: 26
            readonly property real cell: (width - weekWidth) / 7

            Column {
                id: sheet
                width: parent.width
                transform: Translate { id: shift }
                NumberAnimation { id: slide; target: shift; property: "x"; to: 0; duration: Theme.normal; easing.type: Theme.easeMove }
                NumberAnimation { id: fade; target: sheet; property: "opacity"; from: 0.2; to: 1; duration: Theme.normal }

                Row {
                    Label { width: view.weekWidth; height: 24; text: "v."; opacity: 0.6; verticalAlignment: Text.AlignVCenter }
                    Repeater {
                        model: ["må", "ti", "on", "to", "fr", "lö", "sö"]
                        Label {
                            required property string modelData
                            required property int index
                            width: view.cell; height: 24
                            verticalAlignment: Text.AlignVCenter
                            text: modelData
                            color: index === 6 ? Colors.red : Colors.fgDim
                        }
                    }
                }
                Repeater {
                    model: 6
                    Row {
                        id: weekRow
                        required property int index
                        readonly property date monday: menu.addDays(menu.first, index * 7)

                        Label {
                            width: view.weekWidth; height: 34
                            verticalAlignment: Text.AlignVCenter
                            text: menu.week(weekRow.monday)
                            opacity: 0.6
                        }
                        Repeater {
                            model: 7
                            Item {
                                id: cell
                                required property int index
                                readonly property date date: menu.addDays(weekRow.monday, index)
                                readonly property bool inMonth: date.getMonth() === menu.month
                                readonly property bool isToday: menu.same(date, menu.today)
                                readonly property bool red: index === 6 || menu.holiday(date) !== ""
                                width: view.cell; height: 34

                                Rectangle {
                                    anchors.centerIn: parent
                                    width: 32; height: 32; radius: 11
                                    color: cell.isToday ? Colors.accent : Qt.alpha(Colors.fg, area.containsMouse ? 0.10 : 0)
                                    Behavior on color { ColorAnimation { duration: Theme.fast } }

                                    Label {
                                        anchors.centerIn: parent
                                        text: cell.date.getDate()
                                        font.pixelSize: Theme.textNormal
                                        font.weight: cell.isToday ? Font.Bold : Font.Normal
                                        color: cell.isToday ? Colors.bg : (cell.red ? Colors.red : Colors.fg)
                                        opacity: cell.inMonth ? 1 : 0.32
                                    }
                                    // Prick för en helgdag eller afton.
                                    Rectangle {
                                        visible: menu.holiday(cell.date) !== "" || menu.eve(cell.date) !== ""
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        anchors.bottom: parent.bottom
                                        anchors.bottomMargin: 3
                                        width: 4; height: 4; radius: 2
                                        color: cell.isToday ? Colors.bg : Colors.accent2
                                        opacity: cell.inMonth ? 1 : 0.32
                                    }
                                }
                                MouseArea {
                                    id: area
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    onEntered: { menu.hovered = cell.date; menu.hovering = true; }
                                    onExited: if (menu.same(menu.hovered, cell.date)) menu.hovering = false
                                }
                            }
                        }
                    }
                }
            }
            WheelHandler {
                property real sum: 0
                acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                // En månad per hack, även med en styrplatta som skickar små steg.
                onWheel: event => {
                    sum += event.angleDelta.y;
                    if (Math.abs(sum) >= 120) {
                        menu.step(sum > 0 ? -1 : 1);
                        sum = 0;
                    }
                }
            }
        }
    }

    // Dagen man pekar på, annars nästa röda dag.
    IconRow {
        readonly property string special: menu.holiday(menu.focusDay) || menu.eve(menu.focusDay)
        glyph: menu.hovering ? "󰃭" : "󰸗"
        text: menu.hovering
            ? (special || menu.capital(menu.focusDay.toLocaleDateString(menu.sv, "dddd d MMMM")))
            : (menu.next ? menu.next.name : "")
        value: menu.hovering ? menu.relative(menu.daysBetween(menu.today, menu.focusDay))
            : (menu.next ? menu.relative(menu.next.days) : "")
    }
}
