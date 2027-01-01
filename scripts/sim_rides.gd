extends "res://scripts/sim_snow.gd"
## Călătoriile: trei lumi au câte o bucată de drum pe care n-o faci pe jos. Merge singură înainte; tu sari sau zbori,
## stânga-dreapta te mută puțin. Hărțile sunt în rides.gd; în LEVELS sunt doar semnele V (urcarea) și v (coborârea).
##   gondola (Veneția) = una pentru toți; strut (savana) = fiecare cu al lui; zmeu (Marele Zid) = fiecare cu al lui
## La capăt, cine ține stânga o secundă lângă vehicul se întoarce la plecare. Monedele de aici nu se numără la stele.
const Rides := preload("res://scripts/rides.gd")
## w, h = cât lovește; dy = de unde începe față de rândul din hartă; brk = se sparge cu magie; kick = struțul îl dă la o parte
const RIDE_OBS := {
	"b": {w = 12, h = 12, dy = 10, brk = 1}, "G": {w = 34, h = 9, dy = 13, vx = -0.6}, "A": {w = 60, h = 34, dy = 0}, "r": {w = 26, h = 8, dy = 13},
	"k": {w = 14, h = 11, dy = 5, brk = 1}, "R": {w = 18, h = 15, dy = 1}, "e": {w = 36, h = 28, dy = -12}, "g": {w = 12, h = 10, dy = 6, kick = 1, brk = 1}, "s": {w = 12, h = 10, dy = 6, kick = 1, brk = 1},
	"H": {w = 12, h = 14, dy = 1}, "B": {w = 16, h = 9, dy = 3, vx = -0.6, brk = 1}, "f": {w = 7, h = 14, dy = 0}, "n": {w = 28, h = 13, dy = 1}, "o": {w = 10, h = 26, dy = -5},
}
const RIDE_INV := 80
const WATER_Y := 9.0 * T + 7
const SAND_Y := 9.0 * T
const SANDY := [Color("f5da7a"), Color("d9b04a")]

func ride_sp() -> float: return ride.def.sp * [0.88, 1.0, 1.12][difficulty]
## pune drumul călătoriei în hartă; obiectele rămân deoparte, în ride.src, ca să poată fi puse la loc
func ride_rooms(i: int, map: Array) -> Array:
	ride = null; var at: int = map[8].find("V")
	if not Rides.LIST.has(i) or at < 0: return map
	var def: Dictionary = Rides.LIST[i]
	ride = {def = def, kind = def.kind, at = at * T, end = (at + 1 + def.map[0].length()) * T, col = at + 1, mode = "wait", t = 0, x = 0.0, ox = 0.0, v = 0.0, src = [], obs = [], coins = [], back = 0}
	var out := []
	for y in map.size():
		var mid: String = def.map[y]
		for x in mid.length(): if not (mid[x] in ".#Cw"): ride.src.append({k = mid[x], x = x, y = y}); mid[x] = "."
		out.append(map[y].substr(0, at + 1) + mid + map[y].substr(at + 1))
	return out
func _ride_stock() -> void:
	ride.obs = []; ride.coins = []
	for s in ride.src:
		var px: float = (ride.col + s.x) * T; var py: float = s.y * T
		if s.k == "c": ride.coins.append({x = px + 4, y = py + 4, ph = s.x * 0.7}); continue
		var d: Dictionary = RIDE_OBS[s.k]; var x := px + (16 - mini(16, d.w)) / 2.0
		ride.obs.append({k = s.k, x = x, y = py + d.dy, ox = x, oy = py + d.dy, w = d.w, h = d.h, vx = d.get("vx", 0.0), y0 = py + d.dy, t = 0, dead = false, fly = 0.0, go = false, sq = 0})
func seat_x(p: Player) -> float: return 22.0 + (p.slot * 15 if players.size() > 1 else 6) if ride.kind == "gondola" else (-38.0 if p.slot else 0.0)
func _ride_start() -> void:
	var r: Dictionary = ride; r.mode = "run"; r.t = 0; r.x = float(r.at); r.ox = r.x; r.v = 0.0; r.back = 0; r.boat = {y = WATER_Y, oy = WATER_Y, v = 0.0, ox = 0.0, was = 0.0, ground = true, buf = 0, toss = false}
	_ride_stock(); sfx.append("start"); banner = 0
	if r.kind == "strut": sfx.append("coo")
	for p in players:
		p.vx = 0.0; p.vy = 0.0; p.laser = 0; p.storm = 0; p.charge = 0; p.tongue = 0; p.quake = 0; p.jump_buf = 0; p.running = false; p.face = 1; p.snow = 0
		p.rd = {y = 90.0 if r.kind == "zmeu" else SAND_Y, v = 0.0, ox = 0.0, ground = true, hov = 0, buf = 0, x0 = p.x, y0 = p.y}
		puff(p.x + 5, p.y + 6, 10, SPARK, 1.6)
