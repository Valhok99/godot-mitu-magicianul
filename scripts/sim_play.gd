extends "res://scripts/sim_base.gd"
## Jucătorii: răniri, atacuri, mers și sărituri, magia care zboară.

const FOE_COL := {
	"": [Color("5a9a3c"), Color("c9e07a"), Color.WHITE], "bat": [Color("8a74bd"), Color("5a4a86"), Color.WHITE], "thief": [Color("7d8699"), Color("aab3c8"), Color.WHITE],
	"snow": [Color.WHITE, Color("cfe2f6"), Color("9dbbe0")], "monkey": [Color("b8947a"), Color("dcc0a0"), Color("f08a7a")], "scorp": [Color("c9622e"), Color("f09a4a"), Color("8a3b2e")]}

# ------------------------------------------------------------ răniri
func hurt(p: Player, from_x: float) -> void:
	if p.inv > 0 or p.gold > 0 or state != "play": return
	lives[p.slot] -= 1; was_hit = true; shake = 10; sfx.append("hurt")
	if p.kind == "pigeon": puff(p.x + 5, p.y + 6, 8, FEATHERS, 1.4)
	if lives[p.slot] <= 0: knock_out(p); return
	p.inv = dif().inv; p.vy = -3.5
	p.vx = -SPEED if p.x + p.w / 2 < from_x else SPEED
func die() -> void:
	state = "dying"; timer = 110
	for p in players: p.vy = -5.5; p.vx = 0.0
func knock_out(p: Player) -> void:
	if players.size() <= 1: die(); return
	p.out = true; players.erase(p)
	var gy := minf(p.y, height() - 20)
	ghosts.append({p = p, x = p.x, y = gy, ox = p.x, oy = gy, t = 0})
	sfx.append("over"); shake = 12
	float_text(Lang.t(NAMES[p.kind]) + Lang.t(" A IEȘIT"), p.x + 5, minf(p.y, height() - 30) - 10)
func kill_enemy(e: Enemy, pts := 100) -> void:
	e.alive = false; e.squish = 40; score += pts; sfx.append("stomp"); events.append("dusmani")
	puff(e.x + 6, e.y + 4, 10, FOE_COL[e.kind])
	float_text(str(pts), e.x + 6, e.y - 4)
	if e.kind != "": foe_dead(e)
const RIDDLES_PER_FIGHT := 3
func hit_dragon(dmg: int) -> void:
	var d := dragon
	if d == null or d.dead: return
	if d.shield > 0:
		# scutul trolului ține loviturile până se sparge
		var sx := d.x + (6 if d.face < 0 else 58); var wood := [Color("a0623a"), Color("8a5a3a"), Color("c4bcd6")]
		d.shield -= dmg; d.flash = 6; score += 20; sfx.append("clank"); puff(sx, d.y + 34, 6, wood, 1.8)
		if d.shield <= 0:
			d.shield = 0; sfx.append("boom"); shake = maxi(shake, 16); score += 1000
			float_text("SCUTUL S-A SPART!", d.x + 32, d.y - 6); puff(sx, d.y + 34, 24, wood, 3)
		return
	if d.kind == "lion" and d.mode == "charge": dmg = maxi(1, dmg >> 1)   # în fugă e greu de lovit
	if d.kind == "sphinx":
		# cât are o ghicitoare de pus, Sfinxul e apărat de un scut de lumină; amețit, pățește dublu
		if d.want: sfx.append("shield"); puff(d.x + 32, d.y + 16, 3, [Color("8fd3ff"), Color.WHITE], 1.6); return
		if d.mode == "dizzy": dmg *= 2
		var lim := roundi(d.max_hp * (1.0 - (d.asks + 1) / float(RIDDLES_PER_FIGHT + 1))) if d.asks < RIDDLES_PER_FIGHT else 0
		if lim > 0 and d.hp - dmg <= lim:
			dmg = d.hp - lim; d.want = true; d.cd = mini(d.cd, 30); d.wrong = []; d.ask = {}
			if d.mode == "dizzy": d.mode = "walk"
	d.hp -= dmg; d.flash = 10; sfx.append("dhit"); score += 50
	puff(d.x + 32, d.y + 20, 8, SPARK, 2)
	if d.hp <= 0:
		d.dead = true; d.death_t = 120; sfx.append("boom"); shake = 30; score += 5000
		fireballs.clear(); float_text("5000", d.x + 32, d.y)
