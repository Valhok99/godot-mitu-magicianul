extends RefCounted
## Desenul încăperilor și al modurilor speciale: porțile în doi, avalanșa, călătoriile, ușa și camera secretă, duelul.
## back() se desenează în spatele personajelor, front() peste ele. Coordonatele lumii, în pixeli (unități x 2).
const Txt := preload("res://scripts/px_text.gd")
const Sp := preload("res://scripts/sprites.gd")
const Sim := preload("res://scripts/sim.gd")
const INK := Color("2b1d2e")
const GOLD := Color("ffd93d")
static var tx := {}
static var discs := {}
var m

func _init() -> void:
	if tx.is_empty(): for n in ["strut", "gondola_mare", "gondola_mica", "gondolier", "pod", "calatorii", "cocor", "val", "zmeu", "brad_mic", "schiuri", "semn_avalansa", "gard", "om_zapada", "raft", "poarta", "cristal", "peste", "galeata", "elefant", "scorpion", "items"]: tx[n] = load("res://assets/sprites/%s.png" % n)

static func px(ci: CanvasItem, x: float, y: float, w: float, h: float, c: Color) -> void: ci.draw_rect(Rect2(roundf(x), roundf(y), w, h), c)
## disc plin, cu margini de pixeli
static func disc(ci: CanvasItem, c: Vector2, r: float, col: Color) -> void:
	var n := roundi(r)
	if n < 1: return
	if not discs.has(n):
		var im := Image.create(n * 2, n * 2, false, Image.FORMAT_RGBA8)
		for y in n * 2: for x in n * 2: if Vector2(x + 0.5 - n, y + 0.5 - n).length() <= n: im.set_pixel(x, y, Color.WHITE)
		discs[n] = ImageTexture.create_from_image(im)
	ci.draw_texture(discs[n], (c - Vector2(n, n)).round(), col)
static func star(ci: CanvasItem, c: Vector2, f: float, sc := 1.0, mod := Color.WHITE) -> void:
	ci.draw_set_transform(c, 0, Vector2(sc, sc)); ci.draw_texture_rect_region(tx.items, Rect2(-12, -12, 24, 24), Rect2((int(f) % 6) * 24, 48, 24, 24), mod); ci.draw_set_transform(Vector2.ZERO)
static func cell(ci: CanvasItem, n: String, w: int, h: int, f: int, o: Vector2, at: Vector2, flip := false, rot := 0.0, sc := Vector2.ONE, mod := Color.WHITE) -> void:
	ci.draw_set_transform(at, rot, Vector2(-sc.x if flip else sc.x, sc.y)); ci.draw_texture_rect_region(tx[n], Rect2(-o, Vector2(w, h)), Rect2(f * w, 0, w, h), mod); ci.draw_set_transform(Vector2.ZERO)
func lerp2(o) -> Vector2: return Vector2(lerpf(o.ox, o.x, m.alpha), lerpf(o.oy, o.y, m.alpha)) * 2.0
func seen(x: float, l := 200.0, r := 200.0) -> bool: return x > m.cam_x - l and x < m.cam_x + 640 + r
func bar(ci: CanvasItem, x: float, y: float, w: float, k: float, col: Color) -> void: px(ci, x, y, w, 9, INK); px(ci, x + 2, y + 2, roundf((w - 4) * clampf(k, 0, 1)), 5, col)

func back(ci: CanvasItem) -> void:
	_duo(ci); _aval_back(ci); _ride_back(ci)
	if m.sim.duel: duel_back(ci)
func front(ci: CanvasItem) -> void:
	_aval(ci); _ride_front(ci)
	if m.sim.race: _race(ci)
	if m.sim.duel: duel_front(ci)

