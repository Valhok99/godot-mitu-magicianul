# Mițu Magicianul în Godot 2D: design

**Scop:** același joc, dar mai fluid și mai frumos. Stil ales: pixel art detaliat.

**Variante luate în calcul:** A) desen animat HD, cel mai fluid, pierde aerul retro; B) pixel art mai detaliat, păstrează aerul retro. **Aleasă: B.**

## Ce rămâne la fel
Cele 12 niveluri (Regat, Europa, Asia), fizica (viteză, săritură), Mițu, Gugu și Broscoiul blocat, atacurile încărcate, dragonul, trolul, leul chinezesc,
punctele și accesoriile, premiile, lăzile cu bomboane, misiunile, poveștile, setările, cele 3 limbi, tastele. `index.html` nu se modifică.

## Ce se schimbă
- Pixeli de 2 ori mai fini (640x360 în loc de 320x176), personaje cu 6-16 cadre pe mișcare.
- Regulile rulează la 60 de pași/s, iar desenul e interpolat la frecvența ecranului (120 Hz arată fluid).
- Fundal pe mai multe straturi, lumini, raze, ceață, apă cu reflexii, iarbă și flori care se mișcă.
- Controller pe lângă tastatură și butoanele de pe ecran.

## Structură (`godot/`)
- `scripts/levels.gd` hărți; `scripts/themes.gd` aspectul fiecărei lumi; `scripts/sim.gd` regulile jocului, fără desen (se pot testa separat)
- `scripts/main.gd` stări, taste, cameră; `scripts/*_view.gd` desen; `scripts/hud.gd` și `scripts/menus.gd` meniuri
- `scripts/story*.gd` poveștile și cărarea dintre lumi; `scripts/missions.gd` misiunile; `scripts/lang.gd` și `assets/lang/` traducerile
- `tools/gen_art.gd`, `tools/gen_audio.gd` creează fișierele din `assets/`
- `tests/` teste care rulează fără fereastră

Punctele salvate în browser nu se transferă în versiunea Godot.