func dragon_box() -> Rect2:
	match dragon.kind:
		"troll": return Rect2(dragon.x + 12, dragon.y + 6, 40, TROLL_H - 8)
		"lion": return Rect2(dragon.x + 6, dragon.y + 6, 52, LION_H - 8)
		"sphinx": return Rect2(dragon.x + 6, dragon.y + 6, 52, SPHINX_H - 8)
	return Rect2(dragon.x - 4 if dragon.face < 0 else dragon.x + 12, dragon.y + 4, 56, 38)
func dragon_alive() -> bool: return dragon != null and not dragon.dead

# ------------------------------------------------------------ atacuri
func cast(p: Player) -> void:
	if p.cast_cd > 0 or bolts.filter(func(b): return b.owner == p).size() >= 3: return
	if p.kind == "frog":
		p.tongue = 16; p.tongue_hit = false; p.cast_cd = 20; p.cast_t = 16; sfx.append("tongue"); return
	var bx := p.x + p.w + 2 if p.face > 0 else p.x - 8
	var pig := p.kind == "pigeon"
	bolts.append({x = bx, y = p.y + 6, ox = bx, oy = p.y + 6, vx = p.face * (5.0 if pig else 4.2) + extra_vx(), vy = 0.0, life = 60 if pig else 75, t = 0, owner = p, feather = pig, boss = false})
	p.cast_cd = 14 if pig else 16; p.cast_t = 8 if pig else 12; sfx.append("feather" if pig else "magic")
func fire_laser(p: Player) -> void:
	p.laser = LASER_T; p.charge = 0; p.cast_t = 0
	if not race: p.vx = -p.face * 1.4
	shake = maxi(shake, 8); sfx.append("laser")
	puff(p.x + 5 + p.face * 12, p.y + 10, 16, SPARK, 2.4)
func laser_box(p: Player) -> Rect2:
	var y := p.y + 10; var x0 := p.x + p.w + 5 if p.face > 0 else p.x - 5
	var ln := 0.0
	while ln < W + 20 and not solid(fl(x0 + p.face * (ln + 2)), fl(y)): ln += 2
	p.beam_len = ln
	return Rect2(x0 if p.face > 0 else x0 - ln, y - 5, ln, 10)
func update_laser(p: Player) -> void:
	if p.laser <= 0: return
	p.laser -= 1
	var box := laser_box(p); crates_in(box); var end_x := box.end.x if p.face > 0 else box.position.x
	if p.laser % 3 == 0: puff(end_x, box.position.y + 5, 3, SPARK, 1.8)
	if p.laser % 4 == 0: sfx.append("buzz")
	for e in enemies: if e.alive and hitr(box, e): kill_enemy(e, 200)
	for j in range(fireballs.size() - 1, -1, -1):
		var f: Dictionary = fireballs[j]
		if box.intersects(Rect2(f.x - 3, f.y - 3, 6, 6)): fireballs.remove_at(j); score += 20; puff(f.x, f.y, 6, FIRE, 1.2)
	if dragon_alive() and p.laser % 6 == 0 and box.intersects(dragon_box()): hit_dragon(1); shake = maxi(shake, 4)
	if p.laser == 0:
		p.proud = 40; sfx.append("yay")
		if p.on_ground: p.vy = -2.6
		puff(p.x + 5, p.y - 2, 6, [Color("ff7aa2"), Color("ffd93d"), Color("5a9a3c")], 1, 1.5)
