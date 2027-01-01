extends RefCounted
## Pământul, copacii, animalele și decorul din Africa (nivelurile 13-16).
const Rig := preload("res://tools/rig.gd")
const Sc := preload("res://tools/scenery.gd")
const Chars := preload("res://tools/chars.gd")
const OUT := "res://assets/sprites/"

static func build() -> void:
	var sand := ["745224", "9c7238", "c4984e", "e0b868", "f8dc98"]
	Sc.tiles("_savana", ["642f1c", "86442a", "aa5c38", "c87a4c", "e49c68"], ["8c6420", "b88830", "dcb04c", "f8d874", "fff4b4"])
	Sc.tiles("_nil", ["7c5a30", "a07840", "c49858", "deb674", "f4d498"], ["346c30", "4c9440", "74bc4c", "ace070", "dcf8a4"])
	Sc.tiles("_piramide", ["8c6430", "b08440", "d0a45c", "e8c07c", "fcdca4"], ["a47c40", "cca058", "ecc884", "ffe4a8", "fff8d8"], sand)
	Sc.tiles("_sfinx", ["5c4028", "7c5a38", "a07848", "bc9460", "d8b47c"], ["785428", "a47c40", "d0a45c", "f0cc84", "fff0b8"], ["4c3424", "74543c", "a07c50", "bc9864", "dcbc84"])
	acacia(); palm(); giraffe(); elephant(); camel(); obelisk(); papyrus(); torch(); ride()

static func save(im: Image, n: String) -> void: im.save_png(OUT + n + ".png")
static func sheet(n: String, w: int, h: int, frames: int, o: Vector2, fn: Callable) -> void:
	var im := Sc.img(w * frames, h)
	for f in frames: var g := Rig.new(w, h, o); fn.call(g, f); g.outline(); Sc.put(im, g, f * w, 0)
	save(im, n)

static func acacia() -> void:
	var im := Sc.img(160 * 2, 128)
	for v in 2:
		var s := 1 if v else -1; var g := Rig.new(160, 128, Vector2(80, 127)); var T := Rig.ramp(["3c2418", "5e3a26", "84583a", "b08054"])
		for q in [[-34, -84], [-16, -90], [18, -92], [38, -86]]: g.chain([[s * 4, -44, 3.4], [q[0] * 0.55 + s * 3, -66, 2.5], [q[0], q[1], 1.5]], T)
		g.chain([[-9, 0, 2.4], [-3, -5, 4]], T); g.chain([[9, 0, 2.4], [3, -5, 4]], T); g.chain([[0, -2, 5.8], [s * 1, -20, 4.6], [s * 4, -48, 3.8]], T)
		for k in 7: g.line(-2 + k % 3, -6 - k * 6, 0 + k % 3, -9 - k * 6, T[0])
		g.outline(); Sc.put(im, g, v * 160, 0)
		var c := Sc.img(160, 128); var cl := []
		for k in 9: cl.append([80 + (k - 4) * 14.0 + Sc.hs(k, v) % 5, 42 + absf(k - 4) * 1.6 + Sc.hs(k, v + 3) % 4, 11.0 + Sc.hs(k, v + 5) % 4])
		for k in 6: cl.append([80 + (k - 2.5) * 15.0, 32 + Sc.hs(k, v + 9) % 4, 11.0])
		for k in 3: cl.append([80 + (k - 1) * 17.0, 24 + Sc.hs(k, v + 12) % 3, 9.0])
		Sc.leaves(c, cl, Sc.col(["345024", "507430", "78a03c", "a8c850", "dcec88"]), v * 9 + 4, Vector2(80, 36), Vector2(66, 22))
		for x in 160: for y in range(54, 90): c.set_pixel(x, y, Color(0, 0, 0, 0)) # jos, coroana e dreaptă ca o umbrelă
		Sc.outline(c, Color("1c3018")); im.blend_rect(c, Rect2i(0, 0, 160, 128), Vector2i(v * 160, 0))
	save(im, "acacie")

