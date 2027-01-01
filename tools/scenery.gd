extends RefCounted
## Dale, copaci, fundaluri, obiecte, accesorii, font.
const Rig := preload("res://tools/rig.gd")
const Chars := preload("res://tools/chars.gd")
const OUT := "res://assets/"

static func hs(x: int, y: int) -> int:
	var h := (x * 374761393 + y * 668265263) & 0xffffffff
	h = ((h ^ (h >> 13)) * 1274126177) & 0xffffffff
	return (h ^ (h >> 16)) & 0x7fffffff
static func rf(x: int, y: int) -> float: return (hs(x, y) % 10007) / 10007.0
static func img(w: int, h: int) -> Image: return Image.create(w, h, false, Image.FORMAT_RGBA8)
static func col(a: Array) -> Array: return a.map(func(s): return (Color(s) if s is String else s))
static func setp(im: Image, x: int, y: int, c: Color) -> void:
	if x >= 0 and y >= 0 and x < im.get_width() and y < im.get_height(): im.set_pixel(x, y, c)
static func wrapp(im: Image, x: int, y: int, c: Color) -> void:
	if y >= 0 and y < im.get_height(): im.set_pixel(posmod(x, im.get_width()), y, c)
static func put(dst: Image, g, x: int, y: int) -> void:
	dst.blit_rect(g.image(), Rect2i(0, 0, g.w, g.h), Vector2i(x, y))

static func build() -> void:
	tiles(); trees(); castle(); plants(); items(); prizes(); candy(); accessories(); font(); lights(); backgrounds(); icon()

# ---------------------------------------------------------------- dale
## nm = "" pentru lumea cu iarbă; restul lumilor au alt pământ (D) și alt strat de sus (GR)
static func tiles(nm := "", dirt := ["6e3c2c", "8f5236", "ad6a42", "c9854f", "e0a468"], top := ["2a6b40", "3c9448", "5cbf4e", "8fe066", "c8f58a"], stone := ["453c63", "7a7098", "9b91b8", "b9b0d2", "dcd6ec"]) -> void:
	var im := img(32 * 6, 32 * 5)
	var D := col(dirt)
	var GR := col(top)
	for v in 4:
		for row in 2:
			var ox := v * 32; var oy := row * 32
			for y in 32:
				for x in 32:
					var n := rf((x >> 2) + v * 8, (y >> 2) + row * 8)
					setp(im, ox + x, oy + y, D[2] if n > 0.22 else D[1])
			# pietricele și firicele, cu lumină sus și umbră jos
			for k in 5:
				var sx := 3 + hs(k, v * 7 + row) % 24; var sy := (12 if row == 0 else 3) + hs(k + 9, v * 5 + row) % (17 if row == 0 else 25)
				var sw := 2 + hs(k, v + 40) % 4
				for i in sw: 
					setp(im, ox + sx + i, oy + sy, D[4] if k % 2 else D[3]); setp(im, ox + sx + i, oy + sy + 1, D[3] if k % 2 else D[2]); setp(im, ox + sx + i, oy + sy + 2, D[0])
			if row == 0:
				for x in 32:
					var w := 8 + hs((x >> 1) + v * 31, 3) % 5 + (2 if (x >> 2) % 2 else 0)
					for y in w + 3:
						var c: Color = GR[2]
						if y == 0: c = GR[4] if hs(x, v) % 3 else GR[3]
						elif y < 3: c = GR[3]
						elif y >= w: c = D[0]
						elif y >= w - 2: c = GR[0]
						elif y >= w - 4 or hs(x, y + v * 13) % 6 == 0: c = GR[1]
						setp(im, ox + x, oy + y, c)
	# piatră de castel
	var S := col(stone)
	for v in 4:
		var ox := v * 32; var oy := 64
		im.fill_rect(Rect2i(ox, oy, 32, 32), S[0])
		for b in [[0, 0, 15, 15], [16, 0, 16, 15], [0, 16, 7, 15], [8, 16, 15, 15], [24, 16, 8, 15]]:
			var tint := rf(b[0] + v * 50, b[1]) 
			for y in b[3]:
				for x in b[2]:
					var c: Color = S[2] if tint > 0.35 else S[2].lerp(S[1], 0.45)
					if y <= 1: c = S[4] if y == 0 and x > 0 and x < b[2] - 1 else S[3]
					elif x == 0 and b[0] > 0: c = S[3]
					elif y >= b[3] - 2 or (x == b[2] - 1): c = S[1]
					elif hs(x + b[0] + v * 32, y + b[1]) % 23 == 0: c = S[1]
					setp(im, ox + b[0] + x, oy + b[1] + y, c)
		if v == 2:
			for i in 9: setp(im, ox + 12 + (i + 1) / 2 + hs(i, 1) % 2, oy + 18 + i, S[0])
	# mușchi peste piatră (3 feluri)
	for v in 3:
		var ox := v * 32
		for x in 32:
			var w := 3 + hs((x >> 1) + v * 17, 5) % 4
			if hs((x >> 1) + v * 9, 8) % 7 == 0: w += 5
			for y in w:
				setp(im, ox + x, 96 + y, GR[4] if y == 0 and x % 3 else (GR[3] if y < 2 else (GR[1] if y < w - 1 else GR[0])))
	# țepi
	for k in 4:
		var cx := 96 + 4 + k * 8
		var hgt := 18 + (k % 2) * 3
		for y in hgt:
			var hw := maxi(1, roundi((y + 1) * 4.0 / hgt))
			for x in range(-hw, hw):
				var c := Color("f4f2ff") if x < 0 and x > -hw + 0 else (Color("a8a4c8") if x < 0 else Color("6f6a98"))
				if x == -hw or x == hw - 1: c = Rig.INK
				setp(im, cx + x, 128 - hgt + y, c)
	# pod
	var W := col(["4a2c1a", "7a4a2a", "a8703e", "cf9656", "e8ba78"])
	for x in 32:
		for y in 11:
			var pl := x % 8
			var c: Color = W[2] if (x >> 3) % 2 else W[2].lerp(W[3], 0.4)
			if pl == 7: c = W[0]
			elif y == 0: c = W[4]
			elif y == 1: c = W[3]
			elif y >= 9: c = W[0] if y == 10 else W[1]
			elif hs(x, y) % 9 == 0: c = W[1]
			setp(im, 128 + x, 96 + y, c)
	# cărămidă magică
	var B := col(["6b3020", "b05a30", "d87c42", "f0a060", "ffcc8c"])
	im.fill_rect(Rect2i(160, 96, 32, 32), Rig.INK)
	for b in [[1, 1, 14, 9], [16, 1, 15, 9], [1, 11, 6, 9], [8, 11, 15, 9], [24, 11, 7, 9], [1, 21, 14, 10], [16, 21, 15, 10]]:
		for y in b[3]:
			for x in b[2]:
				var c: Color = B[2]
				if y == 0: c = B[4]
				elif y == 1 or x == 0: c = B[3]
				elif y >= b[3] - 2 or x == b[2] - 1: c = B[1]
				setp(im, 160 + b[0] + x, 96 + b[1] + y, c)
	im.save_png(OUT + "sprites/tiles%s.png" % nm)

