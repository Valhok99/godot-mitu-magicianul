extends RefCounted
## Pământul, copacii și decorul din Europa (nivelurile 5-8) și Asia (nivelurile 9-12).
const Rig := preload("res://tools/rig.gd")
const Sc := preload("res://tools/scenery.gd")
const Chars := preload("res://tools/chars.gd")
const OUT := "res://assets/sprites/"

static func build() -> void:
	var green := ["2a6b40", "3c9448", "5cbf4e", "8fe066", "c8f58a"]
	Sc.tiles("_paris", ["6a5a52", "8a7666", "a8937c", "c4b094", "e0d0b4"], green)
	Sc.tiles("_venetia", ["7c4438", "a05e48", "c07e60", "d89c7c", "f0bc9c"], ["8a7058", "b09878", "dcc8a4", "f0e2c4", "fffaf0"])
	Sc.tiles("_alpi", ["4c4460", "675e7e", "837a98", "a29ab4", "c4bed2"], ["8fb0d8", "bcd4ec", "eaf4ff", "ffffff", "ffffff"])
	Sc.tiles("_fiord", ["322c48", "453e5e", "5a5276", "746c92", "9088ac"], ["6c84b0", "94acd0", "ccdcf4", "eef6ff", "ffffff"])
	Sc.tiles("_bambus", ["563c2c", "70523a", "8c6a4a", "a8865e", "c4a47a"], ["2f7034", "46963c", "6fbf4a", "a0e070", "d0f8a0"])
	Sc.tiles("_zid", ["6e3c2c", "8f5236", "ad6a42", "c9854f", "e0a468"], ["7c6448", "a08a64", "c9b08a", "e6d2ae", "fff0d0"])
	Sc.tiles("_templu", ["541a1c", "702824", "8c3a2c", "a84e38", "c86c4c"], ["8a5a1c", "b07c28", "dca440", "ffd45c", "fff0a0"])
	trees(); bamboo(); snow_pines(); lamps(); eiffel(); chalet(); torii(); panda(); pagoda(); rune(); gondola(); shots()

static func save(g, n: String) -> void: g.image().save_png(OUT + n + ".png")

# ---------------------------------------------------------------- copaci
static func trees() -> void:
	# cireși înfloriți: aceeași așezare ca la copacii din pădure (coroana separat de trunchi)
	var can := Sc.img(128 * 3, 104); var tr := Sc.img(64 * 3, 72)
	for v in 3:
		var c := Sc.img(128, 104)
		var P := Sc.col([["a04474", "cf6c98", "f09cc0", "ffc4dc", "fff0f6"], ["b05484", "dc82ac", "f8b4d0", "ffd8e8", "ffffff"], ["963c6c", "c45c8c", "e88cb4", "ffb4d2", "ffe4f0"]][v])
		var cl := [[64, 72, 20], [34, 64, 21], [96, 62, 21], [18, 52, 14], [111, 48, 14], [44, 44, 22], [84, 40, 23], [62, 28, 20], [36, 28, 13], [92, 24, 12], [60, 54, 18]]
		for i in cl.size(): cl[i][0] += Sc.hs(i, v + 80) % 7 - 3; cl[i][1] += Sc.hs(i, v + 85) % 5 - 2
		Sc.leaves(c, cl, P, v * 7 + 3, Vector2(64, 50), Vector2(54, 44))
		for k in 14:
			var x := 16 + Sc.hs(k, v + 90) % 96; var y := 16 + Sc.hs(k, v + 95) % 64
			if c.get_pixel(x, y).a < 0.5: continue
			for q in [[1, 0], [0, 1], [2, 1], [1, 2]]: Sc.setp(c, x + q[0], y + q[1], Color.WHITE)
			Sc.setp(c, x + 1, y + 1, Color("ffd93d"))
		Sc.outline(c, Color("5c2448"))
		can.blit_rect(c, Rect2i(0, 0, 128, 104), Vector2i(v * 128, 0))
		var g := Rig.new(64, 72, Vector2(32, 71)); var T := Rig.ramp(["2e1c28", "4c3038", "6e4a4c", "946a64"])
		g.limb(-1, -26, -20, -52, 3.6, 2.0, T); g.limb(1, -30, 18, -56, 3.4, 2.0, T); g.limb(-14, -44, -24, -46, 1.8, 1.0, T)
		g.chain([[-9, 0, 2.6], [-3, -6, 4.6]], T); g.chain([[9, 0, 2.6], [3, -6, 4.6]], T)
		g.chain([[0, -2, 6.4], [-3, -14, 5.4], [1, -30, 5.2], [-1, -64, 3.6]], T)
		for k in 6: g.line(-4 + k % 3 * 2, -8 - k * 7, -1 + k % 3 * 2, -8 - k * 7, T[0])
		g.outline(); Sc.put(tr, g, v * 64, 0)
	can.save_png(OUT + "canopy_cires.png"); tr.save_png(OUT + "trunk_cires.png")