static func palm() -> void:
	var im := Sc.img(112 * 2, 128)
	for v in 2:
		var s := 1 if v else -1; var g := Rig.new(112, 128, Vector2(56, 127)); var H := 84.0 + v * 8; var T := Rig.ramp(["4c2e1c", "7c5232", "a87848", "d4a468"]); var pr := Vector2.ZERO
		var A := Rig.ramp(["1f5c34", "348c44", "5cbc50", "a0e470"]); var B := Rig.ramp(["184c30", "2a763c", "4aa448", "84d060"]); var top := Vector2(s * 15, -H)
		for k in [0, 7, 1, 6]: _leaf(g, top, -PI + k * PI / 7.0, B, 36.0)
		for k in range(1, 15):
			var u := k / 14.0; var q := Vector2(s * 15 * pow(u, 1.7), -H * u); g.limb(pr.x, pr.y, q.x, q.y, 5.4 - u * 1.9, 4.4 - u * 1.6, T, k > 1); pr = q
		for k in [2, 5, 3, 4]: _leaf(g, top, -PI + k * PI / 7.0, A, 34.0)
		for q in [[-4, 4], [4, 5], [0, 8]]: g.ell(top.x + q[0], top.y + q[1], 3.4, 3.8, Rig.ramp(["7c2c14", "c45c28", "f09050"]))
		g.outline(Color("1c3424")); Sc.put(im, g, v * 112, 0)
	save(im, "palmier")
static func _leaf(g, o: Vector2, a: float, R: Array, ln: float) -> void:
	var ax := cos(a); var up := -sin(a) * 20 + 4; var p0 := o
	for i in range(1, 12):
		var u := i / 11.0; var q := o + Vector2(ax * ln * u + signf(ax) * 4 * u, -up * sin(u * 2.5) + u * u * 24); g.limb(p0.x, p0.y, q.x, q.y, 1.8, 1.4, R, false)
		for s in [-1, 1]: g.poly([[p0.x, p0.y], [q.x, q.y], [q.x + ax * 3, q.y + (9 if s > 0 else -4) * (1.1 - u * 0.7)]], [R[1 if s > 0 else 2], R[2 if s > 0 else 3]], false, 0.5)
		p0 = q

static func giraffe() -> void:
	sheet("girafa", 96, 140, 4, Vector2(44, 139), func(g, f: int) -> void:
		var A := Rig.ramp(["b87c34", "e4ac4c", "f8cc68", "ffe8a4"]); var D := Rig.ramp(["8c5c2c", "b88038", "d49c48"]); var H := Rig.ramp(["402818", "5e3a22", "7c5234"]); var B := Color("a8642c"); var nod: float = [0, 1, 2, 1][f]
		for x in [-22, 12]: g.limb(x + 3, -48, x, -8, 4.2, 2.8, D); g.limb(x, -6, x, -1, 3, 3.4, H)
		g.chain([[-33, -52, 1.6], [-37 + nod * 0.8, -40, 1.4], [-36 + nod * 1.4, -32, 2.6]], D)
		g.ell(-6, -58, 27, 13.5, A); g.chain([[12, -60, 11], [22, -84, 7.4], [26, -108, 5.8]], A)
		for x in [-27, 7]: g.limb(x + 3, -48, x, -8, 4.8, 3.1, A, false); g.limb(x, -6, x, -1, 3.2, 3.6, H)
		for k in 12: g.ell(7.0 + k * 1.4 - 4, -68 - k * 3.9, 2.6, 2.6, H, false) # coama
		for q in [[-26, -60, 4, 3.4], [-16, -65, 5, 3.4], [-5, -62, 5, 4], [6, -66, 4, 3.4], [-20, -51, 4, 3], [-9, -52, 5, 3.2], [3, -54, 4, 3.4], [17, -72, 3.4, 4], [23, -84, 3, 3.6], [20, -94, 2.4, 3], [27, -100, 2.6, 3.2], [-25, -38, 2.4, 3.4], [9, -38, 2.4, 3.4]]: g.ell(q[0], q[1], q[2], q[3], [B, Color("bc7434")], false, q[0] * 0.3)
		var h := -116.0 + nod
		for s in [0, 7]: g.limb(25 + s, h - 5, 24 + s, h - 13, 1.5, 1.3, A); g.ell(24 + s, h - 14, 2.4, 2, H)
		g.poly([[22, h - 3], [11, h - 8 + nod], [13, h], [22, h + 2]], A); g.poly([[20, h - 2], [13, h - 6 + nod], [15, h - 1]], [Color("f0a088")], false)
		g.ell(28, h, 8, 7.4, A); g.ell(39, h + 4, 8, 5.4, Rig.ramp(["d8a468", "fce0a8", "fff4d4"]))
		g.ell(30, h - 2, 2.8, 3.4, [Rig.INK], false) if f != 3 else g.line(27, h - 1, 33, h - 1, Rig.INK, 1.6)
		if f != 3: g.dot(29, h - 4, 2, 2, Color.WHITE)
		g.dot(43, h + 1, 2, 2, Color("7c4c30")); g.line(38, h + 7, 45, h + 6, Color("a86848"), 1); g.ell(28, h + 4, 2.4, 1.4, [Color("ff9a8b")], false))

