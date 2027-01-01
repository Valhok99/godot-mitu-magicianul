extends "res://scripts/sim_play.gd"
## Dușmanii fiecărei lumi.
## liliacul (castel) coboară și urcă în valuri: treci pe sub el când e sus
## porumbelul hoț (Paris, Veneția) nu ia vieți, ci monede: lovește-l cât fuge și le primești înapoi
## bulgărele de zăpadă (Alpi) se rostogolește spre tine: sari peste el, sari pe el sau sparge-l cu magie
## maimuța (Asia) aruncă bețe de bambus în arc
## scorpionul (Africa) înțeapă în față; pe el poți sări doar cât are coada înfiptă în pământ

const FOES := {"u": "bat", "p": "thief", "z": "snow", "M": "monkey", "s": "scorp"}
const LOOT := 5            # câte monede fură porumbelul
const COIN_COL := [Color("ffd93d"), Color("fff2a8"), Color.WHITE]

func new_enemy(c: String, x: int, y: int) -> void:
	var e := Enemy.new(); e.x = x * T + 2; e.y = y * T + 6; e.t = 30 + (x * 13) % 60; e.kind = FOES.get(c, "")
	match e.kind:
		"bat": e.y = y * T; e.mode = "hang"
		"thief": e.y = y * T; e.mode = "idle"; e.t = 20
		"snow": e.x -= 1; e.w = 14; e.h = 14; e.y = y * T + 2; e.mode = "nap"
		"monkey": e.h = 12; e.y = y * T + 4; e.mode = "sit"; e.t = 50
		"scorp": e.mode = "walk"; e.t = 0
	e.hx = e.x; e.hy = e.y; e.ox = e.x; e.oy = e.y; enemies.append(e)

func foe_sp() -> float: return dif().sp / 1.1          # 1 pe NORMAL
func foe_wait(n: int) -> int: return roundi(n * dif().wait / 70.0)
## gravitație și ziduri; întoarce true dacă a dat de un zid
func _foe_walk(e: Enemy) -> bool:
	e.vy = minf(e.vy + GRAV, MAXFALL)
	var wall := move_x(e); move_y(e)
	if e.y > height() + 30: e.alive = false; e.squish = 0
	elif in_water(e): e.alive = false; e.squish = 0; puff(e.x + 6, e.y + 8, 10, WATER, 1.4, 1.4)
	return wall
func _foe_safe(e: Enemy, d: int) -> bool:
	var lx := fl(e.x + e.w / 2 + d * 10); var gy := fl(e.y + e.h + 2)
	return solid(lx, gy) and not solid(lx, gy - 1) and tile_at(lx, gy - 1) != "^"

func _bat(e: Enemy, p: Player) -> void:
	match e.mode:
		"hang": if absf(p.x - e.x) < (170 if race else 76): e.mode = "wake"; e.t = 26; sfx.append("bat")
		"wake":
			e.t -= 1
			if e.t <= 0: e.mode = "fly"; e.dir = -1 if p.x < e.x else 1
		_:
			e.ph += 0.045 * foe_sp(); e.x += e.dir * 0.9 * foe_sp()
			if absf(e.x - e.hx) > 60: e.dir = -1 if e.x > e.hx else 1
			# jos aproape de pământ, sus cât să treci pe sub el
			e.y = e.hy + (1 - cos(e.ph)) / 2 * maxf(0, 9 * T - 15 - e.hy)

func _thief(e: Enemy, p: Player) -> void:
	var dx := p.x - e.x; var dy := p.y - e.y; var run: float = race.v if race else 0.0   # în cursă zboară odată cu alergătorul
	match e.mode:
		"idle":
			e.vx = cos(frame * 0.03 + e.hy) * 0.7; e.dir = -1 if e.vx < 0 else 1; e.vy = sin(frame * 0.08) * 0.3 + (e.hy - e.y) * 0.03
			e.x += (e.hx - e.x) * 0.02
			if e.t > 0: e.t -= 1
			elif absf(dx) < 105 and p.inv <= 0: e.mode = "dive"; e.t = 85; sfx.append("coo")
		"dive":
			var d := maxf(1.0, Vector2(dx, dy).length()); var sp := 1.75 * foe_sp()
			e.vx += (dx / d * sp + run - e.vx) * 0.07; e.vy += (dy / d * sp - e.vy) * 0.07; e.dir = -1 if dx < 0 else 1
			e.t -= 1
			if e.t <= 0: e.mode = "flee" if race else "rise"
		"rise":
			e.vx *= 0.95; e.vy += (-1.1 - e.vy) * 0.06
			if e.y <= e.hy: e.mode = "idle"; e.t = foe_wait(80); e.hx = e.x
		_: # fuge cu prada, destul de încet cât să-l mai prinzi cu o stea
			e.vx += (e.dir * 1.3 + run - e.vx) * 0.06; e.vy += (-0.55 - e.vy) * 0.06
			if e.y < -16: e.alive = false; e.squish = 0
	e.x += e.vx; e.y += e.vy

