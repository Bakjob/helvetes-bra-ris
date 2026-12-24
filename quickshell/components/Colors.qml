pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Färgerna från det dynamiska temat. wallust skriver quickshell/colors.json
// vid varje bakgrundsbyte (mall: wallust/templates/quickshell-colors.json,
// för ankarbilden kopieras wallust/anchor/quickshell-colors.json).
// FileView bevakar filen, så färgerna byts live, med en mjuk övertoning.
// Standardvärdena nedan är Svensk skog (ankaret) och används tills filen
// har lästs, eller om den saknas eller är trasig.
// Se vault/04-tema/dynamiskt-tema.md och vault/01-appar/quickshell.md.
Singleton {
    id: root

    property color bg: "#17211a"       // bakgrund
    property color surface: "#333724"  // yta: kort, brickor
    property color fg: "#ece3c6"       // text
    property color fgDim: "#93a08c"    // dämpad text
    property color accent: "#6f8757"   // mossgrön, fast: aktivt läge, fyllda brickor
    property color accent2: "#a8835c"  // barkbrun, fast: glansen upptill
    property color green: "#adbc80"    // ok / laddar
    property color red: "#c1543f"      // varning / kritiskt
    property color border: "#404437"   // bara kanter
    property color hover: "#495034"    // hover-yta

    // Ikonerna är alltid mörkt lövgröna, oavsett bakgrundsbild (Jakobs val
    // 2026-12-24). Samma färg som @leaf i waybar/style.css.
    readonly property color leaf: "#4f8c3f"

    Behavior on bg { ColorAnimation { duration: Theme.themeFade } }
    Behavior on surface { ColorAnimation { duration: Theme.themeFade } }
    Behavior on fg { ColorAnimation { duration: Theme.themeFade } }
    Behavior on fgDim { ColorAnimation { duration: Theme.themeFade } }
    Behavior on accent { ColorAnimation { duration: Theme.themeFade } }
    Behavior on accent2 { ColorAnimation { duration: Theme.themeFade } }
    Behavior on green { ColorAnimation { duration: Theme.themeFade } }
    Behavior on red { ColorAnimation { duration: Theme.themeFade } }
    Behavior on border { ColorAnimation { duration: Theme.themeFade } }
    Behavior on hover { ColorAnimation { duration: Theme.themeFade } }

    readonly property var keys: ["bg", "surface", "fg", "fgDim", "accent",
        "accent2", "green", "red", "border", "hover"]

    function apply(text: string): void {
        let c;
        try {
            c = JSON.parse(text);
        } catch (e) {
            // wallust kan vara mitt i en skrivning; nästa fileChanged tar det.
            console.warn("colors.json gick inte att läsa:", e);
            return;
        }
        for (const k of keys) {
            if (typeof c[k] === "string" && /^#[0-9a-fA-F]{6}$/.test(c[k]))
                root[k] = c[k];
        }
    }

    FileView {
        id: file
        path: Quickshell.shellPath("colors.json")
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: root.apply(text())
    }
}
