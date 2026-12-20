extends RefCounted
## Regulile jocului, fără desen. Un pas = 1/60 s, coordonate în "unități" (dala = 16).
## Portat din index.html; valorile de fizică sunt aceleași.

const Levels := preload("res://scripts/levels.gd")
const W := 320.0
const T := 16
const GRAV := 0.36
const MAXFALL := 7.0
const SPEED := 1.9
const SUPER_T := 80
const CHARGE_FULL := 55    # pași de ținut apăsat pentru atacul încărcat (~1 secundă)
const LASER_T := 34
const MAXSPAN := W - 44    # cât de departe pot fi cei doi jucători unul de altul
const SOLID := "#BC=L"
const NAMES := {"cat": "MIȚU", "pigeon": "GUGU", "frog": "BROSCOI"}
const JUMP := {"cat": -6.3, "pigeon": -5.7, "frog": -7.3}

const SPARK := [Color("ffd93d"), Color("ff7aa2"), Color("b388ff"), Color.WHITE]
const WATER := [Color("8fd3ff"), Color("cfeeff"), Color.WHITE]
const PETALS := [Color("ff7aa2"), Color("ffb3cf"), Color.WHITE, Color("ff4d8d"), Color("ffd1e8"), Color("b388ff")]
const STORM := [Color("8fd3ff"), Color.WHITE, Color("ffd93d"), Color("b388ff")]
const FEATHERS := [Color("d6dbe6"), Color("9aa3b8"), Color("3fb59a"), Color.WHITE]
const DUST := [Color("fff4e0"), Color("e8d8c8")]
const FIRE := [Color("ff6b1a"), Color("ffd93d")]

class Player:
	var x := 0.0; var y := 0.0; var ox := 0.0; var oy := 0.0
	var w := 10.0; var h := 14.0
	var vx := 0.0; var vy := 0.0
	var kind := "cat"; var slot := 0; var face := 1
	var on_ground := false; var running := false; var out := false
	var coyote := 0; var jump_buf := 0; var inv := 0; var anim := 0.0
	var safe_x := 0.0; var safe_y := 0.0
	var cast_cd := 0; var cast_t := 0; var flaps := 0; var storm := 0
	var charge := 0; var laser := 0; var beam_len := 0.0; var proud := 0
	var tongue := 0; var tongue_reach := 0.0; var tongue_hit := false; var quake := 0
	var flap_t := 0        # doar pentru animație
	var squash := 0.0; var squash_v := 0.0
	var c := {"L": false, "R": false, "RUN": false, "JH": false, "JP": false, "MH": false, "MP": false}

class Enemy:
	var x := 0.0; var y := 0.0; var ox := 0.0; var oy := 0.0
	var w := 12.0; var h := 10.0
	var vx := 0.0; var vy := 0.0
	var alive := true; var squish := 0; var on_ground := false; var t := 0; var dir := -1

class Dragon:
	var x := 0.0; var y := 0.0; var ox := 0.0; var oy := 0.0; var base_y := 0.0
	var hp := 24; var max_hp := 24; var t := 0; var flash := 0; var cd := 150
	var dir := -1; var face := -1; var active := false; var dead := false; var death_t := 0; var fire_t := 0
	var phase := 0.0

var state := "play"        # play, dying, clear, over, win
var frame := 0
var level_idx := 0
var tiles: Array = []
var lw := 0
var two := false
var p1_kind := "cat"
var players: Array = []
var enemies: Array = []
var coins: Array = []
var hearts: Array = []
var flag: Dictionary = {}
var particles: Array = []
var floats: Array = []
var bumps := {}
var bolts: Array = []
var fireballs: Array = []
var petals: Array = []
var strikes: Array = []
var ghosts: Array = []
var dragon: Dragon = null
var cam := 0.0
var ocam := 0.0
var shake := 0
var timer := 0
var banner := 0
var super_t := 0
var super_p: Player = null
var flash_t := 0
var petal_gen := 0
var petal_p: Player = null
var sky := {}
var score := 0
var lives := [3, 3]
var coin_count := 0
var winners: Array = ["cat"]
var sfx: Array[String] = []    # sunete de redat la acest pas

func start(two_players: bool, kind := "cat", level := 0) -> void:
	two = two_players; p1_kind = kind
	score = 0; lives = [3, 3]; coin_count = 0
	load_level(level)

