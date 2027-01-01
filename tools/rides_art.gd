extends RefCounted
## Obiectele călătoriilor (gondolă, struț, zmeu), ale avalanșei, ale camerelor în doi și ale duelului.
const Rig := preload("res://tools/rig.gd")
const Sc := preload("res://tools/scenery.gd")
const Chars := preload("res://tools/chars.gd")
const A := preload("res://tools/africa_art.gd")

static func build() -> void: ostrich(); hulls(); gondolier(); bridge(); things(); crane(); wave(); kite(); snow(); duo(); fish(); room()

static func ostrich() -> void: # 0-7 fuga, 8-9 în aer; centrul corpului deasupra originii, privește spre dreapta
	A.sheet("strut", 104, 104, 10, Vector2(44, 99), func(g, f: int) -> void:
		var B := Rig.ramp(["241c30", "40344e", "5c4e6c", "86789a"]); var W := Rig.ramp(["a8a0bc", "dcd6ea", "ffffff"]); var S := Rig.ramp(["a85c58", "dc8c80", "f4b4a4", "ffd8cc"]); var L := Rig.ramp(["8c4c48", "c47468", "eca090"]); var air := f > 7
		var bob := 0.0 if air else absf(sin(TAU * f / 8.0)) * 2.0
		for s in [1, 0]:
			var ft: Array = [-14.0 + s * 24, -10.0 - s * 4] if air else _step(f / 8.0 + s * 0.5)
			var hip := Vector2(-3 + s * 4, -20 - bob); var knee := Vector2((hip.x + ft[0]) / 2 + 5, (hip.y + ft[1]) / 2 - 1); var R: Array = L if s else S
			g.limb(hip.x, hip.y, knee.x, knee.y, 3.6, 2.2, R); g.limb(knee.x, knee.y, ft[0], ft[1] - 2, 1.9, 1.6, R); g.limb(ft[0] - 1, ft[1] - 1.5, ft[0] + 6, ft[1] - 1, 1.8, 1.3, L)
		for q in [[-20, -36, 6], [-24, -30, 5], [-19, -27, 6]]: g.ell(q[0], q[1] - bob, q[2], q[2] * 0.8, W)
		g.ell(0, -29 - bob, 19, 12, B); g.ell(8, -25 - bob, 9, 7, B, false)
		var nx := 3.0 if air else sin(TAU * f / 4.0) * 2
		g.chain([[15, -33 - bob, 4.6], [21 + nx * 0.5, -46 - bob, 2.8], [22 + nx, -60 - bob, 2.5]], S)
		g.poly([[28 + nx, -68 - bob], [41 + nx, -62.5 - bob], [28 + nx, -59 - bob]], Rig.ramp(["c47820", "ffb03a", "ffdc80"])); g.ell(24 + nx, -65 - bob, 6.6, 6, S); g.ell(26 + nx, -67 - bob, 2.8, 3, [Color.WHITE], false); g.ell(27 + nx, -66.6 - bob, 1.3, 1.8, [Rig.INK], false)
		for k in 3: g.line(21 + nx + k * 2.4, -70 - bob, 18 + nx + k * 3, -76 - bob, Color("40344e"), 1)
		if air:
			var up := f == 8
			g.poly([[-12, -32], [10, -33], [6, -52 if up else -16], [-6, -58 if up else -10], [-22, -52 if up else -12]], W); g.poly([[-10, -33], [11, -34], [7, -43 if up else -24], [-12, -45 if up else -22]], B)
		else: g.poly([[-14, -32 - bob], [9, -34 - bob], [8, -26 - bob], [-4, -20 - bob], [-18, -24 - bob]], W); g.poly([[-12, -33 - bob], [10, -35 - bob], [7, -27 - bob], [-10, -26 - bob]], B)
		# șaua
		g.poly([[-9, -43 - bob], [9, -43 - bob], [11, -36 - bob], [-11, -36 - bob]], Rig.ramp(["8c1c34", "d03c50", "f07078"])); g.line(-10, -37 - bob, 10, -37 - bob, Color("ffd93d"), 1.5))