static func bamboo() -> void:
	var im := Sc.img(80 * 2, 144)
	for v in 2:
		var g := Rig.new(80, 144, Vector2(40, 143))
		for k in 5:
			var x: float = -20 + k * 10 + Sc.hs(k, v + 3) % 5 - 2; var hh: float = 92 + Sc.hs(k, v + 8) % 40; var bend: float = (Sc.hs(k, v + 5) % 9 - 4) * 0.8
			var R: Array = Rig.ramp(["2c6a34", "4a9440", "78c454", "b8f084"]) if k % 2 else Rig.ramp(["245a34", "3a7c3c", "5ea84a", "94d86c"])
			var y := 0.0; var j := 0
			while y < hh:
				var y1 := minf(hh, y + 15); var a := x + bend * pow(y / hh, 2) * 2; var b := x + bend * pow(y1 / hh, 2) * 2
				g.limb(a, -y, b, -y1 + 1, 2.9 - y / hh * 0.8, 2.6 - y / hh * 0.8, R); g.line(b - 3, -y1, b + 2, -y1, R[0], 1.6)
				if j > 1:
					var s := 1 if (j + k) % 2 else -1
					for q in 3: g.poly([[b, -y1], [b + s * (7 + q * 2), -y1 - 5 + q * 5], [b + s * (15 + q), -y1 + 1 + q * 5], [b + s * 6, -y1 + q * 4]], Rig.ramp([["2f7a34", "4cae44", "86dc5c"], ["276a34", "3f9640", "6cc850"]][q % 2]), true)
				y = y1; j += 1
		g.outline(Color("163a24")); Sc.put(im, g, v * 80, 0)
	im.save_png(OUT + "bambus.png")

static func snow_pines() -> void:
	var im := Sc.img(88 * 2, 128)
	for v in 2:
		var g := Rig.new(88, 128, Vector2(44, 127)); var N := Rig.ramp(["143c40", "1f5a50", "2f7a60", "4c9c74"]); var W := Rig.ramp(["a4c4e4", "dcecfc", "ffffff"])
		g.limb(0, 0, 0, -26, 5.4, 4.4, Rig.ramp(["43261c", "6b3f28", "94603a", "c08a54"]))
		for k in 5:
			var b := -14.0 - k * 19; var w: float = 37 - k * 6.6 + (v * 2 if k % 2 else 0); var t := b - 30
			var pts := [[0, t]]
			for q in 5: pts.append([w * (0.35 + q * 0.16), b - 9 + q * 2.0 + (3 if q % 2 else 0)])
			pts.append([w, b]); 
			for q in 7: pts.append([w * (0.72 - q * 0.24), b + (4 if q % 2 == 0 else -1)])
			pts.append([-w, b])
			for q in 5: pts.append([-w * (0.99 - q * 0.16), b - 1 - q * 2.0 + (3 if q % 2 else 0)])
			g.poly(pts, N)
			# zăpada stă pe vârful fiecărui etaj și pe crengi
			g.poly([[0, t], [w * 0.34, b - 14], [w * 0.2, b - 10], [w * 0.08, b - 15], [-w * 0.1, b - 8], [-w * 0.24, b - 13], [-w * 0.42, b - 9]], W, false)
			for s in [-1, 1]: g.limb(s * w * 0.55, b - 4, s * w * 0.88, b - 1, 1.9, 1.3, W, false)
		g.outline(Color("10283c")); Sc.put(im, g, v * 88, 0)
	im.save_png(OUT + "brad.png")

