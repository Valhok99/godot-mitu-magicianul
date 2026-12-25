extends RefCounted
## Trolul și leul chinezesc. Privesc spre stânga; jocul îi oglindește când se întorc.
const Rig := preload("res://tools/rig.gd")
const Sc := preload("res://tools/scenery.gd")
const Chars := preload("res://tools/chars.gd")
const TW := 184
const TH := 176
const LW := 200
const LH := 148

static func build() -> void: troll(); shield(); lion()

# ---------------------------------------------------------------- trolul: coloane 0-7 mers, 8 ridică bolovanul, 9 după aruncare, 10 săritură, 11 face cu mâna
# rânduri: calm, furios, ochi închiși, de piatră
static func troll() -> void:
	var im := Sc.img(TW * 12, TH * 4)
	for e in 3:
		for f in 12:
			var p: Image = _troll(f, e).image(); im.blit_rect(p, Rect2i(0, 0, TW, TH), Vector2i(f * TW, e * TH))
			if e == 2 and f == 0:
				var s: Image = p.duplicate(); var R := Sc.col(["2b2440", "4c4664", "6a6484", "8a84a2", "aea8c2", "d8d4e6"])
				for y in TH:
					for x in TW:
						var c := p.get_pixel(x, y)
						if c.a > 0.5: s.set_pixel(x, y, R[clampi(int(c.get_luminance() * 6.2 + Sc.rf(x >> 1, y >> 1) * 0.5), 0, 5)])
				im.blit_rect(s, Rect2i(0, 0, TW, TH), Vector2i(0, 3 * TH))
	im.save_png("res://assets/sprites/trol.png")

