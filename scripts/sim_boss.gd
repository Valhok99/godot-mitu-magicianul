extends "res://scripts/sim_foes.gd"
## Boșii: dragonul, trolul, leul chinezesc; Sfinxul e în sim_sphinx.gd.

func _dragon() -> void:
	var d := dragon
	if d == null: return
	if d.dead: _boss_end(d); return
	var p := nearest(d.x + 32)
	if not d.active:
		d.phase += 0.1
		if absf(d.x - p.x) < 250: d.active = true; sfx.append("roar"); shake = 12
		else: return
	d.t += 1
	if d.flash > 0: d.flash -= 1
	match d.kind:
		"troll": _troll(d, p)
		"lion": _lion(d, p)
		"sphinx":
			sphinx(d, p)
			if state != "play": return
		_: _fly(d, p)
	var box := dragon_box()
	for q in players.duplicate():
		if q.out or not hitr(box, q) or d.mode in ["center", "riddle"]: continue   # la ghicitori nu atinge pe nimeni
		if q.vy > 0 and q.y + q.h - box.position.y < 8 + q.vy:
			hit_dragon(1); q.vy = -5.5
			if q.kind == "pigeon": q.flaps = 2
		elif d.kind != "sphinx" or d.mode != "dizzy": hurt(q, box.get_center().x)
		if state != "play": return
	_shots()

func sphinx(_d: Dragon, _p: Player) -> void: pass
func _boss_end(d: Dragon) -> void:
	d.t += 1; d.flash = 0
	match d.kind:
		"troll": # se face piatră, ca în poveștile din Norvegia
			d.calm = minf(1, d.calm + 1 / 60.0); d.y = minf(d.base_y, d.y + 4)
			if d.death_t % 5 == 0: puff(d.x + 12 + randf() * 40, d.y + randf() * TROLL_H, 6, ROCK + [Color.WHITE], 1.6)
			if d.death_t == 60: sfx.append("thunder")
		"lion", "sphinx": # se îmblânzește și se așază
			d.calm = minf(1, d.calm + 1 / 40.0); d.y = minf(d.base_y, d.y + 3)
			if d.death_t % 4 == 0: puff(d.x + 8 + randf() * 48, d.y + randf() * 30, 5, PARTY + [Color("ff7aa2")], 1.8)
			if d.death_t % 30 == 0: sfx.append("yay")
		_:
			d.y += 0.4; d.phase += 0.05; d.flash = 4 if d.death_t % 8 < 4 else 0
			if d.death_t % 6 == 0: puff(d.x + randf() * 64, d.y + randf() * 46, 8, FIRE + [Color.WHITE, Color("d94141")], 2.2)
	d.death_t -= 1
	if d.death_t > 0: return
	if d.kind != "dragon": statue = {kind = d.kind, x = d.x, y = d.base_y, face = d.face}
	beaten = d.kind; dragon = null; state = "clear"; timer = 200 if d.kind == "dragon" else 220
	sfx.append("clear"); raise_stars(); score += total_lives() * 100

## pauza dintre atacuri depinde de dificultate
func rest(n: int) -> int: return roundi(n * dif().fire)
func shot(k: String, x: float, y: float, vx: float, vy: float, life: int, grav := 0.0) -> void:
	fireballs.append({k = k, x = x, y = y, ox = x, oy = y, vx = vx, vy = vy, life = life, grav = grav})

func _fly(d: Dragon, p: Player) -> void:
	if d.fire_t > 0: d.fire_t -= 1
	var angry := d.hp <= d.max_hp / 2
	d.phase += 0.16 if angry else 0.12
	d.x += d.dir * (0.7 if angry else 0.45)
	var min_x := 10.0 * T; var max_x := lw * T - 70.0
	if d.x < min_x: d.x = min_x; d.dir = 1
	elif d.x > max_x: d.x = max_x; d.dir = -1
	d.y = d.base_y + 6 + sin(d.t * 0.03) * (34 if angry else 22)
	d.face = -1 if p.x + 5 < d.x + 32 else 1
	d.cd -= 1
	if d.cd <= 0:
		# în doi, dragonul țintește pe rând pe fiecare
		var tp: Player = players[(d.t / 7) % players.size()]
		var mx := d.x - 4 if d.face < 0 else d.x + 68; var my := d.y + 13
		var a := atan2(tp.y + 7 - my, tp.x + 5 - mx); var n := 3 if angry else 1
		for i in n:
			var aa := a + (i - (n - 1) / 2.0) * 0.28; var sp := 2.4 if angry else 2.1
			shot("fire", mx, my, cos(aa) * sp, sin(aa) * sp, 240)
		d.cd = rest(85 if angry else 125); d.fire_t = 16; sfx.append("fire")

