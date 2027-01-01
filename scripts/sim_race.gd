extends "res://scripts/sim_rides.gd"
## Cursa nesfârșită: personajele aleargă singure, tot mai repede; tu sari, frânezi (stânga), grăbești (dreapta) și arunci magie.
## Drumul se inventează bucată cu bucată, iar la fiecare bucată se schimbă lumea. Distanța e în metri (o dală = 1 m).
## Cursa zilei: drumul se face dintr-un număr scos din dată, deci e același pentru toți (și la fel ca în browser).
const RACE_WORLDS := [0, 4, 8, 12, 1, 6, 10, 13, 2, 5, 9, 14, 3, 7]   # ce lumi (niveluri) trec pe rând
const RACE_FOES := {1: "u", 2: "u", 3: "u", 4: "p", 5: "p", 6: "z", 7: "z", 8: "M", 9: "M", 10: "M", 12: "s", 13: "s", 14: "s"}   # restul au broaște
const RACE_V := [[1.8, 3.9], [2.0, 4.6], [2.3, 5.2]]     # viteza de la început și cea maximă: ușor, normal, greu
const RACE_TAIL := 24                                     # drum neted la capătul bucății, cât se schimbă lumea
const M32 := 0xFFFFFFFF
var _seed := -1            # zarul drumului; -1 = la întâmplare. Tot ce ține de drum folosește _road()

static func today() -> String: return Time.get_date_string_from_system()
func day_record(d: String, both: bool) -> int: return day_best.b[1 if both else 0] if day_best.d == d else 0
func race_record() -> int: return day_record(race.day, two) if race and race.day != "" else race_best
static func _imul(a: int, b: int) -> int: return ((a & M32) * (b & M32)) & M32
static func seed_of(s: String) -> int:
	var a := 2166136261
	for i in s.length(): a = _imul(a ^ s.unicode_at(i), 16777619)
	return a
func _road() -> float:
	if _seed < 0: return randf()
	_seed = (_seed + 0x6D2B79F5) & M32; var a := _seed
	var x := _imul(a ^ (a >> 15), 1 | a)
	x = ((x + _imul(x ^ (x >> 7), 61 | x)) & M32) ^ x
	return ((x ^ (x >> 14)) & M32) / 4294967296.0
func _rnd(a: int, b: int) -> int: return a + floori(_road() * (b - a + 1))

func race_v() -> Array: return RACE_V[1 if race.day != "" else difficulty]
func race_speed(m: float) -> float: var r := race_v(); return r[0] + (r[1] - r[0]) * (1 - exp(-m / 800.0))
func race_k() -> float: var r := race_v(); return (race.v - r[0]) / (r[1] - r[0])   # 0 = încet, 1 = viteză maximă
func race_spot(p: Player) -> float: return (66.0 if p.slot else 112.0) if two and players.size() > 1 else 96.0   # unde stă fiecare pe ecran

# inventarea drumului: coloane de câte 11 caractere, aceleași semne ca în LEVELS
var _out := []; var _big := 0; var _gr := ""; var _decor := []; var _heart := false
func _col(g := "", g2 := "") -> Array:
	var c := []; c.resize(11); c.fill("."); c[9] = g if g != "" else _gr; c[10] = g2 if g2 != "" else c[9]; _out.append(c); return c
func _flat(n: int, deco := true) -> void:
	for i in n:
		var c := _col(); _big -= 1
		if deco and _decor.size() and _road() < 0.3:
			var d: String = _decor[_rnd(0, _decor.size() - 1)]
			if d in "fbr": c[8] = d
			elif _big <= 0: c[8] = d; _big = 5
func _hole(n: int, water: bool, with_coins := true) -> void:
	for i in n:
		var c := _col("w" if water else ".")
		if with_coins: c[6 if i == 0 or i == n - 1 else 5] = "c"
func _part(k: String, world: int, stage: int, air: float, gap_max: int, calm: int, v0: float) -> void:
	match k:
		"gap": var n := _rnd(2, gap_max); _hole(n, _road() < 0.4)
		"spikes": for i in _rnd(1, maxi(1, mini(3, floori(air * 0.32)))): _col()[8] = "^"
		"frogs": for i in (_rnd(1, 3) if stage > 1 else 1): _col()[8] = "g"; _flat(2, false)
		"foes": # dușmanul lumii: câte unul, ca să ai loc să sari peste el
			var f: String = RACE_FOES.get(world, "")
			if f == "": _part("frogs", world, stage, air, gap_max, calm, v0)
			elif f == "u": var c := _col(); c[2] = "C"; c[3] = "u"; _flat(5, false)
			elif f == "p": _col()[3] = "p"; _flat(3, false)
			else: _col()[8] = f; _flat(2, false)
		"hill":
			var h := _rnd(1, 2) if stage > 0 else 1
			for i in _rnd(3, 5) + calm:
				var c := _col()
				for j in h: c[8 - j] = _gr
				if i > 1 and i % 2 == 0: c[7 - h] = "c"
		"islands":
			var w := _road() < 0.7
			for i in _rnd(2, 3):
				var g := _rnd(2, maxi(2, gap_max - 1)); _hole(g, w, false)
				for j in maxi(3, ceili(air) - g + 3):
					var c := _col("=", "w" if w else ".")
					if j % 2: c[7] = "c"
			_hole(2, w, false)
		"bricks":
			var n := _rnd(3, 5) + floori(v0); var h := stage % 2 == 1 and not _heart
			for i in n:
				var c := _col(); c[6] = "B"; c[5] = "h" if h and i == n / 2 else "c"
				if i == n - 1 and stage > 0: c[8] = "g"
			if h: _heart = true
			_flat(3)
		"coins": for i in 6: _col()[8 if i % 5 == 0 else 7] = "c"
