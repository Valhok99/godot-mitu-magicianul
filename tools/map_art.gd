extends RefCounted
## Insulele de pe harta lumii: harta.png (în culori) și harta_gri.png (lumea fără Steaua Curcubeu). Forma lor vine din map_data.gd.
const Sc := preload("res://tools/scenery.gd")
const Rig := preload("res://tools/rig.gd")
const Ca := preload("res://tools/cards_art.gd")
const Map := preload("res://scripts/map_data.gd")
static var im: Image
static func noise(x: float, y: float) -> float: return sin(x * 0.021 + y * 0.034) + sin(x * 0.047 - y * 0.029 + 2) * 0.7 + sin(x * 0.011 + y * 0.083 + 5) * 0.6
## micșorează ce s-a compus în Ca.im și îl pune cu mijlocul de jos la (x, y)
static func stamp(s: float, x: float, y: float) -> void:
	var u := Ca.im.get_used_rect(); if u.size.x == 0: return
	var w := roundi(u.size.x * s); var h := roundi(u.size.y * s); var g := Sc.img(w + 2, h + 2)
	for yy in h: for xx in w:
		var c := Color(0, 0, 0, 0); var n := 0
		for b in range(int(yy / s), maxi(int(yy / s) + 1, int((yy + 1) / s))): for a in range(int(xx / s), maxi(int(xx / s) + 1, int((xx + 1) / s))):
			if a >= u.size.x or b >= u.size.y: continue
			var q := Ca.im.get_pixel(u.position.x + a, u.position.y + b); c += Color(q.r * q.a, q.g * q.a, q.b * q.a, q.a); n += 1
		if n > 0 and c.a / n > 0.42: g.set_pixel(xx + 1, yy + 1, Color(c.r / c.a, c.g / c.a, c.b / c.a).lightened(0.06))
	Sc.outline(g, Color("2b1d2e"))
	for k in range(-w / 2, w / 2): for j in 4: if absi(k) + j * 4 < w / 2: var p := Vector2i(int(x) + k, int(y) - 1 + j); im.set_pixelv(p, im.get_pixelv(p).darkened(0.22))
	im.blend_rect(g, Rect2i(Vector2i.ZERO, g.get_size()), Vector2i(roundi(x - w / 2.0 - 1), roundi(y - h - 1)))
static func blank() -> void: Ca.im = Sc.img(640, 360)
static func pine(x: float, y: float) -> void:
	var g := Rig.new(64, 80, Vector2(32, 78)); var C := Rig.ramp(["1f5a44", "2f7a55", "3f9a6a", "6cc48a"]); g.limb(0, -2, 0, -14, 4, 4, Rig.ramp(["4a3020", "6e4a2e", "8e6440"]))
	for k in 3: g.poly([[-25 + k * 6, -12 - k * 17], [25 - k * 6, -12 - k * 17], [0, -44 - k * 16]], C)
	g.outline(); Ca.im.blend_rect(g.image(), Rect2i(0, 0, 64, 80), Vector2i(roundi(x - 32), roundi(y - 78)))
