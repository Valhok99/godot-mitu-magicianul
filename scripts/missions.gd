extends Node
## Catalogul de misiuni (autoload). Progresul se salvează împreună cu punctele, în save.gd.
## Fiecare misiune: id, text, cât trebuie strâns, ce contor urmărește, premiul în puncte, iconița.
const LIST := [
	{id = "monede50", n = "STRÂNGE 50 DE MONEDE", goal = 50, k = "monede", r = 300, ic = "coin"},
	{id = "dusmani20", n = "ÎNVINGE 20 DE DUȘMANI", goal = 20, k = "dusmani", r = 300, ic = "frog"},
	{id = "nivel1", n = "TERMINĂ PRIMUL NIVEL", goal = 1, k = "niveluri", r = 200, ic = "flag"},
	{id = "bomboane3", n = "GĂSEȘTE 3 BOMBOANE", goal = 3, k = "bomboane", r = 500, ic = "candy"},
	{id = "super5", n = "FOLOSEȘTE ATACUL SUPER DE 5 ORI", goal = 5, k = "super", r = 600, ic = "star"},
	{id = "doi", n = "TERMINĂ UN NIVEL ÎN DOI CU GUGU", goal = 1, k = "doi", r = 500, ic = "gugu"},
	{id = "curat1", n = "TERMINĂ UN NIVEL FĂRĂ SĂ FII LOVIT", goal = 1, k = "curat", r = 800, ic = "heart"},
	{id = "scor5000", n = "FĂ 5000 DE PUNCTE ÎNTR-UN JOC", goal = 5000, k = "scor", r = 1000, ic = "star"},
	{id = "dragon", n = "ÎNVINGE DRAGONUL", goal = 1, k = "dragon", r = 1000, ic = "dragon"},
	{id = "monede300", n = "STRÂNGE 300 DE MONEDE", goal = 300, k = "monede", r = 1500, ic = "coin"},
	{id = "bomboane12", n = "GĂSEȘTE 12 BOMBOANE", goal = 12, k = "bomboane", r = 1500, ic = "candy"},
	{id = "trol", n = "ÎNVINGE TROLUL", goal = 1, k = "trol", r = 2000, ic = "troll"},
	{id = "dusmani150", n = "ÎNVINGE 150 DE DUȘMANI", goal = 150, k = "dusmani", r = 2000, ic = "frog"},
	{id = "curat5", n = "TERMINĂ 5 NIVELURI FĂRĂ SĂ FII LOVIT", goal = 5, k = "curat", r = 3000, ic = "heart"},
	{id = "leu", n = "ÎMBLÂNZEȘTE LEUL CHINEZESC", goal = 1, k = "leu", r = 3000, ic = "lion"},
	{id = "ghicitori9", n = "DEZLEAGĂ 9 GHICITORI ALE SFINXULUI", goal = 9, k = "ghicitori", r = 2500, ic = "star"},
	{id = "sfinx", n = "ÎNVINGE SFINXUL", goal = 1, k = "sfinx", r = 4000, ic = "sphinx"},
	{id = "lume", n = "SALVEAZĂ LUMEA", goal = 1, k = "lume", r = 5000, ic = "cup"},
	{id = "lume2", n = "SALVAȚI LUMEA ÎN DOI", goal = 1, k = "lume2", r = 5000, ic = "gugu"},
	{id = "lumegreu", n = "SALVEAZĂ LUMEA PE GREU", goal = 1, k = "lumegreu", r = 10000, ic = "cup"},
]
var count := {}        # contoare: monede, dusmani, niveluri...
var done := {}         # misiuni îndeplinite
var got := {}          # premii ridicate
var toasts: Array[String] = []   # mesaje care așteaptă să fie arătate în joc

## câte niveluri ai terminat la rând: până acolo e deschisă harta
func levels_done() -> int: return int(count.get("niveluri", 0))
func value(ms: Dictionary) -> int: return mini(ms.goal, int(count.get(ms.k, 0)))
func ready_to_claim(ms: Dictionary) -> bool: return done.has(ms.id) and not got.has(ms.id)
func waiting() -> int: return LIST.filter(ready_to_claim).size()
func add(k: String, n := 1) -> void: count[k] = int(count.get(k, 0)) + n; _check()
func reach(k: String, v: int) -> void:
	if v > int(count.get(k, 0)): count[k] = v; _check()
func _check() -> void:
	var any := false
	for ms in LIST:
		if done.has(ms.id) or value(ms) < ms.goal: continue
		done[ms.id] = true; any = true; toasts.append(ms.n); Audio.play("yay")
	if any: Save.store()

## ridică premiul: punctele se adună ca la sfârșitul jocului; întoarce accesoriile deblocate
func claim(ms: Dictionary) -> Array:
	got[ms.id] = true; Save.add_points(ms.r); Save.store()
	return Save.new_unlocks.duplicate()

## ce s-a întâmplat la sfârșitul unui nivel sau al jocului
func level_cleared(sim) -> void:
	reach("niveluri", sim.level_idx + 1)
	if sim.two: add("doi")
	if not sim.was_hit: add("curat")
	if sim.beaten != "": add({"dragon": "dragon", "troll": "trol", "lion": "leu", "sphinx": "sfinx"}[sim.beaten])
	Save.store()
func world_saved(sim) -> void:
	add("lume")
	if sim.two and sim.winners.size() > 1: add("lume2")
	if sim.difficulty == 2: add("lumegreu")
	Save.store()
func reset() -> void: count = {}; done = {}; got = {}; toasts.clear()