func _snow(e: Enemy, p: Player) -> void:
	var dx := p.x - e.x
	match e.mode:
		"nap": if absf(dx) < 135: e.mode = "wake"; e.t = 34
		"wake":
			if e.t % 8 == 0: sfx.append("rumble")
			e.t -= 1
			if e.t <= 0: e.mode = "roll"; e.dir = -1 if dx < 0 else 1
		_:
			e.vx = e.dir * minf(1.65 * foe_sp(), absf(e.vx) + 0.04); e.roll += e.vx
			if e.on_ground and frame % 5 == 0: puff(e.x + 7 - e.dir * 5, e.y + 13, 1, FOE_COL.snow.slice(0, 2), 0.7, 0.6)
	if _foe_walk(e) and e.mode == "roll": e.alive = false; e.squish = 0; sfx.append("bump"); puff(e.x + 7, e.y + 7, 18, FOE_COL.snow, 2.2, 1.4)

func _monkey(e: Enemy, p: Player) -> void:
	var dx := p.x + 5 - (e.x + 6)
	if absf(dx) > 4: e.dir = -1 if dx < 0 else 1
	if e.mode == "sit":
		if absf(dx) < 150:
			e.t -= 1
			if e.t <= 0: e.mode = "aim"; e.t = 30; sfx.append("monkey")
	else:
		e.t -= 1
		if e.t <= 0:
			# 51 de pași în aer: bățul cade unde erai când l-a aruncat
			fireballs.append({k = "bamboo", x = e.x + 6, y = e.y - 6, ox = e.x + 6, oy = e.y - 6, vx = e.dir * 1.2 if race else clampf(dx / 51, -2.6, 2.6), vy = -3.4, life = 200, grav = 0.14})
			e.mode = "sit"; e.t = foe_wait(95) + randi() % 30; sfx.append("throw")
	_foe_walk(e)

func _scorp(e: Enemy, p: Player) -> void:
	var dx := p.x + 5 - (e.x + 6)
	if e.t > 0: e.t -= 1
	if e.mode == "walk":
		if e.on_ground and not _foe_safe(e, e.dir): e.dir = -e.dir
		e.vx = 0.0 if e.on_ground and not _foe_safe(e, e.dir) else e.dir * 0.45 * foe_sp()
		if e.t <= 0 and absf(dx) < 38 and absf(p.y + p.h - e.y - e.h) < 34: e.mode = "aim"; e.t = foe_wait(26); e.dir = -1 if dx < 0 else 1; sfx.append("aim")
	else: e.vx = 0.0
	if e.mode == "aim" and e.t <= 0: e.mode = "strike"; e.t = 7; sfx.append("sting")
	elif e.mode == "strike":
		for q in players.duplicate():
			if not q.out and hit(q, e.x - 13 if e.dir < 0 else e.x + e.w, e.y - 4, 13, 14):
				hurt(q, e.x + 6)
				if state != "play": return
		if e.t <= 0: e.mode = "stuck"; e.t = foe_wait(85); sfx.append("bump"); puff(e.x + 6 + e.dir * 14, e.y + 9, 6, [Color("ecc888"), Color("d9a860")], 1.2)
	elif e.mode == "stuck" and e.t <= 0: e.mode = "walk"; e.t = foe_wait(50)
	var want := 1.0 if e.mode in ["strike", "stuck"] else (-0.25 if e.mode == "aim" else 0.0)
	e.tail += (want - e.tail) * (0.45 if want == 1.0 else 0.15)
	_foe_walk(e)

func _foe_stomp(e: Enemy, q: Player) -> void:
	if e.kind == "snow": # săritura pe el doar te aruncă mai sus
		q.y = e.y - q.h; q.vy = -6.4 if q.c.JH else -4.6; sfx.append("bump"); puff(e.x + 7, e.y, 5, FOE_COL.snow, 1.2, 0.8)
	elif e.kind == "scorp" and e.mode != "stuck": hurt(q, e.x + 6); return   # acul e sus: cine sare pe el se înțeapă
	else: kill_enemy(e); q.vy = -6.0 if q.c.JH else -4.0
	q.squash_v = 0.06
	if q.kind == "pigeon": q.flaps = 2