# ------------------------------------------------------------ porțile care se deschid în doi
func _duo(ci: CanvasItem) -> void:
	var t: float = m.time; var f: float = t * 60
	for r in m.sim.duo:
		var x0: float = r.x0 * 32; if not seen(x0, 520): continue
		ci.draw_texture(tx.raft, Vector2(x0 + (Sim.DUO_SHELF - 1) * 32 - 8, 160 - 8))
		var gx: float = r.gx * 32; var k := minf(1, r.open / float(Sim.DUO_OPEN)); var top := 96.0
		if k < 1:
			var a := (1 - k) * (0.4 + 0.12 * sin(f * 0.08)); px(ci, gx + 4, -8, 24, top + 4, Color(0.7, 0.53, 1, a)); px(ci, gx + 12, -8, 8, top + 4, Color(1, 0.96, 0.69, a))
			for i in 6: px(ci, gx + 6 + (i * 10) % 20, top - 8 - fposmod(f + i * 26, top - 8), 2, 4, Color.WHITE if i % 2 else GOLD)
			var bot := 288 - roundf(k * 160); var y0 := top + 24
			for bx in [4, 14, 24]: px(ci, gx + bx - 1, y0, 6, bot - y0, INK); px(ci, gx + bx, y0, 4, bot - y0 - 3, Color("8c94a8")); px(ci, gx + bx, y0, 2, bot - y0 - 3, Color("d6dbe6")); px(ci, gx + bx, bot - 3, 4, 2, INK)
			var y := bot - 24
			while y > y0: px(ci, gx, y - 1, 32, 7, INK); px(ci, gx + 1, y, 30, 5, Color("c08a2a")); px(ci, gx + 1, y, 30, 2, Color("ffd978")); y -= 36
		ci.draw_texture(tx.poarta, Vector2(gx - 10, top - 8)); disc(ci, Vector2(gx + 16, top + 10), 6, Color("9af08a") if r.solved else (GOLD if r.want else Color("ff6b6b"))); px(ci, gx + 12, top + 6, 3, 3, Color(1, 1, 1, 0.8))
		for i in r.plates.size():
			var p: Dictionary = r.plates[i]; var lit: bool = p.on or r.solved; var h := 4.0 if lit else 9.0; var y: float = (p.y + 4) * 2 - h; var x: float = p.x * 2
			px(ci, x - 1, y - 1, 34, h + 1, INK); px(ci, x + 1, y, 30, h, Color("3f9c48") if lit else Color("d8981c")); px(ci, x + 1, y, 30, h - 2, Color("5ccf5c") if lit else GOLD); px(ci, x + 1, y, 30, 1, Color("c8ffb8") if lit else Color("fff6b0"))
			if not lit: _mark(ci, x + 16, p.y * 2 - 24, i == 0)
		if r.kind == "placi" and r.hold > 0 and not r.solved: bar(ci, gx - 6, top + 30, 44, r.hold / float(Sim.DUO_HOLD), Color("9af08a"))
		if r.gem and (not r.solved or k < 1):
			var c := Vector2(r.gem.x * 2 + 12, r.gem.y * 2 + 15 + sin(t * 2.4) * 2)
			if r.gem.on: disc(ci, c, 22 + sin(f * 0.15) * 2, Color(1, 0.85, 0.24, 0.35))
			cell(ci, "cristal", 48, 48, 1 if r.gem.on else 0, Vector2(24, 24), c)
			if not r.gem.on and fposmod(t, 0.9) < 0.45: star(ci, c + Vector2(-9, -19), t * 10, 0.7)
		if r.lever:
			var c := Vector2(r.lever.x * 2 + 16, r.lever.y * 2 + 24); var d := 1 if r.lever.on else -1
			for i in 18: px(ci, c.x - 3 + roundf(d * i * 0.6), c.y - i, 6, 2, INK)
			for i in 18: px(ci, c.x - 1 + roundf(d * i * 0.6), c.y - i, 3, 2, Color("b8bfd0")); px(ci, c.x - 1 + roundf(d * i * 0.6), c.y - i, 1, 2, Color.WHITE)
			var h := c + Vector2(d * 11, -20); disc(ci, h, 7, INK); disc(ci, h, 6, Color("3fa84c") if r.lever.on else Color("c9304c")); disc(ci, h - Vector2(1, 1), 4, Color("6ee070") if r.lever.on else Color("ff5c78")); px(ci, h.x - 3, h.y - 4, 2, 2, Color.WHITE)
			px(ci, c.x - 15, c.y - 2, 30, 10, INK); px(ci, c.x - 13, c.y, 26, 8, Color("8f86aa")); px(ci, c.x - 13, c.y, 26, 3, Color("d8d0ea")); px(ci, c.x - 13, c.y + 6, 26, 2, Color("5e5478"))
			if r.gem and not r.gem.on and not r.solved:
				disc(ci, c - Vector2(0, 11), 23, Color(0.56, 0.83, 1, 0.4)); for i in 14: var an := i * TAU / 14 + f * 0.03; px(ci, c.x - 1 + cos(an) * 23, c.y - 12 + sin(an) * 23, 3, 3, Color.WHITE if i % 2 else Color("8fd3ff"))
			elif not r.lever.on and not r.solved: _mark(ci, c.x, r.lever.y * 2 - 24, true)