# ---------------------------------------------------------------- copaci
static func leaves(im: Image, clumps: Array, r: Array, seed_: int, ctr: Vector2, rad: Vector2) -> void:
	for cl in clumps:
		var c := Vector2(cl[0], cl[1]); var R: float = cl[2]
		for y in range(int(c.y - R * 1.3), int(c.y + R * 1.3)):
			for x in range(int(c.x - R * 1.3), int(c.x + R * 1.3)):
				var d := Vector2(x + 0.5, y + 0.5) - c
				var an := atan2(d.y, d.x)
				var rr := R * (1.0 + 0.10 * sin(an * 7 + seed_ + cl[0]) + 0.07 * sin(an * 13 + cl[1]))
				var dl := d.length()
				if dl > rr: continue
				var n := d / rr
				var gl := (Vector2(x, y) - ctr) / rad
				var l := (n.x * -0.42 + n.y * -0.66) * 0.62 + (gl.x * -0.35 + gl.y * -0.6) * 0.55 + 0.34
				l += (rf((x + (y >> 1)) >> 1, (y >> 1) + seed_) - 0.5) * 0.42
				if dl > rr - 1.6 and n.y > 0.1: l -= 0.45
				var i := clampi(int(l * 4.2 + 0.6), 0, 4)
				setp(im, x, y, r[i])

static func outline(im: Image, c: Color) -> void:
	var s := im.duplicate()
	for y in im.get_height():
		for x in im.get_width():
			if s.get_pixel(x, y).a > 0.5: continue
			for o in [[-1, 0], [1, 0], [0, -1], [0, 1]]:
				var a: int = x + o[0]; var b: int = y + o[1]
				if a >= 0 and b >= 0 and a < im.get_width() and b < im.get_height() and s.get_pixel(a, b).a > 0.5: im.set_pixel(x, y, c); break

static func trees() -> void:
	var G1 := col(["1f5a3c", "2f8045", "4fae4c", "83d65c", "c2f07e"])
	var G2 := col(["17524a", "23766a", "3fa674", "74d08a", "b8f0a8"])
	var G3 := col(["7a3060", "b04a7c", "e0789c", "ffa8bc", "ffdce4"])
	var can := img(128 * 3, 104); var tr := img(64 * 3, 72)
	for v in 3:
		var c := img(128, 104)
		var cl := [[64, 70, 24], [36, 66, 21], [92, 66, 21], [24, 50, 17], [104, 50, 17], [46, 44, 24], [84, 42, 23], [64, 28, 22], [40, 26, 13], [88, 26, 13], [62, 50, 20]]
		for i in cl.size(): cl[i][0] += hs(i, v) % 7 - 3; cl[i][1] += hs(i, v + 5) % 5 - 2
		leaves(c, cl, [G1, G2, G3][v], v * 11, Vector2(64, 50), Vector2(52, 44))
		if v < 2:
			for k in 9:
				var x := 20 + hs(k, v + 60) % 86; var y := 20 + hs(k, v + 70) % 58
				if c.get_pixel(x, y).a < 0.5: continue
				var a := Color("ff4d5e") if v == 0 else Color("ffd3ec")
				var b := Color("a81a3c") if v == 0 else Color("ff8ac0")
				for q in [[0, 0], [1, 0], [2, 0], [0, 1], [1, 1], [2, 1], [1, -1], [1, 2], [3, 1], [0, 2], [2, 2]]: setp(c, x + q[0], y + q[1], b if q[0] + q[1] > 2 else a)
				setp(c, x, y, Color.WHITE)
		outline(c, [G1, G2, G3][v][0].darkened(0.5))
		can.blit_rect(c, Rect2i(0, 0, 128, 104), Vector2i(v * 128, 0))
		var g := Rig.new(64, 72, Vector2(32, 71))
		var T := Rig.ramp(["43261c", "6b3f28", "94603a", "c08a54"])
		g.limb(0, -30, -16, -56, 3.4, 2.2, T); g.limb(1, -32, 15, -58, 3.2, 2.0, T)
		g.chain([[-9, 0, 3], [-3, -7, 5]], T); g.chain([[9, 0, 3], [3, -7, 5]], T)
		g.chain([[0, -2, 7.5], [0, -14, 6.2], [1, -32, 5.6], [0, -64, 4]], T)
		for k in 7: g.line(-3 + hs(k, v) % 6, -8 - k * 8, -3 + hs(k, v) % 6, -12 - k * 8, T[0])
		g.ell(1, -24, 2.2, 3, [T[0]], false)
		g.outline()
		put(tr, g, v * 64, 0)
	can.save_png(OUT + "sprites/canopy.png"); tr.save_png(OUT + "sprites/trunk.png")
	var bu := img(72 * 2, 40)
	for v in 2:
		var c := img(72, 40)
		leaves(c, [[18, 27, 12], [54, 27, 12], [36, 24, 16], [27, 18, 10], [47, 19, 10]], [G1, G2][v], v * 5 + 2, Vector2(36, 24), Vector2(34, 18))
		for k in 5:
			var x := 12 + hs(k, v + 20) % 48; var y := 14 + hs(k, v + 30) % 16
			for q in [[0, 0], [1, 0], [0, 1], [1, 1]]: setp(c, x + q[0], y + q[1], Color("ff5c7a") if v == 0 else Color("fff0a0"))
		for y in range(37, 40):
			for x in 72: c.set_pixel(x, y, Color(0, 0, 0, 0))
		outline(c, G1[0].darkened(0.5))
		bu.blit_rect(c, Rect2i(0, 0, 72, 40), Vector2i(v * 72, 0))
	bu.save_png(OUT + "sprites/bush.png")

# ---------------------------------------------------------------- castelul de la capăt
static func wall(im: Image, r: Rect2i, S: Array) -> void:
	im.fill_rect(r, S[0])
	var row := 0
	for y in range(0, r.size.y, 12):
		for bx in range(-12 * (row % 2), r.size.x, 24):
			var x0 := maxi(0, bx); var x1 := mini(r.size.x, bx + 23); var y1 := mini(r.size.y, y + 11)
			var t := rf(bx + r.position.x, y)
			for yy in range(y, y1):
				for xx in range(x0, x1):
					var u := float(xx) / r.size.x
					var c: Color = S[2] if t > 0.3 else S[2].lerp(S[1], 0.4)
					if yy == y: c = S[3]
					elif yy >= y1 - 2: c = S[1]
					c = c.lerp(S[0], clampf((u - 0.62) * 0.9, 0.0, 0.4)); c = c.lerp(S[4], clampf((0.18 - u) * 1.6, 0.0, 0.3))
					im.set_pixel(r.position.x + xx, r.position.y + yy, c)
		row += 1
