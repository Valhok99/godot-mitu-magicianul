extends Node2D
## Personaje, dușmani, boșii (dragonul, trolul, leul, Sfinxul), proiectile și particule. Pozițiile sunt interpolate între doi pași ai jocului.
const Sp := preload("res://scripts/sprites.gd")
const Sim := preload("res://scripts/sim.gd")
const Modes := preload("res://scripts/mode_art.gd")
const Riddles := preload("res://scripts/riddles.gd")
const Lang := preload("res://scripts/lang.gd")
const Txt := preload("res://scripts/px_text.gd")
var m
var items: Texture2D = preload("res://assets/sprites/items.png")
var dr = {}
var trol: Texture2D = preload("res://assets/sprites/trol.png")
var scut: Texture2D = preload("res://assets/sprites/scut.png")
var leu: Texture2D = preload("res://assets/sprites/leu.png")
var shots: Texture2D = preload("res://assets/sprites/proiectile.png")
var candy: Texture2D = preload("res://assets/sprites/bomboane.png")
var foe := {}
var sfinx: Texture2D = preload("res://assets/sprites/sfinx.png")
var modes := Modes.new()
var rot = {}      # înclinarea lină a fiecărui jucător

func _ready() -> void:
	for n in ["liliac", "hot", "bulgare", "maimuta", "scorpion", "bat_bambus", "scarabeu"]: foe[n] = load("res://assets/sprites/%s.png" % n)
	for n in ["body", "wing", "wing_far", "head"]: dr[n] = load("res://assets/sprites/dragon_%s.png" % n)
func _process(_d: float) -> void: queue_redraw()

func pos(o) -> Vector2: return Vector2(lerpf(o.ox, o.x, m.alpha), lerpf(o.oy, o.y, m.alpha)) * 2.0
func px(x: float, y: float, w: float, h: float, c: Color) -> void: draw_rect(Rect2(roundf(x), roundf(y), w, h), c)
func item(row: int, f: int, c: Vector2, mod := Color.WHITE, flip := false, sc := 1.0) -> void:
	draw_set_transform(c, 0, Vector2(-sc if flip else sc, sc))
	draw_texture_rect_region(items, Rect2(-12, -12, 24, 24), Rect2(f * 24, row * 24, 24, 24), mod)
	draw_set_transform(Vector2.ZERO)

func shadow(cx: float, feet: float, w: float) -> void:
	var tx = Sim.fl(cx / 2)
	for ty in range(maxi(0, Sim.fl(feet / 2 - 1)), 11):
		if m.sim.solid(tx, ty):
			var d = ty * 32 - feet
			if d < -4 or d > 110: return
			var k = 1.0 - d / 130.0; var ww = roundf(w * k)
			px(cx - ww / 2, ty * 32, ww, 2, Color(0.1, 0.05, 0.2, 0.3 * k)); px(cx - ww / 2 + 3, ty * 32 + 2, ww - 6, 1, Color(0.1, 0.05, 0.2, 0.2 * k))
			return

func anim_of(p) -> Array:
	var t: float = m.time
	if m.sim.state == "dying": return ["hurt", 0]
	if p.stun > 0: return ["hurt", 0]
	if p.bub > 0: return ["glide" if p.kind == "pigeon" else "jump", t * 10 if p.kind == "pigeon" else 1]
	if p.inv > m.sim.dif().inv - 18 and not m.sim.ride_on(): return ["hurt", 0]
	if p.laser > 0 and p.kind == "cat": return ["blast", t * 14]
	if p.storm > 0: return ["fly", t * 20]
	if p.charge > 12: return ["charge", t * (14 if p.charge >= Sim.CHARGE_FULL else 9)]
	if p.cast_t > 0:
		var n = 16.0 if p.kind == "frog" else (8.0 if p.kind == "pigeon" else 12.0)
		return ["cast", (1.0 - p.cast_t / n) * 4]
	if not p.on_ground:
		if p.kind == "pigeon":
			if p.flap_t > 0: return ["fly", (16 - p.flap_t) / 2.0]
			return ["glide", t * 12] if p.c.JH and p.vy > 0 else ["fall", t * 12]
		if p.vy < 0.6: return ["jump", clampf((p.vy + 6.3) / 2.4, 0, Sp.count(p.kind, "jump") - 1)]
		return ["fall", t * 12]
	if p.proud > 0 and p.kind != "pigeon": return ["proud", t * 12]
	if absf(p.vx) > 0.3:
		return ["run", p.anim / 18.0 * Sp.count(p.kind, "run")] if p.running else ["walk", p.anim / 11.0 * Sp.count(p.kind, "walk")]
	return ["idle", t * 9]

