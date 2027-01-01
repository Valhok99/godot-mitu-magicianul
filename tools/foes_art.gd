extends RefCounted
## Dușmanii lumilor: liliacul, porumbelul hoț, bulgărele de zăpadă, maimuța și scorpionul. Toți privesc spre stânga.
const Rig := preload("res://tools/rig.gd")
const Sc := preload("res://tools/scenery.gd")
const Chars := preload("res://tools/chars.gd")
const A := preload("res://tools/africa_art.gd")

static func build() -> void: bat(); thief(); snow(); monkey(); scorp(); bamboo()

## 0-5 zbor, 6 atârnat (cu susul în jos), 7 trezit; celulă 64x56, mijlocul corpului la (32, 28)
static func bat() -> void:
	A.sheet("liliac", 64, 56, 8, Vector2(32, 28), func(g, f: int) -> void:
		var B := Rig.ramp(["3c2c64", "66529c", "9880cc", "c8b4f4"]); var W := Rig.ramp(["30224e", "4c3a7c", "6c56a4"]); var P := Color("ff8cae")
		if f < 6:
			var u := cos(TAU * f / 6.0); var tip := -u * 15.0
			for s in [-1, 1]:
				g.poly([[s * 5, -3], [s * 14, -6 + tip * 0.6], [s * 26, tip], [s * 27, tip + 9], [s * 21, 3 + tip * 0.5], [s * 17, 9 + tip * 0.35], [s * 11, 4 + tip * 0.1], [s * 6, 7]], W); g.limb(s * 5, -2, s * 14, -6 + tip * 0.6, 1.5, 1.2, B, false); g.limb(s * 14, -6 + tip * 0.6, s * 26, tip, 1.2, 0.8, B, false); g.line(s * 14, -5 + tip * 0.6, s * 17, 8 + tip * 0.35, W[0], 1); g.line(s * 14, -5 + tip * 0.6, s * 21, 3 + tip * 0.5, W[0], 1)
		else:
			for s in [-1, 1]: g.poly([[s * 3, 11], [s * 9, 4], [s * 11, -8], [s * 7, -15], [s * 2, -12]], W)
		var up := 1 if f < 6 else -1
		for s in [-1, 1]: g.poly([[s * 2, -6 * up], [s * 8, -6 * up], [s * 8, -15 * up]], B); g.poly([[s * 4, -7 * up], [s * 7, -7 * up], [s * 7, -12 * up]], [P], false)
		g.ell(0, 0, 9.4, 8.8, B); g.ell(0, 4 * up, 5.6, 3.4, Rig.ramp(["9880cc", "d4c4f8"]), false)
		for s in [-1, 1]:
			var ex: float = s * 3.8 - 0.8
			if f == 6: g.line(ex - 2, -1, ex + 2, -1, Rig.INK, 1.4)
			else: g.ell(ex, -1.6 * up, 2.8, 3, [Color("ffe04c")], false); g.ell(ex - 0.6, -1.4 * up, 1.2, 1.9, [Rig.INK], false); if f < 6: g.line(ex - s * 2.6, -3.4, ex + s * 2.4, -5.2, Rig.INK, 1.4)
		for s in [-1, 1]: g.poly([[s * 2.6 - 1.2, 4 * up], [s * 2.6 + 1.2, 4 * up], [s * 2.6, 7 * up]], [Color.WHITE], false)
		if f >= 6: for s in [-1, 1]: g.limb(s * 3, -9, s * 3, -14, 1.3, 1, B))