static func roof(im: Image, cx: int, top: int, h: int, half: int) -> void:
	var R := col(["7a1f4c", "b8396a", "e05c88", "ff8cac", "ffc0d0"])
	for y in h:
		var w := maxf(1.0, (y + 1) * float(half) / h + (1.5 if y % 8 > 5 else 0.0))
		for x in range(int(-w), int(w) + 1):
			var u := x / w
			var c: Color = R[3] if u < -0.45 else (R[2] if u < 0.15 else (R[1] if u < 0.65 else R[0]))
			if y % 8 == 7: c = c.lerp(R[0], 0.55)
			elif y % 8 == 0 and u < 0.1: c = c.lerp(R[4], 0.4)
			setp(im, cx + x, top + y, c)
static func castle() -> void:
	var im := img(208, 264)
	var S := col(["5c5280", "8d82ae", "b8aed2", "d8d0ea", "f4f0ff"])
	var b := 262
	wall(im, Rect2i(40, b - 156, 124, 156), S)
	for i in 8: wall(im, Rect2i(40 + i * 16, b - 168, 11, 13), S)
	wall(im, Rect2i(76, b - 206, 50, 52), S); roof(im, 101, b - 250, 45, 32)
	for tx in [4, 154]:
		wall(im, Rect2i(tx, b - 192, 46, 192), S); wall(im, Rect2i(tx - 3, b - 194, 52, 10), S)
		roof(im, tx + 23, b - 238, 45, 30)
		for y in 22:
			for x in range(-6, 7):
				if y < 6 and Vector2(x, y - 6).length() > 6.5: continue
				var e := y > 19 or absi(x) == 6 or (y < 6 and Vector2(x, y - 6).length() > 5.3)
				setp(im, tx + 23 + x, b - 162 + y, Color("4a3a66") if e or x == 0 or y == 11 else (Color("ffe98a") if x < 0 else Color("ffc94d")))
	for y in 22:
		for x in range(-7, 8):
			if y < 7 and Vector2(x, y - 7).length() > 7.5: continue
			var e := absi(x) == 7 or y > 19 or (y < 7 and Vector2(x, y - 7).length() > 6.2)
			setp(im, 101 + x, b - 192 + y, Color("4a3a66") if e or x == 0 else Color("ffd866"))
	# poarta
	for y in 70:
		for x in range(-21, 22):
			var d := Vector2(x, y - 21).length()
			if y < 21 and d > 21.5: continue
			var e := absi(x) >= 19 or (y < 21 and d > 18.5)
			var c: Color = S[4] if e else Color("2c2040")
			if e and (int(atan2(y - 21, x) * 5) % 2 == 0 if y < 21 else (y >> 3) % 2 == 0): c = S[1]
			if not e and (posmod(x, 8) == 0 or y % 12 == 3): c = Color("7a6a98")
			setp(im, 101 + x, b - 70 + y, c)
	# steaguri mov cu stea
	for tx in [61, 141]:
		for y in 44:
			for x in range(-7, 8):
				if y > 36 and absi(x) < y - 36: continue
				setp(im, tx + x, b - 140 + y, Color("ffd93d") if absi(x) == 7 or y < 2 else (Color("8d5ae8") if x < 2 else Color("6a3cc4")))
		var g := Rig.new(16, 16, Vector2(8, 8)); g.star(0, 0, 5.5)
		im.blend_rect(g.image(), Rect2i(0, 0, 16, 16), Vector2i(tx - 8, b - 130))
	outline(im, Rig.INK)
	im.save_png(OUT + "sprites/castle.png")

# ---------------------------------------------------------------- flori și iarbă care se leagănă (8 cadre)
static func plants() -> void:
	var fl := img(24 * 8, 32 * 5); var P := [["d9407a", "ff7aa2", "ffc0d4"], ["e08a10", "ffd93d", "fff3a0"], ["b8b0dc", "ffffff", "ffffff"], ["6a3cc4", "b388ff", "dcc8ff"], ["c22a40", "ff5c5c", "ffa890"]]
	for v in 5:
		for f in 8:
			var g := Rig.new(24, 32, Vector2(12, 32))
			var s := sin(TAU * f / 8.0) * 2.2; var hh := 13.0 + v % 3 * 3
			var C := Rig.ramp(P[v])
			g.chain([[0, 0, 0.9], [s * 0.3, -hh * 0.5, 0.8], [s, -hh, 0.8]], Rig.ramp(["23643c", "3c9448", "6cc858"]))
			g.ell(3 + s * 0.2, -hh * 0.34, 3, 1.4, Rig.ramp(["2f8045", "5cbf4e", "8fe066"]), true, -0.5)
			g.ell(-3 + s * 0.15, -hh * 0.22, 2.6, 1.3, Rig.ramp(["2f8045", "5cbf4e", "8fe066"]), true, 0.5)
			for k in 5:
				var a := k * TAU / 5 - PI / 2 + s * 0.08
				g.ell(s + cos(a) * 3.1, -hh + sin(a) * 3.0, 2.3, 2.3, C, true)
			g.ell(s, -hh, 1.8, 1.8, Rig.ramp(["c97a10", "ffc94d", "fff0a0"]) if v != 1 else Rig.ramp(["7a4010", "b86a1c", "e09a40"]), false)
			g.outline(Color("234a34"))
			put(fl, g, f * 24, v * 32)
	fl.save_png(OUT + "sprites/flowers.png")
	var gr := img(24 * 8, 16 * 3)
	for v in 3:
		for f in 8:
			var c := img(24, 16)
			for k in 6 + v:
				var x := 4 + k * (16.0 / (5 + v)); var hh := 5 + hs(k, v) % 8
				var s := sin(TAU * f / 8.0 + k * 0.5) * 2.0 + (k - 3) * 0.5
				for y in hh:
					var u := float(y) / hh
					setp(c, roundi(x + s * u * u), 15 - y, Color("2f8045") if u < 0.3 else (Color("5cbf4e") if u < 0.7 else Color("a8ec70")))
			gr.blit_rect(c, Rect2i(0, 0, 24, 16), Vector2i(f * 24, v * 16))
	gr.save_png(OUT + "sprites/grass.png")
	var li := img(80, 24)
	for v in 2:
		var g := Rig.new(40, 24, Vector2(20, 14))
		g.ell(0, 1.6, 16, 5, Rig.ramp(["174a3c", "1f6644"]), false); g.ell(0, 0, 16, 4.6, Rig.ramp(["2f8045", "4fae4c", "83d65c", "b8f07e"]), false)
		g.poly([[2, 0], [9, -5], [14, -4]], [Color(0, 0, 0, 0)], false)
		for a in 5: g.line(0, 0, cos(a * 1.1 + 2.2) * 13, sin(a * 1.1 + 2.2) * 3.6, Color("2f8045"))
		if v:
			for q in [[-9, -4, -0.6], [-3, -4, 0.6], [-6, -6, 0]]: g.ell(q[0], q[1], 2.2, 3.6, Rig.ramp(["e0588c", "ff9ac0", "ffe0ec"]), true, q[2])
			g.ell(-6, -3.6, 1.6, 1.4, Chars.GOLD, false)
		g.outline(Color("143c34")); put(li, g, v * 40, 0)
	li.save_png(OUT + "sprites/lily.png")