static func _step(f: float) -> Array:
	f = fposmod(f, 1.0)
	if f < 0.5: return [2 + lerpf(16, -16, f / 0.5), 0.0]
	var u := (f - 0.5) / 0.5; return [2 + lerpf(-16, 16, smoothstep(0.0, 1.0, u)), -sin(u * PI) * 12]

static func hulls() -> void: _hull("gondola_mare", 64); _hull("gondola_mica", 46)
## originea = (10, 40): colțul din stânga sus al carenei; prova e în dreapta
static func _hull(n: String, w: int) -> void:
	var W := w * 2.0
	A.sheet(n, int(W) + 28, 64, 1, Vector2(10, 40), func(g, _f: int) -> void:
		var K := Rig.ramp(["17101f", "2b1d34", "453250", "6c5478"]); var pts := []; var low := []
		for i in 25:
			var u := i / 24.0; var x := u * W; var e := absf(u * 2 - 1); pts.append([x, -1.0 - pow(e, 5) * (20 if u > 0.5 else 11)]); low.push_front([x, 13.0 - pow(e, 4) * (26 if u > 0.5 else 18)])
		g.poly(pts + low, K, true, 0.5)
		for i in 24:
			var a: Array = pts[i]; var b: Array = pts[i + 1]; g.line(a[0], a[1] + 1, b[0], b[1] + 1, K[3], 1.6)
			if i > 2 and i < 21: g.line(a[0], a[1] + 6, b[0], b[1] + 6, Color("ffd93d"), 1.6); if i % 3 == 0: g.dot(a[0], a[1] + 8.5, 2, 2, Color("e8a317"))
		g.poly([[W - 5, -22], [W + 1, -27], [W + 9, -25], [W + 8, -19], [W + 2, -20], [W + 1, -8], [W - 4, -6]], Rig.ramp(["8c8ca4", "c9c9d6", "f4f4fc"]))
		for i in 3: g.line(W + 1, -16 + i * 4, W + 7, -16 + i * 4, Color("dcdce8"), 1.6)
		g.ell(1, -13, 3, 3, Chars.GOLD))

static func gondolier() -> void:
	A.sheet("gondolier", 48, 56, 2, Vector2(22, 52), func(g, f: int) -> void:
		var G := Rig.ramp(["2e7d3a", "4aa84c", "72cc5c", "b4ec88"])
		for s in [-1, 1]: g.ell(s * 5, -2, 4.6, 2.4, G)
		g.poly([[-7, -18], [7, -18], [8, -3], [-8, -3]], Rig.ramp(["c8c4d8", "ffffff"])); for k in 3: g.line(-7, -15 + k * 4, 7, -15 + k * 4, Color("d94141"), 1.8)
		g.limb(6, -15, 13, -10, 2.2, 2, G); g.limb(-6, -15, -11, -9, 2.2, 2, G); g.ell(0, -24, 11, 8, G)
		for s in [-4.6, 5.4]:
			g.ell(s, -30, 4.2, 4.2, G)
			if f: g.line(s - 2.4, -30, s + 2.4, -30, Rig.INK, 1.4)
			else: g.ell(s, -30, 2.8, 3, [Color.WHITE], false); g.ell(s + 0.9, -29.8, 1.4, 1.9, [Rig.INK], false)
		g.line(-4, -21, 6, -21, Rig.INK, 1.3); var H := Rig.ramp(["b88c3c", "e8c068", "fce4a0"])
		g.ell(0, -35, 14, 3, H); g.poly([[-7, -43], [7, -43], [8, -35], [-8, -35]], H); g.poly([[-7.6, -39], [7.6, -39], [8, -36], [-8, -36]], [Color("a82838"), Color("d94141")], false))