static func thief() -> void: # 6 cadre de zbor; pe rândul 2 cu sacul de monede
	var im := Sc.img(64 * 6, 112)
	for r in 2:
		for f in 6:
			var g := Rig.new(64, 56, Vector2(34, 30)); var u := cos(TAU * f / 6.0); var B := Rig.ramp(["3e455c", "5f6880", "8891a8", "bcc4d6"]); var D := Rig.ramp(["30364a", "4a5168", "6c758e"]); var K := Rig.ramp(["181424", "2c2640"])
			g.poly([[4, -2], [14, -4 - u * 14], [24, -3 - u * 15], [21, 2 - u * 6], [13, 5]], D); g.poly([[13, 0], [26, -4], [28, 1], [25, 5], [12, 6]], D)
			if r: g.ell(-3, 17, 7.4, 6.6, Rig.ramp(["7c4c2c", "b47c48", "d8a468"])); g.ell(-3, 17, 3, 3, Chars.GOLD, false); g.line(-7, 11, 1, 11, Color("5c3420"), 1.6)
			g.ell(4, 1, 13, 9, B); g.ell(-3, 4, 7, 5, Rig.ramp(["a89c9c", "ece4dc", "ffffff"]), false)
			for s in [0, 5]: g.line(1 + s, 9, -1 + s, 13, Color("f08030"), 1.6); g.line(-4 + s, 13.4, 1 + s, 13.4, Color("f08030"), 1.6)
			g.poly([[-12, -2], [4, -4], [5, 2], [-10, 4]], Rig.ramp(["48b0a0", "6cdcb8", "9c7cf0"]), false); g.ell(-9, -9, 8, 7.6, B)
			g.poly([[-20, -7.6], [-14, -10.6], [-14, -5]], Rig.ramp(["c87018", "ffb03a", "ffe08c"])); g.poly([[-17, -12], [0, -12], [1, -6.6], [-16, -6.6]], K, false); g.ell(-11.4, -9.4, 2.7, 2.5, [Color.WHITE], false); g.dot(-13, -10, 2, 2, Rig.INK); g.poly([[-1, -11], [6, -14], [5, -9]], K); g.poly([[-1, -8], [7, -7], [3, -4]], K)
			g.ell(-8, -15.6, 8, 3.4, Rig.ramp(["241c34", "40345c", "5c4c7c"])); g.limb(-16, -14, -1, -14, 1.5, 1.5, Rig.ramp(["8c1c30", "d94141"]), false) # bereta
			g.poly([[2, -3], [13, -5], [20, -4 - u * 19], [12, -7 - u * 21], [3, -4 - u * 12]], B); g.line(6, -4 - u * 5, 15, -5 - u * 15, D[0], 1); g.line(9, -4 - u * 3, 18, -4 - u * 12, D[0], 1)
			g.outline(); Sc.put(im, g, f * 64, r * 56)
	A.save(im, "hot")

static func snow() -> void: # 0 doarme, 1 treaz; se rotește din joc
	A.sheet("bulgare", 48, 48, 2, Vector2(24, 24), func(g, f: int) -> void:
		var S := Rig.ramp(["8caad8", "bcd4f0", "eaf4ff", "ffffff"]); g.ell(0, 0, 15.5, 15.5, S)
		for q in [[-10, -8, 2.6], [9, 9, 3], [11, -5, 2], [-7, 11, 2.4], [2, -13, 2]]: g.ell(q[0], q[1], q[2], q[2] * 0.7, [Color("c4daf2")], false)
		for s in [-1, 1]:
			g.ell(s * 9 - 2, 2, 2.4, 1.6, [Color("ffa4c0")], false)
			if f == 0: g.line(s * 5 - 4, -2, s * 5, -2, Rig.INK, 1.6)
			else: g.ell(s * 5 - 2, -2, 2.4, 3, [Rig.INK], false); g.dot(s * 5 - 3.4, -4, 2, 2, Color.WHITE); g.line(s * 5 - 2 - s * 3, -5, s * 5 - 2 + s * 3, -8, Rig.INK, 1.8)
		if f: g.poly([[-7, 5], [3, 5], [1, 9.4], [-5, 9.4]], [Rig.INK], false); g.poly([[-4.6, 7.6], [0.6, 7.6], [0, 9], [-4, 9]], [Color("e04c5c")], false)
		else: g.ell(-2, 6, 1.6, 1.4, [Rig.INK], false)
		g.outline(Color("3a4a78")))