# ---------------------------------------------------------------- obiecte (celule de 24)
static func items() -> void:
	var im := img(24 * 12, 24 * 6)
	for f in 12: # monedă care se rotește
		var g := Rig.new(24, 24, Vector2(12, 12))
		var w := absf(cos(PI * f / 12.0))
		g.ell(0, 0, maxf(1.4, 7.6 * w), 8, Chars.GOLD)
		if w > 0.35: g.ell(0, 0, 5.2 * w, 5.6, [Color("e8a317")], false); g.ell(0.5 * w, 0.5, 4.6 * w, 5.0, [Color("ffd93d")], false)
		if w > 0.5: g.star(0, 0.4, 3.6 * w, Color("c98a12"), Color("e8a317"))
		g.outline(); put(im, g, f * 24, 0)
	for f in 3: # inimă, goală, inimă care pulsează
		var g := Rig.new(24, 24, Vector2(12, 12)); var s: float = [1.0, 1.0, 1.15][f]
		var C: Array = Rig.ramp(["a81a44", "e0355c", "ff5c7a", "ffa8b8"]) if f != 1 else Rig.ramp(["3a2c4c", "4c3c60", "5c4c72"])
		g.k = s; g.poly([[-7.2, 0], [0, 8], [7.2, 0], [4, -2], [-4, -2]], C, false); g.ell(-3.4, -2, 4, 3.8, C, false); g.ell(3.4, -2, 4, 3.8, C, false)
		if f != 1: g.dot(-5, -4, 2, 2, Color.WHITE)
		g.outline(); put(im, g, f * 24, 24)
	for f in 6: # steaua magică ce se rotește
		var g := Rig.new(24, 24, Vector2(12, 12))
		var a0 := f * TAU / 30.0; var o := []
		for k in 10: o.append([sin(a0 + k * PI / 5) * (8.5 if k % 2 == 0 else 4.0), -cos(a0 + k * PI / 5) * (8.5 if k % 2 == 0 else 4.0)])
		g.poly(o, Chars.GOLD, false); g.ell(0, 0, 3, 3, [Color("fffbe0")], false); g.outline(Color("a8501c")); put(im, g, f * 24, 48)
	for f in 4: # pană
		var g := Rig.new(24, 24, Vector2(12, 12)); var b := [0.0, 1.0, 0.0, -1.0][f] as float
		g.poly([[9, b * 0.5], [3, -3.4 + b], [-8, -1.6 + b], [-10, 1 + b], [-3, 3 + b], [5, 2 + b]], Chars.GREY, false); g.line(10, b * 0.5, -9, 0.6 + b, Color("3d4456")); g.outline(); put(im, g, f * 24, 72)
	for f in 6: # minge de foc
		var g := Rig.new(24, 24, Vector2(12, 12)); var a := TAU * f / 6
		for k in 5: g.ell(cos(a + k * 1.26) * 3.5, sin(a + k * 1.26) * 3.5, 4.6, 4.6, [Color("d93a2c")], false)
		for k in 4: g.ell(cos(-a + k * 1.57) * 2.0, sin(-a + k * 1.57) * 2.0, 3.9, 3.9, [Color("ff7a1c")], false)
		g.ell(cos(a) * 0.8, sin(a) * 0.8, 4.0, 4.0, [Color("ffd23d")], false); g.ell(0, 0, 2.0, 2.0, [Color("fffbe0")], false); put(im, g, f * 24, 96)
	var g := Rig.new(24, 24, Vector2(12, 22)) # lacăt
	g.chain([[-4, -9, 1.2], [-4, -14, 1.2], [0, -17, 1.2], [4, -14, 1.2], [4, -9, 1.2]], Chars.GREY, false); g.poly([[-8, -10], [8, -10], [8, 0], [-8, 0]], Chars.GOLD); g.ell(0, -6, 1.8, 1.8, [Rig.INK], false); g.line(0, -6, 0, -2.5, Rig.INK, 1.6); g.outline(); put(im, g, 0, 120)
	for f in 4: # petale
		g = Rig.new(24, 24, Vector2(12, 12)); g.ell(0, 0, [4.2, 3.0, 1.4, 3.0][f], [2.6, 3.2, 3.8, 2.6][f], Rig.ramp(["c8c8c8", "f0f0f0", "ffffff"]), false, f * 0.5); put(im, g, 24 + f * 24, 120)
	im.save_png(OUT + "sprites/items.png")
	var fg := img(48 * 8, 40) # steagul de final
	for f in 8:
		for x in 40:
			var hh := maxf(2.0, 26.0 - x * 0.56); var wob := sin(TAU * f / 8.0 - x * 0.2) * 2.4 * minf(1.0, x / 14.0); var sh := cos(TAU * f / 8.0 - x * 0.2)
			for y in int(hh):
				var c := Color("7b4bd6") if sh > -0.35 else Color("5430b0")
				if sh > 0.72: c = Color("a57cf2")
				if y == 0 or y == int(hh) - 1: c = Color("ffd93d")
				setp(fg, f * 48 + 2 + x, int(6 + wob + (26 - hh) / 2) + y, c)
		var s := Rig.new(48, 40, Vector2(14, 19 + sin(TAU * f / 8.0 - 2.4) * 2)); s.star(0, 0, 6)
		fg.blend_rect(s.image(), Rect2i(0, 0, 48, 40), Vector2i(f * 48, 0))
		var part := fg.get_region(Rect2i(f * 48, 0, 48, 40)); outline(part, Rig.INK); fg.blit_rect(part, Rect2i(0, 0, 48, 40), Vector2i(f * 48, 0))
	fg.save_png(OUT + "sprites/flag.png")

