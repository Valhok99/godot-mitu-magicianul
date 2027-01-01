extends RefCounted
## Fundalurile din Africa (12-15): savana, Nilul, piramidele, templul Sfinxului. Se repetă la 960 px.
const Rig := preload("res://tools/rig.gd")
const Sc := preload("res://tools/scenery.gd")
const W := preload("res://tools/world_bg.gd")
const BW := 960
const BH := 360

static func build() -> void: savana(); nil(); piramide(); templu()

## acacie văzută de departe: trunchi subțire, ramuri în evantai, coroană plată
static func acacia(im: Image, x: int, y: int, h: int, r: int, c: Array, trunk: Array, sd: int) -> void:
	var g := Rig.new(r * 2 + 24, h + 24, Vector2(r + 12, h + 22)); var ln := (Sc.hs(sd, 5) % 5 - 2) * 1.4; var T := Rig.ramp(trunk)
	g.chain([[0, 0, 2.6], [ln * 0.4, -h * 0.5, 1.9], [ln, -h * 0.68, 1.6]], T, false)
	for s in [-0.72, -0.3, 0.26, 0.7]: g.limb(ln, -h * 0.66, ln + s * r * 0.8, -h * 0.93, 1.3, 0.8, T, false)
	W.stamp(im, g, x, y)
	var t := Sc.img(r * 2 + 30, 50); var cl := []
	for k in 7: cl.append([15 + r + (k - 3) * r * 0.29, 26 + absf(k - 3) * 1.4 - (Sc.hs(k, sd) % 3), 7.5 + Sc.hs(k, sd + 3) % 4])
	for k in 4: cl.append([15 + r + (k - 1.5) * r * 0.3, 19 + Sc.hs(k, sd + 7) % 3, 7.0])
	Sc.leaves(t, cl, c, sd, Vector2(15 + r, 26), Vector2(r, 14))
	for yy in 50:
		for xx in r * 2 + 30:
			if yy < 33 and t.get_pixel(xx, yy).a > 0.5: W.p(im, x + int(ln) + xx - r - 15, y - h + yy - 24, t.get_pixel(xx, yy))

