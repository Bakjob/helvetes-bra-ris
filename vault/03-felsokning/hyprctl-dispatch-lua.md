# hyprctl dispatch gör inget sedan Lua-bytet

**Symptom (2026-12-24):** skärmen släcktes inte efter 15 minuter, och "Logga ut"
i strömmenyn gjorde ingenting.

**Orsak:** med Lua-config tolkas argumentet till `hyprctl dispatch` som Lua. Det
gamla formatet ger bara ett syntaxfel (kod 7), som ingen ser i hypridle/wlogout.

| Gammalt | Nytt |
|---|---|
| `hyprctl dispatch dpms off` | `hyprctl dispatch 'hl.dsp.dpms({ action = "off" })'` |
| `hyprctl dispatch exit` | `hyprctl dispatch 'hl.dsp.exit()'` |

Hypridle läser sin config vid start, så rättningen gäller efter nästa inloggning.

## Testa utan att röra sessionen

En egen Hyprland-instans går att köra gömd på en special-arbetsyta. Lägg till en
skärm med `hyprctl output create headless VIRT` i den, annars ritas inget medan
den är dold. Låsskärm, strömmeny och `hl.dsp.exit()` provades så. Dödas hyprlock
där: `hyprctl eval 'hl.clear_crashed_lockscreen()'`.