func _draw() -> void:
	if m.in_menu(): return
	var sim = m.sim; var t: float = m.time
	for e in sim.enemies:
		var q = pos(e); if q.x < m.cam_x - 60 or q.x > m.cam_x + 700: continue
		if e.kind != "":
			if e.alive or e.squish > 0: _foe(e, q)
			continue
		var feet = Vector2(q.x + 12, q.y + 20)
		if e.alive:
			shadow(feet.x, feet.y, 26)
			if e.on_ground: Sp.draw(self, "enemy", "crouch" if e.t < 10 else "idle", (10 - e.t) / 5.0 if e.t < 10 else t * 8 + e.x, feet, e.dir)
			else: Sp.draw(self, "enemy", "jump" if e.vy < 0 else "fall", t * 8, feet, e.dir, Vector2.ONE, clampf(e.vy * 0.05, -0.2, 0.25) * e.dir)
		elif e.squish > 0:
			var k: float = e.squish / 40.0
			Sp.draw(self, "enemy", "hurt", 0, feet + Vector2(0, 2), e.dir, Vector2(1.25, 0.34), 0, Color(1, 1, 1, minf(1, k * 2.5)))
	if not sim.statue.is_empty(): _statue(sim.statue)
	if sim.dragon:
		match sim.dragon.kind:
			"troll": _troll(sim.dragon)
			"lion": _lion(sim.dragon)
			"sphinx": _sphinx(sim.dragon)
			_: _dragon(sim.dragon)
	if sim.dragon and not sim.dragon.riddle.is_empty(): tablets(self, sim.dragon.riddle)
	for l in sim.lollies:
		var c := pos(l) + Vector2(8, 8 + (sin(l.t * 0.1) * 3 if l.rest else 0.0)); shadow(c.x, pos(l).y + 20, 20)
		draw_texture_rect_region(candy, Rect2(c - Vector2(20, 14), Vector2(40, 28)), Rect2((int(l.t / 5) % 8) * 40, 28 if l.gold else 0, 40, 28))
	for p in sim.players: _player(p)
	for g in sim.ghosts:
		var q = pos(g); var c = Color(0.8, 0.9, 1, maxf(0, 0.75 - g.t / 150.0))
		Sp.draw(self, g.p.kind, "fly" if g.p.kind == "pigeon" else "charge", t * 10, q + Vector2(10, 28), 1, Vector2.ONE, sin(t * 3) * 0.1, c, Save.acc[g.p.kind])
		px(q.x, q.y - 22, 20, 2, Color(1, 0.85, 0.3, c.a)); px(q.x + 2, q.y - 24, 16, 2, Color(1, 0.95, 0.6, c.a))
	for b in sim.bolts:
		if b.feather: item(3, int(t * 18) % 4, pos(b), Color.WHITE, b.vx < 0)
		else:
			for k in 3: item(2, int(t * 20 + k) % 6, pos(b) - Vector2(b.vx, b.vy) * (3.2 * (k + 1)), [Color(1, 0.6, 0.85, 0.5), Color(0.7, 0.55, 1, 0.35), Color(0.6, 0.8, 1, 0.2)][k], false, 0.85 - k * 0.2)
			item(2, int(t * 20) % 6, pos(b))
	for f in sim.fireballs:
		if f.k != "fire": _shot(f); continue
		for k in 3: item(4, int(t * 18 + k * 2) % 6, pos(f) - Vector2(f.vx, f.vy) * (4.0 * (k + 1)), Color(1, 0.7 - k * 0.15, 0.4, 0.45 - k * 0.13), false, 0.8 - k * 0.2)
		item(4, int(t * 18) % 6, pos(f))
	for s in sim.strikes: if s.t > 0 and s.pts.size(): _bolt(s)
	for q in sim.particles:
		var k: float = clampf(q.life / q.max, 0, 1); var s = 4.0 if k > 0.6 else (3.0 if k > 0.3 else 2.0); var a = pos(q)
		px(a.x - s / 2, a.y - s / 2, s, s, Color(q.c, minf(1, k * 3)))
	for q in sim.petals: item(5, 1 + int(q.ph * 1.3) % 4, pos(q), q.c, false, 1.0)
	for f in sim.floats: Txt.draw(self, f.s, f.x * 2, lerpf(f.oy, f.y, m.alpha) * 2, 2 if f.life > 44 else 1.0 + 1.0, Color(1, 0.95, 0.6, minf(1, f.life / 12.0)), 1, Color(0.17, 0.11, 0.18, minf(1, f.life / 12.0)))