func load_level(i: int) -> void:
	level_idx = i; state = "play"
	tiles = Levels.LEVELS[i].map.map(func(r: String): return Array(r.split("")))
	lw = tiles[0].size()
	for a in [enemies, coins, hearts, particles, floats, bolts, fireballs, petals, strikes, ghosts, players]: a.clear()
	bumps.clear(); dragon = null; flag = {}
	for y in tiles.size():
		for x in lw:
			var c: String = tiles[y][x]
			match c:
				"P":
					players = [_new_player(x * T + 3, y * T + (6 if p1_kind == "frog" else 2), p1_kind, 0)]
					if two:
						players.append(_new_player(maxf(0.0, x * T - 12), y * T + 4, "pigeon", 1))
						for q in players: if lives[q.slot] <= 0: lives[q.slot] = 1
				"c": coins.append({x = x * T + 4.0, y = y * T + 4.0, ph = x * 0.7})
				"g":
					var e := Enemy.new(); e.x = x * T + 2; e.y = y * T + 6; e.ox = e.x; e.oy = e.y
					e.t = 30 + (x * 13) % 60; enemies.append(e)
				"h": hearts.append({x = x * T + 4.0, y = y * T + 5.0})
				"F": flag = {x = x * T + 7.0, y = float(y * T)}
				"D":
					dragon = Dragon.new(); dragon.x = x * T; dragon.y = y * T; dragon.base_y = y * T
					dragon.ox = dragon.x; dragon.oy = dragon.y
			if c in ["P", "c", "g", "h", "F", "D"]: tiles[y][x] = "."
	cam = 0.0; ocam = 0.0; banner = 130; super_t = 0; super_p = null; flash_t = 0; petal_gen = 0; petal_p = null; shake = 0
	sky = {x = W + 40, y = 26.0, ox = W + 40, oy = 26.0, dir = -1, t = 0, wait = 200, puff = 0}

func _new_player(x: float, y: float, kind: String, slot: int) -> Player:
	var p := Player.new()
	p.x = x; p.y = y; p.ox = x; p.oy = y; p.safe_x = x; p.safe_y = y; p.kind = kind; p.slot = slot
	p.h = 12.0 if kind == "pigeon" else (10.0 if kind == "frog" else 14.0)
	return p

# ------------------------------------------------------------ ajutoare
func tile_at(tx: int, ty: int) -> String:
	return "." if ty < 0 or ty >= tiles.size() or tx < 0 or tx >= lw else tiles[ty][tx]
func solid(tx: int, ty: int) -> bool:
	if tx < 0 or tx >= lw: return true
	if ty < 0 or ty >= tiles.size(): return false
	return SOLID.contains(tiles[ty][tx])
static func fl(v: float) -> int: return floori(v / T)
func height() -> float: return tiles.size() * T
func other(p: Player) -> Player:
	for q in players: if q != p: return q
	return null
func nearest(x: float) -> Player:
	var b: Player = players[0]
	for p in players: if absf(p.x - x) < absf(b.x - x): b = p
	return b
static func hit(a, bx: float, by: float, bw: float, bh: float) -> bool:
	return a.x < bx + bw and a.x + a.w > bx and a.y < by + bh and a.y + a.h > by
static func hitr(r: Rect2, a) -> bool:
	return r.position.x < a.x + a.w and r.end.x > a.x and r.position.y < a.y + a.h and r.end.y > a.y

func move_x(o) -> bool:
	o.x += o.vx
	var top := fl(o.y); var bot := fl(o.y + o.h - 0.01)
	if o.vx > 0:
		var tx := fl(o.x + o.w)
		for ty in range(top, bot + 1): if solid(tx, ty): o.x = tx * T - o.w; return true
	elif o.vx < 0:
		var tx := fl(o.x)
		for ty in range(top, bot + 1): if solid(tx, ty): o.x = (tx + 1) * T; return true
	return false

## întoarce dala lovită cu capul, sau (-1, -1)
func move_y(o) -> Vector2i:
	o.y += o.vy; o.on_ground = false
	var l := fl(o.x); var r := fl(o.x + o.w - 0.01)
	if o.vy > 0:
		var ty := fl(o.y + o.h)
		for tx in range(l, r + 1):
			if solid(tx, ty): o.y = ty * T - o.h; o.vy = 0.0; o.on_ground = true; break
	elif o.vy < 0:
		var ty := fl(o.y); var cx := fl(o.x + o.w / 2)
		for tx in range(l, r + 1):
			if solid(tx, ty):
				o.y = (ty + 1) * T; o.vy = 0.0
				return Vector2i(cx, ty) if solid(cx, ty) else Vector2i(tx, ty)
	return Vector2i(-1, -1)