static func savana() -> void:
	Sc.sky("12", ["ff9250", "ffb26a", "ffd494", "fff0cc"])
	var im := Sc.img(BW, BH); W.fog(Color("ffdcb0"), 176, 110); var c := Sc.col(["86648c", "a8809c", "fff8f0", "e4c4d4"])
	for m in [[300, 300.0, 108.0], [700, 190.0, 184.0], [905, 150.0, 200.0]]: # Kilimanjaro și frații lui mai mici
		for dx in range(-int(m[1]), int(m[1]) + 1):
			var u := absf(dx); var fl: float = m[1] * 0.16; var top: float = m[2] + (sin(dx * 0.3) * 2 if u < fl else pow((u - fl) / (m[1] - fl), 0.8) * (274.0 - m[2])) + sin(dx * 0.19) * 1.6 + sin(dx * 0.43) * 0.8
			for y in range(int(top), BH):
				var lit := dx < -3 + sin(y * 0.17) * 6; var sn := (34.0 if m[2] < 150 else 0.0) + sin(dx * 0.24) * 9 + sin(dx * 0.09 + 1) * 8 + sin(dx * 0.7) * 3; var gul := sin(dx * 0.2 + y * (0.05 if lit else -0.05)) > 0.7
				W.p(im, m[0] + dx, y, (c[2] if lit else c[3]) if y - m[2] < sn else (c[1] if lit != gul else c[0]))
	for b in 7:
		var x := b * 137 + Sc.hs(b, 2) % 50; var y := 178 + Sc.hs(b, 3) % 50; var w := 90 + Sc.hs(b, 4) % 90
		for q in w: for r in range(-int(4 * sin(PI * q / w) + sin(q * 0.3) * 1.6), 3): Sc.wrapp(im, x + q, y + r, Color("fff4e0") if r < 1 else Color("ffdcc0"))
	W.save(im, "far12")
	var n := [[2, 12], [5, 6], [9, 3]]
	im = Sc.hills(258, n, 2.0, Sc.col(["d8964c", "e8b060", "ffd88c", "b87840"]), Color("ffe4b4"), 0); W.fog(Color("ffe4b4"), 262, 110)
	for i in 16: acacia(im, i * 60 + Sc.hs(i, 5) % 24, 262 + roundi(Sc.ridge(i * 60 + 10, n, 2.0)), 28 + Sc.hs(i, 6) % 10, 20 + Sc.hs(i, 7) % 8, Sc.col(["8a6a3c", "a88448", "c4a058", "dcbc70", "f0d890"]), ["7c5638", "9c7048"], i)
	for i in 5: # turme în zare
		var x := 70 + i * 190 + Sc.hs(i, 9) % 40
		for k in 3:
			var g := Rig.new(60, 50, Vector2(30, 48)); var S := [Color("a06c4c"), Color("b88058")]; var s := 1.0 - k * 0.22; g.k = s
			if i % 2: # elefanți
				for q in [-10, -5, 6, 11]: g.limb(q, 0, q, -9, 2.4, 2.6, S, false)
				g.ell(0, -15, 15, 9, S, false); g.ell(-15, -18, 7, 7.4, S, false); g.chain([[-20, -16, 2.6], [-23, -9, 2], [-22, -2, 1.4]], S, false)
			else: # girafe
				for q in [-6, -3, 5, 8]: g.limb(q, 0, q, -14, 1.1, 1.3, S, false)
				g.ell(1, -17, 9, 4.6, S, false); g.limb(-6, -19, -12, -38, 2.6, 1.7, S, false); g.ell(-14, -40, 4, 2.2, S, false)
			W.stamp(im, g, x + k * 32, 272 + roundi(Sc.ridge(x + k * 32, n, 2.0)) + k * 3)
	W.save(im, "mid12")
	im = Sc.img(BW, BH); W.fog(Color("f0c880"), 300, 90); W.ground(im, 306, [[2, 7], [7, 4]], 1.0, Sc.col(["b87c34", "d8a048", "f8d078"]))
	for i in 8: acacia(im, i * 120 + Sc.hs(i, 15) % 46, 310 + Sc.hs(i, 8) % 6, 66 + Sc.hs(i, 16) % 22, 44 + Sc.hs(i, 17) % 14, Sc.col(["4c4424", "70642c", "948638", "bcac4c", "dccc70"]), ["4a2c20", "6e4630", "8c6040"], i + 20)
	for i in BW: # iarbă înaltă
		if Sc.hs(i, 31) % 3: continue
		var t := 306 + roundi(Sc.ridge(i, [[2, 7], [7, 4]], 1.0)); var h := 4 + Sc.hs(i, 32) % 9; var s := (Sc.hs(i, 33) % 3 - 1) * 0.3
		for k in h: W.p(im, i + int(k * s), t - k, Color("f8dc88") if k > h * 0.6 else Color("d09c44"))
	W.save(im, "near12")

## piramidă din blocuri de piatră, cu vârful aurit
static func pyramid(im: Image, cx: int, base: int, h: int, c: Array, tip: Color) -> void:
	for r in h:
		var w := (r + 1) * 0.92; var y := base - h + r; var edge := int(w * 0.24); var row := r / 6
		for x in range(-int(w), int(w) + 1):
			var lit := x < edge; var q: Color = c[2] if lit else c[0]
			if r % 6 == 5: q = c[1] if lit else c[0].darkened(0.1)
			elif posmod(x + row * 7, 14) == 0: q = c[1] if lit else c[0].darkened(0.08)
			elif r % 6 == 0 and lit: q = c[3]
			elif Sc.hs((x + row * 7) / 14 + cx, row) % 5 == 0: q = q.lerp(c[1], 0.5)
			if x == -int(w) and row % 2: q = c[1]
			if r < h * 0.12: q = tip if lit else tip.darkened(0.3)
			W.p(im, cx + x, y, q)