func _player(p) -> void:
	var sim = m.sim; var t: float = m.time
	var q = pos(p); var feet = Vector2(q.x + p.w, q.y + p.h * 2)
	if p.snow > 0: _snow_roll(p, feet); return
	if not sim.ride_on(): shadow(feet.x, feet.y, 26)
	var a = anim_of(p)
	var target = 0.0
	if not p.on_ground and sim.state == "play": target = clampf(p.vy * 0.022, -0.12, 0.14) * p.face
	rot[p] = lerpf(rot.get(p, 0.0), target, 0.2)
	var full: bool = p.charge >= Sim.CHARGE_FULL or p.storm > 0
	if full and sim.state == "play": feet.x += sin(t * 70) * 1.4
	var sc = Vector2(1.0 - p.squash * 0.8, 1.0 + p.squash)
	var mod = Color.WHITE
	if p.inv > 0 and sim.state == "play": mod = Color(1, 1, 1, 0.45 + 0.45 * sin(p.inv * 0.75))
	if p.inv > m.sim.dif().inv - 6: mod = Color(3, 2, 2)
	if p.gold > 0 and (p.gold > 60 or p.gold % 12 < 6): mod = Color(1.35, 1.2, 0.75)
	if p.running:
		for k in 3:
			var ln = 14.0 + fposmod(t * 160 + k * 21, 22); var y = feet.y - 8 - k * 11
			px(feet.x - 20 - ln - k * 4 if p.face > 0 else feet.x + 20 + k * 4, y, ln, 1 + k % 2, Color(1, 1, 1, 0.5 - k * 0.1))
		for k in 2: Sp.draw(self, p.kind, a[0], a[1], feet - Vector2(p.vx * (5 + k * 5), 0), p.face, sc, rot[p], Color(0.7, 0.55, 1, 0.22 - k * 0.1))
	if p.kind == "cat" and p.laser > 0: _laser(p, q)
	Sp.draw(self, p.kind, a[0], a[1], feet, p.face, sc, rot[p], mod, Save.acc[p.kind])
	if p.kind == "frog" and p.tongue > 0: _tongue(p, q)
	if p.charge > 12 or p.storm > 0:
		# scântei care se strâng în jurul personajului
		var n = 8 if full else 5; var cols: Array = Sim.STORM if p.kind == "pigeon" else Sim.SPARK
		for i in n:
			var an = t * (9 if full else 5) + i * TAU / n; var r = 25.0 if full else 25 + 26 * (1.0 - minf(1, p.charge / 55.0)) * fposmod(1.0 - t * 1.4 - i * 0.3, 1.0)
			var c = feet + Vector2(cos(an) * r, -22 + sin(an) * r * 0.8); var s = 4.0 if (i + int(t * 10)) % 3 == 0 else 3.0
			px(c.x - s / 2, c.y - s / 2, s, s, cols[i % cols.size()])
		if full: item(2, int(t * 16) % 6, feet + Vector2(p.face * 4, -62 + sin(t * 10) * 3))
	if p.kind == "cat" and p.proud > 0: item(5, 1, feet + Vector2(0, -66), Color("ff7aa2"), false, 1.4)
	if sim.two and sim.state == "play" and sim.banner > 0: Txt.draw(self, "P%d" % (p.slot + 1), feet.x, feet.y - 74, 1, Color("8fe0c8") if p.slot else Color("ffd93d"), 1)

