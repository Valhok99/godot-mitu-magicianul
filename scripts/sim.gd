extends "res://scripts/sim_secret.gd"
## Regulile jocului, fără desen. Un pas = 1/60 s, coordonate în "unități" (dala = 16). Portat din jocul de browser.
## Fișierele se leagă unul de altul: sim_base (date, ajutoare) > sim_play (jucători, atacuri) > sim_foes (dușmani) >
## sim_boss, sim_sphinx (boși) > sim_duo (camere în doi) > sim_snow (avalanșa) > sim_rides (călătorii) >
## sim_race (cursa) > sim_duel (duelul) > sim_secret (camere secrete) > sim (niveluri și pasul jocului).

func start(two_players: bool, kind := "cat", level := 0) -> void:
	race = null; two = two_players; p1_kind = kind
	score = 0; lives = [dif().lives, dif().lives]; coin_count = 0; coin_peak = 0; frame = 0
	load_level(level)

func load_level(i: int) -> void:
	clear_modes(); level_idx = i; state = "play"
	tiles = duo_rooms(i, ride_rooms(i, Levels.LEVELS[i].map)).map(func(r: String): return Array(r.split("")))
	lw = tiles[0].size()
	for y in tiles.size():
		for x in lw:
			var c: String = tiles[y][x]
			match c:
				"P":
					players = [_new_player(x * T + 3, y * T + (6 if p1_kind == "frog" else 2), p1_kind, 0)]
					if two:
						players.append(_new_player(maxf(0.0, x * T - 12), y * T + 4, "pigeon", 1))
						for q in players: if lives[q.slot] <= 0: lives[q.slot] = 1   # cine a ieșit revine cu o viață
				"c": coins.append({x = x * T + 4.0, y = y * T + 4.0, ph = x * 0.7})
				"g", "u", "p", "z", "M", "s": new_enemy(c, x, y)
				"h": hearts.append({x = x * T + 4.0, y = y * T + 5.0})
				"F": flag = {x = x * T + 7.0, y = float(y * T)}
				"?": door = new_door(x, y)
				"V": # ce începe aici: călătoria sau avalanșa
					if ride: var d: int = x * T - ride.at; ride.at += d; ride.end += d; ride.col += d / T
					else: new_aval(x, y)
				"v": if aval: aval.end = x * T
				"D":
					dragon = Dragon.new(); dragon.x = x * T; dragon.y = y * T; dragon.base_y = y * T
					dragon.ox = dragon.x; dragon.oy = dragon.y
				"X": _new_boss("troll", x, y, TROLL_H, 32, 120); dragon.shield = 14; dragon.max_shield = 14
				"Y": _new_boss("lion", x, y, LION_H, 48, 90)
				"S": _new_boss("sphinx", x, y, SPHINX_H, 52, 90)
			if c in "PcgupzMshF?VvDXYS": tiles[y][x] = "."
	place_crate(); lvl_coins = coins.size(); banner = 130

## o singură ladă pe nivel, pusă la întâmplare pe pământ, mereu înaintea steagului
func place_crate() -> void:
	var px := fl(players[0].x) if players.size() else 0; var fx := fl(flag.x) if not flag.is_empty() else lw
	var spots := []
	for y in range(1, tiles.size() - 1):
		for x in range(3, lw - 3):
			if tiles[y][x] != "." or tiles[y - 1][x] != "." or absi(x - px) < 5 or x > fx - 4 or duo_at(x) or in_aval(x): continue
			if tiles[y][x - 1] in ["^", "O"] or tiles[y][x + 1] in ["^", "O"]: continue
			if y < 5 and tiles[y + 2][x] == ".": continue                        # platformă prea înaltă: fără bomboană nu ajungi la ea
			if door and y == door.ty and absi(x - door.tx) < 2: continue         # nu acoperă ușa secretă
			if [-1, 0, 1].all(func(k): return tiles[y + 1][x + k] in ["#", "C"]): spots.append(Vector2i(x, y))
	if spots.size(): var q: Vector2i = spots.pick_random(); tiles[q.y][q.x] = "O"

