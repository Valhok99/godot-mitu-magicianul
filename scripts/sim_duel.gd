extends "res://scripts/sim_race.gd"
## Mițu contra Gugu: trei jocuri scurte pe o arenă cât ecranul: monede, ultimul pe platformă, peștele de aur.
## Aici nu sunt vieți și nici dușmani: magia, limba și săriturile în cap îl amețesc pe celălalt.
const DUEL_T := 60 * 60        # o rundă ține un minut, iar prelungirea cel mult 30 de secunde
const DUEL_EXTRA := 30 * 60
const DUEL_HEARTS := 3
const FISH_G := 0.12
## arenele au exact un ecran (20 x 11) și sunt simetrice, ca nimeni să nu aibă avantaj
const DUELS := [
	{id = "monede", n = "VÂNĂTOAREA DE MONEDE", rule = "CINE STRÂNGE MAI MULTE MONEDE?", tip = "LOVEȘTE-L PE CELĂLALT ȘI ÎI SAR 3 MONEDE DIN BUZUNAR!", worlds = [0, 4, 8, 13], map = [
		"....................", "....................", "....................", "........CCCC........", "....................",
		"...CCCC......CCCC...", "........CCCC........", "....................", ".b.f....f..f....f.b.", "####################", "####################"]},
	{id = "platforma", n = "ULTIMUL PE PLATFORMĂ", rule = "CINE RĂMÂNE ULTIMUL SUS?", tip = "BLOCURILE CARE TREMURĂ CAD. ÎMPINGE-L CU MAGIA!", worlds = [3, 11, 7, 15], map = [
		"....................", "....................", "....................", "....................", "....................",
		"....CCC......CCC....", "....................", "....................", "..################..", "....................", "...................."]},
	{id = "peste", n = "PRINDE PEȘTELE", rule = "PRINDE PEȘTELE ȘI DU-L ÎN GĂLEATA TA!", tip = "CINE E LOVIT SCAPĂ PEȘTELE DIN BRAȚE.", worlds = [5, 13, 1, 9], map = [
		"....................", "....................", "....................", "....................", "....CC........CC....",
		"....................", "........CCCC........", "....................", "...f............f...", "######wwwwwwww######", "######wwwwwwww######"]},
]
const POND := [6.0 * T, 14.0 * T]
const CTL_OFF := {"L": false, "R": false, "RUN": false, "JH": false, "JP": false, "MH": false, "MP": false}

## only = -1: toate cele trei runde; altfel doar jocul ales
func start_duel(only: int, kind: String) -> void:
	p1_kind = kind; var won := [0, 0]
	clear_modes(); two = true; duel = {list = [0, 1, 2] if only < 0 else [only], i = 0, won = won}; duel_round()
func duel_round() -> void:
	var keep: Dictionary = duel; clear_modes(); duel = keep
	var k: int = duel.list[duel.i]; var g: Dictionary = DUELS[k]
	duel.merge({k = k, g = g, t = DUEL_T, extra = false, wait = 0, ready = [false, false], pts = [DUEL_HEARTS, DUEL_HEARTS] if k == 1 else [0, 0], res = {}, fallen = [], out = {}, next = 60, fish = {}, spawn = 0}, true)
	level_idx = g.worlds.pick_random(); tiles = g.map.map(func(r): return Array(r.split(""))); lw = 20
	banner = 0; score = 0; coin_count = 0; coin_peak = 0; sky.wait = 1 << 40
	players = [_new_player(56, 0, p1_kind, 0), _new_player(W - 66, 0, "pigeon", 1)]
	# ca să fie cinstit: Mițu are dublă săritură, iar Gugu bate mai tare din aripi (pe platformă nu, acolo îl ajută planatul)
	for p in players: p.y = (8 if k == 1 else 9) * T - p.h; p.oy = p.y; p.face = -1 if p.slot else 1; p.candy = p.slot == 0; p.wings = p.slot == 1 and k != 1
	if k == 0: for i in 8: _duel_coin()
	state = "play"; sfx.append("start")

## pe rând, câte un pas fiecare e primul la socoteală: nici la mustață nu câștigă mereu același
func _turn() -> Array: return players.duplicate() if frame % 2 else [players[1], players[0]]
func _bubble(p: Player, x: float) -> void:
	p.bub = 50; p.x = x; p.y = 22.0; p.ox = x; p.oy = 22.0; p.vx = 0.0; p.vy = 0.0; p.stun = 0; p.inv = 110; p.jump_buf = 0; p.tongue = 0; p.on_ground = false; p.running = false