static func _troll(f: int, e: int):
	var g := Rig.new(TW, TH, Vector2(TW / 2.0, TH - 6))
	var S := Rig.ramp(["3f6238", "5c8450", "82aa6c", "b0d48c"]); var SD := Rig.ramp(["34523a", "4a6c46", "648a58"]); var BL := Rig.ramp(["7c9c60", "a4c480", "cce4a0", "e8f8c4"])
	var F := Rig.ramp(["4a2a1c", "6e4028", "94603a", "bc8852"]); var FD := Rig.ramp(["3a2018", "5a3424", "7a4a30"]); var B := Rig.ramp(["b8a88c", "ece0c4", "fffaec"]); var M := Rig.ramp(["2c4a24", "44682c", "6a8f3a", "98bc50"])
	var air := f == 10; var up := f == 8; var a := TAU * f / 8.0 if f < 8 else 0.0
	var bob := absf(sin(a)) * -2.4 if f < 8 else (-3.0 if air else 0.0); var st := sin(a) * 6.0
	# brațul din spate cu bâta (sau cu bolovanul deasupra capului)
	if up:
		g.poly([[-26, -128], [-18, -148], [2, -160], [22, -154], [32, -138], [26, -122], [-12, -119]], Rig.ramp(["46405e", "6a6484", "918aaa", "d0cae0"])); g.ell(-6, -138, 5, 3.4, [Color("46405e")], false); g.ell(14, -132, 4, 3, [Color("46405e")], false); g.line(-14, -148, 0, -154, Color("ece8f8"), 1.6)
		g.chain([[34, -62, 11], [54, -88, 9.5], [27, -122, 8.5]], SD)
		g.chain([[-34, -62, 11], [-58, -88, 9.5], [-28, -122, 8.5]], S)
	else:
		var sw := -14.0 if f == 9 else st * 0.5
		g.chain([[48 + sw * 0.4, -34 + bob, 5.4], [54 + sw, -74 + bob, 8], [55 + sw, -108 + bob, 11.5], [54 + sw, -120 + bob, 10]], F)
		for q in [[48, -112], [62, -106], [52, -92], [60, -122]]: g.poly([[q[0] + sw - 3, q[1] + bob + 3], [q[0] + sw + (7 if q[0] > 55 else -7), q[1] + bob - 1], [q[0] + sw + 3, q[1] + bob - 3]], B)
		g.chain([[36, -64 + bob, 11], [50 + sw * 0.5, -54 + bob, 9.5], [50 + sw * 0.5, -40 + bob, 8.5]], SD)
	# picioare
	for s in [1, -1]:
		var x: float = s * 17.0 + st * s * 0.5; var ly: float = maxf(0, s * sin(a)) * -5.0 + (-6.0 if air else 0.0)
		g.limb(s * 16, -30 + bob, x, -10 + ly, 12, 11, SD if s > 0 else S); g.ell(x - 4, -5 + ly, 16, 7, FD if s > 0 else F)
		for k in 3: g.ell(x - 15 + k * 5.4, -2.6 + ly, 2.6, 2.4, B, false)
	# trup, burtă, vestă de blană, curea
	g.ell(0, -50 + bob, 43, 31, S); g.ell(-6, -46 + bob, 26, 23, BL, false); g.ell(-7, -38 + bob, 2.4, 1.8, [BL[0]], false)
	for s in [-1, 1]:
		g.poly([[s * 18, -78 + bob], [s * 36, -72 + bob], [s * 45, -48 + bob], [s * 40, -28 + bob], [s * 30, -30 + bob], [s * 25, -52 + bob]], F)
		for k in 6: g.line(s * (29 + k % 3 * 5), -66 + k * 6 + bob, s * (27 + k % 3 * 5), -61 + k * 6 + bob, F[0], 1.6); g.line(s * (32 + k % 2 * 6), -64 + k * 6 + bob, s * (31 + k % 2 * 6), -61 + k * 6 + bob, F[3], 1.2)
	g.chain([[-37, -30 + bob, 5], [-12, -23 + bob, 5.6], [14, -23 + bob, 5.6], [37, -30 + bob, 5]], FD); g.poly([[-14, -31 + bob], [0, -31 + bob], [0, -18 + bob], [-14, -18 + bob]], Chars.GOLD); g.poly([[-10, -27 + bob], [-4, -27 + bob], [-4, -22 + bob], [-10, -22 + bob]], FD, false)
	for x in [-26, 18, 28]: g.poly([[x - 5, -24 + bob], [x + 5, -24 + bob], [x + 1, -12 + bob]], F)
	# cap lat: urechi, coarne, păr de mușchi
	var h := -90.0 + bob + (2.0 if up else 0.0)
	for s in [-1, 1]:
		g.poly([[s * 32 - 4, h - 7], [s * 51 - 4, h - 11], [s * 47 - 4, h + 3], [s * 34 - 4, h + 8]], S); g.poly([[s * 35 - 4, h - 4], [s * 46 - 4, h - 7], [s * 42 - 4, h + 2]], [Color("c88c80")], false)
		g.chain([[s * 22 - 4, h - 15, 5], [s * 27 - 4, h - 25, 3.8], [s * 23 - 4, h - 34, 1.2]], B)
	g.ell(-4, h, 37, 21, S); g.ell(-6, h + 11, 33, 13, S, false)
	for k in 9: var x := -22.0 + k * 4.4; g.poly([[x - 4, h - 17 + absf(k - 4) * 0.7], [x - 3 + sin(k * 2.0) * 5, h - 29 - (k % 3) * 3], [x + 4, h - 17 + absf(k - 4) * 0.7]], M, k % 2 == 0)
	g.ell(-4, h - 17, 21, 5, M, false)
	# ochi
	for s in [-1, 1]:
		var x: float = -8 + s * 14
		g.ell(x, h - 2, 9, 7.4, [SD[1]], false)
		if e == 2: g.ell(x, h - 1.4, 7, 5.6, S, false); g.line(x - 7, h, x + 6, h, Rig.INK, 1.8)
		else:
			g.ell(x, h - 1.4, 7, 5.8, [Color("fff6d8")], false); g.ell(x - 1.6, h - 1, 4.0, 4.6, [Color("ff3b3b") if e == 1 else Color("ffc82e")], false); g.ell(x - 2, h - 1, 1.7, 3.0, [Rig.INK], false); g.dot(x - 0.6, h - 4.4, 2, 2, Color.WHITE)
		if e == 1: g.limb(x - s * 7, h - 5, x + s * 8, h - 13, 3, 2.6, M)
		else: g.limb(x - s * 7, h - 10, x + s * 8, h - 9.4, 2.8, 2.4, M)
	# gură cu colți, nas
	var wave := f == 11; var op := 7.0 if up or air or wave else (3.0 if e == 1 else 0.0)
	g.poly([[-32, h + 11], [22, h + 11], [17, h + 15 + op], [-6, h + 17 + op], [-27, h + 15 + op]], [Color("4a1a2a")], false)
	if op > 3: g.ell(-6, h + 15 + op * 0.6, 12, 3.4, [Color("d9506c")], false)
	for x in [-20, -13, 4, 11]: g.poly([[x - 2.6, h + 11], [x + 2.6, h + 11], [x, h + 15]], B, false)
	for x in [-28, 18]: g.poly([[x - 4, h + 16], [x + 4, h + 16], [x + (1 if x > 0 else -1), h + 3]], B)
	g.ell(-9, h + 6, 9, 6.6, SD); g.ell(-11, h + 4, 5, 3, [S[3]], false); g.dot(-15, h + 9, 2.4, 2, Color("2c3c28")); g.dot(-6, h + 9, 2.4, 2, Color("2c3c28"))
	for q in [[18, 5], [24, 1], [-34, 3]]: g.ell(q[0], h + q[1], 1.8, 1.6, [S[0]], false)
	# brațul din față (ține scutul, desenat separat)
	if wave:
		g.chain([[-34, -64, 11.5], [-60, -78, 10], [-66, -108, 9]], S); g.ell(-66, -118, 10, 9, S)
		for k in 4: g.limb(-73 + k * 5, -124, -78 + k * 8, -135 - (k % 3) * 1.5, 3.4, 2.8, S)
	elif not up: g.chain([[-34, -64 + bob, 11.5], [-46, -50 + bob, 10], [-48, -36 + bob, 9.5]], S); for k in 3: g.ell(-54 + k * 5, -29 + bob, 3, 3.4, S)
	g.outline(); return g