func in_water(o) -> bool:
	var b := fl(o.y + o.h - 0.01)
	for tx in range(fl(o.x), fl(o.x + o.w - 0.01) + 1):
		if tile_at(tx, b) == "w":
			var surf := not (tile_at(tx, b - 1) in ["w", "L"])
			if o.y + o.h > b * T + (7 if surf else 0): return true
	return false

func puff(x: float, y: float, n: int, colors: Array, spd := 1.5, up := 1.0) -> void:
	for i in n:
		var life := 20 + randf() * 20
		particles.append({x = x, y = y, ox = x, oy = y, vx = (randf() - 0.5) * spd * 2, vy = -randf() * spd * up, life = life, max = life, c = colors[i % colors.size()]})
func float_text(s: String, x: float, y: float) -> void: floats.append({s = s, x = x, y = y, oy = y, life = 50})

# ------------------------------------------------------------ răniri
func hurt(p: Player, from_x: float) -> void:
	if p.inv > 0 or state != "play": return
	lives[p.slot] -= 1; shake = 10; sfx.append("hurt")
	if p.kind == "pigeon": puff(p.x + 5, p.y + 6, 8, FEATHERS, 1.4)
	if lives[p.slot] <= 0: knock_out(p); return
	p.inv = 90; p.vy = -3.5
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
	float_text(NAMES[p.kind] + " A IEȘIT", p.x + 5, minf(p.y, height() - 30) - 10)
func fall_reset(p: Player, water: bool) -> void:
	if water: sfx.append("splash"); puff(p.x + 5, p.y + p.h, 22, WATER, 1.7, 1.8)
	lives[p.slot] -= 1; shake = 8
	if not water: sfx.append("hurt")
	if lives[p.slot] <= 0:
		if players.size() <= 1: p.y = height() + 40; p.oy = p.y; die()
		else: knock_out(p)
		return
	p.x = p.safe_x; p.y = p.safe_y - 2; p.vx = 0.0; p.vy = 0.0; p.inv = 90; p.jump_buf = 0
	var o := other(p)
	if o and absf(p.x - o.x) > MAXSPAN - 10:
		p.x = o.safe_x; p.y = o.safe_y - 2
	else:
		for k in 2:
			var nx := p.x - T; var fy := fl(p.y + p.h + 3)
			if nx >= 0 and solid(fl(nx), fy) and solid(fl(nx + p.w), fy) and not solid(fl(nx), fy - 1): p.x = nx
	p.ox = p.x; p.oy = p.y
	puff(p.x + 5, p.y + 6, 10, SPARK, 1.4)
func kill_enemy(e: Enemy, pts := 100) -> void:
	e.alive = false; e.squish = 40; score += pts; sfx.append("stomp")
	puff(e.x + 6, e.y + 4, 10, [Color("5a9a3c"), Color("c9e07a"), Color.WHITE])
	float_text(str(pts), e.x + 6, e.y - 4)
func hit_dragon(dmg: int) -> void:
	var d := dragon
	if d == null or d.dead: return
	d.hp -= dmg; d.flash = 10; sfx.append("dhit"); score += 50
	puff(d.x + 32, d.y + 20, 8, SPARK, 2)
	if d.hp <= 0:
		d.dead = true; d.death_t = 120; sfx.append("boom"); shake = 30; score += 5000
		fireballs.clear(); float_text("5000", d.x + 32, d.y)
func dragon_box() -> Rect2:
	return Rect2(dragon.x - 4 if dragon.face < 0 else dragon.x + 12, dragon.y + 4, 56, 38)
func dragon_alive() -> bool: return dragon != null and not dragon.dead

# ------------------------------------------------------------ atacuri
func cast(p: Player) -> void:
	if p.cast_cd > 0 or bolts.filter(func(b): return b.owner == p).size() >= 3: return
	if p.kind == "frog":
		p.tongue = 16; p.tongue_hit = false; p.cast_cd = 20; p.cast_t = 16; sfx.append("tongue"); return
	var bx := p.x + p.w + 2 if p.face > 0 else p.x - 8
	var pig := p.kind == "pigeon"
	bolts.append({x = bx, y = p.y + 6, ox = bx, oy = p.y + 6, vx = p.face * (5.0 if pig else 4.2), vy = 0.0, life = 60 if pig else 75, t = 0, owner = p, feather = pig, boss = false})
	p.cast_cd = 14 if pig else 16; p.cast_t = 8 if pig else 12; sfx.append("feather" if pig else "magic")