func quake_slam(p: Player) -> void:
	p.quake = 0; shake = 28; flash_t = 4; sfx.append("boom")
	var cx := p.x + 5; var gy := p.y + p.h
	crates_in(Rect2(cx - 60, gy - 20, 120, 18))
	for k in [-1, 1]:
		for i in 18:
			var life := 25 + randf() * 15; var x: float = cx + k * i * 6
			particles.append({x = x, y = gy - 2, ox = x, oy = gy - 2, vx = k * (1 + randf()), vy = -1 - randf() * 2.5 * (1 - i / 18.0), life = life, max = life, c = [Color("c2794a"), Color("fff4e0"), Color("5ccf5c"), Color("a35f38")][i % 4]})
	for e in enemies: if e.alive and absf(e.x + 6 - cx) < 200 and e.x > cam - 10 and e.x < cam + W + 10: kill_enemy(e, 300)
	fireballs.clear()
	if dragon_alive() and absf(dragon.x + 32 - cx) < 220: hit_dragon(2); hit_dragon(2)
func update_tongue(p: Player) -> void:
	if p.tongue <= 0: return
	p.tongue -= 1
	p.tongue_reach = sin((16 - p.tongue) / 16.0 * PI) * 32
	var r := p.tongue_reach
	var box := Rect2(p.x + p.w if p.face > 0 else p.x - r, p.y + 3, r, 5)
	for e in enemies: if e.alive and hitr(box, e): kill_enemy(e, 150)
	for j in range(fireballs.size() - 1, -1, -1):
		var f: Dictionary = fireballs[j]
		if box.intersects(Rect2(f.x - 3, f.y - 3, 6, 6)): fireballs.remove_at(j); score += 20
	if not p.tongue_hit and dragon_alive() and box.intersects(dragon_box()): p.tongue_hit = true; hit_dragon(1)
func start_super(p: Player) -> void:
	super_t = SUPER_T; super_p = p; p.charge = 0; events.append("super")
	sfx.append({"cat": "super_mitu", "pigeon": "super_gugu", "frog": "super_frog"}[p.kind])
func finish_super() -> void:
	var p := super_p
	match p.kind:
		"pigeon": start_storm(p)
		"frog": p.vy = -9.5; p.quake = 1; p.on_ground = false; sfx.append("jump")
		_: fire_laser(p); petal_gen = 46; petal_p = p
func start_storm(p: Player) -> void:
	var cx := p.x + 5; var tg := enemies.filter(func(e): return e.alive and absf(e.x + 6 - cx) < 230 and e.x > cam - 8 and e.x < cam + W + 8)
	tg.sort_custom(func(a, b): return absf(a.x - cx) < absf(b.x - cx))
	strikes.clear()
	for e in tg.slice(0, 8): strikes.append({kind = "enemy", e = e, x = 0.0, y = 0.0})
	if dragon_alive() and dragon.active: for k in 3: strikes.append({kind = "dragon", x = 0.0, y = 0.0})
	# fără inamici aproape: câteva fulgere de spectacol
	if strikes.is_empty(): for k in 3: strikes.append({kind = "show", x = cx + (k - 1) * 60 + p.face * 40, y = 9.0 * T})
	for i in strikes.size(): strikes[i].merge({delay = 6 + i * 9, t = 0, pts = []})
	p.storm = 6 + strikes.size() * 9 + 26
func update_petals() -> void:
	var p := petal_p
	if petal_gen > 0 and p:
		petal_gen -= 1
		for k in 4:
			var x := p.x + 5 + p.face * (4 + randf() * 10); var y := p.y + 2 + randf() * 14 - 6
			petals.append({x = x, y = y, ox = x, oy = y, vx = p.face * (2.4 + randf() * 2.6) + (race.v if race else 0.0), vy = -1.6 + randf() * 2.2, ph = randf() * TAU, life = 80 + randf() * 40, c = PETALS.pick_random()})
		if petal_gen % 5 == 0: sfx.append("petal")
	var d_hit := false
	for i in range(petals.size() - 1, -1, -1):
		var q: Dictionary = petals[i]
		q.ox = q.x; q.oy = q.y
		q.ph += 0.2; q.x += q.vx; q.y += q.vy + sin(q.ph) * 0.9; q.vy *= 0.97; q.vx *= 0.995; q.life -= 1
		var gone: bool = q.life <= 0
		var box := Rect2(q.x - 2, q.y - 2, 4, 4)
		for e in enemies: if e.alive and hitr(box, e): kill_enemy(e, 300); puff(e.x + 6, e.y + 4, 10, PETALS, 1.6); gone = true; break
		for j in range(fireballs.size() - 1, -1, -1):
			var f: Dictionary = fireballs[j]
			if absf(f.x - q.x) < 6 and absf(f.y - q.y) < 6: fireballs.remove_at(j); score += 20; puff(f.x, f.y, 5, PETALS, 1)
		if not d_hit and dragon_alive() and frame % 7 == 0 and box.intersects(dragon_box()): hit_dragon(1); d_hit = true; gone = true
		if gone: petals.remove_at(i)