func _ride_end() -> void:
	var r: Dictionary = ride; r.mode = "done"; r.t = 0; r.back = 0; score += 1000; sfx.append("yay"); sfx.append("heart")
	for p in players: p.x = r.end + 6 + p.slot * 14; p.safe_x = p.x; p.y = 9 * T - p.h; p.safe_y = p.y; p.vx = 0.0; p.vy = -3.0; p.on_ground = false; p.inv = maxi(p.inv, 60); puff(p.x + 5, p.y + 6, 14, SPARK, 2)
	float_text("+1000", r.end + 14, 90)
## înapoi la plecare, pentru cine a uitat ceva în prima parte a nivelului
func _ride_back() -> void:
	var r: Dictionary = ride; r.mode = "wait"; r.t = 0; r.back = 0; flash_t = 5; sfx.append("poof")
	for p in players: p.x = r.at - 20 - p.slot * 14; p.safe_x = p.x; p.y = 9 * T - p.h; p.safe_y = p.y; p.vx = 0.0; p.vy = 0.0; p.face = -1; p.ox = p.x; p.oy = p.y
	cam = maxf(0, r.at - W / 2); ocam = cam
func _ride_hurt(p: Player) -> void:
	if p.inv > 0 or p.gold > 0: return
	lives[p.slot] -= 1; was_hit = true; shake = 10; sfx.append("hurt"); p.inv = maxi(RIDE_INV, dif().inv)
	if p.kind == "pigeon": puff(p.x + 5, p.y + 6, 8, FEATHERS, 1.4)
	if lives[p.slot] <= 0: knock_out(p)
## în gondolă stau toți: dacă se lovește, plătește cel cu mai multe vieți
func _boat_hurt() -> void:
	if players.any(func(p): return p.inv > 0 or p.gold > 0): return
	var p: Player = players[0]
	for q in players: if lives[q.slot] > lives[p.slot]: p = q
	for q in players: if q != p: q.inv = maxi(RIDE_INV, dif().inv)
	_ride_hurt(p)
func _ride_break(o: Dictionary, pts := 100) -> void:
	o.dead = true; score += pts
	if pts: float_text(str(pts), o.x + o.w / 2.0, o.y - 6)
	sfx.append("stomp"); puff(o.x + o.w / 2.0, o.y + o.h / 2.0, 12, [Color("b07a4a"), Color("8a5a3a"), Color("e0b07a")] if o.k == "b" else (FEATHERS if o.k == "B" else [Color("5a9a3c"), Color("c9e07a"), Color.WHITE]), 2)