func fire_laser(p: Player) -> void:
	p.laser = LASER_T; p.charge = 0; p.cast_t = 0; p.vx = -p.face * 1.4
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
	var box := laser_box(p); var end_x := box.end.x if p.face > 0 else box.position.x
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
	super_t = SUPER_T; super_p = p; p.charge = 0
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
			petals.append({x = x, y = y, ox = x, oy = y, vx = p.face * (2.4 + randf() * 2.6), vy = -1.6 + randf() * 2.2, ph = randf() * TAU, life = 80 + randf() * 40, c = PETALS.pick_random()})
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
func update_player(p: Player) -> void:
	var c := p.c; var pig := p.kind == "pigeon"
	var run: bool = c.RUN and p.laser <= 0
	var top := SPEED * 1.85 if run else SPEED
	p.running = run and p.on_ground and absf(p.vx) > SPEED + 0.2
	var vx0 := p.vx
	var acc := (0.3 if p.on_ground else 0.2) * (1.4 if run else 1.0)
	if p.laser > 0: p.vx *= 0.85
	elif c.L and not c.R: p.vx -= acc; p.face = -1
	elif c.R and not c.L: p.vx += acc; p.face = 1
	else:
		p.vx *= 0.72 if p.on_ground else 0.92
		if absf(p.vx) < 0.05: p.vx = 0.0
	if p.proud > 0: p.proud -= 1
	# în original accelerația nu avea limită; aici viteza rămâne la valoarea prevăzută,
	# iar după fugă frânează ușor înapoi la mers
	if absf(p.vx) > top: p.vx = signf(p.vx) * maxf(top, minf(absf(p.vx), absf(vx0)) - 0.15)
	var o := other(p)
	if o:
		var dx := p.x + p.vx - o.x
		if dx > MAXSPAN and p.vx > 0: p.vx = maxf(0, o.x + MAXSPAN - p.x)
		if dx < -MAXSPAN and p.vx < 0: p.vx = minf(0, o.x - MAXSPAN - p.x)
	p.jump_buf = 8 if c.JP else p.jump_buf - 1
	p.coyote = 6 if p.on_ground else p.coyote - 1
	if p.on_ground: p.flaps = 2
	if p.flap_t > 0: p.flap_t -= 1
	if p.jump_buf > 0 and p.coyote > 0:
		p.vy = JUMP[p.kind]; p.jump_buf = 0; p.coyote = 0; sfx.append("flap" if pig else "jump")
		p.squash_v = 0.07; p.flap_t = 16
		puff(p.x + 5, p.y + p.h, 5, DUST, 0.8, 0.5)
	elif pig and c.JP and not p.on_ground and p.coyote <= 0 and p.flaps > 0:
		p.vy = -4.3; p.flaps -= 1; p.jump_buf = 0; sfx.append("flap"); p.squash_v = 0.05; p.flap_t = 16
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
		p.storm -= 1; p.vx *= 0.85; p.flaps = 2; p.flap_t = 16
		p.vy = -0.9 if p.storm > 50 else sin(frame * 0.15) * 0.4
		if frame % 3 == 0: puff(p.x + 5, p.y + 6, 1, STORM, 1.2)
	else: p.vy += GRAV + (GRAV * 1.3 if not c.JH and p.vy < 0 and p.quake == 0 else 0.0)
	var max_fall := 1.1 if pig and c.JH else MAXFALL
	if p.vy > max_fall: p.vy = maxf(max_fall, p.vy - 0.6)
	var was := p.on_ground; var fall_v := p.vy
	if move_x(p): p.vx = 0.0
	var h := move_y(p)
	if h.x >= 0 and tile_at(h.x, h.y) == "B":
		bumps[h] = 10; sfx.append("bump")
		for e in enemies: if e.alive and absf(e.x + 6 - (h.x * T + 8)) < 14 and absf(e.y + e.h - h.y * T) < 3: kill_enemy(e)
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
	# țepi
	var b := fl(p.y + p.h - 0.01)
	for tx in range(fl(p.x), fl(p.x + p.w - 0.01) + 1):
		if tile_at(tx, b) == "^" and p.y + p.h > b * T + 9: hurt(p, tx * T + 8)
	if state != "play" or p.out: return
	if in_water(p): fall_reset(p, true); return
	if p.y > height() + 24: fall_reset(p, false)