static func shield() -> void:
	var im := Sc.img(80 * 4, 80); var W := Rig.ramp(["6a3c22", "94603a", "bc8450", "e0b078"])
	for v in 4:
		var g := Rig.new(80, 80, Vector2(40, 40)); g.ell(0, 0, 33, 33, Rig.ramp(["46405e", "6a6484", "9c94b4", "d8d0ea"])); g.ell(0, 0, 27, 27, W)
		for x in [-18, -9, 0, 9, 18]: var hh := sqrt(27.0 * 27 - x * x) - 1; g.line(x, -hh, x, hh, W[0], 1.4)
		for q in [[-13, -8], [5, 12], [14, -12], [-5, 14]]: g.line(q[0], q[1], q[0], q[1] + 5, W[0])
		for k in 8: g.ell(cos(k * TAU / 8 + 0.4) * 30, sin(k * TAU / 8 + 0.4) * 30, 2.2, 2.2, Chars.GOLD, false)
		g.ell(0, 0, 10, 10, Rig.ramp(["46405e", "8a84a2", "c8c0dc", "ffffff"]))
		var cr := [[], [[-24, -12, -14, -8], [-14, -8, -12, 2]], [[8, 6, 13, 16], [13, 16, 22, 18], [16, -22, 14, -10]], [[-22, 14, -10, 12], [-10, 12, -8, 24], [-4, -26, 2, -14], [22, -4, 12, 0]]]
		for k in v + 1: for q in cr[k]: g.line(q[0], q[1], q[2], q[3], Color("2b1420"), 2.4); g.line(q[0] + 1, q[1] + 2, q[2] + 1, q[3] + 2, W[3])
		if v == 3: g.poly([[34, -20], [16, -27], [26, -14], [20, -6], [34, -2]], [Color(0, 0, 0, 0)], false)
		g.outline(); Sc.put(im, g, v * 80, 0)
	im.save_png("res://assets/sprites/scut.png")

# ---------------------------------------------------------------- leul: coloane 0-7 mers, 8-11 fugă, 12-13 pândă, 14 săritură, 15-16 gură deschisă, 17-18 îmblânzit
# rânduri: calm, furios, ochi închiși
static func lion() -> void:
	var im := Sc.img(LW * 19, LH * 3)
	for e in 3: for f in 19: im.blit_rect(_lion(f, e).image(), Rect2i(0, 0, LW, LH), Vector2i(f * LW, e * LH))
	im.save_png("res://assets/sprites/leu.png")