func _duel_hit(q: Player, dir: int) -> bool:
	if q.inv > 0 or q.bub > 0 or not duel.res.is_empty(): return false
	q.stun = 32; q.inv = 85; q.vx = dir * (4.6 if duel.k == 1 else 3.4); q.vy = -3.0; q.on_ground = false; q.tongue = 0
	sfx.append("hurt"); shake = maxi(shake, 5); puff(q.x + 5, q.y + 4, 8, FEATHERS if q.slot else SPARK, 1.6)
	if duel.k == 0:
		var n := mini(3, duel.pts[q.slot]); duel.pts[q.slot] -= n
		for i in n: coins.append({x = q.x + 1, y = q.y - 4, ph = i * 2.0, vx = dir * -0.6 + (i - 1) * 1.3, vy = -4.2 - randf(), life = 420, lock = 26})
		if n: float_text("-%d" % n, q.x + 5, q.y - 8)
	var f: Dictionary = duel.fish
	if f.get("by") == q and q: f.by = null; f.mode = "loose"; f.x = q.x + 5; f.y = q.y - 4; f.vx = dir * 1.6; f.vy = -4.0; f.lock = 22; f.t = 0; float_text("HOPA!", q.x + 5, q.y - 12)
	return true
func _duel_hits() -> void:
	for i in range(bolts.size() - 1, -1, -1):
		var b: Dictionary = bolts[i]; var q := other(b.owner)
		if q and q.bub <= 0 and hit(q, b.x - 4, b.y - 4, 8, 8):
			if _duel_hit(q, int(signf(b.vx))): puff(b.x, b.y, 8, FEATHERS if b.feather else SPARK, 1.4)
			bolts.remove_at(i)
	var a: Player = players[0]; var o: Player = players[1]
	if a.tongue > 0 and not a.tongue_hit and hit(o, a.x + a.w if a.face > 0 else a.x - a.tongue_reach, a.y + 3, a.tongue_reach, 5): a.tongue_hit = _duel_hit(o, a.face)
	# săritura în cap: cel de sus ricoșează, cel de jos vede stele
	for p in _turn():
		var q := other(p)
		if p.bub > 0 or p.stun > 0 or q.inv > 0 or p.vy <= q.vy or p.vy <= 0.5 or not hit(p, q.x, q.y, q.w, q.h) or p.y + p.h - q.y > 7 + p.vy: continue
		if _duel_hit(q, 1 if q.x > p.x else -1):
			q.vy = 0.0; p.vy = -6.0 if p.c.JH else -4.5; p.squash_v = 0.06; sfx.append("stomp")
			if p.slot: p.flaps = 2
			else: p.air_jumps = 1
		break
## căderea în gol sau în apă
func duel_fall(p: Player, water: bool) -> void:
	if p.bub > 0: return
	if water: sfx.append("splash"); puff(p.x + 5, p.y + p.h, 14, WATER, 1.6, 1.6)
	else: sfx.append("hurt")
	shake = 8
	if not duel.res.is_empty(): p.vy = 0.0; p.y = H + 30; return
	if duel.k == 1:
		duel.pts[p.slot] -= 1; duel.fallen.append(p.slot); _bubble(p, 200 if p.slot else 110)
		if not duel.extra: float_text("-1", p.x + 5, 40)
	else:
		if duel.fish.get("by") == p: _fish_back()
		_bubble(p, W - 66 if p.slot else 56.0)

# ---------- runda 1: monede
func _duel_coin(rain := false) -> void:
	if rain: coins.append({x = 8 + randf() * (W - 24), y = 18.0, ph = randf() * 6, vx = 0.0, vy = 0.5, life = 360, lock = 0}); return
	for k in 40:
		var x := randi() % 20; var y := 2 + randi() % 7
		if tiles[y][x] != "." or not [1, 2, 3].any(func(d): return solid(x, y + d)): continue
		var c := {x = x * T + 4.0, y = y * T + 4.0, ph = x * 0.7}
		if coins.any(func(q): return absf(q.x - c.x) < 14 and absf(q.y - c.y) < 14) or players.any(func(p): return Vector2(p.x - c.x, p.y - c.y).length() < 40): continue
		coins.append(c); return
