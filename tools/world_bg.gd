extends RefCounted
## Fundalurile din Europa (4-7) și Asia (8-11): cer, departe, mijloc, aproape. Se repetă la 960 px.
const Rig := preload("res://tools/rig.gd")
const Sc := preload("res://tools/scenery.gd")
const OUT := "res://assets/bg/"
const BW := 960
const BH := 360

static func build() -> void:
	paris(); venetia(); alpi(); fiord(); fuji(); bambus(); zid(); templu()

# ceața de jos: fiecare strat se topește în culoarea aerului
static var M := Color.WHITE
static var MT := 200.0
static var MD := 120.0
static func fog(c: Color, top: float, depth: float) -> void: M = c; MT = top; MD = depth
static func p(im: Image, x: int, y: int, c: Color) -> void: Sc.wrapp(im, x, y, Sc.fillmist(c, M, y, MT, MD, posmod(x, BW)))
static func box(im: Image, x: int, y: int, w: int, h: int, c: Color) -> void:
	for yy in range(y, y + h): for xx in range(x, x + w): p(im, xx, yy, c)
static func save(im: Image, n: String) -> void: im.save_png(OUT + n + ".png")
## un personaj sau o clădire desenată cu Rig, lipită în fundal (fără contur)
static func stamp(im: Image, g, x: int, y: int) -> void:
	for yy in g.h: for xx in g.w: if g.px[yy * g.w + xx].a > 0.5: p(im, x + xx - int(g.org.x), y + yy - int(g.org.y), g.px[yy * g.w + xx])
static func ground(im: Image, base: int, n: Array, sd: float, c: Array) -> void:
	for x in BW:
		var t := base + roundi(Sc.ridge(x, n, sd))
		for y in range(t, BH): p(im, x, y, c[2] if y - t < 3 else (c[1] if y - t < 10 or Sc.hs(x >> 2, y >> 1) % 9 == 0 else c[0]))

# ---------------------------------------------------------------- Paris
static func dome(im: Image, cx: int, y: int, rx: int, ry: int, c: Array) -> void:
	for yy in range(-ry, 1):
		var w := rx * sqrt(maxf(0, 1.0 - pow(float(yy) / ry, 2)))
		for x in range(int(-w), int(w) + 1): p(im, cx + x, y + yy, c[2] if x < -w * 0.35 else (c[1] if x < w * 0.4 else c[0]))
	box(im, cx - 1, y - ry - 8, 2, 9, c[1])