func _ride() -> void:
	if ride == null or secret: return
	var r: Dictionary = ride; r.t += 1; r.ox = r.x
	if r.mode == "wait":
		if players.any(func(p): return p.x > r.at): _ride_start()
		return
	if r.mode == "done": # malul: înapoi se merge numai cu vehiculul
		var hold := false
		for p in players:
			if p.x < r.end:
				p.x = r.end; p.vx = maxf(0, p.vx)
				if p.c.L and p.on_ground: hold = true
		r.back = r.back + 1 if hold else 0
		if r.back > 60: _ride_back()
		return
	r.v += (ride_sp() - r.v) * 0.04; r.x += r.v
	for o in r.obs:
		o.ox = o.x; o.oy = o.y
		if o.sq > 0: o.sq -= 1
		if o.dead or o.x > r.x + W or o.x < r.x - 200: continue
		o.t += 1; o.x += o.vx
		if o.fly:
			o.x += 5; o.y += o.fly; o.fly += 0.35
			if o.y > H + 20: o.dead = true
		if o.k == "B": o.y = o.y0 + sin(o.t * 0.06) * 14
		if o.k == "f": # racheta sfârâie întâi, ca s-o vezi, apoi urcă
			if not o.go and o.x < r.x + 190: o.go = true; o.t = 0; sfx.append("fuse")
			if not o.go: o.t = 0
			elif o.t > 26:
				o.y -= 2.6
				if o.y < 22: o.dead = true; sfx.append("zap"); puff(o.x + 3, o.y, 30, STORM + SPARK, 3)
	for b in bolts:
		for o in r.obs: if not o.dead and not o.fly and RIDE_OBS[o.k].has("brk") and b.life > 0 and hit(o, b.x - 4, b.y - 4, 8, 8): b.life = 0; _ride_break(o)
	if r.kind == "gondola":
		_ride_boat(r)
		if state != "play": return
	for p in players.duplicate():
		if p.out: continue
		var d: Dictionary = p.rd
		if p.inv > 0: p.inv -= 1
		if p.gold > 0: p.gold -= 1
		if p.cast_cd > 0: p.cast_cd -= 1
		if p.cast_t > 0: p.cast_t -= 1
		if p.c.MP: cast(p)
		p.charge = 0; p.face = 1; p.vx = 0.0; p.vy = 0.0; p.on_ground = true
		var tx: float; var ty: float
		if r.kind == "gondola": tx = r.x + r.boat.ox + seat_x(p); ty = r.boat.y - p.h - 1
		else:
			if r.kind == "strut": _ride_bird(r, p, d)
			else: _ride_kite(r, p, d)
			if state != "play": return
			if p.out: continue
			tx = r.x + d.ox + seat_x(p); ty = d.y - 19 - p.h if r.kind == "strut" else d.y
		# la urcare, fiecare alunecă la locul lui
		var k := minf(1, r.t / 24.0); p.x = d.x0 + (tx - d.x0) * k; p.y = d.y0 + (ty - d.y0) * k; p.safe_x = r.end + 8; p.safe_y = 9 * T - p.h
		for i in range(r.coins.size() - 1, -1, -1):
			var q: Dictionary = r.coins[i]
			if not (q.x < p.x + 16 and q.x + 8 > p.x - 6 and q.y < p.y + p.h + (2 if r.kind == "zmeu" else 20) and q.y + 8 > p.y - 4): continue
			r.coins.remove_at(i); get_coin(p, q.x, q.y)
	if r.x >= r.end - 24: _ride_end()

func get_coin(p: Player, x: float, y: float) -> void:
	coin_count += 1; score += 10; sfx.append("coin"); events.append("monede"); puff(x + 4, y + 4, 8, [Color("ffd93d"), Color.WHITE, Color("ffe98a")], 1.2)
	if coin_count <= coin_peak: return
	coin_peak = coin_count
	if coin_count % 30 == 0 and lives[p.slot] < dif().top: lives[p.slot] += 1; sfx.append("heart"); float_text("+1 VIAȚĂ", x + 4, y - 6)

func _ride_shift(o: Dictionary, l: bool, rr: bool, lo: float, hi: float) -> void:
	var w := hi if rr and not l else (lo if l and not rr else 0.0); o.ox += clampf((w - o.ox) * 0.08, -1.6, 1.6)
func _ride_boat(r: Dictionary) -> void:
	var b: Dictionary = r.boat; var any := func(k: String) -> bool: return players.any(func(p): return p.c[k])
	b.was = b.ox; b.oy = b.y
	_ride_shift(b, any.call("L"), any.call("R"), -40, 50)
	b.buf = 8 if any.call("JP") else maxi(0, b.buf - 1)
	if b.ground and b.buf > 0: b.v = -5.7; b.ground = false; b.buf = 0; sfx.append("jump"); sfx.append("splash"); puff(r.x + b.ox + 30, WATER_Y, 14, WATER, 2, 1.4)
	if not b.ground:
		b.v += 0.28 + (0.3 if b.v < 0 and not b.toss and not any.call("JH") else 0.0); b.y += b.v
		if b.y >= WATER_Y and b.v > 0: b.y = WATER_Y; b.v = 0.0; b.ground = true; b.toss = false; sfx.append("splash"); puff(r.x + b.ox + 30, WATER_Y, 20, WATER, 2.6, 1.6)
	else:
		b.y = WATER_Y + sin(frame * 0.12)
		if frame % 4 == 0: puff(r.x + b.ox + 2, WATER_Y + 2, 2, WATER, 1, 0.8)
	if r.t % 260 == 70: float_text(["O SOLE MIAU!", "LA LA LAAA!", "OAC-ACAPPELLA!"][(r.t / 260) % 3], r.x + b.ox + 60, b.y - 44)
	if r.t < 30: return
	var hull := Rect2(r.x + b.ox + 14, b.y - 5, 36, 9); var heads := Rect2(r.x + b.ox + 16, b.y - 17, 32, 12)
	for o in r.obs:
		if o.dead: continue
		if o.k == "r":
			if b.ground and hitr(hull, o): b.v = -7.4; b.ground = false; b.toss = true; sfx.append("super_frog"); puff(o.x + 13, o.y, 24, WATER, 3, 1.8)
		elif hitr(heads if o.k == "A" else hull, o):
			if o.k == "b": _ride_break(o, 0)
			_boat_hurt()
			if state != "play": return