static func bridge() -> void: # podul Rialto în mic: 88 de unități lat, pilonii coboară în apă; originea (28, 4) = colțul zonei care lovește
	var im := Sc.img(180, 216); var P := Sc.col(["8a7460", "b49c80", "d8c4a4", "f0e0c4", "fff8e8"])
	for i in range(-28, 148):
		var u := maxf(0, 1 - pow((i - 60) / 88.0, 2)); var t := roundi(24 * (1 - u)); var far := absi(i - 60) > 68; var bot := 68 + (140 if far else 0)
		for y in range(t, bot):
			var v := 2; var yy := y - t
			if yy < 3: v = 4
			elif yy < 5: v = 0
			elif yy < 13: v = 1 if posmod(i, 8) < 2 or yy > 11 else 3  # balustrada
			elif yy < 15: v = 0
			else:
				var r := y / 9; v = 2 + (1 if Sc.hs((i + (4 if r % 2 else 0)) / 14, r) % 4 == 0 else 0)
				if y % 9 == 0 or posmod(i + (7 if r % 2 else 0), 14) == 0: v = 1
			Sc.setp(im, i + 28, y + 4, P[v])
	for k in 6: # prăvăliile cu arcade
		var x := 28 + 8 + k * 20
		for yy in 24:
			for xx in 13:
				if yy < 6 and Vector2(xx - 6, (yy - 6) * 1.1).length() > 6.5: continue
				Sc.setp(im, x + xx, 32 + yy, Color("3c2c48") if yy < 15 or k % 2 else Color("c05040") if yy % 4 < 2 else Color("e88068"))
				if xx == 0 or xx == 12 or (yy < 6 and Vector2(xx - 6, (yy - 6) * 1.1).length() > 5.4): Sc.setp(im, x + xx, 32 + yy, P[4])
		if k % 2 == 0: for xx in 7: for yy in 7: Sc.setp(im, x + 3 + xx, 38 + yy, Color("ffc860") if xx != 3 and yy != 3 else Color("8a5a3a"))
	for i in range(-8, 128):
		for y in 4: Sc.setp(im, i + 28, 66 + y, P[0] if y > 1 else P[1])
	Sc.outline(im, Rig.INK); im.save_png("res://assets/sprites/pod.png")

static func things() -> void: # butoi, tufiș, stâncă, lampion, rachetă, nor; celule de 80x64, colțul din stânga sus al obiectului la (16, 16)
	A.sheet("calatorii", 80, 64, 6, Vector2(16, 16), _thing)