static func elephant() -> void:
	sheet("elefant", 124, 88, 4, Vector2(56, 87), func(g, f: int) -> void:
		var A := Rig.ramp(["5c6480", "828ca4", "a4aec4", "ccd4e4"]); var D := Rig.ramp(["4c5470", "68728c", "848ea8"]); var N := Color("fff4e0"); var a := TAU * f / 4.0
		for x in [-24, 12]: g.limb(x, -26, x, -5, 8.4, 7.8, D)
		g.chain([[-43, -46, 1.6], [-47 + sin(a), -34, 1.3], [-46 + sin(a) * 2, -24, 2.2]], D)
		g.ell(-8, -42, 36, 24, A)
		for x in [-32, 4]:
			g.limb(x, -28, x, -6, 9.2, 8.6, A)
			for k in 3: g.ell(x - 5 + k * 5, -2, 2.4, 2, [Color("d8ccb8"), N], false)
		for x in [-24, 12]: for k in 3: g.ell(x - 4 + k * 4.6, -1.6, 2, 1.6, [Color("c8bca8")], false)
		g.ell(30, -50, 19, 18, A)
		g.chain([[42, -46, 8], [49, -34, 6.6], [50, -20, 5], [52 + sin(a) * 1.4, -10, 4], [58 + sin(a) * 2, -7, 3.2]], A)
		for k in 6: g.line(45 + k * 0.6, -36 + k * 5, 52 + k * 0.4, -37 + k * 5, D[0], 1)
		g.chain([[40, -36, 2.8], [46, -29, 2.4], [54, -29, 1.2]], Rig.ramp(["c8b898", "fff0d4", "ffffff"]))
		g.poly([[22, -66], [6 - sin(a) * 2, -70], [-2 - sin(a) * 3, -56], [0 - sin(a) * 2, -40], [10, -32], [22, -38]], A); g.poly([[18, -61], [8 - sin(a) * 2, -64], [3 - sin(a) * 2, -54], [5 - sin(a) * 2, -42], [12, -37], [18, -42]], Rig.ramp(["b07c8c", "d8a0a8", "ecc0c0"]), false)
		g.ell(38, -54, 2.8, 3.4, [Rig.INK], false); g.dot(37, -57, 2, 2, Color.WHITE); g.line(33, -61, 40, -61, D[0], 1.4); g.ell(36, -45, 3, 1.8, [Color("ff9aa8")], false))

static func camel() -> void:
	sheet("camila", 108, 96, 4, Vector2(48, 95), func(g, f: int) -> void:
		var A := Rig.ramp(["8c5c2c", "bc8444", "dca860", "f8d494"]); var D := Rig.ramp(["6c4424", "946234", "b47c44"]); var H := Rig.ramp(["402818", "5e3a22"]); var j: float = [0, 1, 0, -1][f]
		for x in [-22, 14]: g.chain([[x, -32, 4.2], [x + 2, -18, 3], [x, -4, 2.4]], D); g.ell(x + 1, -2, 4.4, 2.6, H)
		g.chain([[-34, -44, 2], [-39 + j, -34, 1.5], [-38 + j, -24, 2.4]], D)
		g.ell(-5, -40, 29, 13, A); g.ell(-4, -54, 14, 13, A); g.chain([[20, -42, 8.6], [31, -48, 6.6], [32, -66, 5.2], [33, -76, 5]], A)
		for x in [-28, 8]: g.chain([[x, -32, 4.8], [x + 2, -18, 3.4], [x, -4, 2.8]], A); g.ell(x + 1, -2, 4.8, 2.8, H)
		g.ell(-5, -66, 5, 2.6, H, false)
		g.poly([[-20, -55], [12, -55], [15, -34], [-22, -34]], Rig.ramp(["8c1c30", "cc3440", "f05c54", "ff9884"]))
		g.line(-20, -52, 12, -52, Color("ffd93d"), 1.6); g.line(-21, -37, 14, -37, Color("ffd93d"), 2); for k in 6: g.ell(-16 + k * 5.4, -45, 2, 2.6, [Color("2f6fd0") if k % 2 else Color("ffe98a")], false); g.line(-19 + k * 6.4, -34, -19 + k * 6.4, -29, Color("ffd93d"), 1.4)
		g.poly([[31, -82], [24, -87], [26, -79]], A); g.ell(37, -79, 7.4, 6, A); g.ell(46, -76 + j * 0.5, 7, 4.8, Rig.ramp(["bc8444", "ecc07c", "fce0ac"]))
		g.ell(-5, -66, 4, 2, H, false); g.ell(33, -86, 4, 2.4, H, false)
		g.line(36, -81, 42, -81, H[0], 1.6); g.ell(40, -79.6, 1.8, 1.6, [Rig.INK], false); g.dot(50, -79, 1.4, 1.4, H[0]); g.line(43, -73 + j * 0.5, 51, -73 + j * 0.5, H[0], 1.2); g.line(33, -70, 48, -74, Color("cc3440"), 1.4))