func _duel_coins() -> void:
	var end: bool = not duel.extra and duel.t < 600   # în ultimele 10 secunde plouă cu monede
	if not duel.extra:
		duel.spawn -= 1
		if duel.spawn <= 0:
			duel.spawn = 14 if end else 34
			if end: _duel_coin(true)
			elif coins.size() < 10: _duel_coin()
	if end and duel.t == 599: float_text("PLOAIE DE MONEDE!", W / 2, 50); sfx.append("yay")
	for i in range(coins.size() - 1, -1, -1):
		var c: Dictionary = coins[i]
		if c.has("vy"):
			if c.lock > 0: c.lock -= 1
			c.life -= 1
			if c.life <= 0: coins.remove_at(i); continue
			var o := {x = c.x, y = c.y, w = 8.0, h = 8.0, vx = c.vx, vy = minf(c.vy + 0.2, 3.2), on_ground = false}; var v: float = o.vy
			if move_x(o): o.vx = -c.vx * 0.6
			move_y(o)
			if o.on_ground: o.vy = -v * 0.5 if v > 1.2 else 0.0; o.vx *= 0.7
			c.x = o.x; c.y = o.y; c.vx = o.vx; c.vy = o.vy
			if c.lock > 0: continue
		var who := _turn().filter(func(p): return p.bub <= 0 and p.stun <= 0 and hit(p, c.x, c.y, 8, 8))
		if who.is_empty(): continue
		# dacă ajung amândoi deodată, o ia cel mai apropiat
		var p: Player = who[0]
		if who.size() > 1 and absf(who[1].x - c.x) < absf(p.x - c.x): p = who[1]
		coins.remove_at(i); duel.pts[p.slot] += 1; sfx.append("coin"); puff(c.x + 4, c.y + 4, 6, [Color("ffd93d"), Color.WHITE, Color("ffe98a")], 1.2)

# ---------- runda 2: ultimul pe platformă (duel.out = dalele care tremură sau au căzut; level_view le desenează separat)
func _duel_tile(c: Vector2i, on: bool) -> void: tiles[c.y][c.x] = DUELS[1].map[c.y][c.x] if on else "."
func _duel_platform() -> void:
	var out: Dictionary = duel.out; var e: float = 1.0 if duel.extra else 1 - duel.t / float(DUEL_T); var cells := []   # e = 0 la început, 1 la sfârșit
	for y in 11: for x in 20: if solid(x, y) and not out.has(Vector2i(x, y)): cells.append(Vector2i(x, y))
	duel.next -= 1
	if duel.next <= 0 and cells.size():
		duel.next = 9 if duel.extra else roundi(62 - 40 * e)
		# aproape jumătate dintre blocuri tremură chiar sub picioarele cuiva: nu poți sta pe loc
		var p: Player = players.pick_random(); var at := Vector2i(fl(p.x + 5), fl(p.y + p.h + 2))
		var c: Vector2i = at if randf() < 0.45 and p.inv <= 60 and at in cells else cells.pick_random()
		out[c] = {t = 0, warn = roundi(56 - 20 * e), py = 0.0, v = 0.0}
	for c in out.keys():
		var o: Dictionary = out[c]; o.t += 1
		if o.t == o.warn: _duel_tile(c, false); sfx.append("drop"); puff(c.x * T + 8, c.y * T + 14, 5, [Color("a89ec0"), Color("8f86aa")], 1)
		if o.t > o.warn: o.v += 0.3; o.py += o.v
		if not duel.extra and o.t > o.warn + 260 + 160 * e and not players.any(func(p): return hit(p, c.x * T - 2, c.y * T, T + 4, T)): _duel_tile(c, true); out.erase(c); puff(c.x * T + 8, c.y * T + 8, 6, SPARK, 1)
	# cine coboară din balon are mereu pământ sub el
	if not duel.extra: for p in players: if p.bub > 0: for x in range(fl(p.x + 5) - 1, fl(p.x + 5) + 2): if out.has(Vector2i(x, 8)): _duel_tile(Vector2i(x, 8), true); out.erase(Vector2i(x, 8))
	if duel.fallen.size():
		var a: int = duel.pts[0]; var b: int = duel.pts[1]
		if duel.extra: duel_end(-1 if duel.fallen.size() > 1 else 1 - duel.fallen[0])
		elif a <= 0 or b <= 0: duel_end(-1 if a <= 0 and b <= 0 else (1 if a <= 0 else 0))
		duel.fallen = []

