extends RefCounted
## Desenele din povești: satul, Steaua Curcubeu, obiectele, camera cu cartea și portretele mari cu expresii.
const Rig := preload("res://tools/rig.gd")
const Sc := preload("res://tools/scenery.gd")
const Chars := preload("res://tools/chars.gd")
const OUT := "res://assets/story/"
const INK := Color("2b1d2e")

static func build() -> void: stars(); village(); hill(); things(); book(); room(); rooftop(); portrait_cat(); portrait_pigeon(); portrait_frog(); eyes()
static func save(im: Image, n: String) -> void: im.save_png(OUT + n + ".png")
static func R(a: Array) -> Array: return Rig.ramp(a)

# ---------------------------------------------------------------- Steaua Curcubeu și cioburile
## raza stelei la unghiul a, cu vârfuri rotunjite
static func star_r(a: float) -> float:
	var s := absf(fposmod(a + PI / 5, TAU / 5) - PI / 5) / (PI / 5)
	return 1.0 / (1.0 + 0.92 * pow(s, 0.86)) - 0.06 * exp(-s * s * 90)
static func star_img(r: float, cell: int, face: String) -> Image:
	var im := Sc.img(cell, cell); var c := Vector2(cell / 2.0, cell / 2.0 + r * 0.05); var G := Sc.col(["c47a12", "e8a317", "ffc62e", "ffdc58", "fff0a0", "fffbe0"])
	for y in cell:
		for x in cell:
			var d := Vector2(x + 0.5, y + 0.5) - c; var a := atan2(d.x, -d.y); var u := d.length() / r / star_r(a)
			if u > 1.0: continue
			var arm := roundf(a / (TAU / 5)); var side := signf(wrapf(a - arm * TAU / 5, -PI, PI)); var ax := arm * TAU / 5 + side * 0.5
			var l := 0.5 + 0.5 * Vector2(sin(ax), -cos(ax)).dot(Vector2(-0.55, -0.83)); l = lerpf(l, 1.0, clampf(1.0 - d.length() / r * 1.5, 0, 1) * 0.8)
			var q := l * 3.6 + 0.6 + (Sc.bay(x, y) - 0.5) * 0.7
			if u > 0.93 and r > 12: q = 4.6 if d.dot(Vector2(-0.5, -0.8)) > 0 else 0.0
			im.set_pixel(x, y, G[clampi(int(q), 0, 5)])
	Sc.outline(im, INK)
	if r > 24: Sc.outline(im, INK)
	if face == "": return im
	var g := Rig.new(cell, cell, c); g.k = r / 15.0
	for s in [-1, 1]:
		var ex: float = s * 3.7
		if face.ends_with("_"): g.line(ex - 1.5, 0, ex + 1.5, 0, INK, 0.7)
		else: g.ell(ex, -0.4, 1.35, 2.2, [INK], false); g.ell(ex - 0.45, -1.3, 0.55, 0.7, [Color.WHITE], false); g.ell(ex + 0.4, 0.5, 0.3, 0.35, [Color("c9a8ff")], false)
		g.ell(s * 6.4, 2.4, 1.3, 0.8, [Color("ff8a9c")], false)
		if face.begins_with("trist"): g.line(ex - s * 1.6, -4.2, ex + s * 1.4, -3.2, INK, 0.6)
	if face.begins_with("trist"): for i in 9: var t := i / 8.0 * 2 - 1; g.dot(t * 1.9 - 0.3, 3.4 + t * t * 1.3, 0.6, 0.6, INK)
	else:
		g.ell(0, 3.4, 2.1, 1.9, [Color("7a1f3a")], false); g.ell(0, 4.6, 1.2, 0.8, [Color("ff6b8a")], false); 
		for yy in range(int(c.y + 1.0 * g.k), int(c.y + 3.0 * g.k)): for xx in range(int(c.x - 2.4 * g.k), int(c.x + 2.4 * g.k)): if g.at(xx, yy) in [Color("7a1f3a"), Color("ff6b8a")]: g.put(xx, yy, Color(0, 0, 0, 0))
		g.line(-2.2, 2.9, 2.2, 2.9, INK, 0.5)
	im.blend_rect(g.image(), Rect2i(0, 0, cell, cell), Vector2i.ZERO); return im
static func stars() -> void:
	for q in [["stea", 30.0, 72], ["stea_mare", 84.0, 192]]:
		var im := Sc.img(q[2] * 4, q[2])
		for i in 4: im.blit_rect(star_img(q[1], q[2], ["vesel", "vesel_", "trist", "trist_"][i]), Rect2i(0, 0, q[2], q[2]), Vector2i(i * q[2], 0))
		save(im, q[0])
	save(star_img(15.0, 40, ""), "stea_mica")
	var sh := Sc.img(160, 40) # patru cioburi, fiecare cu culoarea lui
	for i in 4:
		var g := Rig.new(40, 40, Vector2(20, 20)); var C: Array = [["c47a12", "ffc62e", "fff0a0"], ["b83468", "ff7aa2", "ffd0e0"], ["1f8f7a", "5ed0b4", "d0fff0"], ["3f5fb8", "8fb8ff", "e4eeff"]][i]
		var P: Array = [[[-2, -13], [9, 6], [2, 11], [-9, 8]], [[4, -13], [10, 2], [1, 12], [-8, 3]], [[-7, -10], [6, -8], [9, 7], [-3, 12]], [[1, -14], [8, -2], [5, 11], [-7, 5]]][i]
		g.poly(P, [Color(C[1])], false); var ce: Array = [0.5, 1]
		g.poly([P[0], ce, P[3]], [Color(C[2])], false); g.poly([P[1], P[2], ce], [Color(C[0])], false); g.line(P[0][0], P[0][1], ce[0], ce[1], Color.WHITE); g.outline(); g.outline()
		Sc.put(sh, g, i * 40, 0)
	save(sh, "cioburi")