func _ride_bird(r: Dictionary, p: Player, d: Dictionary) -> void:
	_ride_shift(d, p.c.L, p.c.R, -34, 50)
	d.buf = 7 if p.c.JP else maxi(0, d.buf - 1)
	if d.hov > 0: # după o cădere, struțul bate din aripi deasupra drumului
		d.hov -= 1; d.y += (100 - d.y) * 0.12; d.v = 0.0; d.ground = false
		if frame % 6 == 0: sfx.append("flap"); puff(p.x + 5, p.y + 24, 2, FEATHERS, 1)
		if d.hov > 40 or (not d.buf and d.hov > 0): return
		d.hov = 0
	if d.ground and d.buf > 0: d.v = -6.6; d.ground = false; d.buf = 0; sfx.append("jump")
	var g := ground_row(fl(r.x + d.ox + seat_x(p) + 5)); var was: float = d.y
	if d.ground and g < 0: d.ground = false
	if not d.ground:
		d.v += 0.36 + (0.4 if d.v < 0 and not p.c.JH else 0.0)
		if p.c.JH and d.v > 1.7: # plutește din aripi
			d.v = 1.7
			if frame % 9 == 0: sfx.append("flap")
		d.y += minf(d.v, 7)
		if d.v > 0 and was <= SAND_Y + 3 and d.y >= SAND_Y and g >= 0: d.y = SAND_Y; d.v = 0.0; d.ground = true; puff(p.x + 5, SAND_Y, 5, SANDY, 1, 0.5)
		if d.y > H + 30: d.hov = 90; d.y = H; p.inv = 0; _ride_hurt(p); return
	elif r.t % 9 == 0: sfx.append("step"); puff(r.x + d.ox + seat_x(p), SAND_Y, 2, SANDY, 0.8, 0.6)
	if r.t < 30: return
	var box := Rect2(p.x - 1, d.y - 18, 14, 17)
	for o in r.obs:
		if o.dead or o.fly or not hitr(box, o): continue
		if RIDE_OBS[o.k].has("kick"): o.fly = -5.0; o.vx = 0.0; score += 100; events.append("dusmani"); sfx.append("stomp"); float_text("POC! 100", o.x + 6, o.y - 10); puff(o.x + 6, o.y + 4, 8, SPARK, 2)
		elif o.k == "e" and d.v > 0 and was - o.y < 9: d.y = o.y; d.v = -8.0; d.ground = false; o.sq = 14; sfx.append("ribbit"); sfx.append("jump"); float_text("BOING!", o.x + 18, o.y - 8)
		else:
			if o.k == "k": _ride_break(o, 0)
			_ride_hurt(p)
			if state != "play" or p.out: return
func _ride_kite(r: Dictionary, p: Player, d: Dictionary) -> void:
	_ride_shift(d, p.c.L, p.c.R, -50, 70)
	d.v = clampf(d.v + (-0.17 if p.c.JH else 0.13), -2.3, 2.1); d.y += d.v
	if d.y < 26: d.y = 26.0; d.v = maxf(0, d.v)
	if d.y > H - 30: d.y = H - 30; d.v = -2.2; puff(p.x + 5, H - 12, 8, [Color.WHITE, Color("ffe9c8")], 1.6)   # norii de jos te aruncă înapoi
	if r.t < 30: return
	var box := Rect2(p.x + 1, p.y + 1, 8, p.h - 2)
	for o in r.obs:
		if o.dead or not hitr(box, o): continue
		if o.k == "o": o.dead = true; score += 200; r.v += 1.6; sfx.append("super_mitu"); float_text("200", o.x, o.y - 6); puff(p.x + 5, p.y + 6, 16, STORM, 2.4)
		else:
			_ride_hurt(p)
			if state != "play" or p.out: return
	if solid(fl(box.end.x), fl(box.end.y)) or solid(fl(box.end.x), fl(box.position.y)): _ride_hurt(p)