## Trolul merge spre tine, aruncă bolovani în arc și sare: când aterizează,
## pornesc pe jos două valuri de pietre (sari peste ele!)
func _troll(d: Dragon, p: Player) -> void:
	var angry := d.hp <= d.max_hp / 2; var min_x := float(T); var max_x := lw * T - 64.0 - T
	match d.mode:
		"jump":
			d.vy += 0.32; d.y += d.vy; d.x = clampf(d.x + d.vx, min_x, max_x)
			if d.y >= d.base_y:
				d.y = d.base_y; d.mode = "walk"; d.vx = 0.0; shake = maxi(shake, 14); sfx.append("boom")
				var gy := d.base_y + TROLL_H
				for dir in [-1, 1]: shot("wave", d.x + 32 + dir * 22, gy, dir * (2.3 if angry else 1.8), 0, 200)
				puff(d.x + 32, gy - 2, 16, ROCK, 2.2)
		"throw":
			d.mode_t -= 1
			if d.mode_t == 12:
				# bolovanul zboară în arc și cade lângă jucător
				var tp: Player = players[d.act % players.size()]
				var hx := d.x + 32 - d.face * 8; var hy := d.y - 8; var g := 0.18; var vy0 := -4.6
				var tt := (-vy0 + sqrt(vy0 * vy0 + 2 * g * maxf(0, tp.y + 6 - hy))) / g
				var vx := clampf((tp.x + 5 - hx) / tt, -4, 4); var n := 3 if angry else 1
				for i in n: shot("rock", hx, hy, vx * (0.7 + i * 0.3 if n > 1 else 1.0), vy0 - i * 0.3, 300, g)
				sfx.append("stomp")
			if d.mode_t <= 0: d.mode = "walk"
		_:
			d.face = -1 if p.x + 5 < d.x + 32 else 1
			var dist := p.x + 5 - (d.x + 32)
			if absf(dist) > 26:
				d.x = clampf(d.x + signf(dist) * (0.75 if angry else 0.5), min_x, max_x); d.walk += 1
				if d.walk % 24 == 0: sfx.append("step")
			d.cd -= 1
			if d.cd <= 0:
				if d.act % 2 == 0: d.mode = "throw"; d.mode_t = 34; sfx.append("roar")
				else: d.mode = "jump"; d.vy = -7.0 if angry else -6.3; d.vx = clampf(dist / 50, -1.8, 1.8); sfx.append("jump")
				d.act += 1; d.cd = rest(95 if angry else 140)

