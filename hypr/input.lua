hl.config({
    input = {
        kb_layout = "se",
        follow_mouse = 1,
        sensitivity = 0,
        touchpad = {
            natural_scroll = false,
            tap_to_click = true,
            -- Av sedan 2026-12-19: när en tangent hölls in (WASD i spel)
            -- ignorerades pekplattan hela tiden, så det gick inte att titta
            -- runt. libinputs egen handflatedetektering finns kvar.
            disable_while_typing = false,
            scroll_factor = 0.8,
        },
    },
})