# ---------------------------------------------------------------- lada de lemn și bomboana din ea
static func candy() -> void:
	var c := img(32, 32); var W := col(["5e3a22", "7d4f30", "a06c42", "c08a56", "e0b07a"])
	for y in 32:
		for x in 32:
			var e := mini(mini(x, y), mini(31 - x, 31 - y)); var o: Color
			if e == 0: o = Rig.INK
			elif e <= 5: # rama
				var up := y <= 5 or x <= 5
				o = W[4] if e == 1 and up else (W[1] if e == 5 or (e == 1 and not up) else W[3])
				if rf(x >> 2 if y <= 5 or y >= 26 else x, y >> 2 if y > 5 and y < 26 else y) > 0.82 and e > 1: o = W[2]
			else: # scânduri
				var k := (x - 6) % 5; o = W[0] if k == 4 else (W[2] if rf(x, y >> 2) > 0.3 else W[1])
				if y == 6: o = W[0]
			var dg := absi(x + y - 31) # scândura pe diagonală
			if e > 5 and dg <= 4: o = W[0] if dg == 4 else (W[4] if x + y - 31 == -3 else (W[3] if rf(x - y, 3) > 0.2 else W[2]))
			c.set_pixel(x, y, o)
	for q in [[2, 2], [25, 2], [2, 25], [25, 25]]: # colțare de fier cu nituri
		for y in 5:
			for x in 5: c.set_pixel(q[0] + x, q[1] + y, Color("d6dbe6") if x == 0 or y == 0 else (Color("5d6578") if x == 4 or y == 4 else Color("9aa3b8")))
		c.set_pixel(q[0] + 2, q[1] + 2, Rig.INK); c.set_pixel(q[0] + 1, q[1] + 1, Color.WHITE)
	c.save_png(OUT + "sprites/lada.png")
	var im := img(40 * 8, 28 * 2)
	for v in 2:
		for f in 8:
			var g := Rig.new(40, 28, Vector2(20, 14)); var a := TAU * f / 8.0
			var A: Array = Rig.ramp(["1d7a3a", "35ad4c", "6fdc62"]) if v == 0 else Rig.ramp(["b06c10", "e8a317", "ffcf3d"])
			var B: Array = Rig.ramp(["bfe0c0", "f0fff0", "ffffff"]) if v == 0 else Rig.ramp(["e8b020", "ffe36b", "fff6c0"])
			for s in [-1, 1]: # capetele răsucite ale ambalajului
				var w: float = sin(a) * 0.8 * s
				g.poly([[s * 7, 0], [s * 16, -8 + w], [s * 14, -3], [s * 17, 0 + w], [s * 14, 3], [s * 16, 8 + w]], A); g.poly([[s * 8, 0], [s * 14.5, -4 + w], [s * 13, 0], [s * 14.5, 4 + w]], B, false)
			g.ell(0, 0, 9.4, 8.6, A)
			for k in 3: # dungi oblice care se rotesc
				var u := fposmod(f / 8.0 + k, 3.0) * 6.6 - 10
				for j in 60:
					var yy := -8.6 + j * 0.29; var xx := u + yy * 0.6
					for t in 6: if Vector2((xx + t * 0.5) / 8.9, yy / 8.1).length() < 1: g.dot(xx + t * 0.5, yy, 1, 1, B[1])
			g.ell(-3.4, -4, 2.4, 1.5, [Color(1, 1, 1)], false, -0.5); g.outline(); put(im, g, f * 40, v * 28)
	im.save_png(OUT + "sprites/bomboane.png")

# ---------------------------------------------------------------- premii (ghem, cupă, muscă)
static func prizes() -> void:
	var im := img(96 * 3, 120)
	for v in 3:
		var g := Rig.new(96, 120, Vector2(48, 116))
		if v != 1:
			g.chain([[-26, -7, 8], [26, -7, 8]], Rig.ramp(["a8285c", "d9507f", "ff8cac", "ffc8d8"])); g.limb(-30, -2, 30, -2, 2, 2, Chars.GOLD)
			for x in [-33, 33]: g.star(x, -6, 5)
		if v == 0:
			g.chain([[18, -18, 1], [34, -16, 1], [38, -26, 1], [44, -20, 1]], Chars.VIOLET)
			g.ell(0, -42, 28, 28, Chars.PURPLE)
			for k in 9:
				var pr := Vector2.ZERO
				for a in 41:
					var t := -1.5 + a * 0.075; var rr := 27.0
					var q := Vector2(sin(t), cos(t) * 0.0).rotated(k * 0.7) * rr + Vector2(0, (k - 4) * 5.4 * cos(t)).rotated(k * 0.7)
					if a > 0 and q.length() < 27: g.line(pr.x, -42 + pr.y, q.x, -42 + q.y, Chars.PURPLE[0] if k % 2 else Chars.PURPLE[3])
					pr = q
			g.ell(-11, -55, 5, 3, [Color("e8dcff")], false, -0.6)
		elif v == 1:
			g.limb(-6, -62, 22, -104, 4, 2.6, Chars.WOOD); g.star(25, -108, 8)
			for s in [-1, 1]: g.chain([[s * 22, -74, 3], [s * 34, -70, 3], [s * 33, -56, 3], [s * 16, -46, 3]], Chars.GOLD)
			g.poly([[-26, -82], [26, -82], [22, -56], [10, -42], [-10, -42], [-22, -56]], Chars.GOLD); g.ell(0, -82, 27, 5, Rig.ramp(["c98a12", "ffe98a", "fffbe0"]))
			g.ell(0, -82, 22, 3, [Color("8a5a10")], false); g.star(0, -62, 11, Color("fff6c0"), Color.WHITE)
			g.limb(0, -42, 0, -26, 5, 4, Chars.GOLD); g.ell(0, -33, 7, 3.4, Chars.GOLD); g.poly([[-14, -26], [14, -26], [20, -12], [-20, -12]], Chars.GOLD); g.poly([[-25, -12], [25, -12], [25, 0], [-25, 0]], Chars.PURPLE); g.poly([[-12, -9], [12, -9], [12, -3], [-12, -3]], Chars.GOLD)
		else:
			for s in [-1, 1]: g.ell(s * 16, -66, 18, 9, Rig.ramp(["8ab8e0", "c8e8ff", "f4fcff"]), true, s * -0.5)
			g.ell(4, -44, 19, 16, Chars.GOLD); g.ell(-16, -46, 11, 11, Chars.GOLD)
			for x in [2, 10]: g.line(x, -58, x + 2, -31, Chars.GOLD[0], 2)
			for q in [[-22, -50], [-13, -51]]: g.ell(q[0], q[1], 5, 5.6, Rig.ramp(["a11a3a", "ff4d4d", "ffb0a0"]))
			for x in [-6, 4, 14]: g.line(x, -30, x - 3, -15, Rig.INK, 1.6)
		g.outline(); put(im, g, v * 96, 0)
	im.save_png(OUT + "sprites/prizes.png")

# ---------------------------------------------------------------- accesorii: ancora (mijlocul capului) e în mijlocul celulei
static func crown(g, x: float, y: float, w: float) -> void:
	g.poly([[x - w, y], [x - w - 1, y - 8], [x - w * 0.5, y - 4], [x, y - 10], [x + w * 0.5, y - 4], [x + w + 1, y - 8], [x + w, y]], Chars.GOLD)
	for s in [-1, 0, 1]: g.ell(x + s * (w + 0.4), y - (10.4 if s == 0 else 8.4), 1.3, 1.3, [Color("fff6c0")], false)
	g.ell(x, y - 3, 1.7, 1.7, Rig.ramp(["a11a3a", "ff4d6d", "ffc0cc"]), false); g.dot(x - w * 0.6, y - 3, 1.4, 1.4, Color("4fc3ff")); g.dot(x + w * 0.45, y - 3, 1.4, 1.4, Color("4fc3ff"))