## Leul pândește, apoi se năpustește în fugă (sari peste el!), sare peste tine sau aruncă petarde;
## furios, rage și scuipă un cerc de flăcări. După fugă se lovește de perete și amețește: atunci lovește-l!
func _lion(d: Dragon, p: Player) -> void:
	var angry := d.hp <= d.max_hp / 2; var min_x := float(T); var max_x := lw * T - 64.0 - T
	match d.mode:
		"crouch":
			d.mode_t -= 1
			if d.mode_t <= 0: d.mode = "charge"; d.vx = d.face * (5.2 if angry else 4.3); sfx.append("roar")
		"charge":
			d.x += d.vx; d.walk += 3
			if frame % 3 == 0: puff(d.x + 32 - d.face * 26, d.base_y + LION_H - 2, 2, DUST, 1)
			if d.x <= min_x or d.x >= max_x:
				d.x = clampf(d.x, min_x, max_x); d.mode = "dizzy"; d.mode_t = 50 if angry else 70; d.vx = 0.0
				shake = maxi(shake, 12); sfx.append("boom"); puff(d.x + (4 if d.face < 0 else 60), d.base_y + 20, 14, [Color("ffd93d"), Color.WHITE], 2)
		"dizzy":
			d.mode_t -= 1
			if d.mode_t <= 0: d.mode = "walk"; d.cd = rest(30)
		"pounce":
			d.vy += 0.35; d.y += d.vy; d.x = clampf(d.x + d.vx, min_x, max_x)
			if d.y >= d.base_y:
				d.y = d.base_y; d.mode = "walk"; d.vx = 0.0; d.cd = rest(30 if angry else 50); shake = maxi(shake, 10); sfx.append("stomp")
				for dir in [-1, 1]: shot("wave", d.x + 32 + dir * 20, d.base_y + LION_H, dir * (2.4 if angry else 2.0), 0, 90)
		"throw":
			d.mode_t -= 1
			if d.mode_t == 14:
				for k in (5 if angry else 3): shot("cracker", d.x + 32 + d.face * 22, d.y + 4, d.face * (1 + k * 0.75), -4.8 - (k % 2) * 0.8, 260, 0.2)
				sfx.append("fire")
			if d.mode_t <= 0: d.mode = "walk"; d.cd = rest(40 if angry else 60)
		"roar":
			d.mode_t -= 1
			if d.mode_t == 20:
				shake = maxi(shake, 10); sfx.append("roar"); flash_t = 3
				for k in 10: shot("fire", d.x + 32 + d.face * 20, d.y + 12, cos(PI + k * PI / 9) * 1.9, sin(PI + k * PI / 9) * 1.9, 200)
			if d.mode_t <= 0: d.mode = "walk"; d.cd = rest(45)
		_:
			d.face = -1 if p.x + 5 < d.x + 32 else 1
			var dist := p.x + 5 - (d.x + 32)
			if absf(dist) > 30: d.x = clampf(d.x + signf(dist) * (1.3 if angry else 1.0), min_x, max_x); d.walk += 1
			d.cd -= 1
			if d.cd <= 0:
				var seq := ["crouch", "throw", "pounce", "roar", "crouch", "pounce"] if angry else ["crouch", "throw", "pounce"]
				d.mode = seq[d.act % seq.size()]; d.act += 1
				match d.mode:
					"crouch": d.mode_t = 28 if angry else 40; sfx.append("coo")
					"throw": d.mode_t = 30
					"roar": d.mode_t = 40
					"pounce": d.vy = -7.5; d.vx = clampf(dist / 42, -3.2, 3.2); sfx.append("jump")

const SCARAB := [Color("2fa38a"), Color("ffd93d"), Color("8fe0c8")]
## mingi de foc, bolovani, valuri de pietre, petarde și scântei
func _shots() -> void:
	for i in range(fireballs.size() - 1, -1, -1):
		if i >= fireballs.size(): continue
		var f: Dictionary = fireballs[i]
		if f.k == "bamboo": continue
		f.x += f.vx; f.y += f.vy; f.vy += f.grav; f.life -= 1
		if f.k == "scarab": f.y = f.y0 + sin(f.life * 0.1) * 9
		var cols: Array = SCARAB if f.k == "scarab" else ROCK if f.k in ["rock", "wave"] else (PARTY if f.k in ["cracker", "spark"] else FIRE)
		var every: int = {"fire": 2, "rock": 0, "wave": 3, "cracker": 2, "spark": 3, "scarab": 0}[f.k]
		if every > 0 and frame % every == 0:
			var life := 12.0 if f.k != "wave" else 14.0
			particles.append({x = f.x, y = f.y, ox = f.x, oy = f.y, vx = -f.vx * 0.2 if f.k == "wave" else 0.0, vy = -1.0 if f.k == "wave" else -0.3, life = life, max = life, c = cols[(frame / every) % cols.size()]})
		var wall: bool = solid(fl(f.x + signf(f.vx) * 4), fl(f.y - 4)) if f.k == "wave" else solid(fl(f.x), fl(f.y))
		if f.life <= 0 or wall:
			fireballs.remove_at(i)
			match f.k:
				"cracker": # petarda: bum! și 5 scântei în toate părțile
					sfx.append("crack"); puff(f.x, f.y - 4, 10, cols, 1.8)
					for k in 5: shot("spark", f.x, f.y - 6, cos(-PI * (0.1 + k * 0.2)) * 2.2, sin(-PI * (0.1 + k * 0.2)) * 2.2, 70, 0.08)
				"rock": sfx.append("bump"); puff(f.x, f.y, 9, cols, 1.6)
				_: puff(f.x, f.y - (3 if f.k == "wave" else 0), 5, cols, 1)
			continue
		var box := Rect2(f.x - 4, f.y - 7, 8, 7) if f.k == "wave" else Rect2(f.x - 3, f.y - 3, 6, 6)
		for q in players.duplicate():
			if not q.out and hitr(box, q): fireballs.remove_at(i); hurt(q, f.x); break
		if state != "play": return

