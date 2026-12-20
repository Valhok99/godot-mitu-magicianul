extends RefCounted
## Personajele: fiecare funcție desenează un cadru după o poză (dicționar).
const Rig := preload("res://tools/rig.gd")

static var ORANGE := Rig.ramp(["b8562a", "e07f38", "ffa94d", "ffc878"])
static var CREAM := Rig.ramp(["d9b48c", "f2dcb8", "fff4e0"])
static var PURPLE := Rig.ramp(["35207a", "5430b0", "7b4bd6", "a57cf2"])
static var DPURPLE := Rig.ramp(["2a1860", "3f2590", "5430b0"])
static var GOLD := Rig.ramp(["b87410", "e8a317", "ffd93d", "fff3a0"])
static var PINK := Rig.ramp(["d9587f", "ff7aa2", "ffa8c4"])
static var WOOD := Rig.ramp(["4a2c1a", "7a4a2a", "a8703e"])
static var GREY := Rig.ramp(["5d6578", "8089a0", "a6afc4", "d6dbe6"])
static var DGREY := Rig.ramp(["3d4456", "5d6578", "7a839a"])
static var IRID := Rig.ramp(["1f6f6a", "3fb59a", "7fe0b8"])
static var VIOLET := Rig.ramp(["4b2a9a", "7b4bd6", "b388ff"])
static var BEAK := Rig.ramp(["c9702a", "ffa94d", "ffd08a"])
static var FROG := Rig.ramp(["2c5e2a", "41823a", "62a846", "96d65c"])
static var FROGB := Rig.ramp(["93b050", "c9e07a", "ecf7b0"])
static var TEAL := Rig.ramp(["14564c", "1f7f70", "2fa98f", "6fe0bf"])
static var TEALB := Rig.ramp(["9cc9a0", "d2f0c0", "f2ffe0"])
static var INK := Rig.INK
static var WHITE := Color("ffffff")