static func palm(im: Image, x: int, y: int, h: int, c: Array, trunk: Array, sd: int) -> void:
	var g := Rig.new(96, h + 40, Vector2(48, h + 36)); var ln := 9.0 if sd % 2 else -9.0; var T := Rig.ramp(trunk)
	var pr := Vector2.ZERO
	for k in range(1, 9):
		var q := Vector2(ln * pow(k / 8.0, 1.6), -h * k / 8.0); g.limb(pr.x, pr.y, q.x, q.y, 2.7 - k * 0.1, 2.5 - k * 0.1, T, false); g.line(pr.x - 2.5, pr.y, pr.x + 2.5, pr.y, T[0], 1); pr = q
	for k in 9:
		var a := -PI + k * PI / 8.0; var ax := cos(a); var up := -sin(a) * 13 + 3; var R: Array = c[k % 2]; var p0 := pr; var ln2 := 25.0 - absf(ax) * 1.0
		for i in range(1, 9):
			var u := i / 8.0; var q := pr + Vector2(ax * ln2 * u + signf(ax) * 2, -up * sin(u * 2.5) + u * u * 17)
			g.limb(p0.x, p0.y, q.x, q.y, 2.3 - u * 1.3, 2.1 - u * 1.5, R, false); if i > 2: g.line(q.x, q.y, q.x, q.y + 5 - u * 3, R[0], 1); p0 = q
	g.ell(pr.x - 2, pr.y + 3, 2.2, 2.4, Rig.ramp(["8a3a1a", "d9733a"]), false); g.ell(pr.x + 3, pr.y + 3, 2, 2.2, Rig.ramp(["8a3a1a", "d9733a"]), false)
	W.stamp(im, g, x, y)

static func nil() -> void:
	Sc.sky("13", ["5cbce4", "9cdcf0", "d4f0ec", "fff4d4"]); var m := Color("fff0d0")
	var im := Sc.img(BW, BH); W.fog(m, 196, 90); var P := Sc.col(["c09464", "d0a870", "ecca90", "fce4b4"])
	for q in [[110, 92], [330, 128], [560, 74], [770, 112], [905, 62]]: pyramid(im, q[0], 262, q[1], P, Color("fff4b0"))
	for x in BW: for y in range(260 + int(Sc.ridge(x, [[3, 3], [7, 2]], 1.0)), BH): W.p(im, x, y, Color("f0d49c"))
	W.save(im, "far13")
	im = Sc.img(BW, BH); W.fog(Color("fff0d0"), 268, 200)
	for x in BW: # malul celălalt, verde
		for y in range(250 + int(Sc.ridge(x, [[3, 5], [8, 3], [21, 2]], 2.0)), 270): W.p(im, x, y, Color("78b868") if y < 262 else Color("5c9c5c"))
	for i in 15: palm(im, i * 64 + Sc.hs(i, 3) % 30, 262, 30 + Sc.hs(i, 4) % 16, [Rig.ramp(["4c8c58", "68ac64", "90cc78"]), Rig.ramp(["407c54", "5ca060", "80c070"])], ["8c6c48", "ac8858"], i)
	for y in range(266, BH):
		for x in BW:
			var s := sin(x * 0.11 + y * 1.8 + sin(x * TAU * 5 / BW) * 3) * 0.5 + Sc.bay(x, y) * 0.45
			im.set_pixel(x, y, Color("d8f4ff") if s > 0.84 else (Color("78c4ec") if s > 0.3 else (Color("58a8dc") if s > -0.25 else Color("4894d0"))))
	W.fog(Color("fff0d0"), 400, 100)
	for i in 4: # feluci cu pânze albe
		var g := Rig.new(70, 90, Vector2(35, 84)); var fl := 1 if i % 2 else -1; var V := Rig.ramp(["d8c8b0", "fff4e0", "ffffff"])
		g.poly([[fl * -3, -14], [fl * -3, -74], [fl * 24, -18]], V, false); g.line(fl * -3, -46, fl * 10, -42, Color("d8c8b0")); g.line(fl * -3, -30, fl * 17, -28, Color("d8c8b0")); g.limb(fl * -4, 0, fl * -4, -76, 1, 0.8, Rig.ramp(["6b3f2a", "8c5a3a"]), false)
		g.poly([[-26, -9], [28, -9], [20, 2], [-17, 2]], Rig.ramp(["5c3424", "8c5438", "b87848"]), false); g.line(-26, -9, 27, -9, Color("e0b078"), 1.4); g.line(-24, 5, 24, 5, Color("a8dcf4"), 1)
		W.stamp(im, g, 110 + i * 240, 284 + Sc.hs(i, 2) % 12)
	W.save(im, "mid13")
	im = Sc.img(BW, BH); W.fog(Color("bce8a0"), 306, 90); W.ground(im, 310, [[2, 6], [7, 4]], 3.0, Sc.col(["3c8c50", "5cac58", "98d870"]))
	for i in 10: palm(im, i * 96 + Sc.hs(i, 13) % 44, 314, 76 + Sc.hs(i, 14) % 34, [Rig.ramp(["24643c", "3c8c4c", "64b45c"]), Rig.ramp(["1c5438", "307c48", "50a054"])], ["5c3c28", "8c6440", "ac8454"], i)
	for i in 120: # papirus
		var x := Sc.hs(i, 41) % BW; var h := 10 + Sc.hs(i, 42) % 16; var t := 312 + roundi(Sc.ridge(x, [[2, 6], [7, 4]], 3.0))
		for k in h: W.p(im, x, t - k, Color("3c8448"))
		for k in range(-3, 4): W.p(im, x + k, t - h - 3 + absi(k), Color("b4cc60") if absi(k) % 2 else Color("78ac4c")); W.p(im, x + k / 2, t - h, Color("78ac4c"))
	W.save(im, "near13")