func _foe_touch(e: Enemy) -> void:
	for q in players.duplicate():
		if q.out or not e.alive or not hit(q, e.x, e.y, e.w, e.h): continue
		if q.vy > 0 and q.y + q.h - e.y < 7 + q.vy: _foe_stomp(e, q)
		elif e.kind == "thief": _steal(e, q)
		else: hurt(q, e.x + e.w / 2)
		if state != "play": return
func _steal(e: Enemy, q: Player) -> void:
	if e.mode == "flee" or q.inv > 0 or q.gold > 0: return
	e.loot = mini(LOOT, coin_count); coin_count -= e.loot; e.mode = "flee"; e.dir = 1 if q.x < e.x else -1; e.vy = -1.4; sfx.append("steal")
	float_text("-%d %s" % [e.loot, Lang.t("MONEDE")] if e.loot else "BUZUNARE GOALE!", q.x + 5, q.y - 8)
	if e.loot: puff(q.x + 5, q.y + 4, 8, COIN_COL.slice(0, 2), 1.6)
## ce se întâmplă când e învins: cade de pe ecran, iar hoțul dă monedele înapoi
func foe_dead(e: Enemy) -> void:
	e.vy = -2.6
	if e.kind == "snow": e.squish = 0; puff(e.x + 7, e.y + 7, 14, FOE_COL.snow, 2.2, 1.4)
	if e.loot:
		coin_count += e.loot; sfx.append("coin"); float_text("+%d %s" % [e.loot, Lang.t("MONEDE")], e.x + 6, e.y - 14); puff(e.x + 6, e.y + 4, 12, COIN_COL, 2); e.loot = 0

func _bamboo() -> void:
	for i in range(fireballs.size() - 1, -1, -1):
		if i >= fireballs.size(): continue
		var f: Dictionary = fireballs[i]
		if f.k != "bamboo": continue
		f.vy = minf(f.vy + 0.14, 4); f.x += f.vx; f.y += f.vy; f.life -= 1
		var gone: bool = f.life <= 0 or solid(fl(f.x), fl(f.y + 2))
		if not gone: for q in players.duplicate(): if not q.out and hit(q, f.x - 4, f.y - 3, 8, 6): gone = true; hurt(q, f.x); break
		if gone: fireballs.erase(f); puff(f.x, f.y, 6, [Color("a6e07a"), Color("5aa03c"), Color("2e5e25")], 1.2)
		if state != "play": return

func _frogs() -> void:
	for e in enemies:
		if not e.alive:
			if e.squish > 0:
				e.squish -= 1
				if e.kind != "": e.vy += 0.3; e.y += e.vy   # cade de pe ecran
			continue
		if absf(e.x - cam - W / 2) > W: continue
		var p := nearest(e.x)
		if e.kind != "":
			call("_" + e.kind, e, p)
			if state != "play": return
			if e.alive: _foe_touch(e)
			if state != "play": return
			continue
		e.vy = minf(e.vy + GRAV, MAXFALL)
		if e.on_ground:
			e.vx *= 0.6; e.t -= 1
			if e.t <= 0:
				var dir := -1 if p.x < e.x else 1
				var safe := func(d: int) -> bool:
					var lx := fl(e.x + 6 + d * 30); var gy := fl(e.y + e.h + 2)
					return solid(lx, gy) and tile_at(lx, gy - 1) != "^"
				if not safe.call(dir): dir = -dir
				e.dir = dir; e.vy = -4.2; e.vx = dir * dif().sp if safe.call(dir) else 0.0; e.t = dif().wait + randi() % int(dif().rnd)
				if absf(e.x - p.x) < 200: sfx.append("ribbit")
		var old: float = e.vx
		if move_x(e): e.vx = -old * 0.5
		move_y(e)
		if e.y > height() + 30: e.alive = false
		if in_water(e): e.alive = false; e.squish = 0; puff(e.x + 6, e.y + 8, 10, WATER, 1.4, 1.4)
		for q in players.duplicate():
			if q.out or not e.alive or not hit(q, e.x, e.y, e.w, e.h): continue
			if q.vy > 0 and q.y + q.h - e.y < 7 + q.vy:
				kill_enemy(e); q.vy = -6.0 if q.c.JH else -4.0; q.squash_v = 0.06
				if q.kind == "pigeon": q.flaps = 2
			else: hurt(q, e.x + e.w / 2)
			if state != "play": return