static func monkey() -> void: # 0-3 stă, 4-5 țintește, 6 a aruncat; tălpile la (36, 59)
	A.sheet("maimuta", 72, 64, 7, Vector2(36, 59), func(g, f: int) -> void:
		var B := Rig.ramp(["6c4c3c", "987058", "c0987c", "e4c8a8"]); var F := Rig.ramp(["c45c50", "ec8878", "ffb4a0"]); var aim := f in [4, 5]; var b: float = sin(TAU * f / 4.0) if f < 4 else 0.0
		g.chain([[10, -6, 2.4], [20, -7, 2.2], [24, -16, 2], [20 + b, -24, 1.7], [15 + b, -22, 1.5]], B)
		g.ell(0, -12, 12, 12, B); g.ell(-3, -11, 7, 8.4, Rig.ramp(["b89478", "e4c8a8", "fce8d0"]), false)
		for s in [-1, 1]: g.ell(s * 8 - 1, -4, 6.4, 5, B); g.ell(s * 9 - 5, -1.6, 5, 2.4, F)
		if aim:
			for s in [-1, 1]: g.chain([[s * 9, -18, 3.6], [s * 15, -28, 3.2], [s * 10 - 2, -44 - f % 2, 3]], B); g.ell(s * 10 - 2, -46 - f % 2, 3.2, 3, F)
		elif f == 6: g.chain([[-8, -18, 3.6], [-17, -18, 3.2], [-24, -13, 2.8]], B); g.ell(-25, -12, 3, 2.8, F); g.chain([[9, -18, 3.6], [13, -10, 3]], B)
		else: for s in [-1, 1]: g.chain([[s * 9, -18, 3.6], [s * 12 - 1, -11, 3.1], [s * 7 - 2, -6, 2.7]], B); g.ell(s * 7 - 2, -5, 2.8, 2.4, F)
		var h := -29.0 + b * 0.7
		for s in [-1, 1]: g.ell(s * 11, h, 3.6, 4, B); g.ell(s * 11, h, 1.9, 2.3, F, false)
		g.ell(0, h, 11.4, 10.4, B); g.ell(-2, h + 2, 8.6, 7.4, F, false); g.ell(-6, h - 1.4, 4, 3.6, F, false); g.ell(2, h - 1.4, 4, 3.6, F, false)
		for s in [-6, 2]: 
			if f == 3: g.line(s - 2, h - 1, s + 2, h - 1, Rig.INK, 1.4)
			else: g.ell(s, h - 1.4, 2.3, 2.7, [Color.WHITE], false); g.ell(s - 0.7, h - 1.1, 1.4, 1.9, [Rig.INK], false)
			if aim: g.line(s - 3, h - (3 if s < 0 else 5.4), s + 3, h - (5.4 if s < 0 else 3), Rig.INK, 1.5)
		g.dot(-4, h + 2, 1.2, 1.2, F[0]); g.dot(-1, h + 2, 1.2, 1.2, F[0])
		if aim: g.ell(-2.4, h + 5.6, 3.4, 2.2, [Color("7c1c2c")], false)
		else: g.chain([[-6, h + 5, 0.7], [-2.4, h + 6.6, 0.7], [1, h + 5, 0.7]], [Color("8c2c34")], false)
		g.poly([[-5, h - 9], [0, h - 16], [2, h - 10], [6, h - 13], [5, h - 8]], B))

static func scorp() -> void: # 4 cadre de mers; coada e desenată din joc; tălpile la (32, 43)
	A.sheet("scorpion", 64, 48, 4, Vector2(32, 43), func(g, f: int) -> void:
		var B := Rig.ramp(["6c2c24", "a84c2c", "dc7c38", "ffb86c"]); var D := Rig.ramp(["4c1e1c", "7c3626", "a84c2c"]); var a := TAU * f / 4.0
		for k in 4: var x := -4.0 + k * 5.4; var s := sin(a + k * 1.6) * 2; g.chain([[x, -6, 1.5], [x + 1, -9, 1.3], [x + s + (k - 1.5) * 2, 0, 0.9]], D)
		for k in 4: g.ell(11 - k * 5.4, -9, 6.6 - absf(k - 1.5) * 0.4, 6.4, B)
		g.ell(-8, -9, 7.4, 6.4, B)
		for q in [[-4, D, -5], [0, B, 0]]: # cleștii deschiși
			g.chain([[-9, -6 + q[2], 2], [-15, -5 + q[2], 2]], q[1]); g.ell(-18, -6 + q[2], 4, 3.6, q[1]); g.chain([[-19, -8 + q[2], 2.2], [-24, -11 + q[2] - sin(a), 1.6], [-27, -8 + q[2] - sin(a), 0.7]], q[1]); g.chain([[-19, -4 + q[2], 2], [-24, -2 + q[2] + sin(a), 1.5], [-27, -4 + q[2] + sin(a), 0.7]], q[1])
		for s in [0, 6]: g.ell(-11 + s, -13, 2.4, 2.8, [Color.WHITE], false); g.ell(-11.6 + s, -12.6, 1.3, 1.9, [Rig.INK], false)
		g.line(-14, -17, -9, -15.4, Rig.INK, 1.4); g.line(-6, -15.4, -2, -17, Rig.INK, 1.4); g.line(-13, -6, -8, -5.4, Color("4c1e1c"), 1.2))

static func bamboo() -> void: # 4 rotiri
	A.sheet("bat_bambus", 32, 32, 4, Vector2(16, 16), func(g, f: int) -> void:
		var a := f * PI / 4.0; var d := Vector2(cos(a), sin(a)) * 10; var n := Vector2(-d.y, d.x) * 0.34; g.limb(-d.x, -d.y, d.x, d.y, 3.4, 3.4, Rig.ramp(["2c6a34", "54a040", "8cd05c", "c8f490"]))
		for k in [-0.5, 0.1, 0.66]: g.line(d.x * k - n.x, d.y * k - n.y, d.x * k + n.x, d.y * k + n.y, Color("e4f4a4"), 1.4)
		g.ell(d.x * 1.15, d.y * 1.15, 1.6, 1.6, [Color("e8d8a0")], false))
