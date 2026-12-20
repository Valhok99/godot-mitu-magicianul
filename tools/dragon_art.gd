extends RefCounted
## Dragonul, în bucăți: aripa din spate, corpul cu coada, capul (cu falca), aripa din față.
const Rig := preload("res://tools/rig.gd")
const DW := 208
const DH := 150
const N := 16
static var RED := Rig.ramp(["7a1c34", "b02c3c", "dc4a44", "ff8a70"])
static var DARK := Rig.ramp(["5a1430", "861f38", "a83440"])
static var BELLY := Rig.ramp(["c98434", "f0b050", "ffdc8c"])
static var HORN := Rig.ramp(["a8916a", "e0cc9c", "fff6d8"])
static var WING := Rig.ramp(["6e2350", "96345f", "c04c74", "e87a90"])
static var WINGF := Rig.ramp(["42153a", "5c1f48", "742a56"])
static var BONE := Rig.ramp(["4a1230", "7c2040", "b0384c"])

static var K := 1.0
static func _rig(w: int, h: int, o: Vector2):
	var g := Rig.new(int(w * K), int(h * K), o * K)
	g.k = K
	return g

static func small() -> void:
	# dragonul îndepărtat, de pe cer: 2 rânduri (gura închisă, deschisă)
	K = 0.55
	var w := int(DW * K); var h := int(DH * K)
	var im := Image.create(w * N, h * 2, false, Image.FORMAT_RGBA8)
	for r in 2:
		var hd := _head(r * 0.8, 0)
		for i in N:
			var a := TAU * i / N; var at := Vector2i(i * w, r * h); var full := Rect2i(0, 0, w, h)
			im.blend_rect(_wing(a - 0.35, 104, 68, WINGF), full, at)
			im.blend_rect(_body(a), full, at)
			im.blend_rect(hd, Rect2i(0, 0, hd.get_width(), hd.get_height()), at + Vector2i(int(-16 * K), int(6 * K)))
			im.blend_rect(_wing(a, 92, 72, WING), full, at)
	im.save_png("res://assets/sprites/dragon_small.png")
	K = 1.0

static func build() -> void:
	small()
	var body := Image.create(DW * N, DH, false, Image.FORMAT_RGBA8)
	var wn := Image.create(DW * N, DH, false, Image.FORMAT_RGBA8)
	var wf := Image.create(DW * N, DH, false, Image.FORMAT_RGBA8)
	for i in N:
		var a := TAU * i / N
		body.blit_rect(_body(a), Rect2i(0, 0, DW, DH), Vector2i(i * DW, 0))
		wn.blit_rect(_wing(a, 92, 72, WING), Rect2i(0, 0, DW, DH), Vector2i(i * DW, 0))
		wf.blit_rect(_wing(a - 0.35, 104, 68, WINGF), Rect2i(0, 0, DW, DH), Vector2i(i * DW, 0))
	body.save_png("res://assets/sprites/dragon_body.png")
	wn.save_png("res://assets/sprites/dragon_wing.png")
	wf.save_png("res://assets/sprites/dragon_wing_far.png")
	# 6 deschideri ale gurii x (ochi deschis, clipit, furios)
	var head := Image.create(96 * 6, 80 * 3, false, Image.FORMAT_RGBA8)
	for e in 3:
		for j in 6: head.blit_rect(_head(j / 5.0, e), Rect2i(0, 0, 96, 80), Vector2i(j * 96, e * 80))
	head.save_png("res://assets/sprites/dragon_head.png")

static func _body(a: float) -> Image:
	var g = _rig(DW, DH, Vector2.ZERO)
	# coada se unduiește
	var t := []
	for i in 15: t.append([116 + i * 5.2, 92 + i * 1.0 + sin(a - i * 0.42) * i * 0.75, 12.0 - i * 0.68])
	var e: Array = t[14]
	g.poly([[e[0] - 3, e[1] - 10], [e[0] + 17, e[1] - 1], [e[0] - 2, e[1] + 9], [e[0] + 3, e[1]]], DARK)
	g.chain(t, RED)
	for i in range(0, 12, 2):
		var q: Array = t[i]
		g.poly([[q[0] - 4, q[1] - q[2] + 2], [q[0] + 2, q[1] - q[2] - 6 + i * 0.3], [q[0] + 4, q[1] - q[2] + 2]], HORN)
	# picior din spate (depărtat)
	var s := sin(a) * 1.6
	g.ell(122, 103, 8, 9, DARK); g.limb(122, 108, 124 + s, 116, 5, 4, DARK); g.ell(121 + s, 118, 7, 3.4, DARK)
	for x in [116, 120, 124]: g.ell(x + s, 120, 1.5, 1.6, HORN)
	# trup
	g.ell(98, 88, 34, 21, RED, true, 0.05)
	g.ell(88, 97, 23, 11, BELLY, false, 0.1)
	for i in 5: g.line(70 + i * 9, 92 + absf(i - 2.0) * -1.2 + 2, 73 + i * 9, 105 - absf(i - 2.0) * 1.6, BELLY[0])
	# țepi pe spate
	for i in 6: g.poly([[72 + i * 11, 72 - sin(i * 0.6) * 5], [80 + i * 11, 58 - sin(i * 0.6) * 5], [84 + i * 11, 73 - sin(i * 0.6) * 4]], HORN)
	# solzi
	for q in [[104, 78], [112, 84], [120, 80], [100, 88], [126, 88], [116, 93]]:
		g.line(q[0] - 2, q[1], q[0], q[1] + 2, RED[1]); g.line(q[0], q[1] + 2, q[0] + 3, q[1], RED[1])
	# picior din față
	g.ell(82, 103, 9, 10, RED); g.limb(82, 108, 80 - s, 117, 5.5, 4.5, RED); g.ell(77 - s, 119, 8, 3.8, RED)
	for x in [70, 75, 80]: g.ell(x - s, 121, 1.7, 1.8, HORN)
	# gât: capul stă la (40, 46)
	var nk := [[74, 78, 14], [64, 70, 12.5], [56, 61, 11], [48, 52, 10]]
	g.chain(nk, RED)
	g.chain([[68, 88, 7], [58, 76, 6.5], [49, 65, 6], [42, 57, 5]], BELLY, false)
	for i in 4: g.line(40 + i * 7, 57 + i * 8.4, 48 + i * 7, 59 + i * 7.6, BELLY[0])
	for q in [[60, 55], [69, 62]]: g.poly([[q[0] - 5, q[1]], [q[0] + 5, q[1] - 10], [q[0] + 5, q[1] + 4]], HORN)
	g.outline()
	return g.image()