static func _thing(g, f: int) -> void:
	match f:
		0:
			var W := Rig.ramp(["5e3420", "8c5434", "b87848", "dca468"]); g.poly([[2, 0], [22, 0], [25, 12], [22, 24], [2, 24], [-1, 12]], W)
			for x in [6, 12, 18]: g.line(x, 1, x, 23, W[0], 1)
			for y in [4, 18]: g.poly([[0, y], [24, y], [24, y + 3.4], [0, y + 3.4]], Rig.ramp(["5a6076", "8c94a8", "ccd2e0"]), false)
		1:
			var G := Rig.ramp(["2c5428", "4a7c34", "74a848", "acd468"])
			for q in [[7, 14, 8], [21, 14, 8], [14, 9, 9]]: g.ell(q[0], q[1], q[2], q[2] * 0.95, G)
			g.poly([[-1, 15], [29, 15], [27, 22], [1, 22]], G, false)
			for q in [[0, 9, -6, 4], [8, 2, 4, -6], [15, 0, 16, -9], [22, 4, 27, -3], [28, 11, 35, 7], [8, 13, 3, 9], [19, 12, 23, 6], [13, 18, 12, 11]]: g.poly([[q[0] - 1.6, q[1] + 1], [q[0] + 1.6, q[1] + 1], [q[2], q[3]]], [Color("fff4e0")])
		2:
			var R := Rig.ramp(["6c3420", "a05a34", "cc8450", "f0b07c"]); g.poly([[-2, 30], [0, 16], [5, 4], [15, -1], [26, 2], [34, 12], [38, 30]], R, true); g.poly([[3, 15], [8, 5], [15, 1], [18, 8], [12, 16]], [R[2], R[3]], false); g.poly([[20, 29], [22, 17], [31, 13], [36, 29]], [R[0], R[1]], false)
			g.line(18, 9, 21, 18, R[0], 1.4); g.line(11, 17, 7, 25, R[0], 1.4)
		3:
			g.line(12, -8, 12, 0, Color("5e3a22"), 2); g.ell(12, 14, 14, 12, Rig.ramp(["94202c", "d93c3c", "ff6c50", "ffb488"])); for x in [5, 12, 19]: g.line(x, 4, x, 24, Color("a8283a"), 1)
			for y in [1, 24]: g.poly([[6, y], [18, y], [18, y + 3.4], [6, y + 3.4]], Chars.GOLD)
			for x in [9, 12, 15]: g.line(x, 28, x, 36, Color("ffd93d"), 1)
		4:
			g.line(14, 10, 14, 44, Color("8a5a3a"), 2); g.poly([[1, 7], [13, 7], [13, 27], [1, 27]], Rig.ramp(["94202c", "d93c3c", "ff7c60"])); g.poly([[1, 12], [13, 12], [13, 16], [1, 16]], Chars.GOLD, false); g.poly([[1, 21], [13, 21], [13, 23], [1, 23]], Chars.GOLD, false); g.poly([[-2, 8], [7, -7], [16, 8]], Chars.GOLD)
		5:
			var C := Rig.ramp(["342a52", "54497a", "7a6ea4", "a89cc8"])
			for q in [[12, 16, 15], [44, 16, 14], [29, 8, 17], [28, 20, 13]]: g.ell(q[0], q[1], q[2], q[2] * 0.82, C, false)
			g.ell(20, 14, 3, 3.4, [Color.WHITE], false); g.ell(36, 14, 3, 3.4, [Color.WHITE], false); g.ell(20, 15, 1.4, 1.8, [Rig.INK], false); g.ell(36, 15, 1.4, 1.8, [Rig.INK], false); g.line(15, 9, 24, 12, Rig.INK, 2); g.line(41, 9, 32, 12, Rig.INK, 2); g.line(24, 22, 32, 22, Rig.INK, 2)

static func crane() -> void: # cocorul, privește spre stânga; corpul la (36, 30)
	A.sheet("cocor", 84, 64, 6, Vector2(38, 32), func(g, f: int) -> void:
		var W := Rig.ramp(["a8a8c0", "dcdcec", "ffffff"]); var K := Rig.ramp(["241c30", "4a3e5c"]); var u := cos(TAU * f / 6.0)
		g.poly([[2, -2], [18, -2], [24, -u * 18 - 3], [14, -u * 24 - 2], [6, -u * 12]], [W[0], W[1]]); g.line(14, 2, 32, 4, Color("3c3048"), 2); g.line(13, 4, 31, 7, Color("3c3048"), 2)
		g.ell(6, 0, 13, 6, W); g.chain([[-5, -1, 3.4], [-15, -4, 2.4], [-23, -2, 2.2]], W); g.ell(-25, -3, 4, 3.4, W); g.ell(-25, -5.6, 3, 1.6, [Color("d94141")], false); g.poly([[-28, -4], [-39, -1], [-28, -0.6]], Rig.ramp(["c87818", "ffc04a"])); g.dot(-27, -4, 1.6, 1.6, Rig.INK)
		g.poly([[-4, -2], [12, -3], [20, -u * 20], [8, -u * 27], [0, -u * 13]], W); g.poly([[20, -u * 20], [8, -u * 27], [7, -u * 22], [17, -u * 15]], K, false); g.poly([[14, -3], [22, -2], [20, 4], [12, 4]], K))

static func wave() -> void: # valul care te aruncă în sus; 26 unități lat
	A.sheet("val", 72, 48, 6, Vector2(8, 32), func(g, f: int) -> void:
		var C := ["2c6cb8", "4a9ce4", "7cc8f8", "c4ecff"]
		for i in 56:
			var h := roundf(sin(i / 56.0 * PI) * 24 + sin(f * TAU / 6 + i * 0.35) * 3); if h < 1: continue
			for y in int(h) + 8:
				var c: int = 3 if y < 3 else (2 if y < 7 else (1 if posmod(i + y * 2 + f * 4, 17) > 2 else 2)); g.dot(i, -h + y, 1, 1, Color(C[c]) if y > 1 else Color.WHITE))

