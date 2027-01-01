# Mițu Magicianul în Godot

Platformer pixel art cu un motan magician, făcut în Godot 4.8. E refacerea în Godot a jocului de browser „Mițu Magicianul”, care are repo-ul lui separat.

## Pornire

Deschide `project.godot` în Godot și apasă F5, sau din folderul proiectului (pe Mac):

    /Applications/Godot.app/Contents/MacOS/Godot --path .

Direct la un nivel: adaugă `-- --nivel=16 --jucatori=2` (sau `--cursa`, `--cursa=zilei`, `--duel=0`).

## Cele 16 niveluri

| Tărâmul Fermecat | Europa | Asia | Africa |
|---|---|---|---|
| 1. Pădurea Fermecată | 5. Parisul de Poveste | 9. Grădina Cireșilor | 13. Savana Aurie |
| 2. Lacul de Cristal | 6. Veneția pe Apă | 10. Pădurea de Bambus | 14. Pe Malul Nilului |
| 3. Zidurile Castelului | 7. Alpii Înzăpeziți | 11. Marele Zid | 15. Valea Piramidelor |
| 4. Turnul Dragonului (boss) | 8. Fiordul Trolului (boss) | 12. Templul Leului (boss) | 16. Templul Sfinxului (boss final) |

- **Trolul** are un scut care trebuie spart primul. Aruncă bolovani, iar când sare pornesc pe jos valuri de pietre: sari peste ele.
- **Leul chinezesc** se năpustește, sare și aruncă petarde. După fugă se lovește de perete și amețește: atunci lovește-l. Când e furios, scuipă un cerc de flăcări.
- **Sfinxul** cheamă coloane de nisip și scarabei. De trei ori se apără cu un scut și pune o ghicitoare: sari cu capul în răspunsul bun.

## Ce mai e în joc

- **Harta lumii:** alegi orice nivel deschis. Fiecare nivel are trei stele: terminat, toate monedele, fără lovituri.
- **Cursa nesfârșită** și **cursa zilei** (același drum pentru toți, până la miezul nopții).
- **Duelul Mițu contra Gugu:** trei runde de câte un minut, pe aceeași tastatură sau cu controllere.
- **Camere în doi:** porți care se deschid numai împreună; apar doar în jocul în doi.
- **Camere secrete:** lovește cu magia locul cu scântei. Înăuntru e o carte poștală; toate 16 se strâng în album.
- **Călătorii:** gondola la Veneția, zmeul la Marele Zid, struțul în savană. În Alpi te fugărește o avalanșă.
- **Lada cu bomboana:** una pe nivel, de fiecare dată în alt loc. Bomboana verde dă dublă săritură până la sfârșitul nivelului; cea de aur te face invincibil 5 secunde.
- **Catalogul de misiuni:** 20 de misiuni cu premii în puncte, iar punctele deblochează accesorii.
- **Povestea:** începutul (10 scene) apare la primul joc, finalul (9 scene) după Sfinx, iar între lumi e o cărare animată. Se pot revedea din setări.
- **Setări:** limba (română, engleză, italiană), muzica, efectele, lumina, dificultatea, tremuratul și fulgerele, tastele de pe ecran.

## Taste

| | Un jucător | Doi: jucătorul 1 | Doi: jucătorul 2 (Gugu) |
|---|---|---|---|
| Mers | ← → sau A D | A D | ← → |
| Săritură | Space, ↑, W, Z | W, Space, Z | ↑ |
| Magie (ține apăsat pentru atacul special) | X, J, K | X, F | ↓ sau Enter |
| Fugă | Shift | Shift stânga | Shift dreapta |

P sau Esc: pauză. M: sunet. F11: ecran complet. În meniu, tastele 1-7 aleg direct. Controllere: apeși un buton și intri în joc; primul e Mițu, al doilea Gugu, iar Select le schimbă între ele.

## Ce e unde

- `scripts/levels.gd`: hărțile nivelurilor, desenate cu litere
- `scripts/themes.gd`: cum arată fiecare lume (lumină, cer, copaci, zăpadă, artificii)
- `scripts/sim.gd`: regulile jocului (viteze, sărituri, boși, atacuri)
- `scripts/sim_*.gd`: câte o bucată din reguli (dușmani, boși, Sfinxul, camere în doi, avalanșă, călătorii, cursă, duel, camere secrete)
- `scripts/screens.gd`: harta, albumul și cărțile poștale; `scripts/modes_menu.gd`: cursa și duelul
- `scripts/riddles.gd`, `scripts/cards.gd`: ghicitorile și textele cărților poștale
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