static func dune(base: int, n: Array, sd: float, c: Array, mist: Color, top: float) -> Image:
	var im := Sc.img(BW, BH); W.fog(mist, top, 110)
	for x in BW:
		var r := Sc.ridge(x, n, sd); var t := base + roundi(r); var slope := Sc.ridge(x + 2, n, sd) - r
		for y in range(t, BH):
			var d := y - t; var rip := sin(d * 0.9 + sin(x * TAU * 12 / BW) * 2.2 + x * 0.02) > 0.86 and d > 5; var sh := slope > 0.1 - d * 0.006 + sin(x * 0.07 + d * 0.1) * 0.05
			W.p(im, x, y, c[3] if d < 2 else ((c[0] if sh else c[2]) if not rip else c[1]))
	return im

static func piramide() -> void:
	Sc.sky("14", ["4ca4ec", "88ccf4", "c8e8ec", "fff0c8"]); var m := Color("ffecc0")
	var im := Sc.img(BW, BH); W.fog(m, 190, 110); var P := Sc.col(["b4844c", "c89858", "e4bc78", "fcdc9c"])
	for q in [[200, 168], [420, 110], [690, 140], [860, 84], [40, 76]]: pyramid(im, q[0], 268, q[1], P, Color("fff0a0"))
	for x in BW: for y in range(264 + int(Sc.ridge(x, [[3, 4], [7, 2]], 1.0)), BH): W.p(im, x, y, Color("ecc888"))
	W.save(im, "far14")
	im = dune(262, [[2, 13], [5, 7]], 2.0, Sc.col(["cc9c5c", "dcb070", "ecc888", "fff0c0"]), m, 262)
	for i in 3: # o caravană pe creastă
		for k in 4:
			var x := 120 + i * 330 + k * 30; var y := 264 + roundi(Sc.ridge(x, [[2, 13], [5, 7]], 2.0)); var g := Rig.new(40, 40, Vector2(20, 38)); var S := [Color("8c5c3c"), Color("a87048")]
			for q in [-7, -4, 4, 7]: g.limb(q, 0, q * 0.9, -11, 1, 1.2, S, false)
			g.ell(0, -14, 9, 4.6, S, false); g.ell(0, -19, 4.6, 4, S, false); g.chain([[-8, -14, 2.2], [-12, -15, 1.8], [-13, -22, 1.5]], S, false); g.ell(-15, -23, 3.2, 1.8, S, false); if k % 2 == 0: g.dot(-3, -21, 7, 5, Color("c84c48"))
			W.stamp(im, g, x, y)
	W.save(im, "mid14")
	im = dune(306, [[3, 11], [7, 4]], 4.0, Sc.col(["bc8c4c", "d0a05c", "e4bc78", "ffe4a8"]), Color("f4d494"), 306)
	for i in 5: # coloane și pietre pe jumătate îngropate
		var x := 90 + i * 192 + Sc.hs(i, 7) % 50; var y := 310 + roundi(Sc.ridge(x, [[3, 11], [7, 4]], 4.0)); var g := Rig.new(60, 90, Vector2(30, 86)); var S := Rig.ramp(["94682c", "b88848", "d8ac68", "f4d494"])
		if i % 2: g.poly([[-9, 4], [9, 4], [8, -44], [3, -50], [-3, -46], [-8, -52]], S, false); for k in 3: g.line(-8, -10 - k * 13, 7, -10 - k * 13, S[0], 1.4)
		else: g.poly([[-20, 4], [20, 4], [16, -12], [4, -18], [-14, -13]], S, false); g.poly([[4, -16], [14, -13], [10, -28], [0, -26]], S, false)
		W.stamp(im, g, x, y)
	W.save(im, "near14")

