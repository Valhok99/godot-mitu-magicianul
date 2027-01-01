extends RefCounted
## Sfinxul din templu. Privește spre stânga. Coloane: 0-7 mers, 8 vrăjește, 9 săritură, 10-13 culcat, 14-15 culcat și vorbind.
## Rânduri: ochi deschiși, ochi roșii, ochi închiși, împăcat, amețit.
const Rig := preload("res://tools/rig.gd")
const Sc := preload("res://tools/scenery.gd")
const Chars := preload("res://tools/chars.gd")
const SW := 200
const SH := 152

static func build() -> void:
	var im := Sc.img(SW * 16, SH * 5)
	for e in 5:
		for f in 16: Sc.put(im, _sphinx(f, e), f * SW, e * SH)
	im.save_png("res://assets/sprites/sfinx.png"); scarab()

static func _sphinx(f: int, e: int):
	var g := Rig.new(SW, SH, Vector2(SW / 2.0, SH - 6))
	var S := Rig.ramp(["94642c", "c8964c", "e8be70", "fce4a8"]); var D := Rig.ramp(["74491f", "a47638", "c49450"]); var K := Rig.INK
	var lie := f >= 10; var cast := f == 8; var air := f == 9; var a := TAU * f / 8.0 if f < 8 else 0.0; var la := TAU * (f % 4) / 4.0
	var bob := absf(sin(a)) * -2.4 if f < 8 else (-4.0 if air else 0.0); var tame := e == 3
	# coada cu smoc
	var ty := -32.0 if lie else -56.0 + bob; var tw := sin(la if lie else a) * 4
	g.chain([[50, ty, 4], [64, ty - 8, 3.6], [67 + tw * 0.4, ty - 22, 3.2], [60 + tw, ty - 34, 2.8]], S); g.ell(59 + tw, ty - 40, 5, 7.4, D, true, -0.3)
	if lie: # culcat, ca statuia de la Giza: labele din față întinse
		g.ell(38, -25, 27, 24, S); g.poly([[-24, -56], [28, -52], [44, -40], [44, 0], [-24, 0]], S); g.ell(36, -24, 24, 22, S, false); g.ell(28, -44, 15, 5, [S[3]], false)
		g.chain([[22, -20, 11], [14, -8, 8]], S); g.chain([[40, -6, 6.4], [6, -6, 6.4]], S); for k in 3: g.line(3 + k * 4, -8, 2 + k * 4, -3, S[0], 1.4)
		g.chain([[-16, -9, 8.4], [-64, -8, 7.6]], S); for k in 3: g.line(-69 + k * 5, -9, -70 + k * 5, -3, K, 1.4)
		g.line(-58, -14, -20, -15, S[3], 2)
		for y in [-34, -22]: g.line(4, y, 40, y + 3, S[1], 1)
	else:
		for q in [[32, PI, 1], [-36, 0, 1], [18, 0, 0], [-18, PI, 0]]:
			var s := sin(a + q[1]) * 5.4; var x: float = q[0]; var fx: float = q[0] + s; var ly := maxf(0, cos(a + q[1])) * -3.4 if f < 8 else 0.0; var C: Array = D if q[2] else S
			if air: fx += 9 if x > 0 else -9; ly = -8
			if cast and q[0] == -36: fx -= 10; ly = -20
			g.chain([[x, -32 + bob, 9.6], [lerpf(x, fx, 0.5), -18 + ly * 0.6, 8], [fx, -7 + ly, 6.6]], C); g.ell(fx - 5, -5 + ly, 11.4, 5.8, C)
			for k in 3: g.line(fx - 13 + k * 5, -6 + ly, fx - 13 + k * 5, -1.6 + ly, K, 1.4)
		g.ell(32, -42 + bob, 23, 20, S); g.poly([[-28, -62 + bob], [34, -60 + bob], [44, -46 + bob], [36, -26 + bob], [-28, -24 + bob]], S); g.ell(31, -42 + bob, 21, 18, S, false); g.ell(24, -56 + bob, 15, 4.4, [S[3]], false)
		for y in [-46, -34]: g.line(-6, y + bob, 34, y + 2 + bob, S[1], 1)
		g.poly([[26, -58 + bob], [34, -54 + bob], [24, -40 + bob], [20, -44 + bob]], [S[1], S[2]], false) # șoldul
	# capul, cu nemes în dungi aurii și albastre
	var hx := -26.0; var hy: float = -104.0 + (6 if tame else (8 + sin(la) * 2 if e == 4 else 0.0)) if lie else -110.0 + bob + (-6 if cast else 0)
	var BL := Rig.ramp(["173a84", "2c62c4", "4c8cec", "94c4ff"]); var G := Rig.ramp(["b87414", "e8a81c", "ffd43c", "fff2a0"]); var RD := Rig.ramp(["8a1a34", "d43c40", "ff7468"])
	# colierul lat
	g.chain([[hx - 24, hy + 60, 6], [hx, hy + 64, 7], [hx + 24, hy + 60, 6]], RD); g.chain([[hx - 24, hy + 64, 3], [hx, hy + 69, 3], [hx + 24, hy + 64, 3]], BL, false); g.chain([[hx - 24, hy + 60, 1.4], [hx, hy + 64, 1.4], [hx + 24, hy + 60, 1.4]], G, false)
	for k in 7: g.ell(hx - 21 + k * 7, hy + 69 - absf(k - 3) * 1.3, 1.4, 2, [G[2]], false)
	for r in range(-2, 64):
		var hw: float
		if r < 10: hw = 15 + sqrt(maxf(0, (r + 2) / 12.0)) * 12
		elif r < 28: hw = 27 + (r - 10) * 0.55
		elif r < 48: hw = 37
		else: hw = 37 - (r - 48) * 0.9
		var c: Array = G if posmod(r, 9) < 5 else BL
		for x in range(int(-hw), int(hw) + 1):
			var u := x / hw; var q: Color = c[3] if u < -0.72 and r % 9 in [0, 1] else (c[2] if u < 0.05 else (c[1] if u < 0.74 else c[0]))
			if posmod(r, 9) == 4: q = G[0]
			if absi(x) >= int(hw): q = K
			g.dot(hx + x, hy + r, 1, 1, q)
	# umbra pe sub falcă, apoi fața
	g.ell(hx, hy + 33, 22.5, 24, [K], false); g.ell(hx, hy + 31, 20.6, 22, Rig.ramp(["b47840", "dca05c", "f4cc8c", "ffe8b8"]), false)
	for s in [-1, 1]: g.ell(hx + s * 22, hy + 30, 3.4, 6, Rig.ramp(["b47840", "e4ac68", "fcd89c"]))
	g.poly([[hx - 23, hy + 7], [hx + 23, hy + 7], [hx + 23, hy + 14], [hx - 23, hy + 14]], G); for k in 5: g.ell(hx - 16 + k * 8, hy + 10.4, 1.8, 1.8, [Color("3fb8a0") if k % 2 else Color("d43c40")], false)
	# cobra de pe frunte
	g.chain([[hx, hy + 9, 2.6], [hx, hy + 1, 4.6], [hx, hy - 8, 3.4]], G); g.line(hx, hy - 2, hx, hy + 7, RD[1], 2); g.dot(hx - 3, hy - 9, 1.6, 1.6, K); g.dot(hx + 2, hy - 9, 1.6, 1.6, K)
	for s in [-1, 1]:
		var x: float = hx + s * 9.6; var y: float = hy + 27.0
		g.chain([[x - s * 6, y - 8 + (2 if e == 1 else 0), 1.3], [x, y - 10 + (1 if e == 1 else 0), 1.5], [x + s * 7, y - 8 - (2 if e == 1 else 0), 1.1]], [K], false); g.line(x + s * 5, y + 1, x + s * 12, y + 3, K, 1.8)
		match e:
			2: g.chain([[x - 6, y, 0.9], [x, y + 1.6, 1.1], [x + 6, y, 0.9]], [K], false)
			3: g.chain([[x - 5, y + 2, 1.1], [x, y - 2, 1.1], [x + 5, y + 2, 1.1]], [K], false); g.ell(x + s * 3, y + 9, 3.4, 1.8, [Color("ff9aa0")], false)
			4: g.ell(x, y, 6.4, 5.6, [Color.WHITE], false); g.line(x - 3, y - 3, x + 3, y + 3, K, 1.6); g.line(x - 3, y + 3, x + 3, y - 3, K, 1.6)
			_: g.ell(x, y, 7.6, 5.6, [K], false); g.ell(x, y, 6, 4.2, [Color.WHITE], false); g.ell(x - 1, y, 3.4, 4, [Color("ff3b3b") if e == 1 else Color("2fa38a")], false); g.ell(x - 1.2, y, 1.5, 3, [K], false); g.dot(x - 2, y - 3, 2, 2, Color.WHITE)
	g.poly([[hx - 2, hy + 24], [hx + 2, hy + 24], [hx + 4, hy + 37], [hx - 4, hy + 37]], Rig.ramp(["c88c50", "f0c080", "ffe4b0"]), false); g.line(hx - 4, hy + 37, hx + 3, hy + 37, Color("9c6030"), 1.4)
	if f in [8, 14, 15]: g.ell(hx, hy + 44, 6.4, 4.0 if f != 15 else 2.6, [K], false); g.ell(hx, hy + 45, 4.4, 2.0 if f != 15 else 1.0, [Color("a83c38")], false)
	else: g.chain([[hx - 7, hy + 42, 0.9], [hx - 3, hy + 44, 1.1], [hx + 3, hy + 44, 1.1], [hx + 7, hy + 42, 0.9]], [Color("6c3420")], false)
	# barba împletită
	g.poly([[hx - 4, hy + 52], [hx + 4, hy + 52], [hx + 5, hy + 68], [hx, hy + 72], [hx - 5, hy + 68]], BL); for k in 4: g.line(hx - 4, hy + 55 + k * 4, hx + 3, hy + 55 + k * 4, G[2], 1.4)
	g.outline(); return g

## scarabeul zburător: 4 cadre, merge spre stânga
static func scarab() -> void:
	load("res://tools/africa_art.gd").sheet("scarabeu", 48, 40, 4, Vector2(24, 22), func(g, f: int) -> void:
		var C := Rig.ramp(["14503f", "238a72", "4cc8a4", "b0f4dc"]); var w: float = [-15, -6, 6, -4][f]; var W := Rig.ramp(["a8c8dc", "e0f2fc", "ffffff"])
		g.poly([[2, -4], [14, -4 + w], [20, w * 0.7], [9, 0]], W); g.poly([[-2, -4], [-4, -6 + w], [8, -8 + w], [6, -2]], W)
		for k in 3: g.line(-4 + k * 4, 5, -6 + k * 4, 9, Rig.INK, 1.4)
		g.ell(1, 0, 10.4, 7.4, C); g.line(-6, -4, 10, 0, C[0], 1.2); g.ell(-10, 1, 4.6, 4.6, Chars.GOLD); g.dot(-13, -1, 2, 2, Rig.INK); g.poly([[-13, -3], [-18, -7], [-12, -6]], Chars.GOLD))