func _laser(p, q: Vector2) -> void:
	var t: float = m.time; var tt = Sim.LASER_T - p.laser
	var g = minf(1.0, minf(tt / 4.0, p.laser / 8.0)); var y = roundf(q.y + 20)
	var x0 = roundf(q.x + (p.w * 2 + 14 if p.face > 0 else -14)); var ln: float = maxf(0, p.beam_len * 2 - 4)
	var bands = [[13, Color("7b4bd6")], [10, Color("ff5c9a")], [7, Color("ffb03a")], [4.4, Color("fff08a")], [2, Color.WHITE]]
	for b in bands:
		for x in range(0, int(ln), 4):
			var h = maxf(1.0, roundf((b[0] + sin(x * 0.09 - t * 34) * 1.6 + sin(x * 0.031 + t * 21) * 1.2) * g))
			px(x0 + p.face * x - (4 if p.face < 0 else 0), y - h, 4, h * 2, b[1])
	for k in int(ln / 46) + 1:
		var x = fposmod(t * 700 + k * 46, maxf(1, ln)); px(x0 + p.face * x - 1, y - 15 * g, 3, 30 * g, Color(1, 1, 1, 0.75))
	for e in [x0, x0 + p.face * ln]:
		var r = roundf((13 + sin(t * 50) * 3) * g)
		px(e - r, y - r * 0.6, r * 2, r * 1.2, Color("ffd93d")); px(e - r * 0.6, y - r, r * 1.2, r * 2, Color("ffd93d")); px(e - r * 0.6, y - r * 0.6, r * 1.2, r * 1.2, Color.WHITE)

func _tongue(p, q: Vector2) -> void:
	var r = roundf(p.tongue_reach * 2); if r < 3: return
	var y = roundf(q.y + 8); var x0 = q.x + (p.w * 2 if p.face > 0 else 0.0); var lx: float = x0 if p.face > 0 else x0 - r
	px(lx, y - 3, r, 6, Color("2b1d2e")); px(lx, y - 2, r, 4, Color("d93a6a")); px(lx, y - 2, r, 1, Color("ff9ab8"))
	var tx: float = x0 + p.face * r; px(tx - 6, y - 6, 12, 12, Color("2b1d2e")); px(tx - 5, y - 5, 10, 10, Color("d93a6a")); px(tx - 4, y - 4, 5, 4, Color("ff9ab8"))

func _bolt(s: Dictionary) -> void:
	var fade = clampf((15 - s.t) / 6.0, 0, 1)
	for b in [[10, Color(0.45, 0.6, 1, 0.35 * fade)], [6, Color(0.56, 0.83, 1, fade)], [2, Color(1, 1, 1, fade)]]:
		for i in s.pts.size() - 1:
			var a: Vector2 = s.pts[i] * 2; var c: Vector2 = s.pts[i + 1] * 2; var n = maxi(1, int((c.y - a.y) / 2))
			for k in n: var q = a.lerp(c, float(k) / n); px(q.x - b[0] / 2.0, q.y, b[0], 2, b[1])
	if s.t < 7:
		var r: float = 20 - s.t * 2; px(s.x * 2 - r, s.y * 2 - 4, r * 2, 5, Color.WHITE); px(s.x * 2 - r * 0.5, s.y * 2 - r * 0.6, r, r * 0.6, Color(0.8, 0.92, 1))

func _dragon(d) -> void:
	var q = pos(d); var t: float = m.time
	var ph: float = d.phase + (m.alpha - 1.0) * 0.12; var f = posmod(int(ph / TAU * 16), 16)
	var mod = Color(3.2, 3, 2.6) if d.flash > 5 else (Color(1.5, 1.2, 1.2) if d.flash > 0 else Color.WHITE)
	var open = 1.0 if d.dead or d.fire_t > 0 else clampf((28 - d.cd) / 28.0, 0, 1) * (1.0 if d.active else 0.0)
	var angry: bool = d.hp <= d.max_hp / 2
	var bob = cos(ph) * 3.0; var hb = bob + sin(t * 3.0) * 3.0 - open * 3.0
	draw_set_transform(Vector2(q.x + (128 if d.face > 0 else 0), q.y), 0, Vector2(-1 if d.face > 0 else 1, 1))
	var o = Vector2(-22, -24 + bob)
	draw_texture_rect_region(dr.wing_far, Rect2(o, Vector2(208, 150)), Rect2(f * 208, 0, 208, 150), mod)
	draw_texture_rect_region(dr.body, Rect2(o, Vector2(208, 150)), Rect2(f * 208, 0, 208, 150), mod)
	var eye = 1 if (fposmod(t, 2.8) < 0.12 or d.dead) else (2 if angry else 0)
	draw_texture_rect_region(dr.head, Rect2(-22 + 40 - 56, -24 + 46 - 40 + hb, 96, 80), Rect2(clampi(int(open * 5.5), 0, 5) * 96, eye * 80, 96, 80), mod)
	draw_texture_rect_region(dr.wing, Rect2(o, Vector2(208, 150)), Rect2(f * 208, 0, 208, 150), mod)
	if open > 0.3 and not d.dead:
		for i in 5: px(-14 + i * 5 + sin(t * 30 + i) * 2, 26 + hb + cos(t * 24 + i * 2) * 3, 4, 4, [Color("ffd93d"), Color("ff8c1a"), Color("fff6c0")][i % 3])
	draw_set_transform(Vector2.ZERO)

