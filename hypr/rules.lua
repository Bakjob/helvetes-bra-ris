-- Ignorera maximize-önskemål från appar (t.ex. kitty). Annars öppnas nya
-- fönster maximerade och täcker grannen i stället för att tilas bredvid.
-- Regeln finns i Hyprlands standardconfig men föll bort i Lua-flytten.
hl.window_rule({
    name = "suppress-maximize-events",
    match = { class = ".*" },
    suppress_event = "maximize",
})

-- Rofi 2.x är en layer-yta, inte ett fönster, så en window_rule på
-- class Rofi träffade aldrig. Genomskinligheten kommer från rofi-temat
-- (alfa i rofi/colors.rasi); här läggs bara blur bakom, som för waybar/eww.
hl.layer_rule({
    match = { namespace = "^(rofi)$" },
    blur = true,
})

hl.window_rule({
    match = {
        class = "^(btop-float)$",
    },
    float = true,
    size = "900 600",
    center = true,
})

-- Ingen blur på notis-fönstret: swaync gör den ytan hög/full skärmhöjd för
-- att kunna stapla notiser, och Hyprlands blur täcker hela den layer-ytan —
-- inte bara det synliga kortet. `ignorezero` (som bara skulle blurra där
-- alpha > 0) stöds inte av den här lua-bindningen ("unknown field"), så
-- enklaste fixen är att inte blurra ytan alls här. Kontrollcentret nedan
-- är en fast, liten yta och har inte samma problem — behåller blur där.
hl.layer_rule({
    match = { namespace = "^(swaync-notification-window)$" },
    blur = false,
})

hl.layer_rule({
    match = { namespace = "^(swaync-control-center)$" },
    blur = true,
})

hl.layer_rule({
    match = { namespace = "^(wob)$" },
    blur = true,
})

hl.layer_rule({
    match = { namespace = "^(waybar)$" },
    blur = true,
})

hl.layer_rule({
    match = { namespace = "^(eww-dropdown)$" },
    blur = true,
})


-- Quickshell-panelerna (quickshell/components/MenuPanel.qml). Ytan är
-- större än panelen för att få plats med skuggan, så blur bara där
-- pixlarna är minst halvt täckta (panelen, inte skuggkanten). no_anim:
-- panelerna har egna in- och utanimationer.
hl.layer_rule({
    match = { namespace = "^(quickshell-menu)$" },
    blur = true,
    ignore_alpha = 0.5,
    no_anim = true,
})