# ---------------------------------------------------------------- satul
static func village() -> void:
	var im := Sc.img(88 * 4, 96 * 2)
	var LOOK := [[["c8b098", "e6d4b8", "fff4e0"], ["7a1c28", "a82a30", "d94a40", "ff8468"]], [["c0a0b4", "e4c4d4", "ffe6f0"], ["35207a", "4b2a9a", "7048c8", "a084ec"]],
		[["98acc4", "c0d4e8", "e8f4ff"], ["1c5a48", "2f7a5a", "4ca878", "88d8a0"]], [["c4a878", "e6cc98", "fff0c4"], ["8a4418", "b4602a", "d98444", "f8b470"]]]
	for lit in 2:
		for v in 4:
			var h := Sc.img(88, 96); var W := Sc.col(LOOK[v][0]); var F := Sc.col(LOOK[v][1]); var b := 95; var T := Sc.col(["4a2c1a", "6b3f28", "94603a", "b87e4c"])
			for y in range(b - 40, b + 1): # perete cu bârne
				for x in range(16, 72):
					var c: Color = W[2] if Sc.rf(x >> 1, y >> 1) > 0.2 else W[1]
					if x > 62: c = W[1] if Sc.rf(x, y) > 0.3 else W[0]
					if y < b - 34: c = W[0]
					if x in [16, 17, 18, 69, 70, 71] or y in [b - 40, b - 39, b - 2, b - 1, b]: c = T[2] if x < 60 else T[1]
					if y > b - 6: c = Sc.col(["6a6482", "8f8aa6", "b4aec8"])[2 if (x / 7 + y / 3) % 3 == 0 else (0 if x % 7 == 0 else 1)]
					h.set_pixel(x, y, c)
			for y in range(b - 88, b - 62): for x in range(58, 68): h.set_pixel(x, y, Sc.col(["6a3a3a", "8a5a5a", "b07a70"])[0 if (y % 5 == 0 or x > 65) else (2 if x < 60 else 1)]) # hornul
			for x in range(56, 70): for y in 3: h.set_pixel(x, b - 90 + y, Color("4c4460"))
			for r in 40: # acoperiș cu țigle rotunde
				var hw := 2 + roundi(r * 0.93)
				for x in range(-hw, hw + 1):
					var row := r / 5; var k := posmod(x + row * 4, 8); var q := 2
					if r % 5 == 4 or (r % 5 == 3 and k in [0, 7]): q = 0
					elif k == 0: q = 1
					elif r % 5 == 0 and k in [2, 3]: q = 3
					if x > hw * 0.45: q = maxi(0, q - 1)
					Sc.setp(h, 44 + x, b - 76 + r, F[q])
			for x in range(5, 84): Sc.setp(h, x, b - 36, F[0]); Sc.setp(h, x, b - 35, INK)
			var g := Rig.new(88, 96, Vector2(0, 95))
			g.poly([[22, 0], [22, -21], [25, -25], [35, -25], [38, -21], [38, 0]], [T[0]], false); g.poly([[24, 0], [24, -20], [26, -23], [34, -23], [36, -20], [36, 0]], [T[2]], false); g.line(30, -1, 30, -22, T[1]); g.dot(33, -11, 2, 2, Color("ffd93d")); g.dot(24, 1, 12, 1, T[0])
			var glass: Array = [Color("5a7aa8"), Color("8fb8e0"), Color("d8f0ff")] if lit == 0 else [Color("ffb52e"), Color("ffdc58"), Color("fff6c0")]
			g.dot(47, -29, 18, 18, T[0]); g.dot(49, -27, 14, 14, glass[1]); g.poly([[49, -27], [57, -27], [49, -17]], [glass[2]], false); g.dot(49, -16, 14, 3, glass[0]); g.dot(55, -27, 2, 14, T[1]); g.dot(49, -21, 14, 2, T[1])
			g.dot(45, -11, 22, 4, T[2]); g.dot(45, -8, 22, 1, T[0])
			for i in 5: g.ell(47.5 + i * 4.4, -13, 2.2, 2.0, [Color(["ff7aa2", "ffd93d", "ffffff", "b388ff", "ff8c3a"][(i + v) % 5])], false); g.dot(46 + i * 4, -11, 2, 2, Color("3c9448"))
			g.ell(44, -56, 5, 5, [T[0]], false); g.ell(44, -56, 3.4, 3.4, [glass[1]], false); g.dot(43, -60, 1, 8, T[1]); g.dot(40, -56, 8, 1, T[1])
			h.blend_rect(g.image(), Rect2i(0, 0, 88, 96), Vector2i.ZERO); Sc.outline(h, INK); im.blit_rect(h, Rect2i(0, 0, 88, 96), Vector2i(v * 88, lit * 96))
	save(im, "case")