static func paris() -> void:
	Sc.sky("4", ["84bff6", "b4dafc", "e6e2fb", "ffe2e6"])
	var im := Sc.img(BW, BH); fog(Color("f2e4f4"), 200, 90)
	var c := Sc.col(["9a90c8", "b0a6d8", "ccc4ea"])
	for i in 34: # case în depărtare
		var x := i * 29 + Sc.hs(i, 1) % 10; var h := 26 + Sc.hs(i, 2) % 26; var w := 26 + Sc.hs(i, 3) % 14; var y := 262 - h
		box(im, x, y, w, BH - y, c[1] if i % 3 else c[0]); box(im, x, y, 4, BH - y, c[2])
		for k in 7: box(im, x + 3 - k / 2, y - 8 + k, w - 6 + k / 2 * 2, 1, c[0])
		box(im, x + w - 9, y - 14, 4, 8, c[0])
		for r in 5: for q in w / 8: box(im, x + 6 + q * 7, y + 6 + r * 11, 3, 5, c[0].darkened(0.08))
	for m in 2: # turnul, mic, în zare
		var ex := 200 + m * 560
		if m == 0:
			for y in 150:
				var f := y / 150.0; var hw := 1.5 + pow(f, 2.4) * 34; var inn := 0.0 if f < 0.55 else hw * 0.62 * sqrt((f - 0.55) / 0.45)
				for x in range(int(-hw), int(hw) + 1): if absf(x) >= inn or (f > 0.7 and f < 0.75): p(im, ex + x, 110 + y, c[2] if x < -hw * 0.2 else (c[0] if (x + y) % 4 == 0 else c[1]))
			box(im, ex - 8, 178, 17, 4, c[0]); box(im, ex - 21, 216, 43, 5, c[0]); box(im, ex, 98, 1, 12, c[0])
		else: # bazilica albă de pe deal
			var W := Sc.col(["b4a8d4", "dcd4f0", "faf6ff"])
			for x in range(-110, 111): box(im, ex + x, 232 + int(x * x / 230.0), 1, 80, c[0])
			box(im, ex - 34, 196, 68, 44, W[1]); box(im, ex - 34, 196, 10, 44, W[2]); dome(im, ex, 192, 17, 34, W); box(im, ex - 17, 190, 34, 8, W[0])
			for s in [-1, 1]: dome(im, ex + s * 26, 196, 8, 17, W)
			for k in 5: box(im, ex - 27 + k * 12, 214, 5, 14, W[0])
	save(im, "far4")
	im = Sc.img(BW, BH); fog(Color("e8dcf0"), 262, 110)
	var F := [Sc.col(["b8a490", "d8c8ac", "f0e6cc"]), Sc.col(["b09c98", "d0bfb4", "ecdfd0"]), Sc.col(["ac9a84", "ccb99c", "e6d8b8"])]; var Z := Sc.col(["4c5680", "647098", "8a98bc", "b0bcd8"])
	var x := 0
	for i in 9: # fațade cu mansarde de zinc
		var w := 106 if i < 8 else BW - x; var C: Array = F[i % 3]; var y: int = 250 + [0, 14, -10, 6, 18, -4, 10, -12, 4][i]
		for yy in 32: # acoperișul
			var ins := int((32 - yy) * 0.34); box(im, x + ins, y - 32 + yy, w - ins * 2, 1, Z[1] if yy > 3 else Z[3])
			for k in range(ins, w - ins, 9): p(im, x + k, y - 32 + yy, Z[0])
			box(im, x + ins, y - 32 + yy, 3, 1, Z[2])
		for k in 3: # lucarne
			var dx := x + 16 + k * 32; box(im, dx, y - 23, 15, 21, C[2]); box(im, dx + 3, y - 18, 9, 15, Color("56608c") if (i + k) % 4 else Color("ffe08a")); box(im, dx - 2, y - 26, 19, 4, Z[2]); box(im, dx + 7, y - 18, 1, 15, C[1])
		for k in 2:
			var hx := x + 10 + k * 68; box(im, hx, y - 48, 17, 20, Color("a8604c")); box(im, hx, y - 48, 4, 20, Color("cc8466")); box(im, hx - 1, y - 50, 19, 3, C[1])
			for q in 3: box(im, hx + 1 + q * 6, y - 56, 3, 7, Color("c87850"))
		box(im, x, y, w, BH - y, C[1]); box(im, x, y, w, 3, C[2]); box(im, x, y + 3, w, 2, C[0]); box(im, x, y, 3, BH - y, C[2]); box(im, x + w - 3, y, 3, BH - y, C[0])
		for r in 3:
			for k in 5:
				var wx := x + 9 + k * 19; var wy := y + 12 + r * 36
				box(im, wx - 2, wy - 2, 14, 25, C[2]); box(im, wx, wy, 10, 22, Color("6a749c") if Sc.hs(i * 9 + k, r) % 5 else Color("ffe08a")); box(im, wx + 4, wy, 2, 22, C[2]); box(im, wx, wy, 3, 5, Color("a8b4d8"))
				box(im, wx - 3, wy + 16, 16, 1, Color("3c3c5c")); for q in 5: box(im, wx - 3 + q * 4, wy + 16, 1, 7, Color("3c3c5c"))
			box(im, x, y + 36 + r * 36, w, 2, C[0])
		x += w
	save(im, "mid4")
	fog(Color("bce8b8"), 300, 80)
	im = Sc.hills(300, [[2, 8], [7, 4]], 2.0, Sc.col(["3c8c5c", "58ac64", "8cd47c", "2c6c50"]), M, 0)
	for i in 15: tree(im, i * 64 + Sc.hs(i, 5) % 22, 304 + Sc.hs(i, 8) % 10, 22 + Sc.hs(i, 6) % 9, Sc.col(["2a6a4c", "3f8f56", "62b860", "98dc78", "c8f49c"]), i, Color("5c4038"))
	save(im, "near4")

## copac rotund de fundal
static func tree(im: Image, x: int, y: int, r: int, c: Array, sd: int, trunk: Color) -> void:
	box(im, x - 2, y - r, 4, r + 14, trunk)
	var t := Sc.img(r * 4, r * 4); var o := r * 2.0
	Sc.leaves(t, [[o, o, r * 0.8], [o - r * 0.6, o + r * 0.25, r * 0.6], [o + r * 0.62, o + r * 0.2, r * 0.62], [o - r * 0.2, o - r * 0.6, r * 0.55], [o + r * 0.35, o - r * 0.45, r * 0.5]], c, sd, Vector2(o, o), Vector2(r, r) * 1.2)
	for yy in r * 4: for xx in r * 4: if t.get_pixel(xx, yy).a > 0.5: p(im, x + xx - int(o), y - int(r * 1.6) + yy - int(o), t.get_pixel(xx, yy))