func race_road(world: int, stage: int, m: int) -> Array:
	var map: Array = Levels.LEVELS[world].map; var ln := mini(200, 110 + stage * 15)
	_gr = map[9][0]; _out = []; _big = 0; _heart = false; _decor = Array(map[8].split("")).filter(func(c): return c in "tfblNAQRGemro")
	var v0 := race_speed(m); var v1 := race_speed(m + ln)
	var air := v0 * 2.19                                       # câte dale zboară o săritură întreagă
	var gap_max := maxi(2, floori(air * 0.6)); var calm := floori(v1 * 25 / 16 + 0.5)   # calm = timp de reacție
	var crate := false; var last := ""
	# primele bucăți sunt mai blânde, apoi apar toate obstacolele
	var bag := ["gap", "spikes", "frogs", "foes", "foes", "hill", "bricks", "coins"] + (["gap", "islands", "spikes", "frogs"] if stage > 0 else [])
	var crate_at := _rnd(30, ln - 40)
	while _out.size() < ln:
		_flat(calm + _rnd(1, 2 if stage > 3 else 4))
		if not crate and _out.size() >= crate_at: crate = true; _col()[8] = "O"; _flat(calm + 3, false)   # o singură ladă pe bucată
		var k: String = bag[_rnd(0, bag.size() - 1)]
		while k == last: k = bag[_rnd(0, bag.size() - 1)]
		last = k; _part(k, world, stage, air, gap_max, calm, v0)
	_flat(RACE_TAIL)
	return _out

## lipește bucata următoare după ce se vede acum pe ecran și mută totul înapoi spre stânga
func race_stage(first: bool) -> void:
	var drop := 0 if first else maxi(0, fl(cam) - 6); var sh := drop * T; var cols := []
	if first:
		_gr = Levels.LEVELS[RACE_WORLDS[0]].map[9][0]; _out = []
		for i in 18: var c := _col(); if i in [3, 14]: c[8] = "f"
		cols = _out
	else: for x in range(drop, lw): cols.append(tiles.map(func(r): return r[x]))
	if not first: race.stage += 1
	race.off += drop; level_idx = RACE_WORLDS[race.stage % RACE_WORLDS.size()]
	# pământul rămas de la lumea dinainte ia materialul lumii noi
	var g: String = Levels.LEVELS[level_idx].map[9][0]
	for c in cols: for y in 11: if c[y] in ["#", "C"]: c[y] = g
	var from := cols.size()
	_seed = seed_of("%s/%d" % [race.day, race.stage]) if race.day != "" else -1
	cols.append_array(race_road(level_idx, race.stage, race.off + from)); _seed = -1
	lw = cols.size(); tiles = range(11).map(func(y): return cols.map(func(c): return c[y]))
	for list in [enemies, coins, hearts, lollies, particles, floats, bolts, petals, ghosts, fireballs]:
		for i in range(list.size() - 1, -1, -1):
			var o = list[i]; o.x -= sh
			if list not in [coins, hearts, floats]: o.ox -= sh
			if o is Enemy: o.hx -= sh
			if o.x < -40: list.remove_at(i)
	for p in players: p.x -= sh; p.ox -= sh; p.safe_x -= sh
	cam -= sh; ocam -= sh; bumps.clear(); strikes.clear()
	for x in range(from, lw):
		for y in 11:
			var c: String = tiles[y][x]
			if c == "c": coins.append({x = x * T + 4.0, y = y * T + 4.0, ph = x * 0.7})
			elif c == "g" or FOES.has(c): new_enemy(c, x, y)
			elif c == "h": hearts.append({x = x * T + 4.0, y = y * T + 5.0})
			else: continue
			tiles[y][x] = "."
	map_id += 1; banner = 110
	if first: return
	flash_t = 6; sfx.append("start"); score += 200
	# bomboana ține o lume, iar cine a ieșit revine cu o viață, ca la nivelul următor
	for p in players: p.candy = false; p.candy_gold = false
	if two and players.size() == 1:
		var s: int = 0 if players[0].slot else 1; var q := _new_player(cam + 20, 40, "pigeon" if s else p1_kind, s)
		lives[s] = 1
		if s: players.append(q)
		else: players.push_front(q)
		_hover_start(q); float_text(NAMES[q.kind], q.x + 60, 60)