## săgeată = aici trebuie să ajungă cineva; cu pană = e treaba lui Gugu
func _mark(ci: CanvasItem, x: float, y: float, wing: bool) -> void:
	y += roundf(sin(m.time * 6) * 4)
	if wing: ci.draw_texture_rect_region(tx.items, Rect2(x - 12, y - 20, 24, 24), Rect2(0, 72, 24, 24))
	for i in 9: px(ci, x - 10 + i, y + i, 20 - i * 2, 3, INK)
	for i in 7: px(ci, x - 7 + i, y + 1 + i, 14 - i * 2, 1, GOLD)

# ------------------------------------------------------------ avalanșa
const DX := [4, 10, 12, 8, 0, -12, -28, -48]
const RAD := [18, 20, 20, 19, 20, 21, 23, 25]
func _mass(ci: CanvasItem, front: float, k: float, grow: float, col: Color, dy: float) -> void:
	var f: float = m.time * 60; var left: float = m.cam_x - 8; var last := Vector2.ZERO
	for i in 8:
		var c := Vector2(front - 40 + DX[i] * 2 + sin(f * 0.22 + i * 1.7) * 6, 344 - i * 38 * k + dy * 2 + cos(f * 0.19 + i) * 4); disc(ci, c, (RAD[i] + grow) * 2, col); last = c
		if c.x > left: px(ci, left, c.y, c.x - left, 360 - c.y, col)
	var x := last.x - 52; var n := 0
	while x > left - 60: disc(ci, Vector2(x, last.y + 8 + sin(f * 0.15 + n * 2) * 6), (19 + grow) * 2, col); x -= 52; n += 1
func _aval(ci: CanvasItem) -> void:
	var a = m.sim.aval
	if a == null or m.sim.secret or a.mode == "wait": return
	var k: float = 1 - a.t / 40.0 if a.mode == "done" else minf(1, 0.35 + a.t / 60.0); var f: float = m.time * 60
	if k <= 0: return
	var x: float = lerpf(a.ox, a.x, m.alpha) * 2; var sx: float = x - m.cam_x
	if sx < -40:
		if a.mode == "run": px(ci, m.cam_x, -8, 12 + fposmod(f, 5) * 2, 360, Color(1, 1, 1, 0.35))
		return
	var base: float = 176 * (1 - k) * 0.9 * 0.2
	_mass(ci, x, k, 2, Color("6f8fc0"), base); _mass(ci, x, k, 0, Color("a8c4e4"), base); _mass(ci, x - 6, k, -2, Color("c4daf0"), base); _mass(ci, x - 14, k, -4, Color("dcebfa"), base)
	# ce a luat cu ea: brazi, schiuri și broaștele prinse
	if k > 0.6:
		var bits := ["brad_mic", "schiuri"]; for i in mini(3, a.frogs): bits.append("frog")
		bits.append("brad_mic")
		for i in bits.size():
			var an := f * 0.05 + i * TAU / bits.size(); var c := Vector2(x - 92 + cos(an) * 76, 200 + sin(an) * 112); var q := (int(f / 9) + i) * PI / 2
			match bits[i]:
				"brad_mic": cell(ci, "brad_mic", 28, 32, 0, Vector2(14, 16), c, false, q)
				"schiuri": cell(ci, "schiuri", 36, 24, 0, Vector2(18, 12), c, false, q)
				_: Sp.draw(ci, "enemy", "hurt", 0, c + Vector2(0, 12).rotated(q), 1, Vector2.ONE, q)
	_mass(ci, x - 48, k, -7, Color.WHITE, base + 6)
	if k < 0.6: return
	# fața: sprâncene supărate, gură care cască tot mai tare când te ajunge
	var nx := INF; for p in m.sim.players: nx = minf(nx, p.x)
	var near := clampf(1 - (nx - a.x - 20) / 110.0, 0, 1); var o := Vector2(x - 56, 168 + sin(f * 0.2) * 6)
	for e in [0, 36]:
		var c := o + Vector2(e + 1, 1); disc(ci, c, 14, INK); disc(ci, c, 12, Color.WHITE)
		if a.mode == "done": disc(ci, c, 3, INK)
		else: disc(ci, c + Vector2(4, 2), 6, INK); px(ci, c.x + 3, c.y - 2, 3, 3, Color.WHITE)
	if a.mode == "done": disc(ci, o + Vector2(19, 40), 11, INK); disc(ci, o + Vector2(19, 42), 6, Color("b8405c")); return
	for i in 18: px(ci, o.x - 14 + i, o.y - 20 + i / 2, 1, 7, Color("3a4f86")); px(ci, o.x + 51 - i, o.y - 20 + i / 2, 1, 7, Color("3a4f86"))
	var mh := 12 + roundf(near * 32); px(ci, o.x - 10, o.y + 26, 58, mh, INK); px(ci, o.x - 14, o.y + 30, 66, maxf(4, mh - 8), INK)
	if mh > 24: px(ci, o.x + 4, o.y + 26 + mh - 12, 30, 9, Color("d8507c")); px(ci, o.x + 8, o.y + 26 + mh - 14, 22, 3, Color("ff8fb0"))
	for i in 4:
		px(ci, o.x - 6 + i * 14, o.y + 26, 9, 6, Color.WHITE)
		if mh > 18: px(ci, o.x + i * 14, o.y + 22 + mh, 7, 4, Color.WHITE)