# ---------------------------------------------------------------- Veneția
static func venetia() -> void:
	Sc.sky("5", ["f08c88", "ffb088", "ffd09c", "ffecc4"])
	var im := Sc.img(BW, BH); fog(Color("ffe0b8"), 190, 100); var c := Sc.col(["c8807c", "dc9c8c", "f4bca0"])
	for i in 40:
		var x := i * 24 + Sc.hs(i, 4) % 8; var h := 18 + Sc.hs(i, 5) % 24; var w := 22 + Sc.hs(i, 6) % 12
		box(im, x, 268 - h, w, BH, c[1] if i % 2 else c[0]); box(im, x - 1, 266 - h, w + 2, 3, c[0]); box(im, x, 268 - h, 3, BH, c[2]); for q in w / 8: box(im, x + 5 + q * 7, 276 - h, 3, 6, c[0].darkened(0.1))
	for m in 2:
		var bx := 170 + m * 480
		box(im, bx - 60, 212, 120, 90, c[1]); box(im, bx - 60, 212, 14, 90, c[2]); box(im, bx - 62, 208, 124, 5, c[0]); box(im, bx - 24, 186, 48, 28, c[1]); box(im, bx - 24, 186, 9, 28, c[2])
		dome(im, bx, 186, 26, 32, c); for s in [-1, 1]: dome(im, bx + s * 44, 208, 14, 18, c)
		for k in 5: box(im, bx - 46 + k * 20, 226, 11, 40, c[0]); dome(im, bx - 41 + k * 20, 227, 5, 6, [c[0], c[0], c[0]])
		var tx := bx + 130 # campanila
		box(im, tx - 11, 130, 22, 170, c[1]); box(im, tx - 11, 130, 5, 170, c[2]); box(im, tx + 6, 130, 5, 170, c[0]); box(im, tx - 13, 126, 26, 5, c[2]); box(im, tx - 13, 152, 26, 3, c[2])
		for k in 3: box(im, tx - 7 + k * 6, 136, 3, 13, c[0].darkened(0.15))
		for y in 34: box(im, tx - 11 * y / 34, 92 + y, 22 * y / 34 + 1, 1, c[0] if y % 5 else c[1])
	save(im, "far5")
	im = Sc.img(BW, BH); fog(Color("ffd8b0"), 276, 100)
	var P := [["a85048", "d8705c", "f49478"], ["c08c40", "ecbc68", "ffdc90"], ["98485c", "c86478", "ec909c"], ["b87c60", "e4ac88", "fcd0ac"], ["80649c", "a888bc", "ccb0dc"], ["5c8c8c", "80b4a8", "b0dcc8"]]
	var x := 0
	for i in 12:
		var w := 80; var C := Sc.col(P[(i * 5 + i / 6) % 6]); var y: int = 196 + [0, 22, 8, 34, 14, -6, 26, 4, 30, 12, -2, 20][i]
		box(im, x, y, w, BH - y, C[1]); box(im, x, y, 4, BH - y, C[2]); box(im, x + w - 4, y, 4, BH - y, C[0])
		for k in 60: var a := Sc.hs(k, i) % w; box(im, x + a, y + 8 + Sc.hs(k, i + 40) % 120, 3 + k % 4, 1, C[0] if k % 2 else C[2])
		for r in 9: box(im, x - 3, y - 9 + r, w + 6, 1, Color("b8543c") if r % 3 else Color("8c3830")) # olane
		for k in range(0, w + 6, 5): box(im, x - 3 + k, y - 9, 3, 7, Color("d87450"))
		box(im, x + 52, y - 28, 9, 20, C[0]); for r in 7: box(im, x + 52 - r / 2 - 1, y - 28 - r, 11 + r / 2 * 2, 1, C[2])
		for r in 3:
			for k in 3:
				var wx := x + 11 + k * 23; var wy := y + 16 + r * 38; var lit := Sc.hs(i * 5 + k, r + 3) % 4 == 0
				for yy in range(-7, 20): # ferestre ascuțite
					var hw := 6 if yy >= 0 else int(6 * sqrt(maxf(0, 1 + yy / 8.0)))
					box(im, wx + 6 - hw - 2, wy + yy, hw * 2 + 4, 1, Color("fff4dc")); if yy > -6: box(im, wx + 6 - hw, wy + yy, hw * 2, 1, Color("ffe08a") if lit else Color("5c4868"))
				box(im, wx + 5, wy - 6, 2, 25, Color("fff4dc")); box(im, wx - 3, wy + 20, 18, 3, Color("fff4dc"))
				if r == 1:
					for q in 5: box(im, wx - 2 + q * 4, wy + 16, 3, 4, Color("4c9c54")); box(im, wx - 1 + q * 4, wy + 14 + q % 2, 2, 3, Color("ff5c7a"))
				elif k != 1:
					for s in [-5, 14]: box(im, wx + s, wy, 4, 19, Color("3c8468")); for q in 6: box(im, wx + s, wy + q * 3, 4, 1, Color("2a6450"))
		x += w
	save(im, "mid5")
	im = Sc.img(BW, BH) # canalul: apă cu reflexii, stâlpi vărgați, o gondolă
	for y in range(282, BH):
		for xx in BW:
			var s := sin(xx * 0.10 + y * 1.7 + sin(xx * TAU * 6 / BW) * 3) * 0.5 + Sc.bay(xx, y) * 0.4
			im.set_pixel(xx, y, Color("ffe4b4") if s > 0.72 - (0.2 if y < 285 else 0.0) else (Color("6cb8b8") if s > 0.1 else (Color("4c9ca4") if s > -0.3 else Color("3c808c"))))
	fog(Color("ffd8b0"), 400, 100)
	for i in 16:
		var px := i * 60 + Sc.hs(i, 9) % 26; var top := 226 + Sc.hs(i, 7) % 26; var cc := Color("d83c4c") if i % 3 else Color("3868c0")
		for y in range(top, 306): for xx in 7: im.set_pixel(posmod(px + xx, BW), y, (cc if posmod(y + xx, 14) < 7 else Color("fff4e4")).darkened(0.28 if xx > 4 else (0.0 if xx > 0 else 0.12)))
		box(im, px - 1, top - 3, 9, 4, Color("ffd050")); box(im, px + 1, top - 6, 5, 3, Color("ffe890"))
	for m in 2:
		var g := Rig.new(180, 70, Vector2(90, 50)); var K := Rig.ramp(["1c1830", "2e2848", "4c4470"])
		g.chain([[-74, -26, 1.6], [-68, -8, 3], [-44, 1, 6], [40, 1, 6], [66, -6, 3], [74, -18, 1.4]], K, false); g.line(-46, -5, 44, -5, Color("ffd050"), 1.6)
		g.ell(6, -8, 18, 6, Rig.ramp(["8c1c34", "c8304c", "f05c70"]), false)
		if m == 0: # gondolierul
			g.limb(46, -6, 46, -18, 3, 3, K, false); g.limb(46, -18, 46, -30, 4.4, 4, Rig.ramp(["b4b0d0", "f4f0ff"]), false); for k in 3: g.line(42, -20 - k * 4, 49, -20 - k * 4, Color("d83c4c"), 1.4)
			g.ell(46, -37, 4, 4.4, Rig.ramp(["c88c64", "f0bc90"]), false); g.poly([[38, -39], [54, -39], [54, -41], [50, -45], [42, -45], [38, -41]], Rig.ramp(["d8a840", "ffe080"]), false); g.line(36, -28, 58, 14, Color("7a4a2a"), 1.8)
		stamp(im, g, 260 + m * 470, 290 + m * 6)
	save(im, "near5")