func bolt_path(x: float, y1: float) -> Array:
	var pts := [Vector2(x + (randf() - 0.5) * 10, -8)]
	var y := 10.0
	while y < y1: pts.append(Vector2(x + (randf() - 0.5) * 14, y)); y += 9 + randf() * 6
	pts.append(Vector2(x, y1))
	return pts
func update_strikes() -> void:
	if flash_t > 0: flash_t -= 1
	for i in range(strikes.size() - 1, -1, -1):
		var s: Dictionary = strikes[i]
		if s.delay > 0: s.delay -= 1; continue
		s.t += 1
		if s.t == 1:
			# fulgerul lovește doar inamici, niciodată pe Mițu
			if s.kind == "enemy":
				s.x = s.e.x + 6; s.y = s.e.y + s.e.h
				if s.e.alive: kill_enemy(s.e, 300)
			elif s.kind == "dragon":
				if not dragon_alive(): strikes.remove_at(i); continue
				s.x = dragon.x + 32 + (randf() - 0.5) * 30; s.y = dragon.y + 24; hit_dragon(2)
			sfx.append("thunder"); flash_t = 4; shake = maxi(shake, 9); puff(s.x, s.y, 16, STORM, 2.4, 1.4)
		if s.t % 3 == 1: s.pts = bolt_path(s.x, s.y)
		if s.t > 14: strikes.remove_at(i)