static func hill() -> void:
	var w := 320; var h := 112; var im := Sc.img(w, h); var G := Sc.col(["2a6b40", "35803f", "46a046", "62be4e", "8fe066", "c8f58a"])
	for x in w:
		var u := (x - 160) / 158.0; if absf(u) >= 1: continue
		var top := h - int(78 * pow(cos(u * PI / 2), 1.25)) - 2
		for y in range(top, h):
			var d := y - top; var q := 4.6 - d * 0.075 - u * 1.3 + (Sc.bay(x, y) - 0.5) * 1.2
			if d < 3: q = 4.5 if (x * 7 + d) % 5 else 5.0
			im.set_pixel(x, y, G[clampi(int(q), 0, 5)])
	for i in 60: # fire de iarbă și flori mici
		var x := 30 + Sc.hs(i, 3) % 260; var y := 50 + Sc.hs(i, 5) % 56
		if im.get_pixel(x, y).a < 0.5 or im.get_pixel(x, y - 4).a < 0.5: continue
		if i % 4: for q in [[0, 0], [1, -1], [2, 0], [1, 0]]: Sc.setp(im, x + q[0], y + q[1], G[5] if q[1] else G[1])
		else: var c := Color(["ff7aa2", "ffd93d", "ffffff"][i % 3]); for q in [[0, 0], [2, 0], [1, 1], [1, -1]]: Sc.setp(im, x + q[0], y + q[1], c)
	var S := R(["4c4664", "746e90", "a09abc", "d4cee6"]) # soclul de piatră al stelei
	var g := Rig.new(w, h, Vector2(160, 36)); g.poly([[-13, 4], [13, 4], [10, -2], [-10, -2]], S); g.poly([[-7, -1], [7, -1], [6, -20], [-6, -20]], S); g.poly([[-14, -19], [14, -19], [16, -25], [-16, -25]], S)
	g.line(-3, -4, -1, -10, S[0]); g.line(2, -14, 4, -17, S[0]); g.star(0, -9, 3.5); g.outline(); im.blend_rect(g.image(), Rect2i(0, 0, w, h), Vector2i.ZERO)
	save(im, "deal")

# ---------------------------------------------------------------- obiecte: [baghetă, jumătate, ghiozdan, hartă, bagheta magică, indicator]
static func bread(g, x0: float, x1: float, half := false) -> void:
	var C := R(["8a4e1c", "c07c30", "e8b058", "ffe09c"]); g.limb(x0, 0, x1, 0, 5.4 if not half else 5.6, 4.4, C)
	if half: g.ell(x0 - 2, 0, 3, 5, R(["e8d0a0", "fff0cc"]), false)
	var x := x0 + 3
	while x < x1: g.line(x, 2.5, x + 4, -3, C[0], 1.2); g.line(x + 1.4, 2.5, x + 5.4, -3, C[3]); x += 8
static func things() -> void:
	var im := Sc.img(80 * 6, 80)
	var g := Rig.new(80, 80, Vector2(40, 40)); bread(g, -20, 20); g.outline(); Sc.put(im, g, 0, 0)
	g = Rig.new(80, 80, Vector2(40, 40)); bread(g, -7, 9, true); g.outline(); Sc.put(im, g, 80, 0)
	g = Rig.new(80, 80, Vector2(40, 78)); var O := R(["7a3a18", "a85426", "d87c3c", "f8ac68"]); var B := R(["4a2414", "6e3a20", "94562e"])
	g.chain([[-12, -50, 2.2], [-8, -62, 2.2], [8, -62, 2.2], [12, -50, 2.2]], B); g.limb(-24, -8, -24, -24, 6, 6, O); g.limb(24, -8, 24, -24, 6, 6, O)
	g.poly([[-22, -1], [22, -1], [25, -8], [23, -42], [15, -53], [-15, -53], [-23, -42], [-25, -8]], O); g.poly([[-24, -30], [24, -30], [23, -44], [15, -54], [-15, -54], [-23, -44]], R(["94481e", "c0682e", "ec9450"])); g.poly([[-14, -4], [14, -4], [15, -22], [-15, -22]], O)
	for x in [-12, 10]: g.dot(x, -38, 4, 16, B[1]); g.dot(x - 1, -28, 6, 5, Chars.GOLD[2])
	g.star(0, -12, 6); g.outline(); Sc.put(im, g, 160, 0)
	g = Rig.new(80, 80, Vector2(40, 40)); var P := R(["c9a06a", "ecd4a4", "fff4e0"]); g.poly([[-15, -10], [15, -8], [15, 9], [-15, 8]], P, true, 0.5); g.limb(-16, -10, -16, 9, 3, 3, P); g.limb(16, -9, 16, 10, 3, 3, P)
	for i in 6: g.dot(-10 + i * 3, 3 - (i % 3) * 3, 2, 1, Color("c0502e")); 
	g.line(7, -4, 11, 0, Color("d94141"), 1.4); g.line(11, -4, 7, 0, Color("d94141"), 1.4); g.outline(); Sc.put(im, g, 240, 0)
	g = Rig.new(80, 80, Vector2(40, 40)); g.limb(-12, 12, 6, -6, 1.8, 1.6, Chars.WOOD); g.star(10, -10, 8); g.outline(); Sc.put(im, g, 320, 0)
	g = Rig.new(80, 80, Vector2(30, 78)); g.limb(0, 0, 0, -60, 3, 2.6, Chars.WOOD + [Color("c89058")]); g.poly([[-18, -54], [22, -55], [34, -46], [22, -37], [-18, -38]], R(["7a4a2a", "a8703e", "cc9458", "ecc084"]), true, 0.5); g.line(-14, -44, 18, -45, Color("8a5630")); g.star(-8, -46, 5); g.line(2, -46, 20, -46, INK, 2); g.line(20, -46, 14, -51, INK, 2); g.line(20, -46, 14, -41, INK, 2); g.outline(); Sc.put(im, g, 400, 0)
	save(im, "obiecte")