# ---------------------------------------------------------------- Alpii și fiordul
static func snow_ground(im: Image, base: int, n: Array, sd: float, c: Array) -> void:
	for x in BW:
		var t := base + roundi(Sc.ridge(x, n, sd))
		for y in range(t, BH): p(im, x, y, c[2] if y - t < 4 else (c[1] if y - t < 16 + Sc.ridge(x, [[13, 5]], 3) else c[0]))
static func alpi() -> void:
	Sc.sky("6", ["58a8f0", "94ccfa", "c8e8ff", "f4fbff"]); var m := Color("e0f0ff")
	save(peaks(270, Sc.col(["6c7cb4", "94a4d0", "ffffff", "bccce8"]), m, 1, 130), "far6")
	var im := peaks(300, Sc.col(["5c6ca0", "8090bc", "ffffff", "b0c4e4"]), m, 5, 74)
	fog(m, 280, 120); snow_ground(im, 262, [[2, 12], [5, 6]], 2.0, Sc.col(["b4d0ec", "dcecfc", "ffffff"]))
	for i in 5: # cabane mici cu fum
		var x := 90 + i * 190 + Sc.hs(i, 2) % 40; var y := 262 + roundi(Sc.ridge(x, [[2, 12], [5, 6]], 2.0)) + 4
		box(im, x - 15, y - 16, 30, 18, Color("9c6440")); box(im, x - 15, y - 16, 30, 1, Color("6e4026")); box(im, x - 10, y - 11, 6, 6, Color("ffe08a")); box(im, x + 4, y - 11, 6, 6, Color("ffe08a"))
		for k in range(-20, 21): box(im, x + k, y - 32 + int(absf(k) * 0.75), 1, 6, Color("ffffff") if k < 2 else Color("cce0f4")); 
		for k in range(-14, 15): box(im, x + k, y - 26 + int(absf(k) * 0.75), 1, maxi(1, 10 - int(absf(k) * 0.75)), Color("7c4c30"))
		
	pine_row(im, 268, 26, 26, 22, Sc.col(["4c7c98", "6c9cb0", "f4faff"]), 7)
	save(im, "mid6")
	im = Sc.img(BW, BH); fog(Color("cce4f8"), 296, 110); pine_row(im, 312, 20, 60, 46, Sc.col(["2c5c74", "407c8c", "ffffff"]), 3); snow_ground(im, 312, [[3, 6], [7, 3]], 4.0, Sc.col(["b4d0ec", "dcecfc", "ffffff"]))
	save(im, "near6")
