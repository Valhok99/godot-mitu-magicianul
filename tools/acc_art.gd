extends RefCounted
## Accesoriile: coloana = numărul din Save.ACC minus 1, rândul = personajul (Mițu, Gugu, broscoiul). (0, 0) = mijlocul capului.
const Sc := preload("res://tools/scenery.gd")
const Rig := preload("res://tools/rig.gd")
const Chars := preload("res://tools/chars.gd")
const COUNT := [14, 14, 4]
static func ring(g, x: float, y: float, rx: float, ry: float, c: Color, th: float) -> void:
	for j in 24: var a := j * TAU / 24; var b := a + TAU / 24; g.line(x + cos(a) * rx, y + sin(a) * ry, x + cos(b) * rx, y + sin(b) * ry, c, th)
static func acc(g, kind: int, i: int) -> void:
	var RED := Rig.ramp(["8a1a34", "c92c40", "f05050", "ff9080"])
	var BLUE := Rig.ramp(["1c3f9c", "3470e0", "6aa4ff", "b8d8ff"])
	match [kind, i]:
		[0, 2]:
			g.line(-11, -1, 11, -1, Rig.INK, 1.4)
			for x in [-2.8, 7.0]: g.ell(x, 0.6, 4.2, 3.4, Rig.ramp(["1a1426", "2b2340", "4c4070"]), false); g.line(x - 2, 0, x, -2, Color("8fd3ff"), 1.2)
		[0, 5]:
			g.poly([[-7, -10], [-14, -15], [-14, -5]], Chars.PINK); g.poly([[-7, -10], [0, -15], [0, -5]], Chars.PINK); g.ell(-7, -10, 2.4, 2.4, Rig.ramp(["b0305c", "e0507f", "ff9ab8"]))
		[0, 8]:
			g.chain([[-4, 10, 2.6], [-7, 18, 2.8]], RED); g.line(-8.5, 16, -4.5, 15, Color("fff4e0"), 1.6); g.chain([[-8, 8.4, 2.8], [0, 10, 3.0], [8, 8.4, 2.8]], RED)
			for x in [-5, 1, 7]: g.line(x, 6.4, x - 0.6, 11.6, Color("fff4e0"), 1.6)
		[0, 11]: Sc.crown(g, 0.3, -7.6, 8.6)
		[0, 1]: # monoclu
			ring(g, 7.2, 0.2, 4.6, 4.9, Chars.GOLD[2], 1.5); g.line(5.4, -2, 6.6, -3, Color.WHITE, 1); g.line(10, 4, 10.6, 9, Chars.GOLD[1], 0.9)
		[0, 3]: # mustață
			for s in [-1, 1]: g.chain([[3 + s * 0.8, 4.6, 1.5], [3 + s * 4, 5.2, 1.5], [3 + s * 6.6, 3.2, 0.7]], Rig.ramp(["3a2418", "5a3a22", "8a5c38"]), false)
		[0, 4]: g.poly([[0, 9], [-7, 5], [-7, 13]], RED); g.poly([[0, 9], [7, 5], [7, 13]], RED); g.ell(0, 9, 2.1, 2.5, Rig.ramp(["6a1028", "a12a3a", "d04a50"]))
		[0, 6]: # floare
			for q in 5: var a := q * TAU / 5 - 1.57; g.ell(10 + cos(a) * 3.3, -11 + sin(a) * 3.3, 2.3, 2.3, Chars.PINK)
			g.ell(10, -11, 1.8, 1.8, Chars.GOLD)
		[0, 7]: g.star(-0.6, -15.6, 8.4, Chars.GOLD[2], Color.WHITE)
		[0, 9]: # medalion
			g.line(-6, 8, 0, 13, Chars.GOLD[2], 1.4); g.line(6, 8, 0, 13, Chars.GOLD[2], 1.4); g.ell(0, 14.4, 3.9, 3.9, Chars.GOLD); g.ell(0, 14.4, 2.5, 2.5, Rig.ramp(["1f6fb0", "4fd1ff", "c9f6ff"]), false)
		[0, 10]: # pană de păun
			g.limb(6, -10, 12, -20, 0.8, 0.8, Rig.ramp(["2e7a3a", "4fae4c"])); g.ell(12.6, -21, 3.6, 5.6, Rig.ramp(["1d7a68", "2fa38a", "6fdcb8"]), true, 0.45); g.ell(12.9, -21.8, 2.1, 2.7, [Chars.GOLD[2]], false); g.ell(13, -21.8, 1.3, 1.7, [Color("2b5bd6")], false)
		[0, 12]: # supererou
			g.poly([[-7, 10], [-14.5, 22], [-8.5, 21]], RED); g.poly([[-7.4, 9], [3.6, 9], [4, 18], [-8.6, 18]], RED); g.limb(-8.4, 18.4, 4.6, 18.4, 1.2, 1.2, Chars.GOLD); g.star(-2, 13.4, 4.2, Chars.GOLD[2], Color("ff3b3b")); g.chain([[-8, 8, 2.2], [0, 9.2, 2.2], [6.6, 8, 2.2]], RED)
		[0, 13]: # aripi de zână
			for w in [[-16, 5, 4.6, 8, -0.6], [-14.6, 15, 3.4, 5, -2.2], [14.6, 15.4, 4.2, 6.6, 0.7], [11.4, 22, 2.8, 4, 2.2]]:
				g.ell(w[0], w[1], w[2], w[3], Rig.ramp(["78c0e8", "b8ecff", "e8faff"]), true, w[4]); g.line(w[0] - 1.4, w[1] - 2.6, w[0] + 0.6, w[1] + 2, Color.WHITE, 1)
		[0, 14]: ring(g, -1, -24.5, 10.5, 3.2, Color("ffe66d"), 1.7); ring(g, -1, -24.9, 10.2, 2.8, Color("fffbe0"), 0.7)
		[1, 1]: # eșarfă de pilot
			var W := Rig.ramp(["b8c0d4", "e8eaf2", "ffffff"]); g.chain([[-4, 5, 2], [-11, 2.6, 2], [-17, 5, 1.6]], W); g.chain([[-4.6, 4.6, 2.1], [0, 5.6, 2.1], [2, 5, 1.9]], W)
		[1, 3]: for s in [-1, 1]: g.chain([[5.4 + s * 0.6, 2.9, 1.2], [5.4 + s * 3.2, 3.4, 1.2], [5.4 + s * 5, 1.4, 0.6]], Rig.ramp(["24140c", "3a2418", "6a4630"]), false)
		[1, 4]: # bandană de ninja
			g.limb(-5, -3, -11, -6, 1.5, 0.9, RED); g.limb(-5, -2.6, -11.4, -1.4, 1.5, 0.9, RED); g.chain([[-4.8, -2.8, 1.5], [0, -3.9, 1.5], [4.4, -3.3, 1.3]], RED); g.ell(-5, -2.6, 1.7, 1.7, RED)
		[1, 6]: # căști
			var q := []
			for j in 9: var a := PI + j * PI / 8; q.append([-0.6 + cos(a) * 6, -1.4 + sin(a) * 6, 1.1])
			g.chain(q, Chars.GREY); g.ell(-4, 0.2, 2.7, 3.5, RED); g.ell(-4.5, -0.7, 1, 1.3, [Color("ffc0b0")], false)
		[1, 7]: g.ell(-0.8, -5.4, 7.2, 3, Rig.ramp(["8a1038", "c9184a", "f04c7c", "ff9ab4"]), true, -0.12); g.limb(0, -8, 1, -9.8, 0.8, 0.8, [Rig.INK], false)
		[1, 9]: # ghiozdan
			var O := Rig.ramp(["a85c18", "d9822b", "ffa94d", "ffcf90"]); g.chain([[-4, 6, 1], [-3, 10, 1], [-5, 14, 1]], Rig.ramp(["8a4a10", "b86a20"])); g.poly([[-16, 3], [-7, 2], [-5, 13], [-15, 15]], O); g.poly([[-16.4, 2.4], [-6.8, 1.6], [-6.4, 7], [-16, 8]], Rig.ramp(["8a4a10", "c87424", "e89a44"])); g.dot(-12, 6.4, 2.4, 2.4, Chars.GOLD[3]); g.limb(-13, 1.4, -10, 1.2, 0.8, 0.8, [Rig.INK], false)
		[1, 10]: # coif de petrecere
			g.poly([[-4.6, -4.6], [4.4, -5], [-0.6, -18]], Rig.ramp(["2490c8", "4fd1ff", "b0f0ff"])); g.line(-3.4, -8.6, 2.8, -7, Color("ff7aa2"), 1.7); g.line(-2.3, -12.6, 1.4, -11.4, Color("ff7aa2"), 1.6); g.ell(-0.6, -18.4, 2.4, 2.4, Chars.GOLD)
		[1, 11]: # pălărie de cowboy
			var B := Rig.ramp(["5a3a1a", "8a5a2b", "b07c40", "d8a868"]); g.ell(-1.6, -8.6, 3.1, 4.2, B); g.ell(1.8, -8.6, 3.1, 4.2, B); g.limb(-4.2, -6.4, 4.4, -6.4, 1.1, 1.1, Rig.ramp(["3a2210", "5a3a1a"])); g.chain([[-9.4, -7, 1.3], [-5, -4.7, 1.6], [5, -4.7, 1.6], [9.4, -7, 1.3]], B)
		[1, 13]: # medalie
			g.line(-4, 5.4, 0.4, 12, Color("3470e0"), 2.2); g.line(3, 5.4, 0.8, 12, Color("6aa4ff"), 2.2); g.ell(0.6, 14, 3.7, 3.7, Chars.GOLD); g.star(0.6, 14, 2.5, Color("fff6c0"), Color.WHITE)
		[1, 14]: # baghetă sub aripă
			g.limb(-19, 15.6, 8, 5.4, 2.5, 2.3, Rig.ramp(["a8682c", "d99a4e", "f2c27a", "ffe4ae"])); for j in 5: g.line(-15 + j * 5, 12.4 - j * 1.9, -13 + j * 5, 14.4 - j * 1.9, Color("fff0c8"), 1.1)
		[1, 2]:
			g.ell(-0.4, -3.6, 5.8, 3.6, RED); g.limb(3, -2.8, 10, -2.2, 1.3, 1.0, RED); g.ell(-0.4, -7, 1.2, 0.9, [Color("ffc0b0")], false)
		[1, 5]:
			g.poly([[1.5, 7], [-4, 3.6], [-4, 10.4]], BLUE); g.poly([[1.5, 7], [7, 3.6], [7, 10.4]], BLUE); g.ell(1.5, 7, 1.7, 1.9, BLUE)
		[1, 8]:
			g.line(-5.4, -1.2, 0, -1.6, Color("7a4a22"), 2); g.ell(1.6, -0.9, 3.7, 3.5, Chars.GOLD); g.ell(1.8, -0.9, 2.4, 2.3, Rig.ramp(["2f7fc0", "8fd3ff", "e0f6ff"]), false)
		[1, 12]: Sc.crown(g, -0.4, -3.8, 4.4)
		[2, 1]:
			for s in [-1, 1]: g.chain([[s * 8, -8, 2.4], [s * 13, -11, 1.9], [s * 13.4, -17, 0.8]], Rig.ramp(["c8b48a", "f0e0b8", "fffbe8"]))
			g.ell(0, -8.6, 8.6, 5.6, Chars.GREY); g.limb(-8.6, -5.6, 8.6, -5.6, 1.4, 1.4, Chars.GOLD); g.limb(0, -13, 0, -6, 1.1, 1.1, Chars.GOLD, false)
		[2, 2]:
			g.poly([[-13, -6], [-9, -13], [0, -17], [9, -13], [13, -6], [0, -8]], Rig.ramp(["1c1428", "2f2444", "4a3c68"])); g.line(-12, -6.4, 0, -8.4, Chars.GOLD[2], 1.2); g.line(0, -8.4, 12, -6.4, Chars.GOLD[2], 1.2); g.ell(0, -12, 2.2, 2, [Color.WHITE], false); g.dot(-1.4, -12.4, 1, 1, Rig.INK); g.dot(0.8, -12.4, 1, 1, Rig.INK)
		[2, 3]:
			g.ell(0, -8, 11, 3, Rig.ramp(["2f8045", "4fae4c", "83d65c", "b8f07e"]))
			for q in [[-3, -11, -0.6], [3, -11, 0.6], [0, -13, 0]]: g.ell(q[0], q[1], 2.3, 3.8, Rig.ramp(["e0588c", "ff9ac0", "ffe0ec"]), true, q[2])
		[2, 4]: Sc.crown(g, 0, -7, 6.4)
	g.outline()
static func build() -> void:
	var a := Sc.img(64 * 14, 64 * 3); var b := Sc.img(144 * 14, 144 * 3)
	for kd in 3:
		for i in COUNT[kd]:
			var g := Rig.new(64, 64, Vector2(32, 32)); acc(g, kd, i + 1); Sc.put(a, g, i * 64, kd * 64)
			g = Rig.new(144, 144, Vector2(72, 72)); g.k = 2.5; g.thick = 1.4; acc(g, kd, i + 1); Sc.put(b, g, i * 144, kd * 144)
	a.save_png(Sc.OUT + "sprites/acc.png"); b.save_png(Sc.OUT + "sprites/acc_big.png")