# ------------------------------------------------------------ trolul și leul
## o celulă din planșa bossului, cu tălpile în `feet`; face = -1 privește spre stânga
func _boss(tx: Texture2D, size: Vector2, col: int, row: int, feet: Vector2, face: int, mod := Color.WHITE, sc := Vector2.ONE, part := 1.0) -> void:
	draw_set_transform(feet, 0, Vector2(-face * sc.x, sc.y)); var cut := roundf(size.y * (1.0 - part))
	draw_texture_rect_region(tx, Rect2(-size.x / 2, 6 - size.y + cut, size.x, size.y - cut), Rect2(col * size.x, row * size.y + cut, size.x, size.y - cut), mod)
	draw_set_transform(Vector2.ZERO)
func _flash(d) -> Color: return Color(3.2, 3, 2.6) if d.flash > 5 else (Color(1.5, 1.2, 1.2) if d.flash > 0 else Color.WHITE)
func _zzz(c: Vector2) -> void:
	for k in 3:
		var u := fposmod(m.time * 0.5 + k / 3.0, 1.0); Txt.draw(self, "Z", c.x + u * 26 + sin(u * 7) * 4, c.y - u * 34, 1 + int(u * 2), Color(1, 1, 1, 1.0 - u), 1, Color(0.17, 0.11, 0.18, 1.0 - u))

const TROL := Vector2(184, 176)
const LEU := Vector2(200, 148)
func _troll(d) -> void:
	var t: float = m.time; var q = pos(d); var feet := Vector2(q.x + 64, q.y + d.h * 2); shadow(feet.x, feet.y, 84)
	var eye := 2 if d.dead or not d.active or fposmod(t, 3.1) < 0.12 else (1 if d.hp <= d.max_hp / 2 else 0)
	var col := int(d.walk / 5.0) % 8; var sc := Vector2.ONE
	if d.dead: col = 0
	elif d.mode == "throw": col = 8 if d.mode_t > 12 else 9; feet.x += sin(t * 60) * 1.2 if col == 8 else 0.0
	elif d.mode == "jump": col = 10; sc = Vector2(0.96, 1.05) if d.vy < 0 else Vector2(1.03, 0.98)
	if not d.active: sc.y = 1.0 + sin(t * 2.0) * 0.012; _zzz(feet + Vector2(d.face * 30, -122))
	_boss(trol, TROL, col, eye, feet, d.face, _flash(d), sc)
	if d.calm > 0: _boss(trol, TROL, 0, 3, feet, d.face, Color.WHITE, sc, d.calm)
	if d.shield > 0:
		var v := clampi(int((1.0 - float(d.shield) / d.max_shield) * 4), 0, 3)
		draw_set_transform(feet + Vector2(d.face * 42, -42 + (sin(col * PI / 4) * 2 if col < 8 else -8.0)), 0, Vector2(-d.face, 1))
		draw_texture_rect_region(scut, Rect2(-40, -40, 80, 80), Rect2(v * 80, 0, 80, 80), Color(2.2, 2.2, 2.4) if d.flash > 2 else Color.WHITE); draw_set_transform(Vector2.ZERO)

func _lion(d) -> void:
	var t: float = m.time; var q = pos(d); var feet := Vector2(q.x + 64, q.y + d.h * 2); shadow(feet.x, feet.y, 100)
	var eye := 2 if not d.active or d.mode == "dizzy" or fposmod(t, 3.1) < 0.12 else (1 if d.hp <= d.max_hp / 2 else 0)
	var col := int(d.walk / 4.0) % 8; var sc := Vector2.ONE
	if d.dead: _tame(feet, d.face); return
	match d.mode:
		"charge": col = 8 + int(d.walk / 9.0) % 4
		"crouch": col = 12 + int(t * 10) % 2; feet.x += sin(t * 60) * 1.4
		"pounce": col = 14; sc = Vector2(0.97, 1.05) if d.vy < 0 else Vector2(1.03, 0.97)
		"throw", "roar": col = 15 + int(t * 14) % 2; feet.x += sin(t * 60)
		"dizzy": col = 0; sc.y = 0.96 + sin(t * 9) * 0.02
	if not d.active: sc.y = 1.0 + sin(t * 2.0) * 0.012; _zzz(feet + Vector2(d.face * 40, -98))
	_boss(leu, LEU, col, eye, feet, d.face, _flash(d), sc)
	if d.mode == "dizzy":
		for k in 5: var a := t * 5 + k * TAU / 5; item(2, int(t * 14 + k) % 6, feet + Vector2(d.face * 36 + cos(a) * 36, -112 + sin(a) * 9), Color.WHITE, false, 0.85)