static func column(im: Image, x: int, top: int, w: int, c: Array, gold: Color, broken: bool) -> void:
	for y in range(top, BH):
		for dx in w:
			var u := float(dx) / w; var q: Color = c[3] if u < 0.12 else (c[2] if u < 0.42 else (c[1] if u < 0.8 else c[0]))
			if broken and y < top + 9 + sin(dx * 0.8) * 5 - dx * 0.2: continue
			W.p(im, x + dx, y, q)
	if not broken: # capitel de lotus
		for r in 22:
			var e := int(pow(1.0 - r / 22.0, 1.5) * w * 0.38)
			for dx in range(-e, w + e): W.p(im, x + dx, top - 4 + r, gold if r % 7 == 0 else (c[3] if (dx + 40) % 7 < 2 else (c[2] if dx < w * 0.5 else c[0])))
	var y := top + (30 if not broken else 24); var k := 0
	while y < 320: # brâuri aurite și hieroglife
		W.box(im, x, y, w, 2, gold.darkened(0.15)); W.box(im, x, y + 3, w, 1, gold.darkened(0.45)); var cx := x + w / 2; var g := gold.darkened(0.3)
		match (k + x) % 4:
			0: W.box(im, cx - 6, y + 13, 12, 2, g); W.box(im, cx - 3, y + 11, 6, 6, g); W.box(im, cx - 1, y + 17, 2, 5, g)
			1: W.box(im, cx - 4, y + 10, 2, 13, g); W.box(im, cx - 4, y + 10, 7, 2, g); W.box(im, cx + 3, y + 12, 2, 4, g)
			2: for q in 3: W.box(im, cx - 6, y + 10 + q * 5, 4, 2, g); W.box(im, cx - 2, y + 12 + q * 5, 4, 2, g); W.box(im, cx + 2, y + 10 + q * 5, 4, 2, g)
			_: W.box(im, cx - 1, y + 9, 2, 15, g); W.box(im, cx - 5, y + 15, 10, 2, g); W.box(im, cx - 3, y + 8, 6, 2, g)
		y += 32; k += 1

static func templu() -> void:
	Sc.sky("15", ["0c1034", "201f5c", "46347c", "8c5484"]); var m := Color("744c84")
	var im := Sc.img(BW, BH); W.fog(m, 190, 120); var P := Sc.col(["2c2458", "3c3068", "544484", "7c64a4"])
	for q in [[130, 104], [400, 160], [650, 84], [820, 128]]: pyramid(im, q[0], 276, q[1], P, Color("f0d890"))
	for x in BW: for y in range(272 + int(Sc.ridge(x, [[3, 4], [7, 2]], 1.0)), BH): W.p(im, x, y, Color("4c3c74"))
	W.save(im, "far15")
	im = Sc.img(BW, BH); W.fog(Color("5c4078"), 300, 110)
	W.box(im, 0, 150, BW, 5, Color("58447c")); W.box(im, 0, 155, BW, 13, Color("3c3060")); W.box(im, 0, 160, BW, 2, Color("b08850")); W.box(im, 0, 168, BW, 3, Color("281e48"))
	for i in 12: column(im, i * 80 + 20, 176, 24, Sc.col(["281e48", "342858", "443468", "5c4884"]), Color("c89858"), false)
	W.save(im, "mid15")
	im = Sc.img(BW, BH); W.fog(Color("382654"), 300, 110)
	for i in 6:
		var br := i % 3 == 2; column(im, i * 160 + 30, 190 if br else 92, 40, Sc.col(["1a1030", "241840", "30204e", "463464"]), Color("dca850"), br)
		if not br and i % 3 == 0: # grinda de piatră, cu soare înaripat
			W.box(im, i * 160 + 10, 62, 250, 4, Color("463464")); W.box(im, i * 160 + 10, 66, 250, 20, Color("281a44")); W.box(im, i * 160 + 10, 72, 250, 2, Color("b08440")); W.box(im, i * 160 + 10, 82, 250, 2, Color("b08440")); W.box(im, i * 160 + 10, 86, 250, 3, Color("140c28"))
			for k in range(-16, 17): W.box(im, i * 160 + 135 + k, 74 + absi(k) / 5, 1, 6 - absi(k) / 4, Color("dca850") if absi(k) > 4 else Color("ffdc80"))
	for x in BW: for y in range(308 + int(Sc.ridge(x, [[2, 4], [9, 3]], 1.0)), BH): W.p(im, x, y, Color("3c2a58") if y < 313 else Color("241840"))
	W.save(im, "near15")