static func acc(g, kind: int, i: int) -> void:
	var RED := Rig.ramp(["8a1a34", "c92c40", "f05050", "ff9080"])
	var BLUE := Rig.ramp(["1c3f9c", "3470e0", "6aa4ff", "b8d8ff"])
	match [kind, i]:
		[0, 1]:
			g.line(-11, -1, 11, -1, Rig.INK, 1.4)
			for x in [-2.8, 7.0]: g.ell(x, 0.6, 4.2, 3.4, Rig.ramp(["1a1426", "2b2340", "4c4070"]), false); g.line(x - 2, 0, x, -2, Color("8fd3ff"), 1.2)
		[0, 2]:
			g.poly([[-7, -10], [-14, -15], [-14, -5]], Chars.PINK); g.poly([[-7, -10], [0, -15], [0, -5]], Chars.PINK); g.ell(-7, -10, 2.4, 2.4, Rig.ramp(["b0305c", "e0507f", "ff9ab8"]))
		[0, 3]:
			g.chain([[-4, 10, 2.6], [-7, 18, 2.8]], RED); g.line(-8.5, 16, -4.5, 15, Color("fff4e0"), 1.6); g.chain([[-8, 8.4, 2.8], [0, 10, 3.0], [8, 8.4, 2.8]], RED)
			for x in [-5, 1, 7]: g.line(x, 6.4, x - 0.6, 11.6, Color("fff4e0"), 1.6)
		[0, 4]: crown(g, 0.3, -7.6, 8.6)
		[1, 1]:
			g.ell(-0.4, -3.6, 5.8, 3.6, RED); g.limb(3, -2.8, 10, -2.2, 1.3, 1.0, RED); g.ell(-0.4, -7, 1.2, 0.9, [Color("ffc0b0")], false)
		[1, 2]:
			g.poly([[1.5, 7], [-4, 3.6], [-4, 10.4]], BLUE); g.poly([[1.5, 7], [7, 3.6], [7, 10.4]], BLUE); g.ell(1.5, 7, 1.7, 1.9, BLUE)
		[1, 3]:
			g.line(-5.4, -1.2, 0, -1.6, Color("7a4a22"), 2); g.ell(1.6, -0.9, 3.7, 3.5, Chars.GOLD); g.ell(1.8, -0.9, 2.4, 2.3, Rig.ramp(["2f7fc0", "8fd3ff", "e0f6ff"]), false)
		[1, 4]: crown(g, -0.4, -3.8, 4.4)
		[2, 1]:
			for s in [-1, 1]: g.chain([[s * 8, -8, 2.4], [s * 13, -11, 1.9], [s * 13.4, -17, 0.8]], Rig.ramp(["c8b48a", "f0e0b8", "fffbe8"]))
			g.ell(0, -8.6, 8.6, 5.6, Chars.GREY); g.limb(-8.6, -5.6, 8.6, -5.6, 1.4, 1.4, Chars.GOLD); g.limb(0, -13, 0, -6, 1.1, 1.1, Chars.GOLD, false)
		[2, 2]:
			g.poly([[-13, -6], [-9, -13], [0, -17], [9, -13], [13, -6], [0, -8]], Rig.ramp(["1c1428", "2f2444", "4a3c68"])); g.line(-12, -6.4, 0, -8.4, Chars.GOLD[2], 1.2); g.line(0, -8.4, 12, -6.4, Chars.GOLD[2], 1.2); g.ell(0, -12, 2.2, 2, [Color.WHITE], false); g.dot(-1.4, -12.4, 1, 1, Rig.INK); g.dot(0.8, -12.4, 1, 1, Rig.INK)
		[2, 3]:
			g.ell(0, -8, 11, 3, Rig.ramp(["2f8045", "4fae4c", "83d65c", "b8f07e"]))
			for q in [[-3, -11, -0.6], [3, -11, 0.6], [0, -13, 0]]: g.ell(q[0], q[1], 2.3, 3.8, Rig.ramp(["e0588c", "ff9ac0", "ffe0ec"]), true, q[2])
		[2, 4]: crown(g, 0, -7, 6.4)
	g.outline()
static func accessories() -> void:
	var a := img(64 * 4, 64 * 3); var b := img(144 * 4, 144 * 3)
	for kd in 3:
		for i in 4:
			var g := Rig.new(64, 64, Vector2(32, 32)); acc(g, kd, i + 1); put(a, g, i * 64, kd * 64)
			g = Rig.new(144, 144, Vector2(72, 72)); g.k = 2.5; g.thick = 1.4; acc(g, kd, i + 1); put(b, g, i * 144, kd * 144)
	a.save_png(OUT + "sprites/acc.png"); b.save_png(OUT + "sprites/acc_big.png")

# ---------------------------------------------------------------- font 5x7, cu diacritice
const GLYPHS := {
	"!": "00005F0000", "'": "0000070000", "%": "2313086462", "(": "001C224100", ")": "0041221C00", "+": "08083E0808", ",": "0050300000", "-": "0808080808", ".": "0060600000", "/": "2010080402",
	"0": "3E5149453E", "1": "00427F4000", "2": "4261514946", "3": "2141454B31", "4": "1814127F10", "5": "2745454539", "6": "3C4A494930", "7": "0171090503", "8": "3649494936", "9": "064949291E",
	":": "0036360000", "<": "0814224100", ">": "0041221408", "?": "0201510906",
	"A": "7E1111117E", "B": "7F49494936", "C": "3E41414122", "D": "7F4141221C", "E": "7F49494941", "F": "7F09090901", "G": "3E4149497A", "H": "7F0808087F", "I": "00417F4100", "J": "2040413F01", "K": "7F08142241", "L": "7F40404040", "M": "7F020C027F",
	"N": "7F0408107F", "O": "3E4141413E", "P": "7F09090906", "Q": "3E4151215E", "R": "7F09192946", "S": "4649494931", "T": "01017F0101", "U": "3F4040403F", "V": "1F2040201F", "W": "3F4038403F", "X": "6314081463", "Y": "0708700807", "Z": "6151494543"}
const MARKS := {"Ă": ["A", [[0, 0], [4, 0], [1, 1], [2, 1], [3, 1]]], "Â": ["A", [[2, 0], [1, 1], [3, 1]]], "Î": ["I", [[2, 0], [1, 1], [3, 1]]], "Ș": ["S", [[2, 11], [2, 12], [1, 13]]], "Ț": ["T", [[2, 11], [2, 12], [1, 13]]],
	"À": ["A", [[1, 0], [2, 1]]], "È": ["E", [[1, 0], [2, 1]]], "É": ["E", [[3, 0], [2, 1]]], "Ì": ["I", [[1, 0], [2, 1]]], "Ò": ["O", [[1, 0], [2, 1]]], "Ù": ["U", [[1, 0], [2, 1]]]}