## Mițu. Câmpuri: bob, lean, sq, legs=[[x,y],[x,y]] (spate, față), arm=[x,y], tail, cape, hat, eye, mouth, wand
static func mitu(g, o: Dictionary) -> Vector2:
	var b: float = o.get("bob", 0.0)
	var sq: float = o.get("sq", 1.0)
	g.lean = o.get("lean", 0.0)
	g.sy = sq; g.sx = 1.0 / sqrt(sq)
	var legs: Array = o.get("legs", [[-4, 0], [4, 0]])
	var t: float = o.get("tail", 0.0)
	var cp: float = o.get("cape", 0.0)
	var ht: float = o.get("hat", 0.0)
	# coada
	var tl := []
	for i in 7:
		var f := i / 6.0
		tl.append([-6 - f * 9 - sin(f * 2.6) * 2, -6 - b * 0.5 - f * 11 + sin(t + f * 2.4) * 3.0 * f, 2.6 - f * 0.4])
	g.chain(tl, ORANGE)
	g.ell(tl[6][0], tl[6][1], 2.6, 2.6, CREAM, false)
	# mantia din spate, fluturând
	g.poly([[-3, -17 - b], [-9 - cp * 0.6, -10 - b * 0.6], [-12 - cp, -3 - cp * 0.45], [-7 - cp * 0.6, -2], [2, -3], [5, -16 - b]], DPURPLE)
	# picioare
	g.limb(-3, -6 - b * 0.5, legs[0][0], legs[0][1] - 2, 2.6, 2.4, Rig.ramp(["9c4522", "b8562a", "e07f38"]))
	g.ell(legs[0][0] + 1.2, legs[0][1] - 1.8, 3.4, 2.0, Rig.ramp(["b8916a", "d9b48c", "f2dcb8"]))
	g.limb(3, -6 - b * 0.5, legs[1][0], legs[1][1] - 2, 2.7, 2.5, ORANGE)
	g.ell(legs[1][0] + 1.4, legs[1][1] - 1.8, 3.6, 2.1, CREAM)
	# trup și robă
	g.poly([[-5, -17 - b], [-8, -5 - b * 0.4], [-7, -3.5], [0, -2.6], [7, -3.5], [8, -5 - b * 0.4], [6, -17 - b]], PURPLE)
	g.line(1.5, -14 - b, 2.5, -4, PURPLE[0])
	for q in [[-6, -4.6], [-2, -3.8], [2, -3.8], [6, -4.6]]: g.dot(q[0], q[1], 2, 1, GOLD[2])
	# braț și baghetă
	var arm: Array = o.get("arm", [8, -9])
	var wd: Array = o.get("wand", [6, -5])
	if wd.size():
		var hx: float = arm[0]; var hy: float = arm[1] - b
		g.limb(hx - wd[0] * 0.25, hy - wd[1] * 0.25, hx + wd[0], hy + wd[1], 0.9, 0.9, WOOD)
		g.star(hx + wd[0] * 1.15, hy + wd[1] * 1.15, 3.6 if not o.get("bigstar", false) else 5.0)
	g.limb(3, -14 - b, arm[0], arm[1] - b, 3.0, 2.4, PURPLE)
	g.ell(arm[0] + 0.6, arm[1] - b, 2.3, 2.2, CREAM)
	# cap
	var hy0: float = -24.0 - b * 1.1 + o.get("head", 0.0)
	var hx0: float = 1.5
	# urechi
	for e in [[-7.5, -5, -11.5, -15], [8, -5, 11, -14.5]]:
		g.poly([[hx0 + e[0] - 3.5, hy0 + e[1]], [hx0 + e[2], hy0 + e[3]], [hx0 + e[0] + 4, hy0 + e[1] - 2]], ORANGE)
		g.poly([[hx0 + e[0] - 1.2, hy0 + e[1]], [hx0 + e[2] + (0.6 if e[0] < 0 else -0.6), hy0 + e[3] + 4], [hx0 + e[0] + 1.8, hy0 + e[1]]], PINK, false, 0.5)
	g.ell(hx0, hy0, 11.8, 9.2, ORANGE)
	# dungi pe obraz
	for yy in [0, 3]: g.line(hx0 - 11, hy0 + yy, hx0 - 8, hy0 + yy + 0.6, ORANGE[0])
	# bot
	g.ell(hx0 + 3.2, hy0 + 4.6, 5.6, 3.6, CREAM, false)
	g.ell(hx0 - 6, hy0 + 4.2, 2.0, 1.4, [Color("ff9a8a")], false)
	g.ell(hx0 + 10, hy0 + 4.0, 1.4, 1.3, [Color("ff9a8a")], false)
	var ex1: float = hx0 - 2.6; var ex2: float = hx0 + 7.2; var ey: float = hy0 + 0.4
	match o.get("eye", "open"):
		"open":
			for ex in [ex1, ex2]:
				g.ell(ex, ey, 2.0, 2.9, [INK], false)
				g.dot(ex - 1.4, ey - 2.2, 1.6, 1.6, WHITE)
				g.dot(ex + 0.2, ey + 1.0, 1, 1, Color("8a5ad6"))
		"blink":
			for ex in [ex1, ex2]: g.line(ex - 2, ey + 1, ex + 1.6, ey + 1, INK)
		"happy":
			for ex in [ex1, ex2]:
				g.line(ex - 2.4, ey + 1.2, ex, ey - 1.2, INK, 1.2); g.line(ex, ey - 1.2, ex + 2.2, ey + 1.2, INK, 1.2)
		"squint":
			g.line(ex1 - 2, ey - 2, ex1 + 1.4, ey, INK, 1.2); g.line(ex1 + 1.4, ey, ex1 - 2, ey + 2, INK, 1.2)
			g.line(ex2 + 1.6, ey - 2, ex2 - 1.4, ey, INK, 1.2); g.line(ex2 - 1.4, ey, ex2 + 1.6, ey + 2, INK, 1.2)
		"wide":
			for ex in [ex1, ex2]:
				g.ell(ex, ey, 2.6, 3.2, [WHITE], false); g.ell(ex, ey, 1.4, 2.0, [INK], false)
	g.dot(hx0 + 2.4, hy0 + 2.6, 2.4, 1.4, Color("e0557a"))
	if o.get("mouth", 0.0) > 0.0:
		g.ell(hx0 + 3.4, hy0 + 6.2, 2.4, 2.2 * o.mouth, [Color("7a1f3a")], false)
		g.ell(hx0 + 3.4, hy0 + 7.0, 1.4, 1.0 * o.mouth, [Color("ff6b8a")], false)
	else:
		g.line(hx0 + 1.2, hy0 + 5.2, hx0 + 2.6, hy0 + 5.8, INK); g.line(hx0 + 4, hy0 + 5.8, hx0 + 5.6, hy0 + 5.2, INK)
	# guler
	g.limb(-5, -15.6 - b, 7.5, -15.6 - b, 1.6, 1.6, GOLD)
	g.ell(2, -14.4 - b, 1.9, 1.9, Rig.ramp(["a11a3a", "ff4d6d", "ffc0cc"]))
	# pălăria: con care se îndoaie, boruri, panglică
	var by: float = hy0 - 7.6
	var tip := Vector2(hx0 - 12 - ht * 1.6, by - 17 + ht * 2.2)
	g.chain([[hx0 + 0.4, by - 5.6, 6.4], [hx0 - 0.8, by - 9, 5.0], [hx0 - 3.4, by - 13, 3.6], [hx0 - 7.4 - ht * 0.6, by - 17 + ht * 0.6, 2.2], [tip.x, tip.y, 1.2]], PURPLE)
	g.chain([[hx0 - 6.6, by - 2.4, 1.5], [hx0 + 0.5, by - 1.4, 1.5], [hx0 + 7.4, by - 2.6, 1.5]], GOLD)
	g.ell(hx0 + 0.2, by + 0.2, 13.4, 2.5, PURPLE)
	g.star(hx0 + 1.5, by - 7.0, 3.0)
	g.star(tip.x - 0.5, tip.y + 1.2, 2.8)
	g.outline()
	return g.p(hx0, hy0)