static func obelisk() -> void:
	var g := Rig.new(48, 156, Vector2(24, 155)); var S := Rig.ramp(["8c6030", "b88848", "dcb068", "fcdc9c"]); var K := Color("6c4824")
	g.poly([[-20, 0], [20, 0], [18, -10], [-18, -10]], S); g.poly([[-13, -10], [13, -10], [9, -130], [-9, -130]], S)
	g.poly([[-9, -130], [9, -130], [0, -148]], Chars.GOLD); g.line(-9, -130, 8, -130, K, 1.4)
	for y in [-118, -96, -74, -52, -30]: g.line(-9, y + 9, 9, y + 9, S[0], 1)
	g.ell(0, -118, 5, 3, [K], false); g.ell(0, -118, 2.6, 2, [S[2]], false); g.dot(-1, -119, 2, 2, K); g.line(2, -116, 5, -112, K, 1.4) # ochi
	g.ell(0, -98, 4.4, 4.4, [K], false); g.ell(0, -98, 2.6, 2.6, [Color("ffcc50")], false)                           # soare
	for k in 3: for q in 3: g.line(-6 + q * 4, -79 + k * 4, -4 + q * 4, -81 + k * 4, K, 1); g.line(-4 + q * 4, -81 + k * 4, -2 + q * 4, -79 + k * 4, K, 1) # valuri
	g.ell(-1, -54, 4, 3, [K], false); g.ell(3, -58, 2, 2, [K], false); g.line(4, -58, 7, -57, K, 1.2); g.line(-4, -53, -7, -50, K, 1.6); g.line(0, -51, 0, -47, K, 1.2)   # pasăre
	g.line(0, -37, 0, -24, K, 2); g.line(-5, -33, 5, -33, K, 2); g.ell(0, -39, 3, 3.6, [K], false); g.ell(0, -39, 1.4, 2, [S[2]], false)   # ankh
	g.outline(); g.image().save_png(OUT + "obelisc.png")

static func papyrus() -> void:
	sheet("papirus", 56, 64, 8, Vector2(28, 63), func(g, f: int) -> void:
		for k in 6:
			var x := -17.0 + k * 6.6; var h := 28.0 + Sc.hs(k, 3) % 20; var s := sin(TAU * f / 8.0 + k * 0.6) * 2.4; var S := Rig.ramp(["2c6030", "4c8c3c", "7cbc50"])
			g.chain([[x, 0, 1.2], [x + s * 0.3, -h * 0.5, 1.1], [x + s, -h, 0.9]], S, false)
			for q in 9: var a := -PI + q * PI / 8.0; g.line(x + s, -h, x + s + cos(a) * 7.5, -h + sin(a) * 8 + absf(cos(a)) * 3, Color("78b04c") if q % 2 else Color("a8d060"), 1); g.dot(x + s + cos(a) * 7.5, -h + sin(a) * 8 + absf(cos(a)) * 3, 1.4, 1.4, Color("f0e080"))
			g.ell(x + s, -h + 1, 2, 2.4, Rig.ramp(["8c6430", "c49448"]), false))