func _tame(feet: Vector2, face: int) -> void:
	var t: float = m.time; _boss(leu, LEU, 17 + int(t * 3) % 2, 0, feet, face)
	for k in 4:
		var u := fposmod(t * 0.45 + k * 0.25, 1.0); item(1, 0, feet + Vector2(face * 36 + sin(u * 6 + k * 2) * 20 + (k - 1.5) * 12, -100 - u * 44), Color(1, 1, 1, 1.0 - u), false, 0.6 + 0.3 * u)
func _statue(s: Dictionary) -> void:
	var feet := Vector2(s.x * 2 + 64, s.y * 2 + (Sim.TROLL_H if s.kind == "troll" else Sim.LION_H) * 2); shadow(feet.x, feet.y, 90)
	if s.kind == "troll": _boss(trol, TROL, 0, 3, feet, s.face)
	elif s.kind == "sphinx": _calm_sphinx(Vector2(s.x * 2 + 64, s.y * 2 + Sim.SPHINX_H * 2), s.face)
	else: _tame(feet, s.face)

## bolovan, val de pietre, petardă, scânteie
func _shot(f: Dictionary) -> void:
	var t: float = m.time; var c = pos(f); var fr := int(t * 14 + f.x * 0.01) % 4; var fl := Vector2(-1 if f.vx < 0 else 1, 1)
	match f.k:
		"rock": draw_set_transform(c, 0, fl); draw_texture_rect_region(shots, Rect2(-16, -20, 32, 40), Rect2(fr * 32, 0, 32, 40))
		"wave": draw_set_transform(c, 0, fl * 1.15); draw_texture_rect_region(shots, Rect2(-16, -39, 32, 40), Rect2(fr * 32, 40, 32, 40))
		"cracker": draw_set_transform(c, t * 7 * fl.x, fl); draw_texture_rect_region(shots, Rect2(-16, -26, 32, 40), Rect2(fr * 32, 80, 32, 40))
		"bamboo": draw_texture_rect_region(foe.bat_bambus, Rect2(c - Vector2(16, 16), Vector2(32, 32)), Rect2((int(t * 15) % 4) * 32, 0, 32, 32))
		"scarab": draw_set_transform(c, 0, Vector2(1 if f.vx < 0 else -1, 1)); draw_texture_rect_region(foe.scarabeu, Rect2(-24, -22, 48, 40), Rect2((int(t * 16) % 4) * 48, 0, 48, 40))
		_: item(2, fr, c, [Color("ffd93d"), Color("ff7aa2"), Color("8fe0c8"), Color("ff8a5c")][int(absf(f.vx) * 9) % 4], false, 0.8)
	draw_set_transform(Vector2.ZERO)

# ------------------------------------------------------------ dușmanii lumilor
func _cell(n: String, w: int, h: int, f: int, row: int, o: Vector2, at: Vector2, flip: bool, dead := false, ro := 0.0) -> void:
	draw_set_transform(at, ro, Vector2(-1 if flip else 1, -1 if dead else 1)); draw_texture_rect_region(foe[n], Rect2(-o, Vector2(w, h)), Rect2(f * w, row * h, w, h)); draw_set_transform(Vector2.ZERO)
