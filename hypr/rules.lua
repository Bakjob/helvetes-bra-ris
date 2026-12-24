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

-- swaync: båda ytorna är mycket större än korten (notisytan är full
-- skärmhöjd, notiscentret hela skärmen), så blur bara där pixlarna är minst
-- halvt täckta, precis som för quickshell-menu nedan. Före 2026-12-24 var
-- blur avstängd för notiserna eftersom hela ytan blev suddig.
hl.layer_rule({
    match = { namespace = "^(swaync-notification-window)$" },
    blur = true,
    ignore_alpha = 0.5,
})

hl.layer_rule({
    match = { namespace = "^(swaync-control-center)$" },
    blur = true,
    ignore_alpha = 0.5,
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