static func icon(i: int) -> float:
	blank()
	match i:
		0: pine(200, 280); pine(296, 282); pine(248, 290); return 0.62
		1:
			for y in range(-26, 27): var w := int(sqrt(1 - pow(y / 27.0, 2)) * 92); Ca.rc(300 - w, 260 + y, w * 2, 1, Color("2c62ae").lerp(Color("5cb4f4"), (y + 26) / 60.0)); if y % 9 == 0: Ca.rc(300 - w / 2.0 + y, 260 + y, 34, 3, Color("cfeeff"))
			Ca.b("lily", Rect2i(0, 0, 40, 24), 240, 246); Ca.b("lily", Rect2i(40, 0, 40, 24), 322, 256); Ca.who("broasca", "idle", 2, 262, false, 262); return 0.4
		2: Ca.whole("castle", 224, 27); return 0.25
		3: Ca.tower(); Ca.b("dragon_small", Rect2i(0, 0, 114, 82), 262, 60); return 0.3
		4: Ca.whole("eiffel", 320, 0); return 0.22
		5: Ca.whole("pod", 200, 60); Ca.whole("gondola_mare", 212, 224); return 0.3
		6: Ca.tree("brad", 306, 1); Ca.whole("cabana", 330, 166); Ca.tree("brad", 470, 0); return 0.34
		7: Ca.b("trol", Rect2i(0, 0, 184, 176), 290, 118); Ca.whole("runa", 440, 222); return 0.32
		8: Ca.tree("cires", 200, 1); Ca.tree("cires", 400, 0); Ca.whole("torii", 236, 174); return 0.3
		9:
			for q in [[210, 0], [246, 1], [350, 1]]: Ca.tree("bambus", q[0], q[1])
			Ca.b("panda", Rect2i(0, 0, 72, 76), 270, 213); return 0.38
		10: # Marele Zid
			for x in range(180, 460): var y := 250 + int(sin(x * 0.02) * 10); Ca.rc(x, y, 1, 290 - y, Color(["a88a66", "c9a880", "ddc09a"][1 if (x / 12) % 3 else 0])); Ca.rc(x, y, 1, 4, Color("e6d2ae")); if (x / 9) % 2: Ca.rc(x, y - 9, 1, 9, Color("c9a880"))
			for x in [216, 380]: Ca.rc(x, 196, 56, 94, Color("b89470")); Ca.rc(x, 196, 10, 94, Color("dcbc94")); Ca.rc(x + 46, 196, 10, 94, Color("8e6c50")); Ca.rc(x - 6, 184, 68, 14, Color("6e4a3a")); Ca.rc(x - 6, 184, 68, 4, Color("9a6a52")); for k in 4: Ca.rc(x - 6 + k * 19, 174, 11, 11, Color("c9a880"))
			for x in [216, 380]: Ca.rc(x + 20, 214, 16, 24, Color("4a2a2a"))
			return 0.3
		11: Ca.whole("pagoda", 334, 122); Ca.whole("lampion", 282, 202); return 0.36
		12: Ca.tree("acacie", 230, 0); Ca.b("girafa", Rect2i(0, 0, 96, 140), 270, 150); return 0.4
		13: Ca.tree("palmier", 330, 0); for k in 4: Ca.b("barca_papirus", Rect2i([0, 1, 1, 2][k] * 64, 0, 64, 56), 220 + k * 32, 244)
		14:
			for q in [[360, 96], [270, 150]]: for k in q[1]: var w := roundi((q[1] - k) * 0.94); var c: String = "f6d898" if k % 10 > 6 else ("e0b870" if k % 10 == 0 else "eccc88"); Ca.rc(q[0] - w, 287 - k, w, 1, Color(c)); Ca.rc(q[0], 287 - k, w, 1, Color(c).darkened(0.24))
			Ca.b("camila", Rect2i(0, 0, 108, 96), 380, 194); return 0.33
		15: Ca.b("sfinx", Rect2i(10 * 200, 3 * 152, 200, 152), 262, 142); return 0.38
	return 0.34