## în spatele personajelor: panoul de avertizare, gardul, iar la sfârșit grămada și omul de zăpadă
func _aval_back(ci: CanvasItem) -> void:
	var a = m.sim.aval
	if a == null or m.sim.secret: return
	ci.draw_texture(tx.semn_avalansa, Vector2(a.at * 2 - 72 - 24, (a.y + 16) * 2 - 72))
	var fx: float = a.end * 2; if not seen(fx, 260, 260): return
	ci.draw_texture(tx.gard, Vector2(fx - 8, 288 - 88))
	if a.mode != "done" or a.t < 26: return
	for q in [[-140, 20], [-104, 27], [-60, 33], [-16, 35]]:
		for c in [[1, 0, "9dbbe0"], [0, 0, "dcebfa"], [-7, 5, "ffffff"]]: # jumătate de disc: restul e sub pământ
			var r: float = q[1] + c[0]; for y in int(r): var w := sqrt(r * r - y * y); px(ci, fx + q[0] - w - c[1] * 0.8, 288 - y - 1 - c[1], w * 2, 1, Color(c[2]))
	var up := minf(1, (a.t - 26) / 18.0); var h := roundf(92 * up); var nod := 1.0 + (0.02 if int(m.time * 2.5) % 2 else 0.0)
	ci.draw_texture_rect_region(tx.om_zapada, Rect2(fx - 60 - 28, 288 - h * nod, 64, h * nod), Rect2(0, 0, 64, h))
	if a.frogs and up >= 1: Sp.draw(ci, "enemy", "idle", m.time * 8, Vector2(fx - 60, 288 - 60 - 10), 1)

# ------------------------------------------------------------ călătoriile
func _hull(ci: CanvasItem, n: String, at: Vector2, w: float, flip := false) -> void:
	ci.draw_set_transform(Vector2(at.x + (w if flip else 0.0), at.y), 0, Vector2(-1 if flip else 1, 1)); ci.draw_texture(tx[n], Vector2(-10, -40)); ci.draw_set_transform(Vector2.ZERO)
func boat_at() -> Vector2:
	var r: Dictionary = m.sim.ride; var b: Dictionary = r.boat; return Vector2(lerpf(r.ox + b.was, r.x + b.ox, m.alpha), lerpf(b.oy, b.y, m.alpha)) * 2