# ---------------------------------------------------------------- cartea de vrăji cu harta
static func book() -> void:
	var w := 304; var h := 152; var im := Sc.img(w, h)
	for y in range(4, 148): for x in range(4, 300): im.set_pixel(x, y, Color("a02a3c") if y < 8 or x < 8 else (Color("5e1424") if y > 140 or x > 292 else Color("7a1f2e")))
	for y in range(12, 138):
		for x in range(12, 292):
			var u := absf(x - 151.5); var c := Color("fff4e0") if u > 26 else (Color("f2e2c0") if u > 12 else (Color("dcc49a") if u > 4 else Color("b89468")))
			if u > 26 and Sc.rf(x >> 1, y >> 1) > 0.93: c = Color("f4e4c4")
			if y > 134: c = Color("d8bc90") if x % 3 else Color("b89468")
			im.set_pixel(x, y, c)
	for x in range(168, 284): # marea de pe hartă
		for y in range(20, 128): im.set_pixel(x, y, Color("86c4e8") if (x + int(sin(y * 0.6) * 2)) % 14 > 1 or y % 8 != 0 else Color("b4e0f8"))
	for q in [[196, 96, 26, 21], [250, 50, 24, 18], [258, 104, 22, 16], [214, 54, 18, 13], [229, 113, 16, 14]]: # uscatul
		for y in range(q[1] - q[3], mini(127, q[1] + q[3])): for x in range(q[0] - q[2], mini(283, q[0] + q[2])):
			var a := atan2(y - q[1], x - q[0]); var u := Vector2((x - q[0]) / float(q[2]), (y - q[1]) / float(q[3])).length() + sin(a * 5 + q[0]) * 0.1
			if u < 0.92 and y > 20: im.set_pixel(x, y, (Color("8fcf6a") if q[0] != 229 else Color("f2d08a")) if u < 0.66 else (Color("b4e484") if u < 0.8 else Color("f0dca0")))
	var g := Rig.new(w, h, Vector2.ZERO)
	for q in [[212, 54], [221, 57], [244, 45], [253, 42]]: g.poly([[q[0] - 6, q[1] + 5], [q[0], q[1] - 6], [q[0] + 6, q[1] + 5]], R(["5e5a80", "8f8aae"])); g.poly([[q[0] - 2, q[1] - 2], [q[0], q[1] - 6], [q[0] + 2, q[1] - 2]], [Color.WHITE], false)
	for q in [[188, 90], [204, 104], [265, 110], [252, 100]]: g.ell(q[0], q[1], 4, 4, R(["2f7034", "4c9c44"])); g.dot(q[0], q[1] + 3, 1, 3, Color("6b3f28"))
	g.poly([[226, 122], [236, 107], [246, 122]], [Color("d9a860")], false); g.poly([[236, 107], [246, 122], [239, 122]], [Color("a87c3e")], false)
	g.poly([[191, 104], [191, 98], [195, 94], [199, 98], [199, 104]], R(["b83a30", "e8604c"])) # acasă
	for f in [[166, 18, 120, 2], [166, 128, 120, 2], [166, 18, 2, 112], [284, 18, 2, 112]]: g.dot(f[0], f[1], f[2], f[3], Color("a8743c"))
	for i in 5: g.dot(28, 92 + i * 8, 96 - (i * 37) % 30, 2, Color("c4a078")); 
	for i in 9: g.dot(28 + i * 11, 88, 6, 1, Color("d94141"))
	for q in [[20, 18], [128, 18]]: g.star(q[0], q[1] + 2, 4)
	im.blend_rect(g.image(), Rect2i(0, 0, w, h), Vector2i.ZERO); var st := star_img(22.0, 60, ""); im.blend_rect(st, Rect2i(0, 0, 60, 60), Vector2i(45, 22)); Sc.outline(im, INK); save(im, "carte")