static func torch() -> void:
	var g := Rig.new(40, 72, Vector2(20, 71)); var S := Rig.ramp(["8c6030", "b88848", "dcb068", "fcdc9c"]); var B := Color("2f6fd0")
	g.poly([[-9, 0], [9, 0], [7, -5], [-7, -5]], S); g.poly([[-6, -5], [6, -5], [5, -46], [-5, -46]], S); for y in [-16, -34]: g.line(-6, y, 5, y, B, 2.6); g.line(-6, y - 2, 5, y - 2, Color("8cc0ff"), 1)
	g.poly([[-7, -44], [7, -44], [13, -58], [-13, -58]], Chars.GOLD); g.line(-13, -58, 12, -58, Color("fff6c0"), 1.6); for x in [-7, 0, 7]: g.line(x * 0.7, -46, x, -56, Color("a8681c"), 1)
	g.outline(); g.image().save_png(OUT + "torta.png")
	sheet("flacara", 40, 48, 6, Vector2(20, 44), func(q, f: int) -> void:
		var a := TAU * f / 6.0
		for L in [[1.0, Color("e04c1c")], [0.76, Color("ff8c1c")], [0.52, Color("ffd43c")], [0.28, Color("fffbd0")]]:
			var s: float = L[0]; var h := (30 + sin(a) * 3) * s; var w := 9.0 * s; var t := sin(a + 1) * 4 * s
			q.poly([[-w * 0.6, 0], [-w, -h * 0.28], [-w * 0.7, -h * 0.55], [-w * 0.15 + t * 0.4, -h * 0.72], [t, -h], [w * 0.5 + t * 0.3, -h * 0.66], [w, -h * 0.3], [w * 0.6, 0]], [L[1]], false)
		q.ell(sin(a * 2) * 7, -32 - f % 3 * 3, 1.4, 1.6, [Color("ffb03c")], false))

## barca de papirus (prova, mijloc, pupa) și hipopotamul (cap, spate); dala începe la x = 16
static func ride() -> void:
	var im := Sc.img(64 * 3, 56); var R := Rig.ramp(["7c5820", "b08838", "d8b454", "f8e08c"])
	for v in 3:
		var g := Rig.new(64, 56, Vector2(32, 36)); var s := -1 if v == 0 else 1
		if v != 1: g.chain([[-s * 18, 5, 6.4], [s * 2, 5, 6], [s * 13, 0, 4.6], [s * 17, -12, 3.2], [s * 20, -22, 2.4]], R); g.ell(s * 21, -25, 4, 3, Rig.ramp(["2c6a34", "4caf50", "9be478"])); g.line(s * 13, -4, s * 19, -7, Color("c84438"), 2)
		else: g.poly([[-18, -2], [18, -2], [18, 11], [-18, 11]], R, false)
		for k in 7: var x := -16 + k * 5; if v == 1 or s * x < 8: g.line(x, -1, x, 10, R[0], 1)
		g.line(-16 if v else -8, 2, 16 if v != 2 else 8, 2, Color("c84438"), 1.6)
		var p := g.image(); Sc.outline(p, Rig.INK)
		if v != 0: p.fill_rect(Rect2i(0, 0, 16, 56), Color(0, 0, 0, 0))
		if v != 2: p.fill_rect(Rect2i(48, 0, 16, 56), Color(0, 0, 0, 0))
		im.blit_rect(p, Rect2i(0, 0, 64, 56), Vector2i(v * 64, 0))
	save(im, "barca_papirus")
	sheet("hipopotam", 112, 56, 4, Vector2(56, 36), func(g, f: int) -> void: # o dală: spatele stă între x = -16 și 16; capul e la stânga
		var A := Rig.ramp(["6c5468", "947890", "b498ac", "d8c0d0"]); var P := Color("f0a8b8"); var e := 1.0 if f == 1 else 0.0
		g.ell(2, 7, 22, 9, A); g.ell(18, 8, 5, 5, A)
		for s in [-8, 2]: g.ell(-22 + s, -6 + e, 3.4, 3.6, A); g.ell(-22 + s, -5 + e, 1.6, 1.8, [P], false)
		g.ell(-24, 4, 11, 9.4, A); g.ell(-36, 8, 10, 8, A)
		for s in [-4, 4]: g.ell(-40 + s, 3, 1.6, 1.2, [Color("4c3448")], false)
		if f == 2: g.line(-30, 0, -24, 0, Rig.INK, 1.6)
		else: g.ell(-27, -1, 3, 3.6, [Color.WHITE], false); g.ell(-28, -0.4, 1.8, 2.4, [Rig.INK], false)
		g.line(-44, 11, -30, 12, Color("5c4058"), 1.2))