func start_race(both: bool, kind: String, daily: bool, day := "") -> void:
	clear_modes(); two = both; p1_kind = kind; level_idx = 0
	race = {stage = 0, off = 0, m = 0, v = 0.0, day = (day if day != "" else today()) if daily else "", best = 0, passed = false, is_new = false}
	race.v = race_speed(0); race.best = race_record()
	score = 0; lives = [dif().lives, dif().lives]; coin_count = 0; coin_peak = 0; was_hit = false; frame = 0
	players.append(_new_player(112 if two else 96, 8 * T + (6 if kind == "frog" else 2), kind, 0))
	if two: players.append(_new_player(66, 8 * T + 4, "pigeon", 1))
	race_stage(true); state = "play"

## alergatul: fiecare își ține locul pe ecran; stânga rămâi puțin în urmă, dreapta o iei înainte
func race_run(p: Player, c: Dictionary) -> void:
	var want := cam + race_spot(p) + (-44 if c.L and not c.R else (60 if c.R and not c.L else 0))
	var top: float = race.v + clampf((want - p.x) * 0.06, -race.v * 0.35, race.v * 0.4)
	p.face = 1; p.vx += (top - p.vx) * 0.25; p.running = p.on_ground and p.vx > SPEED + 0.2
func _hover_start(p: Player) -> void:
	p.hover = 60; p.inv = 90; p.vx = race.v; p.vy = 0.0; p.jump_buf = 0; p.charge = 0; p.laser = 0; p.storm = 0; p.quake = 0; p.tongue = 0
## după o cădere, personajul revine într-un balon și coboară singur când are pământ sub el
func race_hover(p: Player) -> void:
	p.hover -= 1; p.inv = maxi(p.inv, 70); p.on_ground = false; p.face = 1; p.running = false
	p.vx = race.v + clampf((cam + race_spot(p) - p.x) * 0.08, -2, 2); p.x += p.vx
	p.y += (34 + sin(frame * 0.1) * 3 - p.y) * 0.2
	if p.hover > 0 and not (p.hover < 40 and p.c.JP): return
	for f in range(16, 41, 2):
		var tx := fl(p.x + 5 + race.v * f)
		if not solid(tx, 9) or tile_at(tx, 8) == "^": return
	p.hover = 0; p.vx = race.v; p.vy = 0.0; puff(p.x + 5, p.y + 6, 12, WATER, 1.6); sfx.append("poof")
func race_lose(p: Player, water: bool) -> void:
	if water: sfx.append("splash"); puff(p.x + 5, p.y + p.h, 14, WATER, 1.6, 1.6)
	lives[p.slot] -= 1; was_hit = true; shake = 8; sfx.append("hurt")
	if lives[p.slot] <= 0:
		if players.size() <= 1: p.y = height() + 40; p.oy = p.y; die()
		else: knock_out(p)
		return
	p.x = cam + 30; p.y = 40.0; p.ox = p.x; p.oy = p.y; _hover_start(p)
## la fiecare pas: camera merge singură înainte, se numără metrii și se lipește drum nou
func _race() -> void:
	race.v = race_speed(race.m); cam += race.v
	var m := floori(race.off + cam / T)
	if m > race.m: score += (m - race.m) * 5; race.m = m
	if race.best > 0 and not race.passed and race.m > race.best: race.passed = true; sfx.append("yay"); sfx.append("heart"); float_text("RECORD NOU!", players[0].x + 20, players[0].y - 14)
	# cine se lovește de un zid și rămâne în urma ecranului pierde o viață
	for p in players.duplicate():
		if p.x + p.w < cam + 2:
			race_lose(p, false)
			if state != "play": return
	# bomboana scoasă din ladă zboară spre alergător
	for l in lollies:
		if l.t > 8:
			var p := nearest(l.x)
			if l.x - p.x < 40 and p.hover <= 0: l.x += race.v + (p.x - l.x) * 0.15; l.y += (p.y - l.y) * 0.25; l.vy = 0.0
	if cam + W + 2 * T > lw * T: race_stage(false)
## la sfârșit: recordul zilei e separat pentru unu și doi jucători; metrii din cursa zilei contează și la recordul cursei
func save_race() -> void:
	race.is_new = race.m > race_record()
	if race.is_new and race.day != "":
		if day_best.d != race.day: day_best.d = race.day; day_best.b = [0, 0]
		day_best.b[1 if two else 0] = race.m
	race_best = maxi(race_best, race.m)

## golește tot ce ține de un nivel sau de un mod de joc
func clear_modes() -> void:
	for a in [enemies, coins, hearts, particles, floats, bolts, fireballs, petals, strikes, ghosts, players, lollies]: a.clear()
	bumps.clear(); dragon = null; statue = {}; beaten = ""; flag = {}; duo = []; aval = null; ride = null; race = null; duel = null; door = null; secret = null
	super_t = 0; super_p = null; flash_t = 0; petal_gen = 0; petal_p = null; shake = 0; cam = 0.0; ocam = 0.0; was_hit = false; map_id += 1
	sky = {x = W + 40, y = 26.0, ox = W + 40, oy = 26.0, dir = -1, t = 0, wait = 200, puff = 0}
