hl.on("hyprland.start", function()
    -- Cursor-tema (beslutat i temaomdesignen): Adwaita, 24px
    hl.exec_cmd("hyprctl setcursor Adwaita 24")
    -- hyprpaper, hypridle, hyprsunset, swaync, waybar, quickshell, wob och
    -- ac-sound-watch körs som systemd --user-tjänster sedan 2026-12-19, så
    -- de startas om om de kraschar. Skriptet faller tillbaka på att starta
    -- dem direkt om en tjänst inte kommer upp. Se vault/01-appar/hyprland.md.
    hl.exec_cmd("~/.config/hypr/scripts/session-ctl.sh start")
    hl.exec_cmd("/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1")
    hl.exec_cmd("sh -c 'SSH_AUTH_SOCK=$XDG_RUNTIME_DIR/ssh-agent.socket ssh-add ~/.ssh/id_ed25519'")
end)