func spring(p: Player) -> void:
	p.squash_v += -p.squash * 0.22; p.squash_v *= 0.74; p.squash += p.squash_v

# ------------------------------------------------------------ pasul principal
func step() -> void:
	frame += 1
	_remember()
	match state:
		"play":
			if super_t > 0:
				super_t -= 1; _particles()
				if super_t == 0: finish_super()
			else:
				_play(); _common()
		"dying":
			for p in players: p.vy += GRAV * 0.8; p.y += p.vy
			_common(); timer -= 1
			if timer <= 0: state = "over"; sfx.append("over")
		"clear":
			for p in players:
				if p.on_ground and (timer + (20 if p.kind == "pigeon" else 0)) % 40 == 0: p.vy = -3.5; p.squash_v = 0.06
				p.vy = minf(p.vy + GRAV, MAXFALL); move_y(p); spring(p)
				if timer % 12 == 0: puff(p.x + 5, p.y - 4, 3, FEATHERS if p.kind == "pigeon" else SPARK, 1.2)
			_common(); timer -= 1
			if timer <= 0:
				if level_idx + 1 >= Levels.LEVELS.size(): state = "win"; winners = players.map(func(q): return q.kind); sfx.append("clear")
				else: load_level(level_idx + 1)

func _remember() -> void:
	ocam = cam
	for a in [players, enemies, bolts, fireballs, ghosts]: for o in a: o.ox = o.x; o.oy = o.y
	if dragon: dragon.ox = dragon.x; dragon.oy = dragon.y
	sky.ox = sky.x; sky.oy = sky.y
	for f in floats: f.oy = f.y

func _play() -> void:
	for p in players.duplicate():
		update_player(p); spring(p)
		if state != "play": return
	_bolts()
	for p in players: update_laser(p); update_tongue(p)
	update_strikes(); update_petals(); _frogs()
	if state != "play": return
	_dragon()
	if state != "play": return
	for p in players:
		for i in range(coins.size() - 1, -1, -1):
			var c: Dictionary = coins[i]
			if hit(p, c.x, c.y, 8, 8):
				coins.remove_at(i); coin_count += 1; score += 10; sfx.append("coin")
				puff(c.x + 4, c.y + 4, 8, [Color("ffd93d"), Color.WHITE, Color("ffe98a")], 1.2)
				if coin_count % 30 == 0 and lives[p.slot] < 5: lives[p.slot] += 1; sfx.append("heart"); float_text("+1 VIAȚĂ", c.x + 4, c.y - 6)
		for i in range(hearts.size() - 1, -1, -1):
			var h: Dictionary = hearts[i]
			if hit(p, h.x, h.y, 7, 6):
				hearts.remove_at(i); sfx.append("heart"); score += 50; lives[p.slot] = mini(5, lives[p.slot] + 1)
				puff(h.x + 3, h.y + 3, 10, [Color("ff4d6d"), Color("ff7aa2"), Color.WHITE])
		if not flag.is_empty() and p.x + p.w > flag.x:
			state = "clear"; timer = 170; score += 500 + total_lives() * 100; sfx.append("clear")
			for q in players: q.vx = 0.0
			if two: sfx.append("coo")
			puff(flag.x, flag.y - 60, 30, SPARK, 2.5, 1.5)
			return

func total_lives() -> int: return lives[0] + lives[1] if two else lives[0]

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
		var gone: bool = b.life <= 0 or (not b.boss and solid(fl(b.x), fl(b.y)))
		var box := Rect2(b.x - 3, b.y - 3, 6, 6)
		if not gone: for e in enemies: if e.alive and hitr(box, e): kill_enemy(e); gone = true; break
		if not gone:
			for j in range(fireballs.size() - 1, -1, -1):
				var f: Dictionary = fireballs[j]
				if absf(f.x - b.x) < 7 and absf(f.y - b.y) < 7: fireballs.remove_at(j); score += 20; gone = true; break
		if not gone and dragon_alive() and box.intersects(dragon_box()): hit_dragon(1); gone = true
		if gone: bolts.remove_at(i); sfx.append("poof"); puff(b.x, b.y, 8, FEATHERS if b.feather else SPARK, 1.4)