## Gugu. Câmpuri: bob, lean, legs, wing (-1 jos .. 1 sus), tuck (aripa strânsă), head=[dx,dy], eye
static func gugu(g, o: Dictionary) -> Vector2:
	var b: float = o.get("bob", 0.0)
	g.lean = o.get("lean", 0.0)
	var sq: float = o.get("sq", 1.0)
	g.sy = sq; g.sx = 1.0 / sqrt(sq)
	var legs: Array = o.get("legs", [[-2, 0], [3, 0]])
	var hd: Array = o.get("head", [0.0, 0.0])
	var tuck: bool = o.get("tuck", true)
	var wg: float = o.get("wing", 0.0)
	var LEG := Rig.ramp(["b8452a", "f0764a", "ffa27a"])
	# aripa din spate
	if not tuck: _wing(g, -1, -13 - b, wg * 0.9 + 0.12, DGREY, DGREY)
	# coada
	g.poly([[-7, -13 - b], [-17, -9 - b * 0.6], [-18, -6 - b * 0.6], [-13, -5 - b * 0.6], [-5, -7 - b]], DGREY)
	g.line(-16.5, -8 - b * 0.6, -8, -10 - b, Color("2f3646")); g.line(-16, -6.4 - b * 0.6, -8, -8.4 - b, Color("2f3646"))
	for i in 2:
		g.limb([-2, 2][i], -6 - b, legs[i][0], legs[i][1] - 1.4, 1.1, 1.0, LEG)
		g.limb(legs[i][0] - 1, legs[i][1] - 1, legs[i][0] + 3, legs[i][1] - 1, 0.9, 0.8, LEG)
	g.ell(-1, -11.5 - b, 10.4, 7.2, GREY, true, 0.14)
	# gât cu luciu verde-mov
	var hx: float = 7.0 + hd[0]; var hy: float = -24.0 - b + hd[1]
	g.chain([[4.0, -14 - b, 5.8], [hx - 1.6, hy + 4.5, 4.2]], IRID)
	g.chain([[6.5, -13 - b, 3.8], [5.0, -16 - b, 3.2]], VIOLET, false)
	g.ell(5.2, -17.5 - b, 3.6, 2.0, IRID, false)
	# cap
	g.poly([[hx + 3.5, hy - 1.4], [hx + 9.6, hy + 1.2], [hx + 3.4, hy + 2.6]], BEAK)
	g.ell(hx, hy, 5.4, 5.0, GREY)
	g.dot(hx + 3.4, hy - 1.8, 2, 1.4, WHITE)
	match o.get("eye", "open"):
		"open":
			g.ell(hx + 1.2, hy - 0.8, 2.4, 2.4, [Color("ffa94d")], false)
			g.ell(hx + 1.5, hy - 0.8, 1.4, 1.5, [INK], false); g.dot(hx + 0.6, hy - 1.8, 1, 1, WHITE)
		"blink": g.line(hx - 0.6, hy - 0.4, hx + 2.8, hy - 0.4, INK)
		"angry":
			g.ell(hx + 1.2, hy - 0.6, 2.4, 2.2, [Color("ffe98a")], false); g.ell(hx + 1.8, hy - 0.6, 1.1, 1.3, [INK], false)
			g.line(hx - 1.4, hy - 3.4, hx + 3.4, hy - 1.8, INK, 1.2)
	if tuck:
		g.poly([[3, -15.5 - b], [5, -10 - b], [0, -6.4 - b], [-13, -7.4 - b], [-9, -12 - b], [-3, -16 - b]], GREY)
		g.line(-11, -8.6 - b, 1.5, -8 - b, GREY[0]); g.line(-9, -10.6 - b, 1, -10.4 - b, GREY[0])
		g.limb(-11, -8 - b, -2, -13.4 - b, 0.9, 0.9, [Color("3d4456")], false)
	else: _wing(g, 0.5, -14 - b, wg, GREY, DGREY)
	g.outline()
	return g.p(hx, hy)