# ---------------------------------------------------------------- felinar parizian și lampion
static func lamps() -> void:
	var g := Rig.new(40, 88, Vector2(20, 87)); var I := Rig.ramp(["241c38", "3c3258", "5c5080", "8c80b0"])
	g.poly([[-8, 0], [8, 0], [5, -7], [-5, -7]], I); g.limb(0, -6, 0, -58, 2.4, 1.8, I); g.ell(0, -12, 4, 3, I); g.ell(0, -34, 3.2, 2, I); g.limb(-7, -54, 7, -54, 1.4, 1.4, I)
	g.poly([[-5, -58], [5, -58], [8, -74], [-8, -74]], [Color("ffd23d"), Color("ffe884")], true, 0.5); g.ell(0, -65, 3.4, 5, [Color("fffbe0")], false)
	g.line(-3, -58, -4.6, -74, I[0]); g.line(3, -58, 4.6, -74, I[0])
	g.poly([[-10, -74], [10, -74], [4, -81], [-4, -81]], I); g.ell(0, -83, 2, 2, Chars.GOLD); g.outline(); save(g, "felinar")
	g = Rig.new(56, 88, Vector2(18, 87)); var W := Rig.ramp(["43261c", "6b3f28", "94603a", "c08a54"])
	g.poly([[-6, 0], [6, 0], [5, -6], [-5, -6]], Rig.ramp(["4c4460", "746c92", "9c94b4"])); g.limb(0, -5, 0, -76, 2.6, 2.4, W); g.limb(-6, -72, 24, -72, 2.0, 1.8, W); g.limb(2, -60, 12, -71, 1.5, 1.5, W)
	g.line(20, -71, 20, -64, Color("2b1d2e"), 1.4); g.ell(20, -50, 11, 12.5, Rig.ramp(["a01c2c", "dc3438", "ff5c4c", "ffa078"]))
	for x in [-6, 0, 6]: g.line(20 + x * 0.7, -61, 20 + x, -50, Color("b82430")); g.line(20 + x, -50, 20 + x * 0.7, -39, Color("b82430"))
	g.poly([[14, -64], [26, -64], [26, -60], [14, -60]], Chars.GOLD); g.poly([[14, -40], [26, -40], [26, -36], [14, -36]], Chars.GOLD)
	for x in [17, 20, 23]: g.line(x, -36, x, -29, Color("ffd93d"))
	g.outline(); save(g, "lampion")

# ---------------------------------------------------------------- Turnul Eiffel
static func eiffel() -> void:
	var im := Sc.img(200, 292); var h := 256; var b := 291; var cx := 100
	var C := Sc.col(["4c3428", "7a563c", "a47a50", "cfa470", "f0d09c"])
	for r in h:
		var f := float(r) / h; var hw := roundi(2.5 + pow(f, 2.3) * h * 0.31); var y := b - h + r
		var inner := -1
		if f > 0.77: inner = roundi(hw * 0.64 * sqrt((f - 0.77) / 0.23))
		elif f > 0.47: inner = roundi(hw * 0.34 * sqrt(clampf((f - 0.5) / 0.1, 0, 1)) * (1.0 if f < 0.73 else 0.0))
		for x in range(-hw, hw + 1):
			if absi(x) < inner: continue
			var leg := absi(x) - maxi(inner, 0); var wd := hw - maxi(inner, 0)
			var edge := absi(x) >= hw - 1 or (inner > 0 and leg < 2)
			var c: Color
			if edge: c = C[3] if x < 0 else C[1]
			elif wd > 5 and f < 0.985: c = C[2] if (posmod(x + y, 9) < 2 or posmod(x - y, 9) < 2 or r % 18 < 2) else C[0]
			else: c = C[2] if x <= 0 else C[1]
			Sc.setp(im, cx + x, y, c)
	for q in [[0.46, 9], [0.765, 13], [0.16, 4]]: # etajele
		var y := b - h + int(h * q[0]); var hw: int = roundi(2.5 + pow(q[0], 2.3) * h * 0.31) + q[1]
		for yy in 9:
			for x in range(-hw, hw + 1):
				var c: Color = C[4] if yy == 0 else (C[3] if yy < 3 else (C[1] if yy > 6 else (C[2] if posmod(x, 4) else C[0])))
				if yy > 6 and absi(x) > hw - 2: continue
				Sc.setp(im, cx + x, y + yy, c)
	# arcada mare de jos, cu dantelă
	for a in range(0, 181):
		for t in 4:
			var rr := 47.0 - t; var q := Vector2(cos(deg_to_rad(a)) * rr, -sin(deg_to_rad(a)) * (rr + 4))
			Sc.setp(im, cx + roundi(q.x), b - 2 + roundi(q.y), C[3] if t == 0 else (C[1] if t == 3 else C[2]))
	for y in 26: Sc.setp(im, cx, b - h - y, C[3]); Sc.setp(im, cx + 1, b - h - y, C[1])
	for y in range(b - h - 6, b - h + 3):
		for x in range(-4, 6): Sc.setp(im, cx + x, y, C[3] if x < 1 else C[2])
	for x in range(-2, 4): for y in 3: Sc.setp(im, cx + x, b - h - 28 + y, Color("ffe98a"))
	Sc.outline(im, Color("2b1d2e")); im.save_png(OUT + "eiffel.png")

