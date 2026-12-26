# Hela sessionen dog när minnet tog slut

**Symptom:** 2026-12-24 kl. 18:09:58 försvann skrivbordet och alla program.

**Orsak:** systemd-oomd ingriper när minne och växling är över 90 % fulla, och
dödar då en hel cgroup. Hyprland, Firefox, Claude och allt de startar ligger i
samma grupp (`session-3.scope`), så hela sessionen dog i stället för ett program.
Godot kraschade fyra gånger minuten innan. Vilket program som tog minnet är inte
fastställt. Quickshells sex krascher 18:10 kom efter att Hyprland dött, inte av Qt-varningen.

**Läge 2026-12-26:** inte åtgärdat, kan hända igen. Förslag: starta program i egna
grupper (t.ex. `systemd-run --user --scope` eller uwsm från rofi och keybinds), så
att bara den största dödas. Kräver ja från Jakob.