func _obs(ci: CanvasItem, o: Dictionary) -> void:
	var t: float = m.time; var f := t * 60; var q := lerp2(o); var S := Vector2(16, 16)
	match o.k:
		"b": cell(ci, "calatorii", 80, 64, 0, S, q + Vector2(0, sin(t * 6 + o.x) * 2), false, 0)
		"G":
			Sp.draw(ci, "enemy", "idle", t * 8, q + Vector2(32, 14), -1); px(ci, q.x + 18, q.y - 10, 28, 3, Color("b88c3c")); px(ci, q.x + 18, q.y - 11, 28, 2, Color("fce4a0")); px(ci, q.x + 24, q.y - 17, 16, 6, Color("e8c068")); px(ci, q.x + 24, q.y - 13, 16, 2, Color("d94141")); _hull(ci, "gondola_mica", q + Vector2(-12, 14), 92, true)
		"A":
			ci.draw_texture(tx.pod, q - Vector2(28, 4))
			if fposmod(t, 0.66) < 0.43: Txt.draw(ci, "!", q.x + 60, q.y + 80, 4, Color("ff4d4d"), 1)
		"r":
			cell(ci, "val", 72, 48, int(t * 10) % 6, Vector2(8, 32), q + Vector2(0, 22)); for i in 3: px(ci, q.x + 20 + i * 7, q.y - 28 - i * 7 + int(t * 15) % 6, 6, 6, INK); px(ci, q.x + 21 + i * 7, q.y - 27 - i * 7 + int(t * 15) % 6, 4, 4, GOLD)
		"k": cell(ci, "calatorii", 80, 64, 1, S, q)
		"R": cell(ci, "calatorii", 80, 64, 2, S, q)
		"e": var s := sin(o.sq / 14.0 * PI) * 0.16; cell(ci, "elefant", 124, 88, int(t * 3) % 4, Vector2(56, 87), q + Vector2(36, 56), true, 0, Vector2(1 + s, 1 - s))
		"g", "s":
			var c := q + Vector2(12, 20); var ro: float = t * 14 if o.fly else 0.0
			if o.k == "g": Sp.draw(ci, "enemy", "hurt" if o.fly else "idle", t * 8 + o.x0 if o.has("x0") else t * 8, c, -1, Vector2.ONE, ro)
			else: cell(ci, "scorpion", 64, 48, int(t * 7) % 4, Vector2(32, 43), c, false, ro); if not o.fly: tail(ci, c, 0.0, -1)
		"H": cell(ci, "calatorii", 80, 64, 3, S + Vector2(12, -8), q + Vector2(12, -8), false, sin(t * 2 + o.x) * 0.08)
		"B": cell(ci, "cocor", 84, 64, int(t * 9) % 6, Vector2(38, 32), q + Vector2(14, 10))
		"f":
			if o.go and o.t <= 26 and fposmod(f, 6) < 4: Txt.draw(ci, "!", q.x + 7, 292, 4, Color("ff4d4d"), 1)
			if o.go: for i in 5: px(ci, q.x + 4 + int(f + i) % 4, q.y + 28 + i * 6, 6 - i * 0.6, 6, GOLD if i % 2 else Color("ff8c1a"))
			cell(ci, "calatorii", 80, 64, 4, S, q)
		"n":
			cell(ci, "calatorii", 80, 64, 5, S, q)
			if fposmod(t + o.y0 * 0.1, 0.66) < 0.17: for e in [[30, 34, 8, 8], [24, 40, 10, 4], [24, 42, 5, 12]]: px(ci, q.x + e[0] - 1, q.y + e[1] - 1, e[2] + 2, e[3] + 2, INK); px(ci, q.x + e[0], q.y + e[1], e[2], e[3], GOLD)
		"o": for i in 24: var a := i * TAU / 24 + f * 0.06; var z := 4.0 if i % 4 else 6.0; px(ci, q.x + 10 + cos(a) * 13 - z / 2, q.y + 26 + sin(a) * 30 - z / 2, z, z, Color("8fd3ff") if i % 4 else Color.WHITE)
func _kite(ci: CanvasItem, q: Vector2, slot: int, v: float) -> void:
	var t: float = m.time; var c := Vector2(q.x + 14 + sin(t * 5 + slot * 2) * 4, q.y - 38 - v * 3); var col := Color("3fb59a") if slot else Color("d94141")
	ci.draw_line(q + Vector2(10, 6), c + Vector2(0, 14), Color("fff4e0"), 1.0); var pr := c - Vector2(28, -2)
	for i in 9:
		var w := Vector2(c.x - 34 - i * 8, c.y + 2 + sin(t * 11 - i * 0.7) * (4 + i * 1.2)); ci.draw_line(pr, w, col, 2.0); pr = w
		if i % 3 == 1: px(ci, w.x - 4, w.y - 5, 8, 4, GOLD); px(ci, w.x - 4, w.y + 2, 8, 4, GOLD)
	cell(ci, "zmeu", 72, 52, slot, Vector2(36, 26), c, false, clampf(v * 0.06, -0.15, 0.15))
