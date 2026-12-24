# rofi

App-launcher. `config.rasi` (inställningar) + `colors.rasi` (separat färgtema-fil,
[[../04-tema/design|samma palett]] som resten av riggen).

## Genomskinlighet och blur

Rofi 2.x på Wayland är en layer-yta (namnrymd `rofi`), inte ett fönster. Den
gamla `window_rule` på `class Rofi` med opacitet 0.82 träffade därför aldrig.
Togs bort 2026-12-19. Genomskinligheten kommer från alfa i `colors.rasi`
(`bg: #080C1De8`), och en `layer_rule` i `hypr/rules.lua` lägger blur bakom,
som för waybar och eww. Layer-regler har ingen opacitet.

## Musklick

Rofi startar normalt en app först vid dubbelklick, och ett enkelt klick
markerar bara. Jakob upplevde att ikonerna inte gick att klicka på. Sedan
2026-10-09 startar ett enkelt klick appen (`me-accept-entry: "MousePrimary"`,
`me-select-entry: ""`), och `hover-select: true` markerar ikonen musen är över.

## Ny stil 2026-12-24

`config.rasi` har samma glas, sökfält och mossgröna markering som panelerna.
`list.rasi` är samma stil i en kolumn och används av urklipp (Super+V) och
fusklappen (Super+H).
