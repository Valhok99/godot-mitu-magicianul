# Mițu Magicianul în Godot

Platformer pixel art cu un motan magician, făcut în Godot 4.8. E refacerea în Godot a jocului de browser „Mițu Magicianul”, care are repo-ul lui separat.

## Pornire

Deschide `project.godot` în Godot și apasă F5, sau din folderul proiectului (pe Mac):

    /Applications/Godot.app/Contents/MacOS/Godot --path .

Direct la un nivel: adaugă `-- --nivel=12 --jucatori=2`.

## Cele 12 niveluri

| Regat | Europa | Asia |
|---|---|---|
| 1. Pădurea Fermecată | 5. Parisul de Poveste | 9. Grădina Cireșilor |
| 2. Lacul de Cristal | 6. Veneția pe Apă | 10. Pădurea de Bambus |
| 3. Zidurile Castelului | 7. Alpii Înzăpeziți | 11. Marele Zid |
| 4. Turnul Dragonului (boss) | 8. Fiordul Trolului (boss) | 12. Templul Leului (boss final) |

- **Trolul** are un scut care trebuie spart primul. Aruncă bolovani, iar când sare pornesc pe jos valuri de pietre: sari peste ele.
- **Leul chinezesc** se năpustește, sare și aruncă petarde. După fugă se lovește de perete și amețește: atunci lovește-l. Când e furios, scuipă un cerc de flăcări.

## Lăzi, misiuni, povești, setări

- **Lada cu bomboana:** una pe nivel, de fiecare dată în alt loc. O spargi alergând în ea, lovind-o cu capul de jos sau cu magie. Bomboana verde dă dublă săritură până la sfârșitul nivelului; cea de aur, din ultimul nivel, te face invincibil 5 secunde.
- **Catalogul de misiuni:** 18 misiuni cu premii în puncte, iar punctele deblochează accesorii.
- **Povestea:** începutul (10 scene) apare la primul joc, finalul (9 scene) după leu, iar între lumi e o cărare animată. Se pot revedea din setări.
- **Setări:** limba (română, engleză, italiană), muzica, efectele, lumina, dificultatea, tremuratul și fulgerele, tastele de pe ecran.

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
- `scripts/themes.gd`: cum arată fiecare lume (lumină, cer, copaci, zăpadă, artificii)
- `scripts/sim.gd`: regulile jocului (viteze, sărituri, boși, atacuri)
- `scripts/main.gd`: ecrane, taste, cameră
- `scripts/*_view.gd`, `scripts/hud.gd`, `shaders/water.gdshader`: desenul
- `scripts/menus.gd`, `scripts/missions.gd`: setările și misiunile
- `scripts/story.gd`, `scripts/story_scenes.gd`, `scripts/story_view.gd`: poveștile (timpul, scenele, desenul)
- `scripts/lang.gd`, `assets/lang/`: traducerile; textul în română e cheia
- `scripts/save.gd`: puncte, accesorii și setări. `FROG_FOR_POINTS = true` face Broscoiul cumpărabil cu puncte
- `tools/`: generatoarele de grafică și sunet

## Refacerea graficii și a sunetelor

    Godot --headless --path . -s tools/gen_art.gd
    Godot --headless --path . -s tools/gen_audio.gd
    Godot --headless --path . --import

Doar o bucată: `-s tools/gen_art.gd -- world_bg:paris boss_art:lion`.

## Teste

    Godot --headless --path . -s tests/test_sim.gd     # regulile; un robot termină toate nivelurile fără boss, apoi se luptă cu boșii
    Godot --path . -s tests/test_game.gd               # jocul întreg, cu taste simulate
    Godot --path . -s tests/shots.gd -- /cale/folder   # capturi de ecran