const ORDER := "!+,-./0123456789:<>?ABCDEFGHIJKLMNOPQRSTUVWXYZĂÂÎȘȚÀÈÉÌÒÙ'%()"
static func font() -> void:
	# rândul 1: litera, rândul 2: conturul ei; celule 9x18, litera începe la (2, 4)
	var im := img(ORDER.length() * 9, 36)
	for n in ORDER.length():
		var ch := ORDER[n]; var base := ch; var mk := []
		if MARKS.has(ch): base = MARKS[ch][0]; mk = MARKS[ch][1]
		var c := img(9, 18); var s: String = GLYPHS[base]
		for x in 5:
			var bits := s.substr(x * 2, 2).hex_to_int()
			for y in 7: if bits >> y & 1: setp(c, 2 + x, 4 + y, Color.WHITE)
		for q in mk: setp(c, 2 + q[0], 1 + q[1], Color.WHITE)
		im.blit_rect(c, Rect2i(0, 0, 9, 18), Vector2i(n * 9, 0))
		var o := img(9, 18)
		for y in 18:
			for x in 9:
				for dy in range(-1, 2):
					for dx in range(-1, 2):
						if x + dx >= 0 and x + dx < 9 and y + dy >= 0 and y + dy < 18 and c.get_pixel(x + dx, y + dy).a > 0.5: setp(o, x, y, Color.WHITE); setp(o, x, y + 1, Color.WHITE)
		im.blit_rect(o, Rect2i(0, 0, 9, 18), Vector2i(n * 9, 18))
	im.save_png(OUT + "sprites/font.png")

# ---------------------------------------------------------------- lumini, soare, lună, nori
const BAYER := [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]
static func bay(x: int, y: int) -> float: return (BAYER[(y & 3) * 4 + (x & 3)] + 0.5) / 16.0
static func lights() -> void:
	var h := img(128, 128)
	for y in 128:
		for x in 128:
			var d := 1.0 - Vector2(x - 63.5, y - 63.5).length() / 63.5
			if d <= 0: continue
			var v := d * d * 10.0
			h.set_pixel(x, y, Color(1, 1, 1, floorf(v + bay(x, y)) / 10.0))
	h.save_png(OUT + "sprites/halo.png")
	for m in 2:
		var im := img(72, 72)
		for y in 72:
			for x in 72:
				var d := Vector2(x - 35.5, y - 35.5)
				if d.length() > 30: continue
				var l := (-d.x - d.y) / 42.0 + bay(x, y) * 0.3
				var c := (Color("fff8c8") if l > 0.0 else Color("ffe98a")) if m == 0 else (Color("fffbe8") if l > -0.3 else Color("e8dcb8"))
				if m == 1:
					for q in [[-9, -8, 6], [10, 4, 8], [-6, 13, 4], [6, -15, 3.4], [-17, 4, 3]]:
						var e := (d - Vector2(q[0], q[1])).length()
						if e < q[2]: c = Color("d6c694") if e < q[2] - 1.4 or d.x < q[0] else Color("fff8dc")
				im.set_pixel(x, y, c)
		im.save_png(OUT + "bg/%s.png" % ["sun", "moon"][m])
	var cl := img(200 * 3, 72)
	for v in 3:
		for y in 60:
			for x in 200:
				var best := -9.0
				for k in 8:
					var cx := 34 + k * 19 + hs(k, v) % 9; var r := 12 + (3.5 - absf(k - 3.5)) * 5.0 + hs(k, v + 9) % 7
					var d := Vector2(x - cx, (y - 50 + r * 0.35) * 1.15).length() / r
					if d < 1: best = maxf(best, (50 - y) / 46.0 * 0.6 + (1.0 - d) * 0.5 - (x - cx) / r * 0.22)
				if y > 50: best = -9.0
				if best > -8: cl.set_pixel(v * 200 + x, y, Color.WHITE if best + bay(x, y) * 0.14 > 0.46 else (Color("e4efff") if best + bay(x, y) * 0.14 > 0.24 else Color("bcd2f4")))
	cl.save_png(OUT + "bg/clouds.png")

# ---------------------------------------------------------------- fundaluri (se repetă la 960 px)
const BW := 960
const BH := 360
static func ridge(x: int, n: Array, seed_: float) -> float:
	var s := 0.0
	for q in n: s += sin(TAU * q[0] * x / BW + seed_ * q[0] * 1.7) * q[1]
	return s
static func fillmist(c: Color, mist: Color, y: int, top: float, depth: float, x: int) -> Color:
	var t := clampf((y - top) / depth, 0.0, 1.0)
	return c.lerp(mist, floorf(t * 6.0 + bay(x, y)) / 6.0 * 0.75)
static func hills(base: int, n: Array, sd: float, c: Array, mist: Color, tr := 0) -> Image:
	var im := img(BW, BH)
	for x in BW:
		var top := base + roundi(ridge(x, n, sd))
		for y in range(maxi(0, top), BH):
			var q: Color = c[2] if y - top < 3 else (c[1] if y - top < 12 + ridge(x, [[23, 4]], 2) or hs(x >> 2, y >> 1) % 11 == 0 else c[0])
			im.set_pixel(x, y, fillmist(q, mist, y, top + 14, 110, x))
	if tr > 0:
		for i in tr:
			var x := int(BW * (i + rf(i, int(sd * 10)) * 0.8) / tr); var top := base + roundi(ridge(x, n, sd)); var r := 7 + hs(i, 3) % 9
			for y in range(-r * 2 - 4, 4):
				for xx in range(-r - 1, r + 2):
					var d := Vector2(xx, (y + r + 3) * 0.95)
					if d.length() < r + sin(atan2(d.y, d.x) * 6 + i) * 1.2:
						var l := (-d.x - d.y * 1.4) / r + (bay(xx + x, y + 64) - 0.5) * 0.8
						wrapp(im, x + xx, top + y, c[2] if l > 0.75 else (c[1] if l > -0.3 else c[3]))
					elif absi(xx) < 2 and y > -r: wrapp(im, x + xx, top + y, c[3])
	return im
static func mountains(base: int, c: Array, mist: Color, snow: bool) -> Image:
	var im := img(BW, BH)
	for m in 9:
		var cx := int(BW * (m + rf(m, 1) * 0.6) / 9.0); var h := 70 + hs(m, 2) % 80; var hw := int(h * (1.1 + rf(m, 3) * 0.5))
		for dx in range(-hw, hw):
			var j := ridge(cx + dx + 4000, [[47, 4], [101, 2.4]], 1.0)
			var top := base - h * (1.0 - absf(dx) / hw) + j
			for y in range(int(top), BH):
				var lit := dx < j * 2.4 + sin(y * 0.16 + m) * 5
				var q: Color = c[1] if lit else c[0]
				if snow and y < base - h * 0.62 + j * 2.2 + absf(dx) * 0.2: q = c[2] if lit else c[2].lerp(c[0], 0.42)
				wrapp(im, cx + dx, y, fillmist(q, mist, y, base - h * 0.5, h, posmod(cx + dx, BW)))
	return im