static func kite() -> void: # dragon de hârtie; 0 roșu, 1 verde
	A.sheet("zmeu", 72, 52, 2, Vector2(36, 26), func(g, f: int) -> void:
		var U := Rig.ramp([["9c2430", "d94141", "f47058"], ["24786c", "3fb59a", "78dcc0"]][f]); var D := Rig.ramp([["d0603c", "ff8c5a", "ffb888"], ["5cb8a0", "8fe0c8", "c8f8e8"]][f])
		g.poly([[0, -20], [31, 0], [-31, 0]], U); g.poly([[-31, 0], [31, 0], [0, 20]], D, false); g.line(-30, 0, 30, 0, Color("ffd93d"), 2); g.line(0, -18, 0, 18, Color("ffd93d"), 2)
		for s in [-9, 9]: g.ell(s, -5, 5, 5.4, [Color.WHITE]); g.ell(s + 1.4, -4.4, 2.2, 3, [Rig.INK], false); g.line(s * 1.6, -13, s * 0.5, -10, Rig.INK, 2)
		g.poly([[-9, 5], [9, 5], [5, 12], [-5, 12]], [Color("5c1c2c")]); for s in [-6, 0, 6]: g.poly([[s - 2, 5], [s + 2, 5], [s, 8.6]], [Color.WHITE], false)
		for s in [-1, 1]: g.poly([[s * 10, -14], [s * 15, -11], [s * 17, -22]], Chars.GOLD))

static func snow() -> void:
	A.sheet("brad_mic", 28, 32, 1, Vector2(14, 30), func(g, _f: int) -> void:
		var P := Rig.ramp(["1c4c40", "2c7458", "48a070", "9cd8b0"]); g.line(0, -5, 0, 0, Color("6c4428"), 3); g.poly([[-10, -4], [0, -16], [10, -4]], P); g.poly([[-8, -11], [0, -22], [8, -11]], P); g.poly([[-5.6, -18], [0, -28], [5.6, -18]], P); g.poly([[-4, -22], [0, -28], [4, -22]], [Color.WHITE], false))
	A.sheet("schiuri", 36, 24, 1, Vector2(18, 12), func(g, _f: int) -> void:
		g.chain([[-15, -9, 1.6], [-12, -5, 1.6], [15, -4, 1.6]], Rig.ramp(["94202c", "e04848", "ff9080"])); g.chain([[-15, 3, 1.6], [-12, 7, 1.6], [15, 8, 1.6]], Rig.ramp(["24508c", "3f7ad9", "8cb8f8"])))
	A.sheet("semn_avalansa", 48, 76, 1, Vector2(24, 72), func(g, _f: int) -> void:
		g.poly([[-3, -36], [3, -36], [3, 0], [-3, 0]], Rig.ramp(["4c2c1c", "7c5034", "a87450"])); g.poly([[0, -66], [20, -32], [-20, -32]], Chars.GOLD); g.poly([[0, -56], [12, -36], [-12, -36]], [Color("fff4b8")], false); g.poly([[-2.4, -53], [2.4, -53], [1.4, -43], [-1.4, -43]], [Rig.INK], false); g.dot(-1.6, -41, 3.4, 3.4, Rig.INK); g.ell(0, -67, 5, 2.4, [Color("dcebfa"), Color.WHITE], false); g.ell(0, 0, 9, 3, [Color("dcebfa"), Color.WHITE]))
	A.sheet("gard", 68, 92, 1, Vector2(8, 88), func(g, _f: int) -> void:
		var W := Rig.ramp(["5c3822", "8c5a38", "b47c50", "dcac78"])
		for y in [-64, -40, -16]: g.poly([[-6, y], [52, y], [52, y + 8], [-6, y + 8]], W)
		for i in 3: var x := i * 18 + 5.0; g.poly([[x - 5, -78], [x, -84], [x + 5, -78], [x + 5, 0], [x - 5, 0]], W); g.ell(x, -81, 7, 4, [Color("dcebfa"), Color.WHITE]); g.ell(x, -62, 1.6, 1.6, [Color("3c2418")], false); g.ell(x, -14, 1.6, 1.6, [Color("3c2418")], false)
		for i in 2: g.ell(14 + i * 18, -64, 8, 2.4, [Color("dcebfa"), Color.WHITE], false))
	A.sheet("om_zapada", 64, 92, 1, Vector2(28, 86), func(g, _f: int) -> void:
		var S := Rig.ramp(["8ca8d4", "c4d8f0", "f0f8ff", "ffffff"]); g.line(-16, -28, -27, -40, Color("5e3a22"), 2); g.line(16, -28, 27, -38, Color("5e3a22"), 2); g.ell(0, -15, 20, 18, S); g.ell(0, -44, 15, 14, S)
		g.poly([[-14, -35], [14, -35], [13, -28], [-13, -28]], Rig.ramp(["94202c", "d94141", "f47058"])); g.poly([[5, -30], [12, -30], [13, -14], [6, -14]], Rig.ramp(["94202c", "d94141", "f47058"]))
		for y in [-22, -12]: g.ell(0, y, 2, 2, [Rig.INK], false)
		for x in [-5, 6]: g.ell(x, -48, 2, 2.6, [Rig.INK], false)
		g.poly([[1, -45], [17, -41], [1, -40]], Rig.ramp(["d06810", "ff9830"])); for q in [[-5, -38], [-2, -36.6], [2, -36.4], [5, -37.4]]: g.dot(q[0], q[1], 1.6, 1.6, Rig.INK))

