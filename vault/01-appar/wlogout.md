# wlogout

Power-meny (logga ut/starta om/stäng av/lås). `layout.json` (knappar) + `style.css`.

## Text och hover (2026-10-09)

Varje knapp visar texten från `layout.json` ("Lås", "Vila" …) under ikonen, och
ikonen har flyttats upp lite för att ge plats. Hover och fokus ger guldkant och
guldtext. Sedan bytet till mossgrönt hade hover samma kantfärg som vila, så
bara bakgrunden ändrades.

## Ny stil 2026-12-24

Fem kort på rad i panelernas stil. Bakgrundsfärgerna importeras från
`waybar/colors.css` och följer därför bakgrundsbilden. `hypr/scripts/power-menu.sh`
räknar ut marginalerna och används av både Super+Shift+E och strömknappen.
Knapparna har id (`#lock`), inte klass, i CSS:en. Omstart och avstängning är röda.

Sedan 2026-12-26 är wlogout bara **reserv**: strömmenyn ritas av Quickshell, se [[quickshell]].