# ---------------------------------------------------------------- cabana alpină
static func chalet() -> void:
	var im := Sc.img(144, 124); var W := Sc.col(["4a2818", "6e4026", "94603a", "b87e4c", "d8a46c"]); var b := 123
	for y in range(b - 60, b + 1): # bârne
		for x in range(24, 120):
			var k := (b - y) % 9; var c: Color = W[3] if k == 8 else (W[0] if k == 0 else (W[1] if k == 1 else W[2]))
			if Sc.hs(x >> 2, y / 9) % 9 == 0 and k > 1: c = c.lerp(W[1], 0.4)
			if x > 104: c = c.lerp(W[0], 0.35)
			Sc.setp(im, x, y, c)
	for y in range(b - 100, b - 58): # fronton
		var hw := int((y - (b - 100)) * 1.25)
		for x in range(-hw, hw + 1): if absi(x) < 50: Sc.setp(im, 72 + x, y, W[1] if posmod(x, 8) == 0 else W[2].lerp(W[0], clampf((x + 10) / 90.0, 0, 0.4)))
	for i in range(-68, 69): # acoperiș gros de zăpadă
		var y := b - 106 + int(absf(i) * 0.76); var drip := 9 + Sc.hs(i >> 2, 3) % 4 + (4 if Sc.hs(i >> 2, 9) % 5 == 0 else 0)
		for k in drip + 5:
			var c: Color = Color("ffffff") if k < 4 else (Color("e4f0fc") if k < drip - 3 else (Color("b4d0ec") if k < drip else W[0]))
			if i > 4 and k < drip: c = c.lerp(Color("b4d0ec"), 0.25)
			Sc.setp(im, 72 + i, y + k, c)
	for wx in [34, 88]: # ferestre luminate, cu flori
		im.fill_rect(Rect2i(wx, b - 46, 22, 20), W[0]); im.fill_rect(Rect2i(wx + 2, b - 44, 18, 16), Color("ffd866")); im.fill_rect(Rect2i(wx + 2, b - 44, 9, 8), Color("fff2b0"))
		im.fill_rect(Rect2i(wx + 10, b - 44, 2, 16), W[1]); im.fill_rect(Rect2i(wx + 2, b - 37, 18, 2), W[1]); im.fill_rect(Rect2i(wx - 3, b - 26, 28, 5), W[1]); im.fill_rect(Rect2i(wx - 3, b - 26, 28, 1), W[3])
		for k in 6:
			im.fill_rect(Rect2i(wx - 2 + k * 4, b - 30, 4, 4), Color("3c9448")); im.fill_rect(Rect2i(wx - 1 + k * 4, b - 31 - k % 2, 3, 3), Color("ff4d6d") if k % 2 else Color("ffb0c4"))
	im.fill_rect(Rect2i(63, b - 36, 19, 37), W[0]); im.fill_rect(Rect2i(65, b - 34, 15, 35), W[1]); for k in 3: im.fill_rect(Rect2i(68 + k * 4, b - 33, 1, 34), W[0])
	im.fill_rect(Rect2i(76, b - 16, 2, 3), Color("ffd93d"))
	for y in 9: for x in range(-6, 7): if absi(x) + absi(y - 4) * 0.8 < 7: Sc.setp(im, 72 + x, b - 72 + y, Color("ffe98a") if absi(x) > 0 and y != 4 else W[0])
	im.fill_rect(Rect2i(98, b - 104, 11, 20), Color("746c92")); im.fill_rect(Rect2i(98, b - 104, 4, 20), Color("9c94b4")); im.fill_rect(Rect2i(96, b - 109, 15, 6), Color.WHITE)
	Sc.outline(im, Color("2b1d2e")); im.save_png(OUT + "cabana.png")