static func _lion(f: int, e: int):
	var g := Rig.new(LW, LH, Vector2(LW / 2.0, LH - 6))
	var R := Rig.ramp(["8c1828", "c82834", "f04840", "ff8c68"]); var Y := Rig.ramp(["c07818", "f0a828", "ffd848", "fff4a8"]); var W := Rig.ramp(["b0a4c4", "e4dcec", "ffffff"]); var O := Rig.ramp(["b84c18", "f07c28", "ffb050"]); var V := Rig.ramp(["1f6a3c", "38a04c", "74d468"])
	var run := f >= 8 and f < 12; var crouch := f in [12, 13]; var air := f == 14; var rear := f in [15, 16]; var tame := f >= 17
	var a := TAU * f / 8.0 if f < 8 else (TAU * (f - 8) / 4.0 if run else (PI * (f % 2)))
	var bob := absf(sin(a)) * -2.0 if f < 8 or run else (6.0 if crouch else (sin(a) * 1.5 if tame else 0.0)); var st := 13.0 if run else 5.0
	# coada pufoasă
	var tw := sin(a) * 4
	g.chain([[52, -46 + bob, 5], [62, -54 + tw + bob, 5]], R); for k in 6: g.ell(68 + cos(k * 1.05) * 6, -60 + tw + sin(k * 1.05) * 6 + bob, 5.6, 5.6, W if k % 2 else Y)
	g.ell(68, -60 + tw + bob, 5, 5, O, false)
	# picioarele dansatorilor: pantaloni galbeni pufoși și labe roșii
	for q in [[44, PI, 1], [-14, 0, 1], [32, 0, 0], [-28, PI, 0]]:
		var s := sin(a + q[1]) * st; var x: float = q[0] + s * 0.4; var fx: float = q[0] + s; var ly := maxf(0, cos(a + q[1])) * (-5.0 if run else -2.5) if f < 12 else 0.0
		if air: fx = q[0] + (12 if q[0] > 0 else -12); ly = -7
		if tame and q[0] > 0: fx = q[0] - 8
		var C: Array = Y if q[2] == 0 else Rig.ramp(["a06014", "d08c20", "f0b838"])
		g.limb(x, -28 + bob, fx, -10 + ly, 10, 8, C)
		for k in 3: g.poly([[lerpf(x, fx, k / 3.0) - 9, -25 + k * 6 + ly], [lerpf(x, fx, k / 3.0) + 9, -25 + k * 6 + ly], [lerpf(x, fx, k / 3.0) + 4, -19 + k * 6 + ly], [lerpf(x, fx, k / 3.0), -22 + k * 6 + ly], [lerpf(x, fx, k / 3.0) - 5, -18 + k * 6 + ly]], O if k == 1 else W, false)
		g.ell(fx - 3, -5 + ly, 11, 6, R); for k in 3: g.ell(fx - 11 + k * 4.4, -2 + ly, 1.9, 2.2, W, false)
	# trupul de pânză roșie cu solzi aurii și blană
	var lift := -10.0 if rear else 0.0; var sit := 9.0 if tame else 0.0; var pts := []
	for k in 8: pts.append([-20 + k * 10.6, -48 + bob * (1 if k > 1 else 0.6) + lift * (1 - k / 7.0) + sit * k / 7.0 + sin(a + k * 0.8) * 1.6, 19.0 - k * 0.7])
	g.chain(pts, R)
	for k in 7:
		var q: Array = pts[k]; var q1: Array = pts[k + 1]
		for r in 3:
			var x: float = q[0] + 5 + (r % 2) * 5; var y: float = q[1] - 9 + r * 8
			g.ell(x, y, 4.2, 3.6, [Y[1]], false); g.ell(x, y - 1.6, 4.2, 3.2, [R[2] if r < 2 else R[1]], false)
		g.poly([[q[0] - 1, q[1] - q[2] + 3], [q[0] + 3, q[1] - q[2] - 8], [q[0] + 7, q[1] - q[2] - 3], [q[0] + 10, q1[1] - q1[2] - 9], [q1[0] + 2, q1[1] - q1[2] + 3]], W if k % 2 else O)
		g.poly([[q[0], q[1] + q[2] - 4], [q1[0] + 1, q1[1] + q1[2] - 4], [q[0] + 9, q[1] + q[2] + 6], [q[0] + 5, q[1] + q[2] + 1], [q[0] + 1, q[1] + q[2] + 7]], W if k % 2 == 0 else Y)
	# capul mare: coamă, obraji, frunte cu oglindă și corn
	var hx := -34.0 - (5 if run or air else 0); var hy := -58.0 + bob * 0.8 + (-12 if rear else (6 if crouch else 0)) + (3 if tame else 0)
	var open := 11.0 if rear else (8.0 if air or run else (5.0 if crouch else (1.5 if tame else 2.5 + sin(a) * 2)))
	for k in 18:
		var an := k * TAU / 18; var rr := 32.0 + sin(a + k * 1.7) * 1.4
		g.ell(hx + cos(an) * rr, hy + 2 + sin(an) * rr * 0.92, 8.4, 8.0, [W, O, Y][k % 3])
	# falca de jos și barba
	for k in 6: g.poly([[hx - 21 + k * 7, hy + 20 + open], [hx - 13 + k * 7, hy + 20 + open], [hx - 17 + k * 7, hy + 35 + open + (k % 2) * 4 - absf(k - 2.5) * 2]], W)
	g.ell(hx, hy + 17 + open, 23, 9, R); g.poly([[hx - 21, hy + 10], [hx + 21, hy + 10], [hx + 19, hy + 17 + open], [hx - 19, hy + 17 + open]], [Color("5a1424")], false)
	g.ell(hx, hy + 17 + open, 11, 4, Rig.ramp(["c83858", "ff7c94"]), false); g.limb(hx - 20, hy + 20 + open, hx + 20, hy + 20 + open, 2.6, 2.6, Y, false)
	for k in 5: g.poly([[hx - 16 + k * 7, hy + 18 + open], [hx - 11 + k * 7, hy + 18 + open], [hx - 13.5 + k * 7, hy + 13 + open]], [Color.WHITE], false)
	g.ell(hx, hy - 1, 29, 21, R)
	g.chain([[hx - 25, hy + 11, 4], [hx - 9, hy + 13, 4.4], [hx + 9, hy + 13, 4.4], [hx + 25, hy + 11, 4]], Y); for k in 6: g.poly([[hx - 20 + k * 7, hy + 16], [hx - 15 + k * 7, hy + 16], [hx - 17.5 + k * 7, hy + 21]], [Color.WHITE], false)
	g.chain([[hx - 21, hy - 15, 2.6], [hx, hy - 19, 3], [hx + 21, hy - 15, 2.6]], Y, false); g.chain([[hx - 19, hy - 11.6, 1.6], [hx, hy - 15, 1.6], [hx + 19, hy - 11.6, 1.6]], V, false)
	g.chain([[hx, hy - 20, 5], [hx + 1, hy - 30, 3.6], [hx + 5, hy - 38, 1.2]], Y)
	g.ell(hx, hy - 12, 6.6, 6, Y); g.ell(hx, hy - 12, 4.4, 4, Rig.ramp(["5ca8e0", "a8e0ff", "ffffff"]), false); g.dot(hx - 2.4, hy - 14.6, 2, 2, Color.WHITE)
	for s in [-1, 1]:
		g.ell(hx + s * 20, hy + 7, 5.6, 4.2, Y, false); g.ell(hx + s * 20, hy + 7, 2.4, 1.8, [O[1]], false)
		var x: float = hx + s * 13; g.ell(x, hy - 1, 9.4, 8, W)
		if e == 2 or tame:
			g.ell(x, hy - 1, 8.6, 7.2, Y, false)
			if tame: g.chain([[x - 5, hy + 1, 1], [x, hy - 2.4, 1], [x + 5, hy + 1, 1]], [Rig.INK], false)
			else: g.line(x - 7, hy + 2, x + 6, hy + 2, Rig.INK, 1.8)
		else:
			var px: float = x - 2.4; g.ell(px, hy - 0.6, 5, 5.4, [Color("ff3b3b") if e == 1 else Color("3fae5a")], false); g.ell(px - 0.4, hy - 0.6, 2.6, 3.8, [Rig.INK], false); g.dot(px + 0.4, hy - 4, 2.4, 2.4, Color.WHITE)
			g.poly([[x - 9, hy - 6 + (3 if e == 1 and s < 0 else 0)], [x + 9, hy - 6 + (3 if e == 1 and s > 0 else 0) * -0.0], [x + 7, hy - 9], [x - 7, hy - 9]], Y, false)
		for k in 4: g.ell(hx + s * (7 + k * 5), hy - 10.5 - sin(k * 1.0) * 2 + (3 - k * 1.6 if e == 1 else 0.0), 4, 3, W)
	g.ell(hx, hy + 8, 7.4, 5, Rig.ramp(["c84878", "ff7ca4", "ffb8cc"])); g.dot(hx - 5, hy + 10, 2.4, 2, Rig.INK); g.dot(hx + 3, hy + 10, 2.4, 2, Rig.INK)
	for s in [-1, 1]: g.poly([[hx + s * 27, hy - 14], [hx + s * 38, hy - 23], [hx + s * 34, hy - 7]], R); g.poly([[hx + s * 30, hy - 14], [hx + s * 36, hy - 19], [hx + s * 33, hy - 10]], [Color("ffb8cc")], false)
	g.outline(); return g