func _strut(ci: CanvasItem, foot: Vector2, air: bool, run: float) -> void:
	cell(ci, "strut", 104, 104, 8 + int(m.time * 8) % 2 if air else int(run / 7.0) % 8, Vector2(44, 99), foot)
func _ride_back(ci: CanvasItem) -> void:
	var r = m.sim.ride
	if r == null or m.sim.secret: return
	var t: float = m.time
	if r.kind == "zmeu": # norii de jos, care te aruncă înapoi
		var x := maxf(r.at * 2 + 32, floorf(m.cam_x / 48) * 48 - 48)
		while x < minf(r.end * 2, m.cam_x + 690): var y := 352 + sin(t * 2.4 + x) * 6; disc(ci, Vector2(x, y), 36, Color(0.95, 0.86, 0.76, 0.9)); disc(ci, Vector2(x + 18, y + 8), 30, Color("fff8ea")); disc(ci, Vector2(x - 4, y - 6), 24, Color(1, 1, 1, 0.7)); x += 48
	var S = m.sim
	if r.mode == "run":
		for o in r.obs: if not o.dead and seen(o.x * 2, 180, 60): _obs(ci, o)
		for c in r.coins: if seen(c.x * 2, 20, 20): ci.draw_texture_rect_region(tx.items, Rect2(c.x * 2 - 4, c.y * 2 - 4, 24, 24), Rect2((int(t * 13 + c.ph * 1.5) % 12) * 24, 0, 24, 24))
		if r.kind == "gondola":
			var b := boat_at(); var a := sin(t * 7) * 8; ci.draw_line(b + Vector2(25, -34), b + Vector2(-12 + a, 12), INK, 5.0); ci.draw_line(b + Vector2(25, -34), b + Vector2(-12 + a, 12), Color("b87848"), 3.0)
			cell(ci, "gondolier", 48, 56, 1 if fposmod(t, 3.0) < 0.14 else 0, Vector2(22, 52), b + Vector2(18, 4))
		for p in S.players:
			var q := lerp2(p)
			if r.kind == "strut": _strut(ci, Vector2(q.x + 11, q.y + p.h * 2 + 38), not p.rd.ground, r.x)
			elif r.kind == "zmeu": _kite(ci, q, p.slot, p.rd.v)
		return
	# unde stau vehiculele când nu merge nimeni cu ele: la plecare sau la sosire
	var at: float = ((r.at + 14 if r.kind == "gondola" else r.at - 8) if r.mode == "wait" else r.end - (66 if r.kind == "gondola" else 30)) * 2
	if r.kind == "gondola": cell(ci, "gondolier", 48, 56, 1 if fposmod(t, 3.0) < 0.14 else 0, Vector2(22, 52), Vector2(at + 18, S.WATER_Y * 2 + 2)); return
	for i in maxi(1, S.players.size()):
		if r.kind == "strut": _strut(ci, Vector2(at + 15 - i * 60, 288), false, 0)
		else: _kite(ci, Vector2(at - i * 64, 240), i, 0)
func _ride_front(ci: CanvasItem) -> void:
	var r = m.sim.ride
	if r == null or m.sim.secret or r.kind != "gondola": return
	if r.mode == "run": _hull(ci, "gondola_mare", boat_at() - Vector2(0, 4), 128)
	else: _hull(ci, "gondola_mare", Vector2((r.at + 14 if r.mode == "wait" else r.end - 66) * 2, m.sim.WATER_Y * 2 - 4 + sin(m.time * 2) * 1.5), 128)

## coada scorpionului: k = 0 sus, 1 înfiptă în pământ
const UP := [[11, 3], [13, 0], [12, -4], [9, -6], [5, -5]]
const HIT := [[11, 2], [9, -2], [4, -5], [-2, -4], [-6, 1]]
static func tail(ci: CanvasItem, feet: Vector2, k: float, dir: int, cy := 1) -> void:
	var P := []; for i in 5: P.append(feet + Vector2(-dir * (lerpf(UP[i][0], HIT[i][0], k) - 5) * 2, (-16 + lerpf(UP[i][1], HIT[i][1], k) * 2) * cy))
	for c in [[6, INK], [4.6, Color("a04820")], [3.4, Color("e07c34")]]:
		for i in 5: disc(ci, P[i], c[0] - (i * 0.5), c[1]); if i < 4: disc(ci, P[i].lerp(P[i + 1], 0.5), c[0] - 0.6 - i * 0.5, c[1])
	var d: Vector2 = (P[4] - P[3]).normalized(); for i in 4: disc(ci, P[4] + d * (4 + i * 2), 3.4 - i * 0.7, INK); disc(ci, P[4] + d * (3 + i * 2), 2.4 - i * 0.5, Color("fff0c0"))