static func duo() -> void:
	A.sheet("raft", 112, 40, 1, Vector2(8, 8), func(g, _f: int) -> void: # 3 dale
		var W := Rig.ramp(["6c4026", "a06c40", "cc9860", "f0cc94"])
		for x in [8, 76]: g.poly([[x, 14], [x + 12, 14], [x + 8, 27], [x + 4, 27]], Chars.GOLD)
		g.poly([[-2, 1], [98, 1], [98, 16], [-2, 16]], [W[2]], true); for x in 100: g.dot(x - 2, 1, 1, 3, W[3]); g.dot(x - 2, 13, 1, 3, W[0]); if x % 11 > 3: g.dot(x - 2, 8 + x / 11 % 2, 1, 1, W[1])
		for x in [31, 63]: g.line(x, 2, x, 15, W[0], 1.6)
		for x in [3, 28, 36, 60, 68, 92]: g.dot(x, 7, 2, 2, W[0]))
	A.sheet("poarta", 52, 40, 1, Vector2(10, 8), func(g, _f: int) -> void: # grinda de sus; colțul dalei la origine
		var S := Rig.ramp(["5c5078", "8c80ac", "bcb0d4", "ece4f8"])
		g.poly([[-6, -2], [38, -2], [38, 22], [-6, 22]], [S[1]]); g.poly([[-8, -4], [40, -4], [40, 2], [-8, 2]], [S[2]]); g.line(-8, -4, 40, -4, S[3], 2); g.poly([[-8, 18], [40, 18], [40, 23], [-8, 23]], [S[0]]); for x in [-3, 33]: g.ell(x, 10, 2, 2, Chars.GOLD)
		g.ell(16, 10, 8, 8, [Rig.INK]))
	A.sheet("cristal", 48, 48, 2, Vector2(24, 24), func(g, f: int) -> void:
		var C := Rig.ramp([["4b2a9a", "7a58c8", "a88cf0", "e8dcff"], ["d08810", "ffc42c", "ffe470", "fffce0"]][f]); g.poly([[0, -15], [11, -5], [0, 15], [-11, -5]], [C[1]]); g.poly([[0, -15], [-11, -5], [-4, -4]], [C[3]], false); g.poly([[0, -15], [-4, -4], [4, -4]], [C[2]], false); g.poly([[-11, -5], [-4, -4], [0, 15]], [C[2]], false); g.poly([[11, -5], [4, -4], [0, 15]], [C[0]], false); g.dot(-5, -8, 2, 4, Color.WHITE))