func _foe(e, q: Vector2) -> void:
	var t: float = m.time; var f: bool = e.dir > 0; var dead: bool = not e.alive; var wob: float = sin(t * 70) * 1.5
	match e.kind:
		"bat":
			var fly: bool = e.mode == "fly" or dead
			if fly and not dead: shadow(q.x + 12, q.y + 20, 20)
			_cell("liliac", 64, 56, int(t * 14 + e.hx) % 6 if fly else (7 if e.mode == "wake" else 6), 0, Vector2(32, 28), q + Vector2(12 + (wob if e.mode == "wake" else 0.0), 12 if fly else 14), f, dead)
		"thief":
			_cell("hot", 64, 56, int(t * (18 if e.mode in ["dive", "flee"] else 12) + e.hx) % 6, 1 if e.loot else 0, Vector2(34, 30), q + Vector2(12, 10), f, dead, clampf(e.vy * 0.12, -0.3, 0.3) * (1 if f else -1))
		"snow":
			shadow(q.x + 14, q.y + 28, 26); var nap: bool = e.mode == "nap"
			_cell("bulgare", 48, 48, 0 if nap else 1, 0, Vector2(24, 24), q + Vector2(14 + (wob if e.mode == "wake" else 0.0), 14), false, false, e.roll / 7.0)
		"monkey":
			var feet := q + Vector2(12, 24); if dead: feet.y -= 44
			else: shadow(feet.x, feet.y, 26)
			_cell("maimuta", 72, 64, 4 + int(t * 8) % 2 if e.mode == "aim" and not dead else (6 if e.mode == "sit" and e.t > m.sim.foe_wait(95) else int(t * 5 + e.hx) % 4), 0, Vector2(36, 59), feet, f, dead)
		_:
			var feet := q + Vector2(12, 20); if dead: feet.y -= 24
			else: shadow(feet.x, feet.y, 30)
			if e.mode == "aim": feet.x += wob
			_cell("scorpion", 64, 48, int(t * 8) % 4 if e.mode == "walk" and absf(e.vx) > 0.05 else 0, 0, Vector2(32, 43), feet, f, dead)
			Modes.tail(self, feet, e.tail, 1 if f else -1, -1 if dead else 1)
			if e.mode == "stuck" and not dead: for k in 3: var a := t * 6 + k * TAU / 3; item(2, int(t * 12 + k) % 6, feet + Vector2(e.dir * 14 + cos(a) * 16, -34 + sin(a) * 5), Color.WHITE, false, 0.6)

## prins de avalanșă: se rostogolește într-un bulgăre, iar urechile și lăbuțele ies din zăpadă
func _snow_roll(p, feet: Vector2) -> void:
	var c := feet - Vector2(0, 18); var ro: float = p.roll * 0.11
	Modes.disc(self, c, 21, Color("6f8fc0")); Modes.disc(self, c, 19, Color("c4daf0")); Modes.disc(self, c - Vector2(2, 3), 16, Color("eef6ff")); Modes.disc(self, c - Vector2(4, 6), 9, Color.WHITE)
	Sp.draw(self, p.kind, "jump", 1, c + Vector2(0, 24).rotated(ro), 1, Vector2.ONE, ro, Color.WHITE, Save.acc[p.kind])
	for k in 6: var a := ro + k * 1.05; Modes.disc(self, c + Vector2(cos(a), sin(a)) * (13 + k % 2 * 3), 5 - k % 2, Color.WHITE)

# ------------------------------------------------------------ Sfinxul și ghicitorile lui
const SFINX := Vector2(200, 152)
func _calm_sphinx(feet: Vector2, face: int) -> void:
	var t: float = m.time; _boss(sfinx, SFINX, 10 + int(t * 3) % 4, 3, feet, face)
	for k in 4: var u := fposmod(t * 0.45 + k * 0.25, 1.0); item(1, 0, feet + Vector2(face * 46 + sin(u * 6 + k * 2) * 20 + (k - 1.5) * 12, -96 - u * 44), Color(1, 1, 1, 1.0 - u), false, 0.6 + 0.3 * u)
func _sphinx(d) -> void:
	var t: float = m.time; var q = pos(d); var feet := Vector2(q.x + 64, q.y + d.h * 2)
	for g in d.geysers: _geyser(g.x * 2, (d.base_y + Sim.SPHINX_H) * 2, g.t)
	shadow(feet.x, feet.y, 110)
	if d.dead: _calm_sphinx(feet, d.face); return
	var row := 2 if not d.active or fposmod(t, 3.1) < 0.12 else (1 if d.asks >= 2 else 0); var col := int(d.walk / 5.0) % 8; var sc := Vector2.ONE; var head := feet + Vector2(d.face * 46, -92)
	match d.mode:
		"riddle": col = 14 + int(t * 9) % 2 if not d.riddle.is_empty() and d.riddle.t < 90 else 10 + int(t * 3) % 4
		"dizzy": col = 10 + int(t * 4) % 4; row = 4
		"cast": col = 8; feet.x += sin(t * 60) * 1.2
		"leap", "center": col = 9; sc = Vector2(0.97, 1.04) if d.vy < 0 else Vector2(1.03, 0.97)
	if not d.active: col = 10 + int(t * 2) % 4; sc.y = 1.0 + sin(t * 2.0) * 0.012; _zzz(head)
	_boss(sfinx, SFINX, col, row, feet, d.face, _flash(d), sc)
	if d.mode == "dizzy": for k in 5: var a := t * 5 + k * TAU / 5; item(2, int(t * 14 + k) % 6, head + Vector2(cos(a) * 34, -18 + sin(a) * 9), Color.WHITE, false, 0.85)
	if d.want: # scutul de lumină: loviturile nu mai dor până la ghicitoare
		for i in 26:
			var a := i * TAU / 26 + t * 1.8; var c := feet + Vector2(cos(a) * 88, -52 + sin(a) * 68); var s := 5.0 if i % 3 == 0 else 3.0; px(c.x - s / 2, c.y - s / 2, s, s, Color("8fd3ff") if i % 2 else Color("fff6b0"))
