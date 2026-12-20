# Mițu Magicianul în Godot 2D: design

**Scop:** același joc, dar mai fluid și mai frumos. Stil ales: pixel art detaliat.

**Variante luate în calcul:** A) desen animat HD, cel mai fluid, pierde aerul retro; B) pixel art mai detaliat, păstrează aerul retro. **Aleasă: B.**

## Ce rămâne la fel
Cele 4 niveluri, fizica (viteză, săritură), Mițu, Gugu și Broscoiul blocat, atacurile încărcate, dragonul,
punctele și accesoriile, premiile, textele în română, tastele. `index.html` nu se modifică.

## Ce se schimbă
- Pixeli de 2 ori mai fini (640x360 în loc de 320x176), personaje cu 6-16 cadre pe mișcare.
- Regulile rulează la 60 de pași/s, iar desenul e interpolat la frecvența ecranului (120 Hz arată fluid).
- Fundal pe mai multe straturi, lumini, raze, ceață, apă cu reflexii, iarbă și flori care se mișcă.
- Controller pe lângă tastatură și butoanele de pe ecran.

## Structură (`godot/`)
- `scripts/levels.gd` hărți și teme; `scripts/sim.gd` regulile jocului, fără desen (se pot testa separat)
- `scripts/main.gd` stări, taste, cameră; `scripts/*_view.gd` desen; `scripts/hud.gd` meniuri
- `tools/gen_art.gd`, `tools/gen_audio.gd` creează fișierele din `assets/`
- `tests/` teste care rulează fără fereastră

Punctele salvate în browser nu se transferă în versiunea Godot.