func fall_reset(p: Player, water: bool) -> void:
	if race: race_lose(p, water); return
	if duel: duel_fall(p, water); return
	if water: sfx.append("splash"); puff(p.x + 5, p.y + p.h, 22, WATER, 1.7, 1.8)
	lives[p.slot] -= 1; was_hit = true; shake = 8
	if not water: sfx.append("hurt")
	if lives[p.slot] <= 0:
		if players.size() <= 1: p.y = height() + 40; p.oy = p.y; die()
		else: knock_out(p)
		return
	p.x = p.safe_x; p.y = p.safe_y - 2; p.vx = 0.0; p.vy = 0.0; p.inv = dif().inv; p.jump_buf = 0
	if aval_on(): aval_back(p.x)
	var o := other(p)
	if o and absf(p.x - o.x) > MAXSPAN - 10:
		p.x = o.safe_x; p.y = o.safe_y - 2
	else:
		for k in 2:
			var nx := p.x - T; var fy := fl(p.y + p.h + 3)
			if nx >= 0 and solid(fl(nx), fy) and solid(fl(nx + p.w), fy) and not solid(fl(nx), fy - 1): p.x = nx
	p.ox = p.x; p.oy = p.y
	puff(p.x + 5, p.y + 6, 10, SPARK, 1.4)

## stelele nivelului: 1 = terminat, 2 = toate monedele, 4 = fără nicio lovitură; se adună din mai multe încercări
func raise_stars() -> void:
	var now := 1 | (2 if coins_left() == 0 else 0) | (0 if was_hit else 4)
	stars[level_idx] = int(stars.get(level_idx, 0)) | now; star_run = {now = now, all = stars[level_idx], t = 0}
const STAR_AT := [24, 46, 68]  # pasul la care apare fiecare stea pe ecranul de final
const STAR_NAMES := ["TERMINAT", "TOATE MONEDELE", "FĂRĂ LOVITURI"]
func _tick_stars() -> void:
	star_run.t += 1; var k := STAR_AT.find(star_run.t)
	if k >= 0 and star_run.all & (1 << k): sfx.append("star%d" % (k + 1))
	if star_run.t == 90 and star_run.now == 7: sfx.append("yay")

# ------------------------------------------------------------ pasul principal
func step() -> void:
	frame += 1
	_remember()
	match state:
		"play":
			if super_t > 0:
				super_t -= 1; _particles()
				if super_t == 0: finish_super()
			elif duel: _duel(); _common()
			else:
				_play(); _common()
				if state == "play" and not race: _secret()
		"duelEnd", "duelWin": duel_cheer(); _common()
		"dying":
			for p in players: p.vy += GRAV * 0.8; p.y += p.vy
			_common(); timer -= 1
			if timer <= 0:
				state = "over"; sfx.append("over")
				if race: save_race()
		"clear":
			for p in players:
				if p.on_ground and (timer + (20 if p.kind == "pigeon" else 0)) % 40 == 0: p.vy = -3.5; p.squash_v = 0.06
				p.vy = minf(p.vy + GRAV, MAXFALL); move_y(p); spring(p)
				if timer % 12 == 0: puff(p.x + 5, p.y - 4, 3, FEATHERS if p.kind == "pigeon" else SPARK, 1.2)
			_common(); _tick_stars(); timer -= 1
			if timer <= 0:
				if level_idx + 1 >= Levels.LEVELS.size(): state = "win"; winners = players.map(func(q): return q.kind); sfx.append("clear")
				else: load_level(level_idx + 1)

func _remember() -> void:
	ocam = cam
	for a in [players, enemies, bolts, fireballs, ghosts, lollies]: for o in a: o.ox = o.x; o.oy = o.y
	if dragon: dragon.ox = dragon.x; dragon.oy = dragon.y
	sky.ox = sky.x; sky.oy = sky.y
	for f in floats: f.oy = f.y

func _play() -> void:
	if race:
		_race()
		if state != "play": return
	if not ride_on():
		for p in players.duplicate():
			update_player(p); spring(p)
			if state != "play": return
	_ride()
	if state != "play": return
	_aval()
	if state != "play": return
	_duo(); _bolts()
	for p in players: update_laser(p); update_tongue(p)
	update_strikes(); update_petals(); _frogs()
	if state != "play": return
	_bamboo()
	if state != "play": return
	_dragon()
	if state != "play": return
	for p in players:
		for i in range(coins.size() - 1, -1, -1):
			var c: Dictionary = coins[i]
			if hit(p, c.x, c.y, 8, 8):
				coins.remove_at(i); get_coin(p, c.x, c.y)
		for i in range(lollies.size() - 1, -1, -1):
			var l: Dictionary = lollies[i]
			if not hit(p, l.x - 3, l.y, 14, 9): continue
			lollies.remove_at(i); events.append("bomboane"); p.candy = true; p.air_jumps = 1; score += 500; sfx.append("heart"); sfx.append("yay")
			if p.kind == "pigeon": p.flaps = 3
			if l.gold: p.gold = GOLD_T; p.candy_gold = true; sfx.append("super_mitu"); float_text("INVINCIBIL 5 SECUNDE!", p.x + 5, p.y - 8)
			else: float_text("DUBLĂ SĂRITURĂ!", p.x + 5, p.y - 8)
			puff(l.x + 4, l.y + 4, 16, GOLDEN if l.gold else CANDY, 1.8)
		for i in range(hearts.size() - 1, -1, -1):
			var h: Dictionary = hearts[i]
			if hit(p, h.x, h.y, 7, 6):
				hearts.remove_at(i); sfx.append("heart"); score += 50; lives[p.slot] = mini(maxi(lives[p.slot], dif().top), lives[p.slot] + 1)
				puff(h.x + 3, h.y + 3, 10, [Color("ff4d6d"), Color("ff7aa2"), Color.WHITE])
		if not flag.is_empty() and p.x + p.w > flag.x:
			state = "clear"; timer = 170; score += 500 + total_lives() * 100; sfx.append("clear"); raise_stars()
			for q in players: q.vx = 0.0
			if two: sfx.append("coo")
			puff(flag.x, flag.y - 60, 30, SPARK, 2.5, 1.5)
			return