static func fish() -> void:
	A.sheet("peste", 40, 32, 4, Vector2(20, 16), func(g, f: int) -> void:
		var u := sin(TAU * f / 4.0) * 3; var F := Rig.ramp(["c86010", "ff9a20", "ffd040", "fff4a8"]); g.poly([[-7, 0], [-16, -8 + u], [-13, u * 0.6], [-16, 8 + u]], F); g.poly([[-4, -6], [4, -11], [6, -5]], F); g.poly([[-1, 5], [4, 10], [5, 4]], F); g.ell(2, 0, 11, 7, F); for x in [-2, 2]: g.line(x, -3, x - 1, 3, F[1], 1); g.ell(8, -1.6, 2.2, 2.4, [Color.WHITE], false); g.dot(8, -2, 2, 2.4, Rig.INK))
	A.sheet("galeata", 56, 44, 2, Vector2(8, 10), func(g, f: int) -> void: # 20 x 15 unități
		var W := Rig.ramp(["6c3c20", "a06438", "c88c54", "ecbc84"]); g.poly([[0, 2], [40, 2], [36, 29], [4, 29]], W); for x in [9, 16, 24, 31]: g.line(x, 4, x + (20 - x) * 0.08, 28, W[0], 1)
		var c: Array = [["c89010", "ffd93d", "fff0a0"], ["48a890", "8fe0c8", "d0fff0"]][f]; g.poly([[1, 11], [39, 11], [38, 17], [2, 17]], Rig.ramp(c), false); g.ell(20, 2, 20, 4, Rig.ramp(["3c84cc", "8fd3ff", "dcf4ff"])))

## camera secretă: zid întunecat cu două ferestre boltite prin care se vede lumea de afară
static func room() -> void:
	Sc.tiles("_secret", ["2e2348", "463a6a", "5e5088", "7868a4", "9484c0"], ["3c3060", "5c4e88", "7c6cac", "a494d0", "d0c4f0"], ["2e2348", "574a80", "6a5a96", "8a78b8", "ac9cd8"])
	var im := Sc.img(640, 360); var B := Sc.col(["17102c", "221a40", "2c2250", "362a5e", "44366e"]); var F := Sc.col(["463a6a", "7868a4", "9c8ccc", "c8bce8"])
	var inside := func(x: int, y: int, g: int) -> bool:
		for c in [184, 456]:
			var dx := absf(x + 0.5 - c); var hw := 60.0 + g
			if dx > hw or y < 76 - g or y >= 216 + g: continue
			if y >= 120 or pow(dx / hw, 2) + pow((120 - y) / (44.0 + g), 2) <= 1: return true
		return false
	for y in 360:
		for x in 640:
			if inside.call(x, y, 0):
				for c in [184, 456]: if absi(x - c) < 2 or (absi(y - 128) < 2 and absi(x - c) < 61): im.set_pixel(x, y, F[1] if x < c and y < 128 else F[0])
				continue
			if inside.call(x, y, 8): im.set_pixel(x, y, F[0] if inside.call(x, y, 2) else (F[3] if not inside.call(x, y, 7) else (F[1] if (y / 14 + x / 20) % 3 else F[2]))); continue
			var r := y / 24; var bx := x + (28 if r % 2 else 0); var h := Sc.hs(bx / 56, r) % 7; var v := 2 if h > 2 else (1 if h else 3); var yy := y % 24; var xx := bx % 56
			if yy < 2 or xx < 2: v = 0
			elif yy == 2: v += 1
			elif yy > 21: v = maxi(1, v - 1)
			elif Sc.hs(x / 2, y / 2) % 23 == 0: v = maxi(1, v - 1)
			im.set_pixel(x, y, B[mini(v, 4)])
	for c in [184, 456]: for y in 8: for x in range(c - 74, c + 74): im.set_pixel(x, 220 + y, F[3] if y < 2 else (F[1] if y < 6 else F[0]))
	im.save_png("res://assets/bg/camera.png")