# ------------------------------------------------------------ jucători
func race_hover(_p: Player) -> void: pass
func race_run(_p: Player, _c: Dictionary) -> void: pass
func snow_roll(_p: Player) -> void: pass
func update_player(p: Player) -> void:
	var c := p.c; var pig := p.kind == "pigeon"
	if race and p.hover > 0: race_hover(p); return
	if p.snow > 0: snow_roll(p); return
	var run: bool = (c.RUN or aval_on()) and p.laser <= 0
	var top := SPEED * 1.85 if run else SPEED
	p.running = run and p.on_ground and absf(p.vx) > SPEED + 0.2
	var vx0 := p.vx
	var acc := (0.3 if p.on_ground else 0.2) * (1.4 if run else 1.0)
	if race: race_run(p, c)
	elif p.laser > 0: p.vx *= 0.85
	elif c.L and not c.R: p.vx -= acc; p.face = -1
	elif c.R and not c.L: p.vx += acc; p.face = 1
	else:
		p.vx *= 0.72 if p.on_ground else 0.92
		if absf(p.vx) < 0.05: p.vx = 0.0
	if p.proud > 0: p.proud -= 1
	# în original accelerația nu avea limită; aici viteza rămâne la valoarea prevăzută,
	# iar după fugă frânează ușor înapoi la mers
	if not race and absf(p.vx) > top: p.vx = signf(p.vx) * maxf(top, minf(absf(p.vx), absf(vx0)) - 0.15)
	var o: Player = null if race or duel else other(p)
	if o:
		var dx := p.x + p.vx - o.x
		if dx > MAXSPAN and p.vx > 0: p.vx = maxf(0, o.x + MAXSPAN - p.x)
		if dx < -MAXSPAN and p.vx < 0: p.vx = minf(0, o.x - MAXSPAN - p.x)
	p.jump_buf = 8 if c.JP else p.jump_buf - 1
	p.coyote = 6 if p.on_ground else p.coyote - 1
	if p.on_ground: p.flaps = 3 if p.candy else 2; p.air_jumps = 1
	if p.flap_t > 0: p.flap_t -= 1
	if p.jump_buf > 0 and p.coyote > 0:
		p.vy = -6.3 if p.wings else JUMP[p.kind]; p.jump_buf = 0; p.coyote = 0; sfx.append("flap" if pig else "jump")
		p.squash_v = 0.07; p.flap_t = 16
		puff(p.x + 5, p.y + p.h, 5, DUST, 0.8, 0.5)
	elif not pig and p.candy and c.JP and not p.on_ground and p.coyote <= 0 and p.air_jumps > 0 and p.quake != 2:
		# dubla săritură dată de bomboană
		p.vy = -6.6 if p.kind == "frog" else JUMP.cat * 0.95; p.air_jumps -= 1; p.jump_buf = 0; sfx.append("double"); p.squash_v = 0.06
		puff(p.x + 5, p.y + p.h, 10, CANDY.slice(0, 3), 1.2, 0.2)
	elif pig and c.JP and not p.on_ground and p.coyote <= 0 and p.flaps > 0:
		p.vy = -5.0 if p.wings else -4.3; p.flaps -= 1; p.jump_buf = 0; sfx.append("flap"); p.squash_v = 0.05; p.flap_t = 16
		puff(p.x + 5, p.y + p.h - 2, 5, FEATHERS, 0.9, 0.3)
	if p.cast_cd > 0: p.cast_cd -= 1
	if p.cast_t > 0: p.cast_t -= 1
	# apasă scurt = stea / pană; ține apăsat ~1 secundă și dă drumul = atacul încărcat
	var busy := p.laser > 0 or p.storm > 0
	if not busy and c.MP: cast(p); p.charge = 0
	if busy: p.charge = 0
	elif c.MH:
		p.charge += 1
		if pig and p.charge % 9 == 0: sfx.append("zap")
		if p.charge == CHARGE_FULL: sfx.append("charged"); puff(p.x + 5, p.y + 6, 10, STORM if pig else SPARK, 1.6)
	else:
		if p.charge >= CHARGE_FULL and super_t <= 0: start_super(p)
		p.charge = 0
	if p.storm > 0:
		p.storm -= 1; p.vx *= 1.0 if race else 0.85; p.flaps = 2; p.flap_t = 16
		p.vy = -0.9 if p.storm > 50 else sin(frame * 0.15) * 0.4
		if frame % 3 == 0: puff(p.x + 5, p.y + 6, 1, STORM, 1.2)
	else: p.vy += GRAV + (GRAV * 1.3 if not c.JH and p.vy < 0 and p.quake == 0 else 0.0)
	var max_fall := (2.4 if duel else 1.1) if pig and c.JH else MAXFALL
	if p.vy > max_fall: p.vy = maxf(max_fall, p.vy - 0.6)
	var was := p.on_ground; var fall_v := p.vy
	var vx1 := p.vx
	var n_lol := lollies.size()
	if move_x(p):
		if race or p.running or absf(vx1) > SPEED + 0.3: crates_in(Rect2(p.x + (p.w + 1 if vx1 > 0 else -2.0), p.y + 2, 1, p.h - 4))
		p.vx = vx1 if race and lollies.size() > n_lol else 0.0
	var h := move_y(p)
	if h.x >= 0 and tile_at(h.x, h.y) == "B":
		bumps[h] = 10; sfx.append("bump")
		for e in enemies: if e.alive and absf(e.x + 6 - (h.x * T + 8)) < 14 and absf(e.y + e.h - h.y * T) < 3: kill_enemy(e)
	elif h.x >= 0: break_crate(h.x, h.y)
	if p.quake == 1 and not p.on_ground: p.quake = 2
	if p.quake == 2:
		if p.vy > 0: p.vy = minf(p.vy + 0.5, 9)
		if p.on_ground: quake_slam(p)
	if not was and p.on_ground and fall_v > 1.5: p.squash_v = -0.018 * fall_v
	if not was and p.on_ground and fall_v > 3: puff(p.x + 5, p.y + p.h, 8, DUST, 1.1, 0.4)
	var fy := fl(p.y + p.h + 1)
	if p.on_ground and solid(fl(p.x), fy) and solid(fl(p.x + p.w), fy): p.safe_x = p.x; p.safe_y = p.y
	var before := int(p.anim / 18.0)
	if absf(p.vx) > 0.3: p.anim += absf(p.vx)
	if p.running and int(p.anim / 18.0) != before: sfx.append("step")
	if p.running and frame % 4 == 0: puff(p.x + 5 - p.face * 4, p.y + p.h, 2, DUST, 0.5, 0.4)
	if p.inv > 0: p.inv -= 1
	if p.gold > 0:
		p.gold -= 1
		if frame % 3 == 0: var gx := p.x + randf() * 10; var gy := p.y + p.h - randf() * 14; particles.append({x = gx, y = gy, ox = gx, oy = gy, vx = (randf() - 0.5) * 0.6, vy = -0.8 - randf(), life = 20.0, max = 20.0, c = GOLDEN.pick_random()})
		if p.gold < 60 and p.gold % 15 == 0: sfx.append("bump")
		if p.gold == 0: sfx.append("poof"); puff(p.x + 5, p.y + 6, 10, GOLDEN, 1.4)
	# țepi
	var b := fl(p.y + p.h - 0.01)
	for tx in range(fl(p.x), fl(p.x + p.w - 0.01) + 1):
		if tile_at(tx, b) == "^" and p.y + p.h > b * T + 9: hurt(p, tx * T + 8)
	if state != "play" or p.out: return
	if in_water(p): fall_reset(p, true); return
	if p.y > height() + 24: fall_reset(p, false)

