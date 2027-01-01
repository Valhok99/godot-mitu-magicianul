extends "res://scripts/sim_sphinx.gd"
## Camerele în doi: când joacă și Mițu, și Gugu, în drum se adaugă câte o cameră cu o poartă care se deschide numai împreună.
## Singur, camerele nu există deloc. Dacă unul rămâne fără vieți, porțile se deschid singure.
##   parghie = Gugu zboară pe raft și trage pârghia
##   placi   = Mițu stă pe placa de jos și Gugu pe cea de pe raft, în același timp
##   cristal = Mițu aprinde cristalul cu magia, apoi pârghia lui Gugu iese din balonul de lumină
##   schimb  = Gugu ține poarta deschisă pentru Mițu, apoi Mițu o ține deschisă pentru Gugu
## Camera nouă = un rând aici: nivelul (de la 0) și [felul, cam pe unde vine: 0 = început, 1 = steag]
const DUO := {
	0: [["parghie", 0.45]], 1: [["placi", 0.5]], 2: [["cristal", 0.55]],
	4: [["schimb", 0.35], ["parghie", 0.7]], 5: [["cristal", 0.4], ["placi", 0.75]], 6: [["placi", 0.3], ["schimb", 0.7]],
	8: [["parghie", 0.3], ["cristal", 0.7]], 9: [["schimb", 0.4], ["placi", 0.75]], 10: [["cristal", 0.35], ["schimb", 0.7]],
	12: [["placi", 0.35], ["parghie", 0.7]], 13: [["schimb", 0.4], ["cristal", 0.7]], 14: [["cristal", 0.3], ["schimb", 0.65]],
}
# | = poartă, _ = raft; pe raft (la 4 blocuri de pământ) ajunge doar Gugu
const DUO_W := 15
const DUO_GATE := 9
const DUO_SHELF := 4
const DUO_OPEN := 36
const DUO_GRACE := 14
const DUO_HOLD := 30

## pune camerele în hartă; întoarce harta cea nouă (rânduri de text, ca în LEVELS)
func duo_rooms(i: int, map: Array) -> Array:
	duo = []
	if not two or not DUO.has(i): return map
	var fx: int = map[8].find("F"); var px: int = map[8].find("P")
	if fx < 0: return map
	var a0 := -1; var a1: int = map[8].find("v")   # nicio poartă în calea avalanșei
	for r in map: if a0 < 0: a0 = r.find("V")
	# locul bun: pământ neted de o parte și de alta, fără țepi sau blocuri lângă perete
	var fits := func(x: int) -> bool:
		if a0 >= 0 and x > a0 - 12 and x < a1 + 4: return false
		for k in range(x - 2, x + 2):
			if not (map[9][k] in "#C") or not (map[10][k] in "#C"): return false
			for y in 9: if SOLID.contains(map[y][k]) or map[y][k] == "^": return false
		return true
	var cuts := []
	for d in DUO[i]:
		var want := roundi(px + (fx - px) * d[1]); var bst := -1
		for x in range(px + 6, fx - 5):
			if fits.call(x) and not cuts.any(func(c): return absi(c.x - x) < 8) and (bst < 0 or absi(x - want) < absi(bst - want)): bst = x
		if bst >= 0: cuts.append({x = bst, kind = d[0]})
	cuts.sort_custom(func(a, b): return a.x < b.x)
	for n in cuts.size():
		var x: int = cuts[n].x + n * DUO_W; var gx := x + DUO_GATE; var kind: String = cuts[n].kind; var out := []
		for y in map.size():
			var row: String = map[y]; var mid := ".".repeat(DUO_W)
			if y >= 9: mid = row[x - 1].repeat(DUO_W)
			else:
				mid[DUO_GATE] = "|"
				if y == 5: for k in 3: mid[DUO_SHELF - 1 + k] = "_"
				if y == 7: for k in 3: mid[DUO_GATE + 2 + k] = "c"
				if y == 8: mid[1] = "f"; mid[DUO_W - 1] = "f"
			out.append(row.substr(0, x) + mid + row.substr(x))
		map = out
		var plate := func(tx: int, ty: int) -> Dictionary: return {x = tx * T, y = ty * T + 12, w = 16, h = 4, on = false}
		var sx := x + DUO_SHELF
		var r := {kind = kind, x0 = x, gx = gx, solved = false, open = 0, want = false, keep = 0, hold = 0, t = 0, plates = [], lever = null, gem = null}
		if kind in ["parghie", "cristal"]: r.lever = {x = sx * T, y = 4 * T, w = 16, h = 16, on = false}
		if kind == "cristal": r.gem = {x = gx * T - 14, y = 6 * T, w = 13, h = 15, on = false}
		if kind == "placi": r.plates = [plate.call(sx, 4), plate.call(gx - 2, 8)]
		if kind == "schimb": r.plates = [plate.call(sx, 4), plate.call(gx + 3, 8)]
		duo.append(r)
	return map