func _frogs() -> void:
	for e in enemies:
		if not e.alive:
			if e.squish > 0: e.squish -= 1
			continue
		if absf(e.x - cam - W / 2) > W: continue
		var p := nearest(e.x)
		e.vy = minf(e.vy + GRAV, MAXFALL)
		if e.on_ground:
			e.vx *= 0.6; e.t -= 1
			if e.t <= 0:
				var dir := -1 if p.x < e.x else 1
				var safe := func(d: int) -> bool:
					var lx := fl(e.x + 6 + d * 30); var gy := fl(e.y + e.h + 2)
					return solid(lx, gy) and tile_at(lx, gy - 1) != "^"
				if not safe.call(dir): dir = -dir
				e.dir = dir; e.vy = -4.2; e.vx = dir * 1.1 if safe.call(dir) else 0.0; e.t = 70 + randi() % 50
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

func _dragon() -> void:
	var d := dragon
	if d == null: return
	if d.dead:
		d.t += 1; d.y += 0.4; d.phase += 0.05; d.flash = 4 if d.death_t % 8 < 4 else 0
		if d.death_t % 6 == 0: puff(d.x + randf() * 64, d.y + randf() * 46, 8, FIRE + [Color.WHITE, Color("d94141")], 2.2)
		d.death_t -= 1
		if d.death_t <= 0: dragon = null; state = "clear"; timer = 200; sfx.append("clear"); score += total_lives() * 100
		return
	var p := nearest(d.x + 32)
	if not d.active:
		d.phase += 0.1
		if absf(d.x - p.x) < 250: d.active = true; sfx.append("roar"); shake = 12
		else: return
	d.t += 1
	if d.flash > 0: d.flash -= 1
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
			fireballs.append({x = mx, y = my, ox = mx, oy = my, vx = cos(aa) * sp, vy = sin(aa) * sp, life = 240})
		d.cd = 85 if angry else 125; d.fire_t = 16; sfx.append("fire")
	var box := dragon_box()
	for q in players.duplicate():
		if q.out or not hitr(box, q): continue
		if q.vy > 0 and q.y + q.h - box.position.y < 8 + q.vy:
			hit_dragon(1); q.vy = -5.5
			if q.kind == "pigeon": q.flaps = 2
		else: hurt(q, box.get_center().x)
		if state != "play": return
	for i in range(fireballs.size() - 1, -1, -1):
		if i >= fireballs.size(): continue
		var f: Dictionary = fireballs[i]
		f.x += f.vx; f.y += f.vy; f.life -= 1
		if frame % 2 == 0: particles.append({x = f.x, y = f.y, ox = f.x, oy = f.y, vx = 0.0, vy = -0.3, life = 12.0, max = 12.0, c = FIRE[(frame / 2) % 2]})
		if f.life <= 0 or solid(fl(f.x), fl(f.y)): fireballs.remove_at(i); puff(f.x, f.y, 5, FIRE, 1); continue
		for q in players.duplicate():
			if not q.out and hit(q, f.x - 3, f.y - 3, 6, 6): fireballs.remove_at(i); hurt(q, f.x); break
		if state != "play": return

func _particles() -> void:
	for i in range(particles.size() - 1, -1, -1):
		var q: Dictionary = particles[i]
		q.ox = q.x; q.oy = q.y; q.x += q.vx; q.y += q.vy; q.vy += 0.1; q.life -= 1
		if q.vy > 0 and solid(fl(q.x), fl(q.y)): q.y = q.oy; q.vy = 0.0; q.vx *= 0.6   # praful se oprește pe pământ
		if q.life <= 0: particles.remove_at(i)

func _common() -> void:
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
	if dragon == null:
		if sky.wait > 0: sky.wait -= 1
		else:
			sky.t += 1; sky.x += sky.dir * 0.7; sky.y = 22 + sin(sky.t * 0.025) * 10
			if sky.t % 160 == 80: sky.puff = 24
			if (sky.dir < 0 and sky.x < -70) or (sky.dir > 0 and sky.x > W + 60): sky.dir = -sky.dir; sky.t = 0; sky.y = 22.0; sky.wait = 360 + randi() % 300
		if sky.puff > 0: sky.puff -= 1
	if players.is_empty(): return
	var focus := 0.0
	if players.size() > 1:
		for p in players: focus += (p.x + p.w / 2) / players.size()
	else: focus = players[0].x + players[0].w / 2 + players[0].face * 20
	cam += (clampf(focus - W / 2, 0, lw * T - W) - cam) * 0.12