## creste ascuțite cu zăpadă: c = umbră, lumină, zăpadă, zăpadă în umbră
static func peaks(base: int, c: Array, mist: Color, sd: int, hh: int) -> Image:
	var im := Sc.img(BW, BH); fog(mist, base - hh * 0.35, hh * 1.0)
	for i in 8:
		var cx := int(BW * (i + Sc.rf(i, sd) * 0.5) / 8.0); var h := hh + Sc.hs(i, sd + 1) % 56; var hw := int(h * (0.86 + Sc.rf(i, sd + 2) * 0.3))
		for dx in range(-hw, hw):
			var j := Sc.ridge(cx + dx + 4000, [[31, 5], [83, 3], [160, 1.5]], sd); var top := base - h * (1.0 - absf(dx) / hw) + j
			for y in range(int(top), BH):
				var dy := y - (base - h); var lit := dx < sin(y * 0.13 + i) * 5 + sin(y * 0.41 + i) * 2.5 + j * 1.4
				var line := h * 0.5 + sin(dx * 0.35 + i) * 9 + sin(dx * 0.13) * 12 + j * 2
				var gully := sin(dx * 0.16 + sin(dy * 0.05 + i) * 0.5 + dy * (0.035 if lit else -0.035) + i * 2) > 0.62
				var q: Color = (c[2] if lit else c[3]) if dy < line and not (gully and dy > h * 0.2) else (c[1] if lit else c[0])
				if dy >= line and gully and dy < line + 26: q = c[2] if lit else c[3]
				p(im, cx + dx, y, q)
	return im
static func pine_row(im: Image, base: int, count: int, h0: int, hv: int, c: Array, sd: int) -> void:
	for i in count:
		var x := int(BW * (i + Sc.rf(i, sd) * 0.7) / count); var h := h0 + Sc.hs(i, sd + 1) % hv; var b := base + 6; var tier := 8 + h / 11
		for y in h:
			var k := y % tier; var w := (y / tier) * (h * 0.05) + k * 0.66 + 1.0
			for dx in range(int(-w), int(w) + 1):
				var q: Color = c[1] if dx < w * 0.15 else c[0]
				if k < 3 + Sc.hs(dx + i * 9, y / tier) % 3 and y > 2 and absf(dx) < w * 0.9: q = c[2] if dx < w * 0.3 else c[2].lerp(c[0], 0.35)
				p(im, x + dx, b - h + y, q)
static func fiord() -> void:
	Sc.sky("7", ["0a1030", "14204c", "223468", "3c5488"]); var m := Color("34508c")
	save(peaks(262, Sc.col(["1c2850", "2c3c6c", "8ca0d0", "5468a0"]), m, 11, 104), "far7")
	var im := peaks(286, Sc.col(["141e40", "202c58", "7088bc", "44588c"]), m, 23, 60) # apa fiordului cu lumina lunii
	for y in range(258, BH):
		for x in BW:
			var s := sin(x * 0.11 + y * 1.9 + sin(x * TAU * 5 / BW) * 3) * 0.5 + Sc.bay(x, y) * 0.5
			im.set_pixel(x, y, Color("8cb4e0") if s > 0.86 else (Color("2c4880") if s > 0.35 else (Color("203868") if s > -0.2 else Color("182c58"))))
	fog(m, 500, 100)
	for i in 7: # căsuțe roșii pe piloni, cu geamuri aprinse
		var x := 40 + i * 136 + Sc.hs(i, 3) % 40; var y := 262; var R: Color = [Color("a83440"), Color("b88838"), Color("8c2c3c")][i % 3]
		for k in 4: box(im, x + 2 + k * 11, y, 2, 13, Color("241c30"))
		box(im, x - 2, y - 2, 42, 3, Color("4c3848")); box(im, x, y - 20, 38, 18, R); box(im, x, y - 20, 38, 2, R.darkened(0.4)); for k in range(4, 38, 6): box(im, x + k, y - 18, 1, 16, R.darkened(0.2))
		for q in [6, 24]: box(im, x + q - 1, y - 15, 9, 9, Color.WHITE); box(im, x + q, y - 14, 7, 7, Color("ffd860")); box(im, x + q + 1, y + 6, 6, 1, Color("ffd860")); box(im, x + q - 1, y + 10, 8, 1, Color("d8a850")); box(im, x + q + 2, y + 15, 5, 1, Color("a88850"))
		for k in range(-23, 24): box(im, x + 19 + k, y - 37 + int(absf(k) * 0.72), 1, 5, Color("e8f0ff") if k < 0 else Color("a8bce0"))
		for k in range(-17, 18): box(im, x + 19 + k, y - 32 + int(absf(k) * 0.72), 1, maxi(1, 13 - int(absf(k) * 0.72)), R.darkened(0.12))
	save(im, "mid7")
	im = Sc.img(BW, BH); fog(Color("24386c"), 300, 120); pine_row(im, 314, 24, 54, 60, Sc.col(["0c1630", "142244", "9cb4e0"]), 31); snow_ground(im, 314, [[3, 6], [8, 3]], 4.0, Sc.col(["4c649c", "8ca4d4", "ccdcf8"]))
	save(im, "near7")