static func pines(base: int, n: Array, count: int, h0: int, hv: int, c: Array, mist: Color, sd: int) -> Image:
	var im := img(BW, BH)
	for x in BW:
		var t := base + roundi(ridge(x, n, sd))
		for y in range(t, BH): im.set_pixel(x, y, fillmist(c[0], mist, y, t, 90, x))
	for pass_ in 2:
		for i in count:
			if i % 2 != pass_: continue
			var x := int(BW * (i + rf(i, sd) * 0.7) / count); var h := h0 + hs(i, sd + 1) % hv; var b := base + roundi(ridge(x, n, sd)) + 4
			var tier := 9 + h / 12
			for y in h:
				var k := y % tier; var w := (y / tier) * (h * 0.052) + k * 0.62 + 1.0 + (hs(y + i * 50, 2) % 3) * 0.7
				for dx in range(int(-w), int(w) + 1):
					var q: Color = c[1] if dx < w * 0.2 else c[0]
					if k > tier - 3: q = c[0]
					elif dx < -w * 0.35 and k > 1: q = c[2]
					wrapp(im, x + dx, b - h + y, fillmist(q if pass_ else q.lerp(mist, 0.3), mist, b - h + y, b - h * 0.45, h * 1.1, posmod(x + dx, BW)))
	return im
static func castles(base: int, c: Array, mist: Color, lit: bool) -> Image:
	var im := hills(base + 26, [[2, 12], [5, 5]], 2.0, [c[0], c[1], c[2], c[0]], mist)
	var win: Color = Color("ffd866") if lit else c[0].darkened(0.25)
	for m in 3:
		var bx := 40 + m * 320
		for t in [[0, 200, 56, false], [12, 30, 118, true], [60, 22, 96, true], [88, 44, 156, true], [140, 24, 104, true], [170, 32, 130, true]]:
			var x0: int = bx + t[0] + hs(m, t[0]) % 7; var w: int = t[1]; var hh: int = t[2] + hs(m, t[0] + 1) % 14; var top := base + 30 - hh
			for y in range(top, base + 60):
				for x in w:
					var u := float(x) / w
					var q: Color = c[2] if u < 0.14 else (c[1] if u < 0.6 else c[0])
					if (y - top) % 10 == 0 and hs(x >> 3, y) % 3 == 0: q = c[0]
					wrapp(im, x0 + x, y, fillmist(q, mist, y, base - 20, 90, posmod(x0 + x, BW)))
			if t[3]:
				var rh: int = w + 10
				for y in rh:
					var hw := (y + 1) * (w / 2.0 + 4) / rh
					for x in range(int(-hw), int(hw) + 1): wrapp(im, x0 + w / 2 + x, top - rh + y, c[4] if x < -hw * 0.1 else c[3])
				for k in 2:
					for y in 8:
						for x in range(-2, 2): if not (y == 0 and (x == -2 or x == 1)): wrapp(im, x0 + w / 2 + x, top + 14 + k * 26 + y, win)
			else:
				for x in range(0, w, 12):
					for y in 8:
						for xx in 7: wrapp(im, x0 + x + xx, top - 8 + y, c[1] if xx > 1 else c[2])
	return im
static func sky(nm: String, cs: Array) -> void:
	var im := img(16, BH); var c := col(cs); var st := (c.size() - 1) * 6
	for y in BH:
		for x in 16:
			var t := minf(0.9999, y / 300.0) * st
			var i := mini(st, int(t + bay(x, y))); var f := float(i) / 6.0; var a := mini(c.size() - 2, int(f))
			im.set_pixel(x, y, c[a].lerp(c[a + 1], f - a))
	im.save_png(OUT + "bg/sky%s.png" % nm)
static func backgrounds() -> void:
	sky("0", ["4fa4f0", "82c8fa", "b8e6fc", "ecfaf0"]); sky("1", ["3cb0cc", "7cd6de", "b8f0e4", "f4fce4"])
	sky("2", ["7a4a9c", "d96a8c", "ff9e7c", "ffd8a0"]); sky("3", ["100c2c", "241a54", "3f2c7c", "6a4a9c"])
	var m := Color("d8f2ec")
	mountains(262, col(["7fb0dc", "a4cdec", "f4fbff"]), m, true).save_png(OUT + "bg/far0.png")
	hills(250, [[2, 14], [5, 7], [9, 3]], 1.0, col(["5cae78", "7cc884", "b0e69a", "3f8f6c"]), Color("c8f0cc"), 44).save_png(OUT + "bg/mid0.png")
	pines(306, [[3, 7], [7, 4]], 30, 52, 46, col(["1f6650", "2f8a5c", "5cb870"]), Color("a0dcac"), 3).save_png(OUT + "bg/near0.png")
	m = Color("dcf8ee")
	castles(228, col(["7fb4c8", "98cbd8", "bce4e8", "6f98c0", "8fb8d8"]), m, false).save_png(OUT + "bg/far1.png")
	hills(256, [[3, 12], [4, 8], [11, 3]], 3.0, col(["58b08c", "78ca92", "aee8a0", "3c8c7c"]), m, 34).save_png(OUT + "bg/mid1.png")
	pines(304, [[2, 8], [9, 3]], 22, 44, 50, col(["2a7a5c", "3f9c64", "78cc74"]), Color("b4ecc0"), 8).save_png(OUT + "bg/near1.png")
	m = Color("ffc49c")
	castles(222, col(["a8608c", "c47a98", "ec9ca0", "8a4480", "b05c8c"]), m, true).save_png(OUT + "bg/far2.png")
	pines(272, [[3, 10], [5, 6]], 46, 50, 40, col(["7a4080", "96548c", "c4749a"]), Color("f09c98"), 5).save_png(OUT + "bg/mid2.png")
	pines(304, [[2, 7], [7, 5]], 30, 70, 66, col(["43265c", "5a3470", "84508c"]), Color("b0688c"), 12).save_png(OUT + "bg/near2.png")
	m = Color("5c4492")
	mountains(258, col(["2a2060", "3a2c78", "7c6cc0"]), m, true).save_png(OUT + "bg/far3.png")
	castles(244, col(["2c205c", "3c2c74", "5a4698", "1f1648", "30225e"]), m, true).save_png(OUT + "bg/mid3.png")
	pines(312, [[2, 9], [5, 5]], 28, 50, 60, col(["150f34", "1e1644", "34285e"]), Color("3c2c70"), 21).save_png(OUT + "bg/near3.png")

static func icon() -> void:
	var g := Rig.new(128, 128, Vector2(58, 122)); g.k = 2.3; g.thick = 1.4
	var im := img(128, 128)
	for y in 128:
		for x in 128:
			var d := Vector2(maxf(0, absf(x - 63.5) - 40), maxf(0, absf(y - 63.5) - 40)).length()
			if d < 22: im.set_pixel(x, y, Color("5430b0").lerp(Color("2a1860"), y / 128.0) if d < 19 else Color("ffd93d"))
	Chars.mitu(g, {eye = "open"})
	im.blend_rect(g.image(), Rect2i(0, 0, 128, 128), Vector2i.ZERO)
	im.save_png(OUT + "icon.png")
