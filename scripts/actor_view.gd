extends Node2D
## Personaje, dragon, proiectile și particule. Pozițiile sunt interpolate între doi pași ai jocului.
const Sp := preload("res://scripts/sprites.gd")
const Sim := preload("res://scripts/sim.gd")
const Txt := preload("res://scripts/px_text.gd")
var m
var items: Texture2D = preload("res://assets/sprites/items.png")
var dr = {}
var rot = {}      # înclinarea lină a fiecărui jucător

func _ready() -> void:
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
	if p.inv > 72: return ["hurt", 0]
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
	if m.screen == "title" or m.screen == "wardrobe": return
	var sim = m.sim; var t: float = m.time
	for e in sim.enemies:
		var q = pos(e); if q.x < m.cam_x - 60 or q.x > m.cam_x + 700: continue
		var feet = Vector2(q.x + 12, q.y + 20)
		if e.alive:
			shadow(feet.x, feet.y, 26)
			if e.on_ground: Sp.draw(self, "enemy", "crouch" if e.t < 10 else "idle", (10 - e.t) / 5.0 if e.t < 10 else t * 8 + e.x, feet, e.dir)
			else: Sp.draw(self, "enemy", "jump" if e.vy < 0 else "fall", t * 8, feet, e.dir, Vector2.ONE, clampf(e.vy * 0.05, -0.2, 0.25) * e.dir)
		elif e.squish > 0:
			var k: float = e.squish / 40.0
			Sp.draw(self, "enemy", "hurt", 0, feet + Vector2(0, 2), e.dir, Vector2(1.25, 0.34), 0, Color(1, 1, 1, minf(1, k * 2.5)))
	if sim.dragon: _dragon(sim.dragon)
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
	shadow(feet.x, feet.y, 26)
	var a = anim_of(p)
	var target = 0.0
	if not p.on_ground and sim.state == "play": target = clampf(p.vy * 0.022, -0.12, 0.14) * p.face
	rot[p] = lerpf(rot.get(p, 0.0), target, 0.2)
	var full: bool = p.charge >= Sim.CHARGE_FULL or p.storm > 0
	if full and sim.state == "play": feet.x += sin(t * 70) * 1.4
	var sc = Vector2(1.0 - p.squash * 0.8, 1.0 + p.squash)
	var mod = Color.WHITE
	if p.inv > 0 and sim.state == "play": mod = Color(1, 1, 1, 0.45 + 0.45 * sin(p.inv * 0.75))
	if p.inv > 84: mod = Color(3, 2, 2)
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