# ---------- runda 3: peștele de aur
func _fish_back() -> void:
	var f: Dictionary = duel.fish; f.by = null; f.mode = "swim"; f.t = 0; f.x = POND[0] + 16 + randf() * (POND[1] - POND[0] - 32); f.y = 9.0 * T + 10; sfx.append("splash"); puff(f.x, 9 * T + 6, 8, WATER, 1.3, 1.4)
func _duel_fish() -> void:
	if duel.fish.is_empty(): duel.fish = {mode = "swim", t = -20, x = W / 2, y = 9.0 * T + 10, ox = W / 2, oy = 9.0 * T + 10, vx = 0.0, vy = 0.0, by = null, lock = 0}
	var f: Dictionary = duel.fish; f.t += 1; f.ox = f.x; f.oy = f.y
	if f.lock > 0: f.lock -= 1
	if f.by:
		var p: Player = f.by; f.x = p.x + 5; f.y = p.y - 5; f.vx = p.face
		if p.stun <= 0 and hit(p, W - 30 if p.slot else 0.0, 7 * T, 30, 2 * T):
			duel.pts[p.slot] += 1; sfx.append("heart"); sfx.append("yay"); float_text("+1", p.x + 5, p.y - 14); puff(W - 14 if p.slot else 14.0, 8 * T, 16, SPARK + WATER, 2, 1.5)
			p.vy = -3.0; f.by = null; f.mode = "swim"; f.t = -40; f.x = POND[0] + 20 + randf() * 88; f.y = 9.0 * T + 10
		return
	if f.mode == "swim": # bulele arată de unde o să sară
		if f.t > 10 and f.t % 7 == 0: puff(f.x + (randf() - 0.5) * 8, 9 * T + 7, 1, WATER, 0.6, 1.4)
		if f.t > 48: f.mode = "leap"; f.vy = -(4.3 + randf() * 0.9); f.vx = (POND[0] + 14 + randf() * (POND[1] - POND[0] - 28) - f.x) / (-2 * f.vy / FISH_G); sfx.append("splash"); puff(f.x, 9 * T + 6, 10, WATER, 1.5, 1.8)
		return
	if f.mode == "leap":
		f.vy += FISH_G; f.x += f.vx; f.y += f.vy
		if f.vy > 0 and f.y > 9 * T + 8: _fish_back(); return
	else: # scăpat pe jos: se zbate și sare singur înapoi spre apă
		var o := {x = f.x - 5, y = f.y - 3, w = 10.0, h = 7.0, vx = f.vx, vy = minf(f.vy + 0.25, 4), on_ground = false}
		if move_x(o): o.vx = -f.vx * 0.5
		move_y(o)
		if o.on_ground:
			o.vx *= 0.6
			if f.t % 24 == 0:
				o.vy = -2.0; sfx.append("flop")
				if f.t > 200: o.vx = signf(W / 2 - f.x) * 1.8
		f.x = o.x + 5; f.y = o.y + 3; f.vx = o.vx; f.vy = o.vy
		if in_water(o): _fish_back(); return
	if f.lock > 0: return
	var who := _turn().filter(func(p): return p.bub <= 0 and p.stun <= 0 and hit(p, f.x - 8, f.y - 6, 16, 12))
	if who.size():
		var p: Player = who[0]
		if who.size() > 1 and absf(who[1].x + 5 - f.x) < absf(p.x + 5 - f.x): p = who[1]
		f.by = p; sfx.append("coin"); puff(f.x, f.y, 8, WATER, 1.4)

