# wob (Wayland Overlay Bar)

On-screen-display för volym/ljusstyrka. `wob.ini`. Startas via
`scripts/wob-init.sh` i [[hyprland|Hyprlands autostart]]; volym/ljusstyrka-ändringar
skickas till wob via `hypr/scripts/osd-volume.sh` och `osd-brightness.sh`.

**Sedan 2026-12-24 bara reserv.** Stapeln ritas av `quickshell/panels/Osd.qml`
(ikon, stapel och siffra i panelernas stil), eftersom wob bara klarar en enfärgad
stapel. Skripten använder wob om `qs ipc call osd display` misslyckas.