static func room() -> void:
	var w := 640; var h := 296; var im := Sc.img(w, h); var P := Sc.col(["2c1a18", "3a2420", "4a2e26", "5a3a2c", "6e4a36"])
	for y in h:
		for x in w: # scânduri, mai calde spre lumânare
			var k := x % 40; var l := 1.0 + 2.2 * clampf(1.0 - Vector2(x - 552, (y - 120) * 1.2).length() / 420.0, 0, 1) + (Sc.bay(x, y) - 0.5)
			if k == 0: l = 0
			elif k == 1: l += 0.8
			elif Sc.rf(x / 3 + (x / 40) * 9, y / 22) > 0.86: l -= 0.8
			im.set_pixel(x, y, P[clampi(int(l), 0, 4)])
	var g := Rig.new(w, h, Vector2.ZERO); var T := R(["43261c", "6b3f28", "94603a", "c08a54"])
	g.dot(40, 24, 96, 84, INK); g.dot(42, 26, 92, 80, T[1]); g.dot(48, 32, 80, 68, Color("1b1540"))
	for i in 16: g.dot(50 + Sc.hs(i, 2) % 76, 34 + Sc.hs(i, 4) % 50, 1 + i % 2, 1 + i % 2, Color("d8d0ff"))
	g.ell(106, 52, 10, 10, R(["d8cc98", "fff4c8", "fffbe8"]), false); g.poly([[48, 100], [48, 86], [64, 78], [84, 88], [104, 80], [128, 90], [128, 100]], [Color("2a2160")], false); g.dot(86, 32, 4, 68, T[1]); g.dot(48, 64, 80, 4, T[1]); g.dot(36, 106, 104, 6, T[2]); g.dot(36, 111, 104, 2, INK)
	for s in 2: # rafturi cu cărți și poțiuni
		var y := 70 + s * 62; var x := 398; g.dot(390, y, 150, 6, T[2]); g.dot(390, y + 5, 150, 2, INK)
		var i := s * 7
		while x < 520:
			var bw := 7 + Sc.hs(i, 7) % 7; var bh := 28 + Sc.hs(i, 9) % 18
			if i % 5 == 3:
				var c: Array = [["2a6a9a", "4ca8e0", "a8e4ff"], ["8a2a6a", "d85ca8", "ffb4dc"], ["2a7a4a", "5cc878", "b4f8b8"]][i / 5 % 3]; g.poly([[x + 6, y], [x + 18, y], [x + 21, y - 8], [x + 14, y - 16], [x + 14, y - 24], [x + 10, y - 24], [x + 10, y - 16], [x + 3, y - 8]], R(c)); g.dot(x + 9, y - 28, 6, 5, T[2]); x += 26
			else: var c: Color = [Color("a83244"), Color("4b2a9a"), Color("2f7a5a"), Color("b4802a"), Color("3a5a9a")][i % 5]; g.dot(x, y - bh, bw, bh, INK); g.dot(x + 1, y - bh + 1, bw - 1, bh - 1, c); g.dot(x + 1, y - bh + 1, 1, bh - 1, c.lightened(0.4)); g.dot(x + 1, y - bh + 6, bw - 1, 2, Color("ffd93d")); x += bw + 1
			i += 1
	for y in range(216, h): for x in w: # masa
		var c: Color = T[3] if y < 219 else (INK if y == 222 else (T[2] if Sc.rf(x / 9, y / 3) > 0.35 else T[1])); if y > 222 and (y - 222) % 26 == 0: c = T[0]
		g.put(x, y, c)
	g.ell(554, 219, 16, 4, Chars.GOLD); g.limb(554, 214, 554, 178, 7, 6.4, R(["d8c8a8", "f4e8d0", "fffaf0"])); g.limb(549, 180, 548, 192, 2, 2.4, R(["f4e8d0", "fffaf0"])); g.line(554, 174, 554, 169, INK, 1.5)
	im.blend_rect(g.image(), Rect2i(0, 0, w, h), Vector2i.ZERO); save(im, "camera")

static func rooftop() -> void:
	var w := 480; var h := 160; var im := Sc.img(w, h); var F := Sc.col(["6a1824", "8f222c", "b83634", "d94a40", "f87860"])
	for y in range(26, 72): for x in range(330, 362): im.set_pixel(x, y + 6, Sc.col(["5a3034", "7a484a", "9a6460", "b87e74"])[0 if (y % 8 == 0 or (x + (y / 8 % 2) * 6) % 12 == 0) else (3 if x < 336 else (1 if x > 354 else 2))])
	for y in 10: for x in range(324, 368): im.set_pixel(x, 24 + y, Color("4c4460") if y < 8 else INK)
	for r in 90:
		var hw := 96 + int(r * 2.4)
		for x in range(-hw, hw):
			if 240 + x < 0 or 240 + x >= w: continue
			var row := r / 13; var k := posmod(x + (row % 2) * 13, 26); var e := r % 13; var curve := 9 + int(3.4 * sqrt(maxf(0, 1.0 - pow((k - 13) / 13.0, 2)))); var q := 3
			if e >= curve: q = 0
			elif e >= curve - 2: q = 1
			elif k < 2: q = 1
			elif e < 2: q = 4 if k in range(6, 18) else 3
			elif k > 19: q = 2
			im.set_pixel(240 + x, 70 + r, F[q])
	for x in range(136, 344): for y in 7: im.set_pixel(x, 65 + y, F[[4, 3, 3, 2, 1, 0, 0][y]] if x % 22 > 1 else F[0]) # coama
	Sc.outline(im, INK); save(im, "acoperis")

# ---------------------------------------------------------------- portrete mari, cu șase expresii
const EXP := ["det", "vesel", "speriat", "trist", "calm", "ochi"]
const PW := 232
const PH := 288
static func _sheet(n: String, fn: Callable) -> void:
	var im := Sc.img(PW * EXP.size(), PH * 2)
	for i in EXP.size():
		for f in 2:
			var g := Rig.new(PW, PH, Vector2(PW / 2.0, PH - 8)); g.k = 1.72; g.thick = 2.0; fn.call(g, EXP[i], f); g.outline(); g.outline(); Sc.put(im, g, i * PW, f * PH)
	save(im, n)
static func _arc(g, x: float, y: float, rx: float, ry: float, a0: float, a1: float, c: Color, th: float) -> void:
	var n := 14; for i in n: var a := lerpf(a0, a1, float(i) / n); var b := lerpf(a0, a1, (i + 1.0) / n); g.line(x + cos(a) * rx, y + sin(a) * ry, x + cos(b) * rx, y + sin(b) * ry, c, th)