# ---------------------------------------------------------------- Japonia și China
static func torii() -> void:
	var g := Rig.new(128, 116, Vector2(64, 115)); var R := Rig.ramp(["8c1c2c", "c8303a", "f05048", "ff9478"]); var K := Rig.ramp(["1c1628", "322a48", "50466c"])
	for s in [-1, 1]: g.limb(s * 36, 0, s * 33, -88, 5.2, 4.8, R); g.poly([[s * 36 - 7, 0], [s * 36 + 7, 0], [s * 36 + 6, -10], [s * 36 - 6, -10]], K)
	g.poly([[-50, -74], [50, -74], [50, -66], [-50, -66]], R, true, 0.5); g.line(-50, -74, 49, -74, R[3])
	g.poly([[-54, -96], [54, -96], [52, -88], [-52, -88]], R, true, 0.5)
	g.poly([[-62, -106], [-30, -101], [30, -101], [62, -106], [58, -95], [-58, -95]], K, true, 0.5); g.line(-58, -103, -30, -100, K[2]); g.line(-30, -100, 30, -100, K[2]); g.line(30, -100, 58, -103, K[2])
	g.poly([[-7, -92], [7, -92], [7, -68], [-7, -68]], Chars.GOLD); g.poly([[-4, -89], [4, -89], [4, -71], [-4, -71]], K, false, 0.0)
	# frânghia sfântă cu hârtii albe
	for i in 13:
		var x := -30 + i * 5; g.ell(x, -62 + sin(i / 12.0 * PI) * 7, 3, 2.4, Rig.ramp(["a8844c", "dcbc7c", "fff0c0"]), false)
		if i % 4 == 2:
			var y := -58 + sin(i / 12.0 * PI) * 7; g.poly([[x - 3, y], [x + 2, y], [x + 4, y + 6], [x, y + 6], [x + 3, y + 13], [x - 3, y + 6]], [Color.WHITE], false)
	g.outline(); save(g, "torii")

static func panda() -> void:
	var im := Sc.img(72 * 4, 76) # 4 cadre: ronțăie
	for f in 4:
		var g := Rig.new(72, 76, Vector2(34, 75)); var K := Rig.ramp(["181424", "2c2640", "4c4468"]); var W := Rig.ramp(["a8a4c0", "dcdaec", "ffffff"]); var j: float = [0, 1, 1.6, 0.8][f]
		g.ell(0, -20, 22, 20, W); g.ell(-1, -31, 21, 9, K, false)
		for s in [-1, 1]: g.ell(s * 15, -6, 9, 7, K); g.ell(s * 16, -5, 4, 3.4, Rig.ramp(["8c7080", "c8a0ac"]), false)
		for s in [-1, 1]: g.ell(s * 15, -61, 6.4, 6.2, K)
		g.ell(0, -47 + j * 0.4, 21, 17, W)
		for s in [-1, 1]: g.ell(s * 8.4, -48 + j * 0.4, 5.4, 6.2, K, false, s * 0.5); g.ell(s * 7.6, -49 + j * 0.4, 2, 2.2, [Color.WHITE], false); g.dot(s * 7.6 - 0.6, -49 + j * 0.4, 2, 2, Color("181424"))
		for s in [-1, 1]: g.ell(s * 14, -40 + j * 0.4, 3, 1.8, [Color("ffa8bc")], false)
		g.ell(0, -42 + j * 0.4, 3, 2, K, false); g.ell(0, -37 + j * 0.6, 3.6, 1 + j, [Color("8c2c44")], false)
		var B := Rig.ramp(["2c6a34", "4a9440", "78c454", "b8f084"]); g.limb(20, -4, 9 - j, -37, 2.4, 2.2, B); g.poly([[20, -10], [31, -18], [34, -10], [24, -7]], B); g.poly([[17, -18], [28, -28], [30, -20]], B)
		g.limb(18, -28, 15, -21, 6, 5.4, K); g.limb(-18, -28, -10, -18, 6, 5.4, K)
		g.outline(); Sc.put(im, g, f * 72, 0)
	im.save_png(OUT + "panda.png")