static func _wing(a: float, sx: float, sy: float, r: Array) -> Image:
	var g = _rig(DW, DH, Vector2.ZERO)
	var v := sin(a); var lag := sin(a - 0.7)
	var s := Vector2(sx, sy)
	var el := s + Vector2(10, -30 * v - 6)
	var f := [s + Vector2(-26, -38 * lag - 12), s + Vector2(10, -56 * lag - 8), s + Vector2(44, -46 * lag - 4), s + Vector2(60, -22 * lag + 2)]
	var b := s + Vector2(34, 8)
	var pts := [s, f[0]]
	for i in 3:
		var m: Vector2 = ((f[i] + f[i + 1]) / 2.0).lerp(el, 0.36)
		pts.append(m); pts.append(f[i + 1])
	pts.append(((f[3] + b) / 2.0).lerp(el, 0.2)); pts.append(b)
	g.poly(pts.map(func(q): return [q.x, q.y]), r)
	# cute de umbră între degete
	for i in 4: 
		var q: Vector2 = f[i]
		g.limb(el.x + 3, el.y + 3, q.x + 2, q.y + 3, 2.0, 0.6, [r[0]], false)
	for i in 4:
		var q: Vector2 = f[i]
		g.limb(el.x, el.y, q.x, q.y, 2.0, 0.9, BONE, false)
	g.limb(s.x, s.y, el.x, el.y, 4.6, 2.8, BONE if r != WINGF else WINGF)
	g.limb(el.x, el.y, el.x - 2, el.y - 6, 1.8, 0.6, HORN)
	g.outline()
	return g.image()

static func _head(open: float, eye: int) -> Image:
	# centrul capului la (56, 40); botul spre stânga
	var g = _rig(96, 80, Vector2(56, 40))
	var o := open * 11.0
	# coarnele din spate
	g.chain([[8, -8, 3.6], [18, -18, 2.8], [30, -22, 1.0]], Rig.ramp(["8a7450", "bca67a", "dcc89c"]))
	g.poly([[8, 2], [24, 0], [14, 8]], DARK); g.poly([[7, 7], [21, 10], [10, 13]], DARK)
	# falca de jos
	g.chain([[6, 8, 5], [-12, 10 + o, 4.2], [-28, 8 + o * 1.25, 3.2]], DARK)
	if open > 0.05:
		g.poly([[4, 3], [-32, 5], [-30, 7 + o * 1.1], [-10, 9 + o * 0.85], [5, 8]], [Color("4a0e1e"), Color("6a1428")], false, 0.5)
		g.limb(0, 7 + o * 0.5, -20, 6 + o * 0.95, 2.4, 1.6, Rig.ramp(["c9385a", "ff6b8a"]), false)
		for i in 4: g.poly([[-29 + i * 6, 6 + o * (1.2 - i * 0.12)], [-27 + i * 6, 1.5 + o * (1.1 - i * 0.12)], [-25 + i * 6, 6 + o * (1.16 - i * 0.12)]], [Color("fff6d8")], false)
	g.ell(0, 0, 15, 12.5, RED)
	g.chain([[-6, 0, 9], [-20, 1, 7.4], [-28, 1.4, 6]], RED, false)
	g.ell(-28, -4.4, 3.6, 2.8, RED, false); g.ell(-29.5, -4, 1.5, 1.2, [Color("3a0c20")], false)
	g.line(-33, 5.6, 2, 6, RED[0])
	if open > 0.05 or eye == 2:
		for i in 5: g.poly([[-32 + i * 6, 5.4], [-30 + i * 6, 10], [-28 + i * 6, 5.4]], [Color("fff6d8")], false)
	else:
		for i in [0, 3]: g.poly([[-31 + i * 6, 5.4], [-29.5 + i * 6, 9], [-28 + i * 6, 5.4]], [Color("fff6d8")], false)
	# corn din față, sprânceană, ochi
	g.chain([[3, -10, 4.2], [12, -22, 3.2], [25, -29, 1.2]], HORN)
	for i in 3: g.line(6 + i * 5, -12 - i * 4.4, 10 + i * 5, -13.4 - i * 4.4, HORN[0])
	g.ell(-5, -4, 5.4, 4.6, [RED[1]], false)
	if eye == 1: g.line(-9, -3, 0, -3, Rig.INK, 1.5)
	else:
		g.ell(-5, -3.6, 4.4, 3.6, [Color("ffd93d")], false)
		g.ell(-6.4, -3.6, 1.5, 3.2, [Rig.INK], false); g.dot(-4.6, -6, 2, 2, Color.WHITE)
	g.limb(-12, -5.4 if eye == 2 else -7.2, 2, -10.4, 1.8, 2.4, DARK, false)
	g.ell(8, 4, 3, 2, [RED[1]], false)
	g.outline()
	return g.image()
