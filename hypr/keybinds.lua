local mod = "SUPER"

-- Varje bind har en description: den visas i fusklappen (Super+H,
-- scripts/cheatsheet.sh). scripts/check.sh varnar för binds utan.

hl.bind(mod .. " + RETURN", hl.dsp.exec_cmd("kitty"), { description = "Öppna terminal (kitty)" })
hl.bind(mod .. " + SPACE", hl.dsp.exec_cmd("rofi -show drun"), { description = "Starta program (rofi)" })
-- Urklippshistorik (cliphist + rofi), se vault/01-appar/hyprland.md
-- Fusklapp: alla kortkommandon + användbara kommandon, sökbar i rofi
hl.bind(mod .. " + H", hl.dsp.exec_cmd("~/.config/hypr/scripts/cheatsheet.sh"), { description = "Visa den här fusklappen" })
hl.bind(mod .. " + V", hl.dsp.exec_cmd("~/.config/hypr/scripts/clipboard.sh"), { description = "Urklippshistorik" })
hl.bind(mod .. " + B", hl.dsp.exec_cmd("firefox"), { description = "Öppna Firefox" })
hl.bind(mod .. " + N", hl.dsp.exec_cmd("swaync-client -t -sw"), { description = "Visa/dölj notiscentret" })
hl.bind(mod .. " + C", hl.dsp.window.close(), { description = "Stäng fönstret" })
hl.bind(mod .. " + F", hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }), { description = "Helskärm av/på" })

hl.bind(mod .. " + LEFT", hl.dsp.focus({ direction = "left" }), { description = "Fokus till fönstret till vänster" })
hl.bind(mod .. " + RIGHT", hl.dsp.focus({ direction = "right" }), { description = "Fokus till fönstret till höger" })
hl.bind(mod .. " + UP", hl.dsp.focus({ direction = "up" }), { description = "Fokus till fönstret ovanför" })
hl.bind(mod .. " + DOWN", hl.dsp.focus({ direction = "down" }), { description = "Fokus till fönstret nedanför" })

hl.bind(mod .. " + 1", hl.dsp.focus({ workspace = 1 }), { description = "Gå till arbetsyta 1" })
hl.bind(mod .. " + 2", hl.dsp.focus({ workspace = 2 }), { description = "Gå till arbetsyta 2" })
hl.bind(mod .. " + 3", hl.dsp.focus({ workspace = 3 }), { description = "Gå till arbetsyta 3" })
hl.bind(mod .. " + 4", hl.dsp.focus({ workspace = 4 }), { description = "Gå till arbetsyta 4" })
hl.bind(mod .. " + 5", hl.dsp.focus({ workspace = 5 }), { description = "Gå till arbetsyta 5" })

hl.bind(mod .. " + SHIFT + 1", hl.dsp.window.move({ workspace = 1 }), { description = "Flytta fönstret till arbetsyta 1" })
hl.bind(mod .. " + SHIFT + 2", hl.dsp.window.move({ workspace = 2 }), { description = "Flytta fönstret till arbetsyta 2" })
hl.bind(mod .. " + SHIFT + 3", hl.dsp.window.move({ workspace = 3 }), { description = "Flytta fönstret till arbetsyta 3" })
hl.bind(mod .. " + SHIFT + 4", hl.dsp.window.move({ workspace = 4 }), { description = "Flytta fönstret till arbetsyta 4" })
hl.bind(mod .. " + SHIFT + 5", hl.dsp.window.move({ workspace = 5 }), { description = "Flytta fönstret till arbetsyta 5" })

hl.bind(mod .. " + SHIFT + R", hl.dsp.exec_cmd("sh -c '~/.config/hypr/scripts/session-ctl.sh restart waybar; hyprctl reload'"), { description = "Starta om waybar och ladda om Hyprland" })
hl.bind(mod .. " + SHIFT + E", hl.dsp.exec_cmd("wlogout -b 5 -l ~/.config/wlogout/layout.json -C ~/.config/wlogout/style.css"), { description = "Strömmeny (logga ut, vila, stäng av)" })

-- Skärmdump av valt område → urklipp + fil + notis med "Redigera" (satty).
hl.bind(mod .. " + SHIFT + S", hl.dsp.exec_cmd("~/.config/hypr/scripts/screenshot.sh region"), { description = "Skärmdump av ett område" })

-- Helskärmsskärmdump, samma notis+redigera-flöde
hl.bind(mod .. " + SHIFT + F", hl.dsp.exec_cmd("~/.config/hypr/scripts/screenshot.sh full"), { description = "Skärmdump av hela skärmen" })

-- Regn på skärmen (en av skärmeffekterna, se vault/04-tema/skarmeffekter.md -
-- övriga effekter väljs i eww-galleriet Inställningar → Effekter). Slås på/av
-- live, rör ingen config. Stillastående regn (i princip gratis). Gillar du inte den: ta bara bort den här raden.
-- Se vault/04-tema/regn-shader.md.
hl.bind(mod .. " + SHIFT + W", hl.dsp.exec_cmd("~/.config/hypr/scripts/effects.sh toggle rain"), { description = "Regn på skärmen (stilla)" })
-- Animerat (rinnande) regn - kostar ~1,9 W eftersom hela skärmen ritas om
-- 60 ggr/s. Super+Shift+W ovan ger stillastående regn, som är i princip gratis.
hl.bind(mod .. " + ALT + W", hl.dsp.exec_cmd("~/.config/hypr/scripts/effects.sh toggle rain_anim"), { description = "Regn på skärmen (rinnande, drar ström)" })

-- Flytta/ändra storlek på fönster med mus + mod
hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(), { description = "Flytta fönster (dra med vänster musknapp)" })
hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { description = "Ändra storlek (dra med höger musknapp)" })

-- Lås skärmen manuellt
hl.bind(mod .. " + L", hl.dsp.exec_cmd("hyprlock"), { description = "Lås skärmen" })

-- Volym (wob visar overlay-bar; tak på 150% - samma gräns pavucontrol använder
-- som standard, högre än så ger allvarlig distorsion/skaderisk för högtalarna)
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("~/.config/hypr/scripts/osd-volume.sh up"), { locked = true, repeating = true, description = "Volym upp" })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("~/.config/hypr/scripts/osd-volume.sh down"), { locked = true, repeating = true, description = "Volym ned" })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("~/.config/hypr/scripts/osd-volume.sh mute"), { locked = true, description = "Ljud av/på" })
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("pactl set-source-mute @DEFAULT_SOURCE@ toggle"), { locked = true, description = "Mikrofon av/på" })

-- Ljusstyrka (wob visar overlay-bar)
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("~/.config/hypr/scripts/osd-brightness.sh up"), { locked = true, repeating = true, description = "Ljusstyrka upp" })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("~/.config/hypr/scripts/osd-brightness.sh down"), { locked = true, repeating = true, description = "Ljusstyrka ned" })

-- Strömknapp: kort tryck öppnar power-menyn (samma som Super+Shift+E).
-- Långt tryck (systemd-logind, se logind.conf.d/) stänger av på riktigt.
-- Går via ett litet skript (inte wlogout direkt) som filtrerar bort
-- "eko"-tryckningen som knappen genererar när den väcker datorn ur vila -
-- se vault/03-felsokning/strömknapp-ekar-efter-vila.md.
hl.bind("XF86PowerOff", hl.dsp.exec_cmd("~/.config/hypr/scripts/power-button.sh"), { locked = true, description = "Strömmeny (håll in för att stänga av)" })

-- Mediauppspelning
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true, description = "Spela/pausa" })
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true, description = "Nästa låt" })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true, description = "Föregående låt" })