func duo_at(tx: int) -> bool: return duo.any(func(r): return tx >= r.x0 and tx < r.x0 + DUO_W)
func _duo_wall(r: Dictionary, on: bool) -> void:
	for y in 9: if tiles[y][r.gx] == ("." if on else "|"): tiles[y][r.gx] = "|" if on else "."
## e cineva chiar sub poartă? atunci nu coboară
func _duo_under(r: Dictionary) -> bool:
	return (players + enemies.filter(func(e): return e.alive)).any(func(o): return o.x < (r.gx + 1) * T + 1 and o.x + o.w > r.gx * T - 1)
func _duo_solve(r: Dictionary, alone := false) -> void:
	r.solved = true; r.want = true; sfx.append("yay")
	if alone: return
	sfx.append("heart"); score += 300; float_text("300", r.gx * T + 8, 5 * T); puff(r.gx * T + 8, 6 * T, 22, SPARK, 2.4, 1.4)

func _duo() -> void:
	for r in duo:
		r.t += 1
		if r.solved: pass   # rămâne deschisă
		elif players.size() < 2: _duo_solve(r, true)
		else:
			for pl in r.plates:
				var on := players.any(func(p): return p.on_ground and p.x + p.w > pl.x + 1 and p.x < pl.x + pl.w - 1 and absf(p.y + p.h - (pl.y + pl.h)) < 2)
				if on and not pl.on: sfx.append("bump")
				pl.on = on
			if r.gem and not r.gem.on and _duo_magic(r.gem):
				r.gem.on = true; sfx.append("magic"); sfx.append("charged"); puff(r.gem.x + 6, r.gem.y + 7, 16, SPARK, 2); puff(r.lever.x + 8, r.lever.y + 6, 16, STORM, 1.8)
			if r.lever and (not r.gem or r.gem.on) and players.any(func(p): return hit(p, r.lever.x, r.lever.y, 16, 16)): r.lever.on = true; sfx.append("stomp"); _duo_solve(r)
			if r.kind == "placi":
				if r.plates.all(func(p): return p.on):
					r.hold += 1
					if r.hold % 10 == 0: sfx.append("zap")
					if r.hold >= DUO_HOLD: _duo_solve(r)
				else: r.hold = 0
			if r.kind == "schimb":
				r.keep = DUO_GRACE if r.plates.any(func(p): return p.on) else maxi(0, r.keep - 1)
				r.want = r.keep > 0
				if players.all(func(p): return p.x > (r.gx + 1) * T): _duo_solve(r)
		if r.want and r.open < DUO_OPEN:
			if r.open % 8 == 0: sfx.append("gate")
			r.open += 1
			if r.open == DUO_OPEN / 2: _duo_wall(r, false)
		elif not r.want and r.open > 0 and (r.open > DUO_OPEN / 2 or not _duo_under(r) or tiles[8][r.gx] == "|"):
			r.open -= 1
			if r.open == DUO_OPEN / 2 - 1: _duo_wall(r, true); sfx.append("stomp")

## cristalul se aprinde de la steaua, laserul sau petalele lui Mițu (ori de la limba broscoiului); penele lui Gugu nu ajung
func _duo_magic(g: Dictionary) -> bool:
	for b in bolts: if not b.feather and hit(g, b.x - 4, b.y - 4, 8, 8): bolts.erase(b); return true
	if petals.any(func(q): return hit(g, q.x - 2, q.y - 2, 4, 4)): return true
	return players.any(func(p): return (p.laser > 0 and hitr(laser_box(p), g)) or (p.tongue > 0 and hit(g, p.x + p.w if p.face > 0 else p.x - 32, p.y, 32, 10)))

## ce trebuie făcut acum, scris sus pe ecran cât timp sunteți lângă poartă
func duo_hint() -> String:
	for r in duo:
		if r.solved or not players.any(func(p): return p.x > r.x0 * T - 16 and p.x < (r.x0 + DUO_W) * T): continue
		match r.kind:
			"parghie": return "GUGU, ZBOARĂ PE RAFT LA PÂRGHIE!"
			"cristal": return "GUGU, PÂRGHIA E LIBERĂ! ZBOARĂ LA EA!" if r.gem.on else ("BROSCOI, SARI ȘI ATINGE CRISTALUL CU LIMBA!" if p1_kind == "frog" else "MIȚU, SARI ȘI LOVEȘTE CRISTALUL CU MAGIA!")
			"placi": return "STAȚI AMÂNDOI PE PLĂCI, UNUL SUS ȘI UNUL JOS!"
		return "ACUM ȚINE-I POARTA PRIETENULUI: STAI PE PLACĂ!" if players.any(func(p): return p.x > (r.gx + 1) * T) else "GUGU, STAI PE PLACA DE SUS CÂT TRECE PRIETENUL!"
	return ""
