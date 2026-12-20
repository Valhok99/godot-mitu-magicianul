# Mițu Magicianul în Godot

Platformer pixel art cu un motan magician, făcut în Godot 4.8. E refacerea în Godot a jocului de browser „Mițu Magicianul”, care are repo-ul lui separat.

## Pornire

Deschide `project.godot` în Godot și apasă F5, sau din folderul proiectului (pe Mac):

    /Applications/Godot.app/Contents/MacOS/Godot --path .

Direct la un nivel: adaugă `-- --nivel=4 --jucatori=2`.

## Taste

| | Un jucător | Doi: jucătorul 1 | Doi: jucătorul 2 (Gugu) |
|---|---|---|---|
| Mers | ← → sau A D | A D | ← → |
| Săritură | Space, ↑, W, Z | W, Space, Z | ↑ |
| Magie (ține apăsat pentru atacul special) | X, J, K | X, F | ↓ sau Enter |
| Fugă | Shift | Shift stânga | Shift dreapta |

P sau Esc: pauză. M: sunet. F11: ecran complet. Merg și controllerele (primul e jucătorul 1).

## Ce e unde

- `scripts/levels.gd`: hărțile nivelurilor, desenate cu litere
- `scripts/sim.gd`: regulile jocului (viteze, sărituri, dragon, atacuri)
- `scripts/main.gd`: ecrane, taste, cameră
- `scripts/*_view.gd`, `scripts/hud.gd`, `shaders/water.gdshader`: desenul
- `scripts/save.gd`: puncte și accesorii. `FROG_FOR_POINTS = true` face Broscoiul cumpărabil cu puncte
- `tools/`: generatoarele de grafică și sunet

## Refacerea graficii și a sunetelor

    Godot --headless --path . -s tools/gen_art.gd
    Godot --headless --path . -s tools/gen_audio.gd
    Godot --headless --path . --import

## Teste

    Godot --headless --path . -s tests/test_sim.gd     # regulile; un robot termină nivelurile 1-3
    Godot --path . -s tests/test_game.gd               # jocul întreg, cu taste simulate
    Godot --path . -s tests/shots.gd -- /cale/folder   # capturi de ecran