## ochii mari și strălucitori, sprâncenele, obrajii, lacrima; f = 1 e cadrul cu ochii închiși o clipă
static func _face(g, ex: String, f: int, dx: float, y: float, rx: float, ry: float, iris: Color) -> void:
	for s in [-1, 1]:
		var x: float = s * dx
		if ex == "vesel" or (ex == "ochi" and s > 0): _arc(g, x, y + 4, rx, ry * 0.95, PI * 1.08, PI * 1.92, INK, 2.4)
		elif f == 1 and ex != "speriat": _arc(g, x, y, rx, 4, 0.1, PI - 0.1, INK, 2.2)
		else:
			var K := 1.14 if ex == "speriat" else 1.0; g.ell(x, y, (rx + 1.6) * K, (ry + 1.8) * K, [INK], false)
			var c: Vector2 = g.p(x, y); var a: float = rx * K * g.k; var b: float = ry * K * g.k
			for yy in range(floori(c.y - b), ceili(c.y + b)):
				for xx in range(floori(c.x - a), ceili(c.x + a)):
					var u := (xx + 0.5 - c.x) / a; var v := (yy + 0.5 - c.y) / b
					if u * u + v * v > 1: continue
					var o := Color.WHITE if v > -0.62 else Color("cfc4e4")
					if ex == "speriat":
						var q := Vector2(u, v - 0.05).length(); if q < 0.34: o = INK if q < 0.18 else iris
					else:
						var q := Vector2(u / 0.84, (v - 0.1) / 0.92).length()
						if q < 1:
							var t := v + (Sc.bay(xx, yy) - 0.5) * 0.24; o = iris.darkened(0.55) if t < -0.25 else (iris.darkened(0.2) if t < 0.2 else (iris.lightened(0.18) if t < 0.62 else iris.lightened(0.55)))
							if q > 0.9: o = iris.darkened(0.65)
						if Vector2(u / 0.4, (v - 0.08) / 0.5).length() < 1: o = INK
						if Vector2((u + 0.34) / 0.34, (v + 0.4) / 0.27).length() < 1 or Vector2((u - 0.34) / 0.17, (v - 0.44) / 0.14).length() < 1: o = Color.WHITE
						var lid := -9.0 # pleoapa coboară: hotărât spre nas, trist spre margini
						if ex == "det": lid = -0.42 - u * s * 0.42
						elif ex == "trist": lid = -0.42 + u * s * 0.4
						if v < lid: o = INK if v > lid - 0.2 else Color(0, 0, 0, 0)
					if o.a > 0: g.put(xx, yy, o)
					else: g.put(xx, yy, g.at(int(c.x + s * a * 1.35), int(c.y - b * 1.2)) if g.at(int(c.x + s * a * 1.35), int(c.y - b * 1.2)).a > 0.5 else iris)
			g.line(x + s * rx * 0.86, y - ry * 0.6, x + s * (rx + 4), y - ry * 0.95, INK, 1.8)
		var by := y - ry - 4.5
		match ex: # sprâncenele
			"det": g.line(x + s * 8, by - 4, x - s * 7, by + 3, INK, 2.6)
			"trist": g.line(x + s * 8, by + 2, x - s * 6, by - 4, INK, 2.2)
			"speriat": _arc(g, x, by - 1, 8, 5, PI * 1.15, PI * 1.85, INK, 2.0)
			_: _arc(g, x, by + 3, 8, 5, PI * 1.2, PI * 1.8, INK, 1.8)
		if ex in ["vesel", "calm", "ochi"]:
			g.ell(x + s * 5, y + ry + 2, 6.5, 3.2, [Color("ff8a9c")], false); for i in 3: g.line(x + s * 5 - 4 + i * 3.2, y + ry + 3.4, x + s * 5 - 2.4 + i * 3.2, y + ry + 0.4, Color("e8406a"), 0.8)
	if ex == "trist": g.ell(-dx - 3, y + ry + 3 + f * 5, 2.8, 4.0, R(["5cb0e8", "a8e0ff", "ffffff"]))
	if ex == "speriat": g.poly([[dx + 19, y - 24], [dx + 24, y - 12], [dx + 19, y - 8], [dx + 14, y - 12]], R(["5cb0e8", "a8e0ff", "ffffff"])); 
	if ex == "speriat": for i in 4: g.line(-dx - 8 + i * 5, y - ry - 14, -dx - 8 + i * 5, y - ry - 8, Color("4d6bd9"), 1.0)
static func _mouth(g, ex: String, f: int, y: float, w: float) -> void:
	match ex:
		"det": g.poly([[-w, y], [w, y], [w * 0.6, y + 5 + f * 3], [-w * 0.6, y + 5 + f * 3]], [INK], false); g.poly([[-w + 1.4, y + 1], [w - 1.4, y + 1], [w * 0.5, y + 4 + f * 3], [-w * 0.5, y + 4 + f * 3]], [Color("8a1f3a")], false); g.dot(-w + 2, y + 1, w * 2 - 4, 1.6, Color.WHITE)
		"speriat": g.ell(0, y + 4, w * 0.62, 6.4 + f, [INK], false); g.ell(0, y + 4.4, w * 0.45, 5 + f, [Color("8a1f3a")], false); g.ell(0, y + 8, w * 0.34, 2.4, [Color("ff7aa2")], false)
		"trist": _arc(g, 0, y + 5, w * 0.6, 4, PI * 1.12, PI * 1.88, INK, 1.8)
		"vesel": for q in [[1.0, INK], [0.8, Color("8a1f3a")]]: g.poly([[-w * q[0], y], [w * q[0], y], [w * 0.55 * q[0], y + 9 * q[0]], [-w * 0.55 * q[0], y + 9 * q[0]]], [q[1]], false)
	if ex == "vesel": g.ell(0, y + 5.6, w * 0.42, 2.2, [Color("ff7aa2")], false)
	if ex in ["calm", "ochi"]: _arc(g, -w * 0.45, y, w * 0.45, 4, 0.1, PI - 0.1, INK, 1.6); _arc(g, w * 0.45, y, w * 0.45, 4, 0.1, PI - 0.1, INK, 1.6)