func _particles() -> void:
	for i in range(particles.size() - 1, -1, -1):
		var q: Dictionary = particles[i]
		q.ox = q.x; q.oy = q.y; q.x += q.vx; q.y += q.vy; q.vy += 0.1; q.life -= 1
		if q.vy > 0 and q.y < height() and solid(fl(q.x), fl(q.y)): q.y = q.oy; q.vy = 0.0; q.vx *= 0.6   # praful se oprește pe pământ
		if q.life <= 0: particles.remove_at(i)

func _common() -> void:
	for l in lollies: # bomboana sare din ladă și rămâne pe pământ
		l.t += 1
		if l.rest: continue
		l.vy = minf(l.vy + 0.25, 4); l.y += l.vy
		var ty := fl(l.y + 10)
		if l.vy > 0 and solid(fl(l.x + 4), ty): l.y = ty * T - 10.0; l.rest = true
	for k in bumps.keys():
		bumps[k] -= 1
		if bumps[k] <= 0: bumps.erase(k)
	_particles()
	for i in range(floats.size() - 1, -1, -1):
		floats[i].y -= 0.4; floats[i].life -= 1
		if floats[i].life <= 0: floats.remove_at(i)
	if shake > 0: shake -= 1
	if banner > 0: banner -= 1
	for i in range(ghosts.size() - 1, -1, -1):
		var g: Dictionary = ghosts[i]
		g.t += 1; g.y -= 0.6; g.x += sin(g.t * 0.1) * 0.6
		if g.t > 110: ghosts.remove_at(i)
	# dragonul de pe cer e doar decor: nu atacă și nu poate fi lovit
	if dragon == null and level_idx < 3 and not duel:
		if sky.wait > 0: sky.wait -= 1
		else:
			sky.t += 1; sky.x += sky.dir * 0.7; sky.y = 22 + sin(sky.t * 0.025) * 10
			if sky.t % 160 == 80: sky.puff = 24
			if (sky.dir < 0 and sky.x < -70) or (sky.dir > 0 and sky.x > W + 60): sky.dir = -sky.dir; sky.t = 0; sky.y = 22.0; sky.wait = 360 + randi() % 300
		if sky.puff > 0: sky.puff -= 1
	if players.is_empty() or race or duel: return   # în cursă camera merge singură, iar arena de duel e cât ecranul
	if ride_on(): cam += (clampf(ride.x - (92 if players.size() > 1 and ride.kind != "gondola" else 70), 0, lw * T - W) - cam) * 0.2; return
	var focus := 0.0
	if players.size() > 1:
		for p in players: focus += (p.x + p.w / 2) / players.size()
	else: focus = players[0].x + players[0].w / 2 + players[0].face * 20
	if aval_on(): # se vede și ce vine din spate, și ce urmează
		focus = 10.0 if players.size() > 1 else 12.0
		for p in players: focus += (p.x + 5) / players.size()
	var goal: float = dragon.riddle.cam if dragon and not dragon.riddle.is_empty() else clampf(focus - W / 2, 0, lw * T - W)
	cam += (goal - cam) * 0.12

func _new_boss(kind: String, tx: int, ty: int, h: float, hp: int, cd: int) -> void:
	var d := Dragon.new(); dragon = d
	d.kind = kind; d.h = h; d.hp = hp; d.max_hp = hp; d.cd = cd
	d.x = tx * T - 24; d.y = (ty + 1) * T - h; d.base_y = d.y; d.ox = d.x; d.oy = d.y