# ---------- mersul rundei
func _duel() -> void:
	if flash_t > 0: flash_t -= 1
	if duel.ready[0] and duel.ready[1] and duel.wait > 0:
		duel.wait -= 1
		if duel.wait % 45 == 0:
			if duel.wait: sfx.append("tick")
			else: sfx.append("start"); sfx.append("coo")
	var live: bool = duel.ready[0] and duel.ready[1] and duel.wait <= 0
	for p in _turn():
		var real: Dictionary = p.c; var carry: bool = duel.fish.get("by") == p
		if not live and not duel.ready[p.slot] and real.JP:
			duel.ready[p.slot] = true; p.vy = -4.0; p.on_ground = false; sfx.append("coo" if p.slot else "yay")
			if duel.ready[1 - p.slot]: duel.wait = 135
		if p.bub > 0:
			p.bub -= 1; p.y = 22 + sin(frame * 0.1) * 2; p.inv = maxi(p.inv, 60); p.on_ground = false
			p.x = clampf(p.x + (-1.2 if real.L else 0.0) + (1.2 if real.R else 0.0), 2, W - 12)
			if duel.k != 1: p.x = maxf(W - 90, p.x) if p.slot else minf(80, p.x)
			if p.bub == 0: p.vy = 0.0; p.flaps = 2; sfx.append("poof"); puff(p.x + 5, p.y + 6, 12, WATER, 1.6)
			continue
		# amețit = nu asculți de nicio tastă; cu peștele în brațe nu fugi și nu arunci magie
		if not live or p.stun > 0: p.c = CTL_OFF.duplicate()
		elif carry: p.c = real.duplicate(); p.c.RUN = false; p.c.MP = false; p.c.MH = false
		if carry: p.vx = clampf(p.vx, -1.35, 1.35)
		update_player(p); spring(p); p.c = real; p.charge = 0   # fără atacuri super la duel
		if p.stun > 0: p.stun -= 1
		if p.y < 0: p.y = 0.0; p.vy = maxf(0, p.vy)
	if not live: return
	_bolts(); update_tongue(players[0]); _duel_hits(); duel.t -= 1
	match duel.k:
		0: _duel_coins()
		1: _duel_platform()
		_: _duel_fish()
	if not duel.res.is_empty(): return
	var a: int = duel.pts[0]; var b: int = duel.pts[1]
	if duel.extra:
		if duel.k != 1 and a != b: duel_end(0 if a > b else 1)
		elif duel.t <= 0: duel_end(-1)
		return
	if duel.t > 0:
		if duel.t <= 600 and duel.t % 60 == 0: sfx.append("tick2" if duel.t <= 180 else "tick")
		return
	if a != b: duel_end(0 if a > b else 1); return
	# egalitate: prelungire, iar următorul punct câștigă
	duel.extra = true; duel.t = DUEL_EXTRA; flash_t = 4; sfx.append("charged"); float_text("CADE TOT!" if duel.k == 1 else "URMĂTORUL PUNCT CÂȘTIGĂ!", W / 2, 60)
	if duel.k == 0: coins = [{x = W / 2 - 4, y = 30.0, ph = 0.0}]
	if duel.k == 1: duel.pts = [1, 1]
func duel_end(w: int) -> void:
	duel.res = {w = w, t = 0}; state = "duelEnd"; bolts.clear(); sfx.append("clear")
	if w >= 0: duel.won[w] += 1; duel_wins[w] += 1
	if w == 1: sfx.append("coo")
	if duel.k == 1: for c in duel.out: _duel_tile(c, true)
	duel.out = {}
	for p in players:
		p.vx = 0.0; p.stun = 0; p.inv = 0; p.tongue = 0; p.bub = 0; var floor_y: float = (8 if duel.k == 1 else 9) * T - p.h
		if p.y > floor_y or p.y < 30: p.x = W - 66 if p.slot else 56.0; p.y = floor_y; p.ox = p.x; p.oy = p.y
func duel_last() -> bool: return duel.i == duel.list.size() - 1
## după rundă: câștigătorul sare de bucurie, celălalt plânge
func duel_cheer() -> void:
	var r: Dictionary = duel.res; r.t += 1
	for p in players:
		if r.w != 1 - p.slot and p.on_ground and (r.t + p.slot * 20) % 40 == 0: p.vy = -3.5; p.squash_v = 0.06
		p.vy = minf(p.vy + GRAV, MAXFALL); move_y(p); spring(p)
		if r.w == p.slot and r.t % 12 == 0: puff(p.x + 5, p.y - 4, 3, FEATHERS if p.slot else SPARK, 1.2)
		if r.w == 1 - p.slot and r.t % 24 == 0: puff(p.x + 5, p.y + 3, 2, WATER, 0.8)