static func _wing(g, x: float, y: float, a: float, r: Array, r2: Array) -> void:
	# a: 1 = ridicată, -1 = coborâtă; penele se desfac în evantai
	for i in 5:
		var f := i / 4.0
		var ang := lerpf(-2.2, -2.9, f) if a > 0 else lerpf(2.35, 2.95, f)
		ang = lerp_angle(PI * 0.98, ang, clampf(absf(a), 0.0, 1.0))
		var ln := 21.0 - f * 6.0
		g.limb(x - f * 2, y + f, x + cos(ang) * ln - 1, y + sin(ang) * ln, 2.6, 1.4, r2 if i % 2 else r)
	g.ell(x, y + 0.5, 4.2, 3.4, r, true)

## Broasca. Câmpuri: h (0 ghemuit .. 1 întins), throat, eye, air, player (culori turcoaz)
static func frog(g, o: Dictionary) -> Vector2:
	var pl: bool = o.get("player", false)
	var C: Array = TEAL if pl else FROG
	var B: Array = TEALB if pl else FROGB
	var sq: float = o.get("sq", 1.0)
	g.sy = sq; g.sx = 1.0 / sqrt(sq)
	g.lean = o.get("lean", 0.0)
	var air: float = o.get("air", 0.0)
	var th: float = o.get("throat", 0.0)
	var st: float = o.get("step", 0.0)
	var y := -10.0 - air * 3.0
	# picioare din spate
	if air > 0.0:
		g.chain([[-6, y + 4, 3.4], [-12, y + 8, 2.6], [-9 - air * 3, y + 14, 2.0], [-13 - air * 4, y + 16, 1.4]], C)
		g.chain([[7, y + 4, 2.4], [10 + air * 3, y + 7 - air * 4, 1.8], [13 + air * 3, y + 6 - air * 5, 1.4]], C)
	else:
		g.ell(-9, -4.6, 4.8, 4.6, C); g.limb(-10 + st, -1.4, -4 + st, -1.4, 1.5, 1.3, C)
		g.limb(6, -8, 8.5 - st, -2, 2.2, 1.6, C); g.limb(6.5 - st, -1.3, 11.5 - st, -1.3, 1.3, 1.2, C)
	# trup
	g.ell(0, y + 1, 11.4, 8.4, C)
	g.ell(3.4, y + 4.4 + th * 0.4, 7.4, 4.4 + th, B, false)
	for q in [[-6, -3], [-8, 1], [-3, -5]]: g.ell(q[0], y + q[1], 1.5, 1.1, [C[1]], false)
	# ochi pe cap
	for e in [[-2.6, -8.0], [7.6, -7.4]]:
		g.ell(e[0], y + e[1], 4.2, 4.2, C)
		match o.get("eye", "open"):
			"open":
				var ec: Color = Color("ffffff") if pl else Color("ffe04a")
				g.ell(e[0] + 0.8, y + e[1] + 0.2, 2.9, 2.9, [ec], false)
				g.ell(e[0] + 1.8, y + e[1] + 0.4, 1.3, 2.0, [INK], false); g.dot(e[0] + 0.2, y + e[1] - 1.8, 1, 1, WHITE)
				if not pl: g.line(e[0] - 2.2, y + e[1] - (3.2 if e[0] < 0 else 1.4), e[0] + 3.6, y + e[1] - (1.4 if e[0] < 0 else 3.2), INK, 1.4)
			"blink": g.line(e[0] - 1.6, y + e[1] + 0.6, e[0] + 3.2, y + e[1] + 0.6, INK)
			"happy":
				g.line(e[0] - 1.8, y + e[1] + 1.2, e[0] + 0.8, y + e[1] - 1.2, INK, 1.2); g.line(e[0] + 0.8, y + e[1] - 1.2, e[0] + 3.2, y + e[1] + 1.2, INK, 1.2)
	# gura
	if o.get("mouth", 0.0) > 0.0:
		g.ell(5.5, y + 1.2, 5.0, 2.8 * o.mouth, [Color("7a1f3a")], true)
	else:
		g.line(-3, y - 0.6, 2, y + 1.4, C[0].darkened(0.3)); g.line(2, y + 1.4, 9, y + 1.2, C[0].darkened(0.3)); g.line(9, y + 1.2, 11, y - 0.6, C[0].darkened(0.3))
	for q in [[2.2, -2.6], [4.4, -2.6]]: g.dot(q[0], y + q[1], 1, 1, C[0])
	g.outline()
	return g.p(2.5, y - 4)