# ------------------------------------------------------------ ușa și cartea secretă
const SPARK := [Color("ffd93d"), Color("ff7aa2"), Color("b388ff"), Color.WHITE]
func door(ci: CanvasItem, d: Dictionary) -> void:
	var x: float = d.x * 2; var y: float = d.y * 2; var f: float = m.time * 60
	if not d.open: # cât e ascunsă, sclipește din când în când
		for k in 3:
			var q := fposmod(f, 130) - k * 13
			if q > 0 and q < 22: star(ci, Vector2(x + 5 + (k * 14) % 26, y + 20 - k * 14), f * 0.2, 0.35 + 0.65 * sin(q / 22.0 * PI), Color(1, 1, 0.85))
		return
	var h := roundi(52 * minf(1, d.open / 20.0))
	for r in h:
		var top := maxf(0, r - 38); var hw := 19.0 - roundf(top * top * 0.09); var yy := y + 31 - r
		if hw < 1: continue
		px(ci, x + 16 - hw, yy, hw * 2, 1, INK)
		if hw > 2: px(ci, x + 18 - hw, yy, hw * 2 - 4, 1, Color("d8941c") if r % 12 > 9 else (GOLD if r % 12 > 1 else Color("fff0a0"))); px(ci, x + 18 - hw, yy, 2, 1, Color("fff6c0"))
		if hw > 7 and r < 46: px(ci, x + 23 - hw, yy, hw * 2 - 14, 1, INK); px(ci, x + 24 - hw, yy, hw * 2 - 16, 1, [Color("4b2a9a"), Color("5a32a8"), Color("7b4bd6"), Color("9a6cf0"), Color("7b4bd6"), Color("5a32a8")][int((r + f * 0.3) / 4) % 6])
	if h > 40: for k in 5: var a := f * 0.07 + k * 1.26; px(ci, x + 15 + cos(a) * 8, y + 8 + sin(a) * 14, 2, 2, SPARK[k % 4])
func secret(ci: CanvasItem) -> void:
	var S = m.sim; var t: float = m.time
	if S.secret == null:
		if S.door and not S.door.done: door(ci, S.door)
		return
	door(ci, S.secret.door)
	if S.secret.card:
		var c := Vector2(S.secret.card.x * 2, S.secret.card.y * 2 + sin(t * 4.2) * 4)
		for k in 8: var a := t * 2.4 + k * TAU / 8; px(ci, c.x - 1 + cos(a) * 30, c.y - 1 + sin(a) * 22, 4 if k % 2 else 3, 4 if k % 2 else 3, GOLD if k % 2 else Color("fff6b0"))
		mini_card(ci, Rect2(c - Vector2(17, 13), Vector2(34, 26)), S.level_idx)
		if S.secret.had and fposmod(t, 1.0) < 0.66: Txt.draw(ci, "O AI DEJA", c.x, c.y - 42, 1, Color("c9b8e8"), 1)
static var _mini := {}
static func mini_card(ci: CanvasItem, r: Rect2, i: int) -> void:
	ci.draw_rect(r.grow(1), INK); ci.draw_rect(r, Color("fff4e0")); if not _mini.has(i): _mini[i] = load("res://assets/cards/carte%d.png" % (i + 1))
	ci.draw_texture_rect_region(_mini[i], r.grow(-2), Rect2(8, 0, 400, 240))

# ------------------------------------------------------------ cursa: balonul celor care revin și steagul recordului
func bubble(ci: CanvasItem, c: Vector2, r: float) -> void:
	disc(ci, c, r, Color(0.6, 0.85, 1, 0.16)); for i in 60: var a := i * TAU / 60; px(ci, c.x + cos(a) * r - 1, c.y + sin(a) * r - 1, 2, 2, Color.WHITE if i > 36 and i < 51 else Color("8fd3ff"))
	px(ci, c.x - r * 0.5, c.y - r * 0.6, 6, 3, Color(1, 1, 1, 0.8))