static func build() -> void:
	var W := Map.width() * 2; im = Sc.img(W, 352)
	for w in Map.WORLDS.size():
		var C: Array = Sc.col(Map.WORLDS[w].c); var S: Array = Sc.col(["b8905c", "dcbc84", "f0dfae", "fbf0cc"])
		for x in Map.WW * 2:
			var hh := Map.isle(w, x / 2.0) * 2 + sin(x * 0.31) * 1.4; if hh < 10: continue
			for y in range(maxi(0, int(Map.CY * 2 - hh - 8)), mini(352, int(Map.CY * 2 + hh + 12))):
				var d := y - Map.CY * 2; var e := hh - absf(d); var X := w * 600 + x; var n := noise(X, y) * 3
				if d > 0: e = hh - d
				if e < -2 and d > 0 and e > -7: im.set_pixel(X, y, Color("a87c4a") if e > -5 else Color("7a5834"))
				elif e < -2: im.set_pixel(X, y, Color(0.91, 0.965, 1, 0.5 if e < -5 else 0.75))
				elif e < 11 + n: im.set_pixel(X, y, S[clampi(int(1.4 + e / 7.0 + Sc.bay(x, y)), 0, 3)])
				elif e < 15 + n: im.set_pixel(X, y, C[4] if d < 0 else C[0])
				else: im.set_pixel(X, y, C[clampi(int(1.95 + noise(X, y) * 0.34 + Sc.bay(x, y) * 0.8 - 0.3 + (0.35 if d < 0 else 0.0)), 1, 3)])
		for i in 260: # fire de iarbă și floricele
			var x := 40 + Sc.hs(i, w * 7 + 1) % 520; var g := int(Map.isle(w, x / 2.0) * 2) - 24; if g < 8: continue
			var y := Map.CY * 2 - g + Sc.hs(i, w * 7 + 2) % (g * 2); var X := w * 600 + x
			if i % 6 == 0: for q in [[0, -1], [0, 1], [-1, 0], [1, 0]]: Sc.setp(im, X + q[0], y + q[1], [Color.WHITE, Color("ff9ac0"), Color("ffd93d")][i % 3]); Sc.setp(im, X, y, Color("e8a317"))
			else: for q in [[0, 0], [1, -1], [1, -2], [3, 0], [3, -1]]: Sc.setp(im, X + q[0], y + q[1], C[4] if i % 2 else C[0])
	var n: int = Map.nodes.size()
	for pass_ in 2: for j in (n - 1) * 90: # drumul de pământ
		var q := Map.xy(j / 90.0); if Map.at_sea(q): continue
		var r := 7 if pass_ == 0 else 5
		for b in range(-r, r + 1): for a in range(-r, r + 1): if a * a + b * b * 1.7 <= r * r: Sc.setp(im, roundi(q.x * 2) + a, roundi(q.y * 2) + 2 + b, Color("8a6238") if pass_ == 0 else (Color("d0a26a") if b < 1 else Color("b88850")))
	for i in n - 1: for k in 12: var q := Map.xy(i + 0.04 + k * 0.08); for b in 4: for a in 6: if not ((a in [0, 5]) and (b in [0, 3])): Sc.setp(im, roundi(q.x * 2) - 3 + a, roundi(q.y * 2) + b, Color("fff4cc") if b < 3 else Color("d8b888"))
	for w in Map.WORLDS.size(): # copaci, departe de drum și de desenele nivelurilor
		var spots := []
		for i in 130:
			var x := 24 + Sc.hs(i, w * 5 + 3) % (Map.WW - 48); var g := int(Map.isle(w, x)) - 9; if g < 8: continue
			var y := Map.CY - g + 8 + Sc.hs(i, w * 5 + 4) % (g * 2 - 6); var X := w * Map.WW + x
			if Map.nodes.any(func(q): return absi(q.x - X) < 32 and y > q.y - 46 and y < q.y + 22) or spots.any(func(s): return absi(s[0] - X) < 10 and absi(s[1] - y) < 7): continue
			if range(0, (n - 1) * 20).any(func(j): var q := Map.xy(j / 20.0); return absf(q.x - X) < 11 and y > q.y - 5 and y < q.y + 16): continue
			spots.append([X, y, i])
		spots.sort_custom(func(a, b): return a[1] < b[1])
		for s in spots:
			blank(); var t: String = Map.WORLDS[w].tree
			if t == "pin": pine(300, 288)
			else: Ca.tree(t, 300, s[2] % (3 if t == "cires" else 2))
			stamp({"pin": 0.42, "copac": 0.22, "cires": 0.22, "acacie": 0.25}[t], s[0] * 2, s[1] * 2)
	for i in n: var s := icon(i); stamp(s, Map.nodes[i].x * 2, (Map.nodes[i].y - 9) * 2)
	im.save_png("res://assets/bg/harta.png")
	for y in 352: for x in W: var c := im.get_pixel(x, y); if c.a > 0: var v := (c.r * 0.3 + c.g * 0.59 + c.b * 0.11) * 0.72; im.set_pixel(x, y, Color(v + 0.03, v + 0.016, v + 0.094, c.a))
	im.save_png("res://assets/bg/harta_gri.png")
## stelele nivelurilor: mare și mică, luată și goală (celule de 44 x 44)
static func stars() -> void:
	var o := Sc.img(176, 44)
	for i in 4:
		var g := Rig.new(44, 44, Vector2(22, 22)); var on := i % 2 == 0; g.star(0, 1, 18.0 if i < 2 else 9.0, Color("ffd93d") if on else Color("5e5478"), Color("fff6c0") if on else Color("766b94")); g.outline()
		o.blit_rect(g.image(), Rect2i(0, 0, 44, 44), Vector2i(i * 44, 0))
	o.save_png("res://assets/sprites/stele.png")