# ---------------------------------------------------------------- Japonia
static func fuji() -> void:
	Sc.sky("8", ["88c0f4", "bcdcfc", "fcd8ec", "fff0f4"])
	var im := Sc.img(BW, BH); fog(Color("fce4f0"), 196, 90); var c := Sc.col(["6474b4", "8898cc", "ffffff", "c4d0f0"])
	for dx in range(-330, 331): # Fuji, cu poalele largi
		var u := absf(dx); var top := 92.0 + (0.0 if u < 26 else pow((u - 26) / 304.0, 0.72) * 178.0) + (sin(dx * 0.5) * 2 if u < 26 else sin(dx * 0.21) * 1.5)
		for y in range(int(top), BH):
			var lit := dx < -4 + sin(y * 0.2) * 5; var sn := 46 + sin(dx * 0.28) * 12 + sin(dx * 0.11 + 1) * 10 + sin(dx * 0.7) * 4
			p(im, 330 + dx, y, (c[2] if lit else c[3]) if y - 92 < sn else (c[1] if lit else c[0]))
	for b in 9: # fâșii de nori
		var x := b * 107 + Sc.hs(b, 2) % 50; var y := 196 + Sc.hs(b, 3) % 44; var w := 90 + Sc.hs(b, 4) % 80
		for q in w: for r in range(-int(5 * sin(PI * q / w) + sin(q * 0.3) * 2), 4): Sc.wrapp(im, x + q, y + r, Color("ffffff") if r < 1 else Color("f4dcf0"))
	for i in BW: for y in range(250 + int(Sc.ridge(i, [[3, 6], [7, 3]], 1.0)), BH): p(im, i, y, Color("a4b4dc"))
	save(im, "far8")
	fog(Color("e4f0d4"), 270, 100); im = Sc.hills(258, [[2, 14], [5, 7], [9, 3]], 5.0, Sc.col(["6cb07c", "8ccc84", "bce89c", "508c6c"]), M, 26)
	for i in 3: # pagode și terase
		var x := 130 + i * 320; var y := 262 + roundi(Sc.ridge(x, [[2, 14], [5, 7], [9, 3]], 5.0)); var w := 25.0
		for k in 4:
			box(im, int(x - w * 0.5), y - 15, int(w), 16, Color("d8604c")); box(im, int(x - w * 0.5), y - 15, 4, 16, Color("f08468")); box(im, x - 2, y - 11, 4, 9, Color("ffe08a"))
			for r in 7: box(im, int(x - w * 0.42 - r * 1.7 - (2 if r == 6 else 0)), y - 22 + r, int(w * 0.84 + r * 3.4 + (4 if r == 6 else 0)), 1, Color("4c5c84") if r < 5 else Color("34406c"))
			y -= 20; w -= 4
		box(im, x - 1, y - 16, 2, 16, Color("d8a840"))
	save(im, "mid8")
	im = Sc.img(BW, BH); fog(Color("ffdcec"), 296, 90)
	ground(im, 306, [[2, 7], [5, 4]], 1.0, Sc.col(["58a068", "7cc474", "b0e890"]))
	for i in 13: tree(im, i * 74 + Sc.hs(i, 5) % 26, 306 + Sc.hs(i, 8) % 8, 27 + Sc.hs(i, 6) % 10, Sc.col([["b04c80", "d8749c", "f49cc0", "ffc4dc", "fff0f6"], ["a84878", "d0689c", "ec90bc", "ffb8d8", "ffe4f0"]][i % 2]), i, Color("5c3c44"))
	save(im, "near8")

static func stalks(im: Image, count: int, sd: int, c: Array, w0: int, top: int) -> void:
	for i in count:
		var x := int(BW * (i + Sc.rf(i, sd) * 0.8) / count); var w := w0 + Sc.hs(i, sd + 1) % 3; var seg := 26 + Sc.hs(i, sd + 2) % 12; var lean := (Sc.rf(i, sd + 3) - 0.5) * 0.12; var t0 := top + Sc.hs(i, sd + 4) % 40
		for y in range(t0, BH):
			var xx := x + int((y - BH) * lean); var k := posmod(y + i * 7, seg)
			for q in w: p(im, xx + q, y, c[0] if k == 0 else (c[3] if k == 1 else (c[2] if q < w * 0.35 else (c[1] if q < w - 1 else c[0]))))
			if k == 0 and i % 2 == (y / seg) % 2: # smoc de frunze
				var s := 1 if (y / seg + i) % 4 < 2 else -1
				for f in 4:
					var a := -0.75 + f * 0.42; var ln := 13 + w0 * 2 - f
					for u in ln: var th := int(sin(PI * u / ln) * (w0 * 0.42)) + 1; for r in th: p(im, xx + w / 2 + int(s * u * cos(a)), y + int(u * sin(a) + u * u * 0.02) + r, c[3] if r == 0 else (c[2] if f % 2 else c[1]))