func _race(ci: CanvasItem) -> void:
	var R: Dictionary = m.sim.race
	if R.best > 0:
		var x: float = ((R.best - R.off) * 16 + 96) * 2
		if seen(x, 80, 20): px(ci, x - 2, 112, 6, 176, INK); px(ci, x - 1, 113, 4, 175, GOLD); px(ci, x - 1, 113, 1, 175, Color("fff6b0")); px(ci, x - 2, 112, 66, 21, INK); px(ci, x, 114, 62, 17, GOLD); Txt.draw(ci, "RECORD", x + 32, 119, 1, Color("4b2a9a"), 1, Color(0, 0, 0, 0))
	for p in m.sim.players: if p.hover > 0: bubble(ci, lerp2(p) + Vector2(10, p.h), 28)

# ------------------------------------------------------------ duelul
const DCOL := [Color("ffd93d"), Color("8fe0c8")]
func duel_back(ci: CanvasItem) -> void:
	var D: Dictionary = m.sim.duel
	if D.k == 1: for i in 6: var x := fposmod(i * 134 - m.time * 18, 800) - 100; var y := 330.0 + (i % 2) * 12; for q in [[0, 0, 22], [26, -8, 28], [56, -2, 22]]: disc(ci, Vector2(x + q[0], y + q[1]), q[2], Color(1, 1, 1, 0.9))
func fish(ci: CanvasItem, c: Vector2, rot := 0.0, flip := false) -> void: cell(ci, "peste", 40, 32, int(m.time * 10) % 4, Vector2(20, 16), c, flip, rot)
func duel_front(ci: CanvasItem) -> void:
	var D: Dictionary = m.sim.duel; var t: float = m.time; var f := t * 60; var S = m.sim
	if D.k == 1:
		var art: ImageTexture = m.level_view.baked
		for c in D.out: # blocul care tremură, apoi cade
			var o: Dictionary = D.out[c]; var src := Rect2(c.x * 32, c.y * 32, 32, 32)
			if o.t < o.warn: var d := 2.0 if int(f) % 4 < 2 else -2.0; var R := Rect2(src.position + Vector2(d, 2), src.size); ci.draw_texture_rect_region(art, R, src); ci.draw_rect(R, Color(1, 0.24, 0.24, 0.15 + 0.4 * o.t / o.warn))
			elif src.position.y + o.py * 2 < 352: ci.draw_texture_rect_region(art, Rect2(src.position + Vector2(0, o.py * 2), src.size), src)
	if D.k == 2:
		for s in 2:
			var x := 590.0 if s else 10.0; cell(ci, "galeata", 56, 44, s, Vector2(8, 10), Vector2(x, 258))
			if D.pts[s]: fish(ci, Vector2(x + 20, 246 + sin(t * 6 + s) * 3), -PI / 2); px(ci, x + 4, 260, 32, 3, Color("8fd3ff"))
			if D.fish.get("by") and D.fish.by.slot == s and m.get_node("HUD/View").blink(): for i in 9: px(ci, x + 10 + i, 216 + i, 20 - i * 2, 3, INK); px(ci, x + 12 + i, 217 + i, maxf(1, 16 - i * 2), 1, DCOL[s])
		var F: Dictionary = D.fish
		if F and (F.by or F.mode != "swim"):
			var q: Vector2 = lerp2(F.by) + Vector2(10, -10) if F.by else lerp2(F); fish(ci, q, signf(F.vy) * PI / 2 * (1 if F.vx >= 0 or true else -1) if F.mode == "leap" and not F.by and absf(F.vy) > 1.6 else 0.0, F.vx < 0 and not (F.mode == "leap" and not F.by and absf(F.vy) > 1.6))
			if fposmod(t, 0.4) < 0.2: star(ci, q + Vector2(16, -12), t * 10, 0.7)
	if D.extra and D.k == 0 and S.state == "play": for c in S.coins: for i in 10: var a := t * 3.6 + i * TAU / 10; px(ci, c.x * 2 + 7 + cos(a) * 22, c.y * 2 + 7 + sin(a) * 22, 3, 3, GOLD if i % 2 else Color("fff6b0"))
	for p in S.players:
		if p.bub > 0: bubble(ci, lerp2(p) + Vector2(10, p.h), 26)
		if p.stun > 0: for i in 3: var a := t * 12 + i * TAU / 3; star(ci, lerp2(p) + Vector2(10 + cos(a) * 20, -12 + sin(a) * 6), t * 10 + i, 0.7)