static func pagoda() -> void:
	var g := Rig.new(128, 168, Vector2(64, 167)); var R := Rig.ramp(["7c1c2c", "b83038", "e04c44", "ff8c70"]); var T := Rig.ramp(["1c2444", "2c3c68", "44609c", "7c9cd4"]); var S := Rig.ramp(["4c4460", "746c92", "9c94b4", "c8c0dc"])
	g.poly([[-46, 0], [46, 0], [42, -11], [-42, -11]], S); g.line(-42, -11, 41, -11, S[3])
	var y := -11.0
	for k in 3:
		var w := 31.0 - k * 6.5; var h := 27.0 - k * 3
		g.poly([[-w, y], [w, y], [w, y - h], [-w, y - h]], R)
		for s in [-1, 1]: g.limb(s * w * 0.92, y, s * w * 0.92, y - h, 2.2, 2.2, Chars.GOLD, false)
		var dw := 8.0 - k; g.poly([[-dw, y], [dw, y], [dw, y - h + 7], [-dw, y - h + 7]], [Color("43261c")], false)
		g.poly([[-dw + 2, y - 2], [dw - 2, y - 2], [dw - 2, y - h + 9], [-dw + 2, y - h + 9]], [Color("ffc94d"), Color("ffe98a")], false, 0.5); g.line(0, y - 2, 0, y - h + 9, Color("8a4a1c"))
		for s in [-1, 1]:
			var c: float = s * (w * 0.6); g.poly([[c - 4, y - 8], [c + 4, y - 8], [c + 4, y - h + 9], [c - 4, y - h + 9]], [Color("ffc94d")], false); g.line(c, y - 8, c, y - h + 9, Color("8a4a1c"))
		y -= h
		var r := w + 17
		g.poly([[-r - 5, y - 6], [-r + 2, y + 2], [r - 2, y + 2], [r + 5, y - 6], [w * 0.72, y - 15], [-w * 0.72, y - 15]], T)
		for i in range(-int(r) + 6, int(r) - 4, 6): g.line(i, y + 0.5, i * 0.55, y - 13, T[0])
		g.line(-r + 2, y + 2, r - 3, y + 2, Color("ffd93d"), 1.6)
		for s in [-1, 1]: g.ell(s * (r + 1), y + 6, 2.2, 2.8, Chars.GOLD)
		y -= 14
	g.limb(0, y, 0, y - 18, 2, 1, Chars.GOLD); for k in 3: g.ell(0, y - 4 - k * 5, 4.4 - k, 1.8, Chars.GOLD)
	g.outline(); save(g, "pagoda")

static func rune() -> void:
	var g := Rig.new(48, 72, Vector2(24, 71)); var S := Rig.ramp(["46405e", "6a6484", "918aaa", "bcb6d0"])
	g.poly([[-15, 0], [15, 0], [14, -40], [8, -56], [-6, -58], [-14, -44]], S)
	for k in 9: g.line(-11 + Sc.hs(k, 2) % 20, -6 - k * 5, -8 + Sc.hs(k, 2) % 20, -6 - k * 5, S[1])
	for q in [[0, -10, 0, -44], [0, -44, 7, -38], [7, -38, 0, -32], [0, -28, 6, -20], [0, -20, -6, -26]]: g.line(q[0], q[1] + 1, q[2], q[3] + 1, Color("2c2440"), 2.4); g.line(q[0], q[1], q[2], q[3], Color("7cfcd0"), 1.6)
	g.poly([[-14, -44], [-6, -58], [8, -56], [13, -44], [8, -48], [3, -45], [-3, -49], [-9, -44]], Rig.ramp(["a4c4e4", "e4f0fc", "ffffff"]), false)
	for s in [-1, 1]: g.ell(s * 13, -1, 7, 4, Rig.ramp(["a4c4e4", "e4f0fc", "ffffff"]))
	g.outline(); save(g, "runa")