static func bambus() -> void:
	Sc.sky("9", ["a8e0cc", "c8f0d8", "e4fae0", "f8fff0"])
	var im := Sc.hills(214, [[2, 22], [3, 12], [7, 5]], 1.0, Sc.col(["98d0b0", "acdcbc", "c8ecd0", "84c0a4"]), Color("e8fae4"), 30); fog(Color("e8fae4"), 210, 130)
	stalks(im, 46, 3, Sc.col(["88c4a0", "9cd4ac", "b8e4c0", "ccf0d0"]), 3, -30); save(im, "far9")
	im = Sc.img(BW, BH); fog(Color("c4ecb8"), 190, 180); ground(im, 286, [[3, 8], [5, 5]], 2.0, Sc.col(["64ac6c", "80c47c", "ace494"])); stalks(im, 34, 7, Sc.col(["4c9460", "68b06c", "8ccc7c", "b4e498"]), 6, -40); save(im, "mid9")
	im = Sc.img(BW, BH); fog(Color("78bc78"), 250, 160); stalks(im, 12, 12, Sc.col(["1f5c3c", "307c48", "4c9c50", "80c864"]), 11, -60); ground(im, 306, [[2, 6], [7, 4]], 5.0, Sc.col(["2c7444", "40944c", "78c45c"]))
	for i in 5: # lampioane de piatră
		var g := Rig.new(40, 60, Vector2(20, 58)); var S := Rig.ramp(["4c6458", "6c8474", "98ac98", "c4d4bc"])
		g.poly([[-11, 0], [11, 0], [8, -6], [-8, -6]], S); g.poly([[-4, -6], [4, -6], [4, -24], [-4, -24]], S); g.poly([[-9, -24], [9, -24], [9, -36], [-9, -36]], S); g.poly([[-5, -26], [5, -26], [5, -34], [-5, -34]], [Color("ffe890")], false); g.poly([[-15, -36], [15, -36], [5, -46], [-5, -46]], S); g.ell(0, -48, 3, 3, S); stamp(im, g, 90 + i * 196, 308)
	save(im, "near9")

# ---------------------------------------------------------------- China
static func zid() -> void:
	Sc.sky("10", ["f8a878", "ffc490", "ffe0b0", "fff4d8"]); var m := Color("ffe8c4")
	var im := Sc.mountains(256, Sc.col(["a8a088", "c4b898", "e8dcb4"]), m, false); fog(m, 200, 100); save(im, "far10")
	var n := [[2, 26], [3, 16], [5, 7]]; im = Sc.hills(236, n, 2.0, Sc.col(["7c9858", "98b468", "c4d884", "5c7c4c"]), Color("f0e4b0"), 34); fog(Color("f0e4b0"), 262, 120)
	for x in BW: # zidul urcă și coboară pe creastă
		var y := 230 + roundi(Sc.ridge(x, n, 2.0)); var lit := Sc.ridge(x + 1, n, 2.0) < Sc.ridge(x, n, 2.0)
		for k in 17: p(im, x, y + k, Color("f0d8a8") if k == 0 else (Color("a07850") if k == 5 or k > 15 or (posmod(x + (k / 4 % 2) * 4, 8) == 0) else (Color("d8b484") if lit else Color("c49c70"))))
		if x % 8 < 5: for k in 4: p(im, x, y - 1 - k, Color("e8cc98") if x % 8 < 2 else Color("c8a074"))
	for i in 6:
		var x := 60 + i * 160 + Sc.hs(i, 4) % 30; var y := 230 + roundi(Sc.ridge(x, n, 2.0))
		box(im, x - 16, y - 26, 32, 48, Color("cca478")); box(im, x - 16, y - 26, 7, 48, Color("ecd0a0")); box(im, x + 9, y - 26, 7, 48, Color("a07850")); box(im, x - 18, y - 28, 36, 3, Color("f0d8a8")); for k in 5: box(im, x - 18 + k * 8, y - 33, 5, 5, Color("dcbc8c"))
		for k in 2: box(im, x - 8 + k * 11, y - 18, 5, 9, Color("6c4838"))
		if i % 2: box(im, x - 12, y - 44, 24, 14, Color("b04838")); for r in 8: box(im, x - 9 - r - (3 if r == 7 else 0), y - 51 + r, 18 + r * 2 + (6 if r == 7 else 0), 1, Color("5c6478") if r < 6 else Color("404860"))
	save(im, "mid10")
	im = Sc.img(BW, BH); fog(Color("f0d8a0"), 300, 100); ground(im, 304, [[2, 8], [7, 4]], 3.0, Sc.col(["6c8848", "8cac58", "bcd478"]))
	for i in 12: tree(im, i * 80 + Sc.hs(i, 5) % 30, 306 + Sc.hs(i, 8) % 8, 21 + Sc.hs(i, 6) % 10, Sc.col([["84402c", "b85c34", "e08840", "fcb858", "ffe08c"], ["4c6c38", "6c8c40", "94b04c", "bcd068", "e4ec94"], ["8c2c30", "c04438", "e86c48", "ff9c68", "ffcc98"]][i % 3]), i, Color("5c3c2c"))
	save(im, "near10")