static func portrait_cat() -> void:
	_sheet("portret_mitu", func(g, ex, f):
		var O: Array = Chars.ORANGE; var P: Array = Chars.PURPLE; var G: Array = Chars.GOLD
		g.poly([[-52, 6], [-46, -20], [-32, -40], [32, -40], [46, -20], [52, 6]], P); g.line(-14, -28, -20, 6, P[0], 1.2); g.line(16, -28, 22, 6, P[0], 1.2); g.star(-33, -12, 7); g.star(35, -6, 5)
		g.poly([[-24, -40], [-30, -33], [0, -10], [30, -33], [24, -40]], G); g.ell(0, -15, 6, 6, R(["a11a3a", "ff4d6d", "ffc0cc"]))
		for s in [-1, 1]:
			g.poly([[s * 38, -74], [s * 43, -118], [s * 12, -92]], O); g.poly([[s * 33, -80], [s * 38, -107], [s * 19, -91]], Chars.PINK, false, 0.5)
		for s in [-1, 1]: g.poly([[s * 28, -40], [s * 48, -46], [s * 41, -52], [s * 50, -57], [s * 36, -72]], O)
		g.ell(0, -64, 42, 33, O)
		for s in [-1, 1]: for i in 2: g.poly([[s * 41, -70 + i * 9], [s * 28, -67 + i * 8], [s * 40, -66 + i * 9]], [O[0]], false)
		g.ell(0, -47, 19, 12, Chars.CREAM, false); _face(g, ex, f, 17, -63, 10, 12, Color("4caa50")); g.poly([[-4.4, -56], [4.4, -56], [0, -51]], R(["c03a62", "ff7aa2", "ffc0d4"])); _mouth(g, ex, f, -47.0, 9)
		for s in [-1, 1]: for i in 3: g.line(s * 22, -50 + i * 4, s * 52, -55 + i * 7, Color("fff4e0"), 0.9)
		g.chain([[1, -110, 22], [-1, -120, 18], [2, -135, 12.5], [12, -149, 8], [27, -153, 4]], P); g.line(-2, -133, 9, -137, P[0], 1.2); g.star(28, -151, 7)
		g.chain([[-27, -101, 5], [0, -98, 5.4], [27, -101, 5]], G); g.ell(0, -92, 51, 8, P); g.star(-3, -117, 8))
static func portrait_pigeon() -> void:
	_sheet("portret_gugu", func(g, ex, f):
		var W: Array = Chars.GREY; var D: Array = Chars.DGREY; var up := 8.0 if ex == "vesel" and f else 0.0
		for s in [-1, 1]:
			for i in 4: g.limb(s * 30, -30 + i * 4, s * (58 - i * 3), -18 + i * 9 - up * 2, 8, 5, D if i % 2 else W)
			g.ell(s * 34, -28, 14, 13, W)
		g.ell(0, -8, 33, 36, W); for i in 9: g.ell(-16 + (i % 3) * 16, -10 + (i / 3) * 7, 4, 2, [W[3]], false)
		g.chain([[0, -30, 25], [0, -48, 21]], Chars.IRID); g.ell(9, -34, 15, 7, Chars.VIOLET, false); g.ell(-8, -44, 10, 3, [Chars.IRID[2]], false)
		for i in 3: g.limb(-3 + i * 3, -98, -9 + i * 9, -114 + absf(i - 1) * 5, 3.6, 2.6, W)
		g.ell(0, -74, 36, 32, W); g.ell(-10, -96, 9, 4, [W[3]], false)
		_face(g, ex, f, 16, -76, 9.6, 11.6, Color("ff8c3a"))
		if ex in ["det", "speriat", "vesel"]: g.poly([[-7, -58], [7, -58], [0, -46]], R(["5e1428", "8a1f3a"])); g.ell(0, -54, 3, 2.4, [Color("ff7aa2")], false)
		g.poly([[-10, -63], [10, -63], [4, -55], [0, -50 if not ex in ["det", "speriat", "vesel"] else -55], [-4, -55]], Chars.BEAK); g.ell(-4, -65, 5, 3.6, R(["c4c8d8", "f4f6ff"])); g.ell(4, -65, 5, 3.6, R(["c4c8d8", "f4f6ff"])))
static func portrait_frog() -> void:
	_sheet("portret_broscoi", func(g, ex, f):
		var C: Array = Chars.TEAL; var B: Array = Chars.TEALB
		g.ell(0, 0, 50, 34, C); g.ell(0, 6, 32, 28, B, false); g.ell(0, -54, 54, 35, C); g.ell(0, -36, 40, 15, B, false)
		for q in [[-34, -66, 4], [34, -62, 5], [26, -74, 3], [-24, -78, 3]]: g.ell(q[0], q[1], q[2], q[2] * 0.7, [C[1]], false)
		for s in [-1, 1]: g.ell(s * 25, -88, 19, 18, C)
		_face(g, ex, f, 25, -88, 12, 12.4, Color("e0b020")); for s in [-1, 1]: g.dot(s * 5 - 1, -64, 2.4, 1.8, C[0])
		if ex in ["calm", "ochi", "trist"]: _arc(g, 0, -54 if ex != "trist" else -36, 30, 12, 0.25 if ex != "trist" else PI * 1.2, PI - 0.25 if ex != "trist" else PI * 1.8, INK, 2.2)
		else: _mouth(g, ex, f, -50.0, 22))