func _geyser(x: float, gy: float, t: float) -> void:
	if t < 0: return
	var f: float = m.time * 60
	if t < 50:
		var k := t / 50.0; var w := 8 + roundf(k * 12); px(x - w, gy - 4, w * 2, 6, Color(1, 0.42, 0.1, 0.25 + (0.4 if int(t) % 10 < 5 else 0.16) * k))
		for i in 3: var h := roundf((4 + k * 8) * [0.6, 1.0, 0.7][i]); px(x - w / 2 + i * w / 3, gy - h, w / 3, h, [Color("d9ac64"), Color("f2d08a"), Color("c49448")][i])
		return
	var q := t - 50; var h := roundf(84 * minf(1, minf(q / 5.0, (28 - q) / 8.0))); var r := 0.0
	while r < h:
		var w := 12 + roundf(sin(r * 0.25 + f * 0.6) * 3) + (5 if r > h - 14 else 0); px(x - w - 2, gy - r - 2, w * 2 + 4, 2, Color("8a6430")); px(x - w, gy - r - 2, w * 2, 2, Color("d9ac64")); px(x - w, gy - r - 2, 5, 2, Color("ecc884")); px(x + w - 5, gy - r - 2, 5, 2, Color("b88840")); px(x - w + 6 + fposmod(r * 1.7 + f * 2, w * 2 - 12), gy - r - 2, 5, 2, Color("fff0b8")); r += 2
	if h > 4: for i in 7: var a := f * 0.3 + i * 0.9; Modes.disc(self, Vector2(x + sin(a * 1.3) * 16, gy - h - 3 + cos(a) * 5), 4 + i % 3, Color("f7dc98") if i % 2 else Color("e0b870"))
func tablets(ci: CanvasItem, r: Dictionary) -> void:
	var L: Array = Riddles.LIST[r.q][Lang.lang]; var k := minf(1, r.t / 20.0); var t: float = m.time
	for b in r.tabs:
		if b.broken: continue
		var x: float = b.x * 2; var y := roundf(b.y * 2 - (1 - k) * 60 + sin(t * 3 + b.a) * 2.4); var w: float = b.w * 2; var h: float = b.h * 2; var A := func(c: String) -> Color: return Color(Color(c), k)
		ci.draw_rect(Rect2(x - 2, y - 2, w + 4, h + 4), A.call("2b1d2e")); ci.draw_rect(Rect2(x, y, w, h), A.call("d9ac64"))
		for e in [[0, 0, w, 3, "ffe8b0"], [0, 0, 3, h, "f7dc98"], [0, h - 4, w, 4, "a87c3e"], [w - 3, 0, 3, h, "b88c48"], [7, 7, w - 14, 2, "2f6fd0"], [7, h - 9, w - 14, 2, "2f6fd0"]]: ci.draw_rect(Rect2(x + e[0], y + e[1], e[2], e[3]), A.call(e[4]))
		for e in [[14, 31], [40, 12], [110, 30], [132, 13], [72, 31]]: ci.draw_rect(Rect2(x + e[0], y + e[1], 5, 1), A.call("b88c48"))
		var s: String = L[b.a]; var sc := 2.0 if Txt.width(s, 2) < w - 12 else 1.0; Txt.draw(ci, s, x + w / 2, y + (13 if sc > 1 else 17), sc, A.call("3a2418"), 1, Color(0, 0, 0, 0))
		if fposmod(t, 1.0) < 0.5: for i in 5: ci.draw_rect(Rect2(x + w / 2 - i, y + h + 7 + i, i * 2 + 1, 1), Color("ffd93d"))