static func hall(im: Image, cx: int, y: int, w: int, h: int, c: Array, roof: Array, win: Color, foot := 90) -> void:
	box(im, cx - w / 2, y - h, w, h + foot, c[1]); box(im, cx - w / 2, y - h, 5, h + foot, c[2])
	for k in range(8, w - 10, 16): box(im, cx - w / 2 + k, y - h + 7, 9, h - 10, win); box(im, cx - w / 2 + k + 4, y - h + 7, 1, h - 10, c[0]); box(im, cx - w / 2 + k, y - h + 7 + (h - 10) / 2, 9, 1, c[0])
	for r in 15:
		var e := int(pow(r / 14.0, 1.7) * 17); var hw := w / 2 - 9 + e
		for x in range(-hw, hw + 1): p(im, cx + x, y - h - 13 + r - (2 if absi(x) > hw - 6 and r > 10 else 0), roof[2] if r < 2 else (roof[0] if posmod(x, 5) == 0 or r > 12 else roof[1]))
	for s in [-1, 1]: box(im, cx + s * (w / 2 + 9) - 1, y - h - 5, 3, 4, roof[2])
static func templu() -> void:
	Sc.sky("11", ["1c0a28", "3c1238", "6c2040", "a84044"]); var m := Color("80304c")
	var im := Sc.img(BW, BH); fog(m, 200, 110)
	for x in BW: for y in range(246 + int(Sc.ridge(x, [[2, 12], [5, 6]], 1.0)), BH): p(im, x, y, Color("44183c"))
	for i in 5:
		var x := 90 + i * 192 + Sc.hs(i, 3) % 40; var y := 250; var w := 58 + Sc.hs(i, 4) % 14
		for k in 3 + i % 3: hall(im, x, y, w, 22, Sc.col(["2c1030", "48183c", "642448"]), Sc.col(["200c28", "34143a", "7c3450"]), Color("e88848"), 14); y -= 34; w -= 9
		box(im, x - 1, y - 14, 2, 14, Color("7c3450"))
	save(im, "far11")
	im = Sc.img(BW, BH); fog(Color("5c1c38"), 270, 120)
	for i in 4:
		var x := 120 + i * 240; var big := i % 2 == 0
		if big: hall(im, x, 262, 176, 36, Sc.col(["340c1c", "78202c", "a83434"]), Sc.col(["4c2810", "a06420", "ffd050"]), Color("ffc850")); hall(im, x, 214, 116, 26, Sc.col(["340c1c", "78202c", "a83434"]), Sc.col(["4c2810", "a06420", "ffd050"]), Color("ffd870"))
		else: hall(im, x, 272, 110, 32, Sc.col(["340c1c", "641828", "902c30"]), Sc.col(["182030", "2c3c54", "6480a0"]), Color("ffb840"))
	save(im, "mid11")
	im = Sc.img(BW, BH); fog(Color("44142c"), 306, 90) # zid întunecat, cu șiruri de lampioane
	for x in BW:
		for y in range(282, BH): p(im, x, y, Color("6c2034") if y < 285 else (Color("2c0c20") if posmod(x + (y / 9 % 2) * 11, 22) == 0 or y % 9 == 0 else Color("4c1628")))
		for y in range(270, 282): p(im, x, y, Color("c88430") if y == 270 else (Color("3c2010") if x % 6 == 0 or y > 279 else Color("845020")))
	for i in 8:
		box(im, i * 120 + 2, 196, 5, 90, Color("300c1c")); box(im, i * 120 + 2, 196, 2, 90, Color("5c1c2c"))
		for q in 120:
			var y := 200 + int(sin(PI * q / 120.0) * 20); Sc.wrapp(im, i * 120 + 4 + q, y, Color("200818"))
			if q % 30 == 15:
				var g := Rig.new(24, 32, Vector2(12, 2)); g.ell(0, 12, 8, 9, Rig.ramp(["a01c2c", "e83c38", "ff7850", "ffc078"]), false); g.line(-4, 5, -5, 19, Color("b82830")); g.line(4, 5, 5, 19, Color("b82830")); g.dot(-3, 1, 6, 3, Color("ffd050")); g.dot(-3, 20, 6, 3, Color("ffd050")); g.line(0, 23, 0, 28, Color("ffd050"))
				stamp(im, g, i * 120 + 4 + q, y)
	save(im, "near11")