func spring(p: Player) -> void:
	p.squash_v += -p.squash * 0.22; p.squash_v *= 0.74; p.squash += p.squash_v

# ------------------------------------------------------------ magia și broaștele
func _bolts() -> void:
	for i in range(bolts.size() - 1, -1, -1):
		var b: Dictionary = bolts[i]
		b.t += 1; b.life -= 1
		# magia caută ușor ținta din față (penele zboară drept)
		var tgt := INF; var bd := 120.0
		if not b.feather:
			for e in enemies:
				if not e.alive: continue
				var dx: float = e.x + 6 - b.x
				if dx * signf(b.vx) > 0 and absf(dx) < bd and absf(e.y + 5 - b.y) < 50: bd = absf(dx); tgt = e.y + 5
			if dragon_alive():
				var dx: float = dragon.x + 32 - b.x
				if dx * signf(b.vx) > 0 and absf(dx) < 260: tgt = dragon.y + 24; b.boss = true
		if tgt != INF: b.vy = clampf(b.vy + signf(tgt - b.y) * 0.25, -2.6, 2.6)
		b.x += b.vx; b.y += b.vy
		if b.t % 2 == 0: particles.append({x = b.x, y = b.y, ox = b.x, oy = b.y, vx = -b.vx * 0.1, vy = (randf() - 0.5) * 0.6, life = 14.0, max = 14.0, c = (FEATHERS if b.feather else SPARK)[b.t % 4]})
		var gone: bool = b.life <= 0 or break_crate(fl(b.x), fl(b.y)) or (not b.boss and solid(fl(b.x), fl(b.y)))
		var box := Rect2(b.x - 3, b.y - 3, 6, 6)
		if not gone: for e in enemies: if e.alive and hitr(box, e): kill_enemy(e); gone = true; break
		if not gone:
			for j in range(fireballs.size() - 1, -1, -1):
				var f: Dictionary = fireballs[j]
				if absf(f.x - b.x) < 7 and absf(f.y - b.y) < 7: fireballs.remove_at(j); score += 20; gone = true; break
		if not gone and dragon_alive() and box.intersects(dragon_box()): hit_dragon(1); gone = true
		if gone: bolts.remove_at(i); sfx.append("poof"); puff(b.x, b.y, 8, FEATHERS if b.feather else SPARK, 1.4)

