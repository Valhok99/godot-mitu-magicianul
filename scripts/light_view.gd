extends Node2D
## Lumini adunate peste scenă: raze de soare, străluciri, licurici, scântei.
const Sim := preload("res://scripts/sim.gd")
const Themes := preload("res://scripts/themes.gd")
var m
var halo: Texture2D = preload("res://assets/sprites/halo.png")

func _ready() -> void:
	var mt = CanvasItemMaterial.new(); mt.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD; material = mt
func _process(_d: float) -> void: queue_redraw()
func glow(c: Vector2, r: float, col: Color) -> void:
	draw_texture_rect(halo, Rect2(c - Vector2(r, r), Vector2(r, r) * 2), false, col)
func lp(o) -> Vector2: return Vector2(lerpf(o.ox, o.x, m.alpha), lerpf(o.oy, o.y, m.alpha)) * 2.0

func _draw() -> void:
	var T: Dictionary = Themes.of(m.theme()); var t: float = m.time; var cx: float = m.cam_x
	if m.in_menu():
		_ambient(T, t, cx); return
	var sim = m.sim; var night: float = T.night
	if T.rays != null:
		for i in 5:
			var x = fposmod(i * 210.0 - cx * 0.35, 1050.0) - 130 + cx; var w = 34.0 + (i % 3) * 22
			var a = (0.10 + 0.05 * sin(t * 0.5 + i * 1.9)) * T.rays.a; var c = Color(T.rays, a)
			draw_polygon([Vector2(x + 150, -10), Vector2(x + 150 + w, -10), Vector2(x + w * 1.5 - 20, 300), Vector2(x - 20, 300)], [c, c, Color(c, 0), Color(c, 0)])
	for l in m.level_view.lit: glow(l[0], l[1] + sin(t * 5 + l[0].x) * 3, l[2])
	for c in sim.coins: glow(Vector2(c.x * 2 + 8, c.y * 2 + 8 + sin(t * 3.4 + c.ph) * 3), 22, Color(1, 0.8, 0.25, 0.32 * night + 0.06))
	for h in sim.hearts: glow(Vector2(h.x * 2 + 7, h.y * 2 + 6), 30 + sin(t * 6) * 4, Color(1, 0.3, 0.45, 0.5))
	for l in sim.lollies: glow(lp(l) + Vector2(8, 6), 32 + sin(t * 6) * 4, Color(1, 0.8, 0.25, 0.7) if l.gold else Color(0.5, 1, 0.55, 0.45))
	for p in sim.players:
		if p.gold > 0: glow(lp(p) + Vector2(p.w, p.h), 58 + sin(t * 14) * 6, Color(1, 0.82, 0.25, 0.75 if p.gold > 60 or p.gold % 12 < 6 else 0.2))
		var c = lp(p) + Vector2(p.w, p.h)
		if p.kind == "cat": glow(c + Vector2(p.face * 18, 4), 20 + sin(t * 7) * 2, Color(1, 0.85, 0.4, 0.3 + 0.2 * night))
		if T.dark: glow(c, 80, Color(0.5, 0.42, 0.8, 0.22))
		if p.charge > 12: glow(c, 24 + minf(p.charge, 60) * 0.7, Color(0.6, 0.8, 1, 0.6) if p.kind == "pigeon" else Color(0.85, 0.55, 1, 0.6))
		if p.storm > 0: glow(c, 80 + sin(t * 30) * 8, Color(0.5, 0.75, 1, 0.75))
		if p.laser > 0 and p.kind == "cat":
			var ln: float = p.beam_len * 2
			for k in int(ln / 40) + 2: glow(c + Vector2(p.face * (24 + minf(k * 40.0, ln)), 6), 50, Color(1, 0.45, 0.8, 0.45))
	for b in sim.bolts: if not b.feather: glow(lp(b), 30, Color(0.8, 0.6, 1, 0.7))
	for f in sim.fireballs:
		match f.k:
			"fire": glow(lp(f), 40 + sin(t * 40) * 4, Color(1, 0.5, 0.15, 0.8))
			"cracker": glow(lp(f) + Vector2(4, -14), 22 + sin(t * 50) * 5, Color(1, 0.8, 0.3, 0.8))
			"scarab": glow(lp(f), 30, Color(0.5, 1, 0.85, 0.6))
			"spark": glow(lp(f), 24, Color(1, 0.7, 0.3, 0.7))
	for s in sim.strikes: if s.t > 0 and s.t < 12: glow(Vector2(s.x, s.y) * 2, 110 - s.t * 5, Color(0.55, 0.78, 1, 0.9 - s.t * 0.06))
	if sim.dragon and sim.dragon.kind != "dragon":
		var d = sim.dragon; var c = lp(d) + Vector2(64, d.h)
		if d.calm > 0: glow(c, 110, Color(0.6, 0.75, 1, 0.5 * sin(d.calm * PI)) if d.kind in ["troll", "sphinx"] else Color(1, 0.6, 0.75, 0.4))
		if d.kind == "sphinx":
			if d.want: glow(c, 130 + sin(t * 8) * 8, Color(0.45, 0.75, 1, 0.45))
			if not d.riddle.is_empty(): for b in d.riddle.tabs: if not b.broken: glow(Vector2(b.x + b.w / 2, b.y + b.h / 2) * 2, 90, Color(1, 0.8, 0.4, 0.3))
	elif sim.dragon:
		var d = sim.dragon; var c = lp(d)
		if d.active and not d.dead and (d.cd < 28 or d.fire_t > 0): glow(c + Vector2(-8 if d.face < 0 else 136, 28), 34 + (28 - mini(28, d.cd)), Color(1, 0.55, 0.15, 0.85))
		if d.dead: glow(c + Vector2(64, 46), 130, Color(1, 0.6, 0.2, 0.5 + 0.4 * sin(t * 24)))
	if not sim.flag.is_empty(): glow(Vector2(sim.flag.x * 2 + 2, 66), 30 + sin(t * 4) * 3, Color(1, 0.85, 0.3, 0.6))
	_ambient(T, t, cx)

func _ambient(T: Dictionary, t: float, cx: float) -> void:
	if T.air in ["zapada", "petale", "frunze"]: return   # astea cad în fața nivelului: front_view.gd
	# polen, licurici și scântei; pozițiile depind doar de timp
	var off = cx if not m.in_menu() else 0.0
	for i in 26:
		var sp = 5.0 + (i * 7) % 11
		var x = fposmod(i * 91.0 + t * sp * (1 if i % 2 else -1) + sin(t * 0.7 + i) * 18 - cx * 0.7, 680.0) - 20 + off
		var y = 70.0 + fposmod(i * 57.0 - (t * 9 if T.air == "scantei" else 0.0), 230.0) + sin(t * 1.1 + i * 2.1) * 12
		var a = maxf(0, sin(t * (1.0 + (i % 4) * 0.35) + i * 2.4))
		match T.air:
			"polen": draw_rect(Rect2(roundf(x), roundf(y), 2, 2), Color(1, 1, 0.75, a * 0.55))
			"scantei": draw_rect(Rect2(roundf(x), roundf(y), 2, 2), Color(1, 0.6, 0.25, a * 0.8))
			"licurici":
				glow(Vector2(x, y), 12, Color(0.75, 1, 0.4, a * 0.7)); draw_rect(Rect2(roundf(x) - 1, roundf(y) - 1, 2, 2), Color(0.9, 1, 0.6, a))