# ---------------------------------------------------------------- prim-plan pe ochii boșilor: rândul de jos al fiecăruia e cel prietenos
static func eyes() -> void:
	var w := 640; var h := 112; var im := Sc.img(w, h * 8)
	for k in 4:
		var S := Sc.col([["6a1420", "941e2a", "c43434", "e85444", "ff8a68"], ["2f4a30", "456a40", "628c54", "82ac6c", "a8cc88"], ["8a1420", "b8242c", "e23b3b", "ff6450", "ffa070"], ["a8763c", "d09a58", "f0c484", "f8d8a0", "ffecc4"]][k])
		var iris: Array = Sc.col([["8a3a08", "d8780c", "ffc428", "fff08a"], ["8a1010", "d82818", "ff6a3a", "ffc080"], ["14603a", "2f9a50", "6cd878", "ccffc0"], ["0e4a44", "1f8074", "3fc0a8", "b4fff0"]][k])
		for fr in 2:
			var ir: Array = iris if k != 1 or fr == 0 else Sc.col(["8a5a08", "d8980c", "ffd23c", "fff4a0"]); var oy := (k * 2 + fr) * h
			for y in h:
				for x in w:
					var l := 2.0 + (Sc.bay(x, y) - 0.5) - absf(y - 50) / 40.0
					match k:
						0: # solzi
							var row := y / 14; var u := posmod(x + (row % 2) * 14, 28) - 14; var v := y % 14; var d := Vector2(u / 14.0, v / 14.0).length(); l += 1.2 - d * 1.6; if d > 1.0: l = 0
						1: l += 1.4 * (Sc.rf(x / 5, y / 4) - 0.5) + (1.0 if Sc.rf(x / 13, y / 11) > 0.86 else 0.0)
						2: l += sin(x * 0.16 + y * 0.05) * 1.1
						3: l += 0.5 - (0.8 if Sc.rf(x / 6, y / 3) > 0.9 else 0.0)
					var c: Color = S[clampi(int(l), 0, 4)]
					if k == 2 and (x < 120 + y * 0.4 or x > 520 - y * 0.4): var q := (x + int(sin(y * 0.14) * 6)) / 9 % 4; c = Sc.col(["ffd93d", "ff9a2e", "fff4e0", "e8a317"])[q]
					if k == 3 and (x < 116 or x > 524): c = Sc.col(["ffd93d", "ffec90", "e8a317", "2f6fd0", "5a9af0", "1f4a98"])[(0 if (x / 19) % 2 else 3) + (1 if x % 19 < 4 else (2 if x % 19 > 15 else 0))]
					var X := (x - 320) / 150.0; var top := -34.0 * (1 - X * X) * (1.0 if fr else 0.86) + (0.0 if fr else X * -14.0 * (1 - X * X)); var bot := (26.0 if fr == 0 else 20.0) * (1 - X * X); var Y := y - 58.0
					if absf(X) < 1:
						if Y > top - 6 and Y < bot + 5: c = INK
						if Y > top and Y < bot:
							c = Color("fff4c8") if Y > top + 9 else Color("d8c08a"); var d := Vector2(x - 320, Y + 4).length()
							if d < 44: var a := atan2(Y + 4, x - 320.0); var t := d / 44.0 + sin(a * 24) * 0.06 + (Sc.bay(x, y) - 0.5) * 0.15; c = ir[3] if t < 0.45 else (ir[2] if t < 0.72 else (ir[1] if t < 0.92 else ir[0]))
							if d >= 42 and d < 45: c = INK
							if fr: 
								if d < 23: c = INK
								if Vector2(x - 306, Y + 17).length() < 11 or Vector2(x - 333, Y - 5).length() < 5: c = Color.WHITE
							else:
								if (k == 0 and Vector2((x - 320) / 6.0, (Y + 4) / 38.0).length() < 1) or (k > 0 and d < 13): c = INK
								if Vector2(x - 304, Y + 18).length() < 6: c = Color.WHITE
					var br := Y + (41 + X * 7 if fr == 0 else 49 - X * X * 15) # sprânceana: încruntată sau veselă
					if absf(X) < 1.12 and absf(br) < 8.5 * (1.0 - 0.4 * absf(X)): c = INK if absf(br) > 6.0 * (1.0 - 0.4 * absf(X)) else S[0].darkened(0.3)
					if k == 3: # ochiul conturat cu negru, ca la egipteni
						for e in [[146.0, -4.0, 196.0, 14.0, 7.0], [-44.0, 34.0, -74.0, 52.0, 5.0]]:
							var A := Vector2(e[0], e[1]); var B := Vector2(e[2], e[3]); var P := Vector2(x - 320, Y); var u := clampf((P - A).dot(B - A) / (B - A).length_squared(), 0, 1)
							if P.distance_to(A.lerp(B, u)) < e[4] * (1 - u * 0.4): c = INK
					im.set_pixel(x, y + oy, c)
	save(im, "ochi")
