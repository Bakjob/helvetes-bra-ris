# swaync (SwayNotificationCenter)

Notifikationsdaemon, startas i [[hyprland|Hyprlands autostart]]. `config.json` +
`style.css`.

## Stil (2026-12-24)

Notiser och notiscenter ser ut som Quickshell-panelerna: mörkt glas, guldglans,
kort i lager och guld för det aktiva. Kritiska notiser har röd kant och ton.

**Blur:** GTK 4.24 talar själv om för Hyprland var det ska vara blur, och då
räcker inte layer-regeln i `hypr/rules.lua`. Därför står `backdrop-filter: blur()`
i `style.css`. Den måste ligga på `.floating-notifications` och
`.control-center`, på själva notiskortet har den ingen effekt. Regelns
`ignore_alpha = 0.5` håller mellanrummen mellan korten skarpa.

**Provat och avfärdat:** `relative-timestamps: false` ger ett långt
ISO-klockslag som tränger undan rubriken. Därför står det "Now" på engelska.

**Prova en ändring utan att röra de riktiga notiserna:** kör en egen `swaync` i
`dbus-run-session` med `-c` och `-s`.