## gondola: 3 bucăți (prova, mijloc, pupa), fiecare 48x56, dala începe la x = 8
static func gondola() -> void:
	var im := Sc.img(48 * 3, 56); var K := Rig.ramp(["14101e", "2a2238", "463a5c", "6c5e88"]); var G := Chars.GOLD
	for v in 3:
		var g := Rig.new(48, 56, Vector2(24, 36))
		if v == 0:
			g.chain([[17, 5, 6.4], [2, 4, 5.8], [-10, -2, 3.8], [-15, -12, 2.4], [-16, -20, 1.6]], K)
			for k in 5: g.line(-22, -21 + k * 3.4, -16, -21 + k * 3.4, Color("dcdcf0"), 1.4)
			g.line(-16, -23, -22, -22, Color("dcdcf0"), 2)
		elif v == 2:
			g.chain([[-17, 5, 6.4], [-2, 4, 5.8], [10, -1, 3.6], [15, -10, 2.2], [15, -17, 1.4]], K); g.ell(15, -18, 2.4, 2.4, G)
		else: g.poly([[-17, -2], [17, -2], [17, 11], [-17, 11]], K, false)
		g.poly([[-17 if v != 0 else -4, -2], [17 if v != 2 else 4, -2], [17 if v != 2 else 2, 1], [-17 if v != 0 else -2, 1]], G, false, 0.5)
		if v == 1: g.ell(0, -4, 13, 5, Rig.ramp(["8c1c34", "c8304c", "f05c70", "ff9ca8"]), false); g.poly([[-17, -1], [17, -1], [17, 2], [-17, 2]], G, false, 0.5)
		var p := g.image(); Sc.outline(p, Rig.INK)
		if v != 0: p.fill_rect(Rect2i(0, 0, 8, 56), Color(0, 0, 0, 0))   # bucățile se lipesc fără contur între ele
		if v != 2: p.fill_rect(Rect2i(40, 0, 8, 56), Color(0, 0, 0, 0))
		im.blit_rect(p, Rect2i(0, 0, 48, 56), Vector2i(v * 48, 0))
	im.save_png(OUT + "gondola.png")

# ---------------------------------------------------------------- bolovan (4 rotiri), val de pietre (4), petardă (4); celule 32x40
static func shots() -> void:
	var im := Sc.img(32 * 4, 40 * 3); var S := Rig.ramp(["46405e", "6a6484", "918aaa", "d0cae0"])
	for f in 4:
		var a := f * TAU / 4; var g := Rig.new(32, 40, Vector2(16, 20)); var o := []
		for k in 9: var an := a + k * TAU / 9; var rr := 9.0 + Sc.hs(k, 4) % 4; o.append([cos(an) * rr, sin(an) * rr])
		g.poly(o, S, false); g.ell(cos(a + 1) * 4, sin(a + 1) * 4, 2.6, 2.0, [S[0]], false); g.ell(cos(a + 3) * 5, sin(a + 3) * 5, 1.8, 1.6, [S[0]], false); g.line(-5, -6, 0, -8, S[3], 1.6); g.outline(); Sc.put(im, g, f * 32, 0)
		g = Rig.new(32, 40, Vector2(16, 39))
		for k in 5: # merge spre dreapta
			var x := -11.0 + k * 5.4; var hh := 5.0 + k * 3.2 + sin(a + k * 1.3) * 2.4
			g.poly([[x - 4.6, 0], [x + 4.6, 0], [x + 2 + k * 0.7, -hh], [x - 1, -hh + 2]], S)
		g.outline(); Sc.put(im, g, f * 32, 40)
		g = Rig.new(32, 40, Vector2(16, 26)); g.lean = [0.0, 0.25, 0.0, -0.25][f]
		g.poly([[-5, -8], [5, -8], [5, 8], [-5, 8]], Rig.ramp(["a01c2c", "dc3438", "ff5c4c", "ffa078"])); for y in [-6, 5]: g.poly([[-5, y], [5, y], [5, y + 3], [-5, y + 3]], Chars.GOLD, false)
		g.line(0, -9, 3, -14, Color("5e3a22"), 1.4); g.outline(); g.star(3, -16, 5.5 if f % 2 else 4.0); Sc.put(im, g, f * 32, 80)
	im.save_png(OUT + "proiectile.png")
