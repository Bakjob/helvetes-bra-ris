#!/usr/bin/env bash
# Kontrollerar riggens config innan den körs live. Körs automatiskt av
# git pre-commit-hooken (.githooks/pre-commit) och går att köra för hand:
#   ~/dotfiles/scripts/check.sh
# Startar inget och rör inte den körande sessionen. Se vault/01-appar/hyprland.md.
set -u
cd "$(dirname "$(readlink -f "$0")")/.." || exit 1
fail=0
ok()  { printf '  ok    %s\n' "$1"; }
bad() { printf '  FEL   %s\n' "$1"; fail=1; }

echo "Hyprland (lua)"
# --verify-config startar ingen compositor. HYPRLAND_INSTANCE_SIGNATURE tas
# bort så att kontrollen inte ens försöker röra den körande sessionens socketar.
if out=$(env -u HYPRLAND_INSTANCE_SIGNATURE Hyprland --config hypr/hyprland.lua --verify-config 2>&1); then
    ok "hypr/hyprland.lua"
else
    bad "hypr/hyprland.lua"
    printf '%s\n' "$out" | sed -n '/Config parsing result/,$p' | sed 's/^/        /'
fi

echo "Kortkommandon"
# Fusklappen (Super+H) visar description - en bind utan blir obegriplig där.
missing=$(grep -n '^hl\.bind(' hypr/keybinds.lua | grep -v 'description = ')
if [ -z "$missing" ]; then
    ok "alla binds i hypr/keybinds.lua har description"
else
    bad "binds utan description (syns dåligt i fusklappen):"
    printf '%s\n' "$missing" | sed 's/^/        /'
fi

echo "Skalskript"
sh_fail=0
while IFS= read -r f; do
    if bash -n "$f" 2>/tmp/check-$$.err; then :; else bad "$f"; sh_fail=1; sed 's/^/        /' /tmp/check-$$.err; fi
done < <(find . -path ./.git -prune -o -path ./vault -prune -o -name '*.sh' -print | sort)
rm -f /tmp/check-$$.err
[ $sh_fail -eq 0 ] && ok "bash -n på alla *.sh"
if command -v shellcheck >/dev/null; then
    find . -path ./.git -prune -o -path ./vault -prune -o -name '*.sh' -print0 \
        | xargs -0 shellcheck -S error >/dev/null 2>&1 && ok "shellcheck (fel)" || bad "shellcheck hittade fel (kör shellcheck -S error själv)"
fi

echo "JSON"
python3 -I - <<'PY' || fail=1
import json, re, sys
def strip_jsonc(s):
    out, i, n, in_str = [], 0, len(s), False
    while i < n:
        c = s[i]
        if in_str:
            out.append(c)
            if c == '\\': out.append(s[i+1]); i += 2; continue
            if c == '"': in_str = False
        elif c == '"': in_str = True; out.append(c)
        elif s.startswith('//', i):
            while i < n and s[i] != '\n': i += 1
            continue
        elif s.startswith('/*', i):
            i = s.find('*/', i) + 2; continue
        else: out.append(c)
        i += 1
    return re.sub(r',(\s*[}\]])', r'\1', ''.join(out))   # tillåt avslutande komma
def many(s):   # wlogout: flera objekt efter varandra
    d, i, s = json.JSONDecoder(), 0, s.strip()
    while i < len(s):
        _, i = d.raw_decode(s, i)
        while i < len(s) and s[i] in ' \t\r\n,': i += 1
files = {'waybar/config.jsonc': 'c', 'fastfetch/config.jsonc': 'c',
         'swaync/config.json': 'j', 'wlogout/layout.json': 'm',
         'wallust/anchor/quickshell-colors.json': 'j'}
bad = 0
for f, kind in files.items():
    try:
        s = open(f, encoding='utf-8').read()
        if kind == 'c': json.loads(strip_jsonc(s))
        elif kind == 'j': json.loads(s)
        else: many(s)
        print(f'  ok    {f}')
    except FileNotFoundError:
        pass
    except Exception as e:
        print(f'  FEL   {f}: {e}'); bad = 1
sys.exit(bad)
PY

echo "Quickshell"
# Qt6:s qmllint (/usr/bin/qmllint är Qt5:s och förstår inte Qt6-QML).
# Fångar syntaxfel, inte allt som bara syns när Quickshell kör configen.
QMLLINT=/usr/lib/qt6/bin/qmllint
if [ -x "$QMLLINT" ] && [ -d quickshell ]; then
    if out=$("$QMLLINT" -I /usr/lib/qt6/qml quickshell/shell.qml quickshell/components/*.qml quickshell/panels/*.qml 2>&1); then
        ok "quickshell/*.qml (qmllint)"
    else
        bad "quickshell/*.qml (qmllint)"; printf '%s\n' "$out" | grep -v '^$' | head -20 | sed 's/^/        /'
    fi
fi

echo "systemd-enheter"
if out=$(systemd-analyze --user verify systemd/user/*.service systemd/user/*.timer 2>&1) && [ -z "$out" ]; then
    ok "systemd/user/*"
else
    bad "systemd/user/*"; printf '%s\n' "$out" | sed 's/^/        /'
fi

echo
if [ $fail -eq 0 ]; then echo "Allt ok."; else echo "Fel hittade."; fi
exit $fail
