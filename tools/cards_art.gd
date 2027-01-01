extends RefCounted
## Cărțile poștale din camerele secrete: fundalul lumii, monumentul ei, Mițu și Gugu. Textele se scriu în joc (hud.gd).
## Scena se compune ca pe ecran (640 x 352, pământul la y = 288) și se taie la 416 x 240.
const Sc := preload("res://tools/scenery.gd")
const Themes := preload("res://scripts/themes.gd")
const SP := "res://assets/sprites/"
static var cache := {}
static var im: Image
static func tx(p: String) -> Image:
	if not cache.has(p): var i := Image.load_from_file(p); i.convert(Image.FORMAT_RGBA8); cache[p] = i
	return cache[p]
## o bucată din planșă, cu colțul stânga sus la (x, y)
static func b(n: String, r: Rect2i, x: float, y: float, flip := false, tint := Color.WHITE) -> void:
	var q := tx(n if n.begins_with("res") else SP + n + ".png").get_region(r)
	if flip: q.flip_x()
	if tint != Color.WHITE: for yy in q.get_height(): for xx in q.get_width(): q.set_pixel(xx, yy, q.get_pixel(xx, yy) * tint)
	im.blend_rect(q, Rect2i(Vector2i.ZERO, q.get_size()), Vector2i(roundi(x), roundi(y)))
static func whole(n: String, x: float, y: float) -> void: var q := tx(SP + n + ".png"); b(n, Rect2i(Vector2i.ZERO, q.get_size()), x, y)
static func who(kind: String, anim: String, f: int, x: float, flip: bool, y := 289.0) -> void:
	var M: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(SP + "meta.json")); var a: Dictionary = M[kind][anim]; b(kind, Rect2i(f * 64, int(a.row) * 64, 64, 64), x - 32, y - 59, flip)
static func rc(x: float, y: float, w: float, h: float, c: Color) -> void:
	for yy in range(int(y), int(y + h)): for xx in range(int(x), int(x + w)): if xx >= 0 and xx < 640 and yy < 360: im.set_pixel(xx, yy, im.get_pixel(xx, yy).blend(c))
static func disc(c: Vector2, r: float, col: Color) -> void:
	for y in range(int(c.y - r), int(c.y + r) + 1): for x in range(int(c.x - r), int(c.x + r) + 1): if Vector2(x, y).distance_to(c) <= r and y >= 0 and y < 360: im.set_pixel(x, y, im.get_pixel(x, y).blend(col))
static func water(x0: int, x1: int, y0 := 290) -> void:
	for y in range(y0, 352): for x in range(x0, x1): im.set_pixel(x, y, Color("cfeeff") if y < y0 + 2 else (Color("8fd3ff") if (x + int(sin(y * 0.6) * 9) + y * 7) % 46 < 15 and y % 8 < 2 else Color("3f94dc").lerp(Color("24589c"), (y - y0) / 70.0)))
static func tree(t: String, x: float, v: int) -> void: # x = mijlocul trunchiului
	match t:
		"copac": b("trunk", Rect2i(v * 64, 0, 64, 72), x - 32, 217); b("canopy", Rect2i(v * 128, 0, 128, 104), x - 64, 150)
		"cires": b("trunk_cires", Rect2i(v * 64, 0, 64, 72), x - 32, 217); b("canopy_cires", Rect2i(v * 128, 0, 128, 104), x - 64, 150)
		"bambus": b("bambus", Rect2i(v % 2 * 80, 0, 80, 144), x - 40, 145)
		"brad": b("brad", Rect2i(v % 2 * 88, 0, 88, 128), x - 44, 161)
		"acacie": b("acacie", Rect2i(v % 2 * 160, 0, 160, 128), x - 80, 161)
		"palmier": b("palmier", Rect2i(v % 2 * 112, 0, 112, 128), x - 56, 161)

static func tower() -> void:
	for y in range(130, 290): for x in range(400, 478): var r := y / 12; im.set_pixel(x, y, Sc.col(["3a2c58", "54447a", "6a5a92", "8474ac"])[0 if y % 12 == 0 or (x + r % 2 * 12) % 24 == 0 else (3 if x < 410 else (1 if x > 464 else 2))])
	for k in 5: rc(390 + k * 21, 112, 14, 12, Color("6a5a92")); rc(390 + k * 21, 112, 14, 2, Color("a090c8"))
	rc(390, 122, 98, 14, Color("54447a")); rc(390, 122, 98, 3, Color("8474ac")); rc(430, 168, 20, 34, Color("2a1c40")); rc(433, 172, 14, 30, Color("ffb347")); rc(439, 172, 2, 30, Color("2a1c40")); rc(433, 186, 14, 2, Color("2a1c40"))

static func build() -> void:
	DirAccess.make_dir_recursive_absolute("res://assets/cards")
	for i in 16: card(i)
static func card(i: int) -> void:
	var T: Dictionary = Themes.of(i); im = Image.create(640, 360, false, Image.FORMAT_RGBA8)
	var sky := tx("res://assets/bg/sky%d.png" % i); for y in 360: var c := sky.get_pixel(0, mini(y, sky.get_height() - 1)); im.fill_rect(Rect2i(0, y, 640, 1), c)
	if T.stars: for k in 70: rc(posmod(k * 97 + k * k * 13, 640), posmod(k * 53 + k * k * 7, 190), 2 if k % 5 == 0 else 1, 2 if k % 5 == 0 else 1, Color(1, 1, 0.92, 0.9))
	var orb: Vector2 = T.orb; if orb.x > 460: orb.x = 400
	for k in 5: disc(orb, 70 - k * 9, Color(T.glow, 0.10))
	whole("../bg/" + ("moon" if T.moon else "sun"), orb.x - 36, orb.y - 20)
	for n in [["far", 0.10], ["mid", 0.24], ["near", 0.46]]:
		var l := tx("res://assets/bg/%s%d.png" % [n[0], i]); var off := int(i * 106 * n[1]) % 960
		for k in 2: im.blend_rect(l, Rect2i(0, 0, l.get_width(), mini(360, l.get_height())), Vector2i(k * 960 - off, 0))
	var ground := i != 5; var W: Array = [[130, 160], [92, 228], [82, 238], [84, 112], [94, 122], [148, 176], [92, 122], [84, 112], [146, 172], [100, 220], [96, 126], [84, 112], [122, 148], [146, 174], [82, 238], [84, 112]][i]
	match i: # decorul, în spatele lor
		0: tree("copac", 176, 1); tree("copac", 250, 0); tree("copac", 440, 2); tree("copac", 500, 1)
		1: tree("copac", 130, 0); tree("copac", 512, 1)
		2: whole("castle", 224, 27)
		3: tower()
		4: whole("eiffel", 320, -2); whole("felinar", 130, 202); whole("felinar", 486, 202)
		5: water(0, 640, 268)
		6: tree("brad", 306, 1); whole("cabana", 330, 166)
		7: whole("runa", 450, 218)
		8: whole("torii", 244, 174); tree("cires", 138, 1); tree("cires", 470, 0)
		9:
			for q in [[112, 0], [146, 1], [492, 0], [528, 1]]: tree("bambus", q[0], q[1])
			b("panda", Rect2i(0, 0, 72, 76), 250, 213); b("panda", Rect2i(144, 0, 72, 76), 336, 213)
		10: whole("pagoda", 334, 122); whole("lampion", 282, 202)
		11: whole("lampion", 452, 202)
		12: tree("acacie", 158, 0); b("girafa", Rect2i(0, 0, 96, 140), 334, 150); b("elefant", Rect2i(0, 0, 124, 88), 408, 202)
		13: tree("palmier", 148, 0); tree("palmier", 500, 1); b("papirus", Rect2i(0, 0, 56, 64), 158, 226); b("papirus", Rect2i(56, 0, 56, 64), 440, 226)
		14:
			for k in 150: var w := roundi((150 - k) * 0.94); var c: String = ["f6d898", "eccc88", "e0b870"][0 if k % 10 > 6 else (2 if k % 10 == 0 else 1)]; rc(300 - w, 287 - k, w, 1, Color(c)); rc(300, 287 - k, w, 1, Color(c).darkened(0.24))
			b("camila", Rect2i(0, 0, 108, 96), 350, 194)
		15: whole("obelisc", 452, 134)
	if ground:
		var t := tx(SP + "tiles%s.png" % T.tiles); var stone: bool = i in [3, 10, 11]
		for x in 20: for y in 2:
			var s := Vector2i((Sc.hs(x, y) % 4) * 32, 64 if stone else (0 if y == 0 else 32)); im.blend_rect(t, Rect2i(s, Vector2i(32, 32)), Vector2i(x * 32, 288 + y * 32))
			if stone and y == 0: im.blend_rect(t, Rect2i((x % 3) * 32, 96, 32, 32), Vector2i(x * 32, 288))
	if i == 0: for k in 9: b("flowers", Rect2i((k * 3 % 8) * 24, (k % 5) * 32, 24, 32), 122 + k * 46, 258)
	if i == 1: water(224, 416); b("lily", Rect2i(0, 0, 40, 24), 240, 282); b("lily", Rect2i(40, 0, 40, 24), 340, 284); who("broasca", "idle", 2, 360, true, 290)
	if i == 13: water(200, 440)
	for x in W: if ground and i != 13: rc(x * 2 - 14, 289, 28, 2, Color(0.1, 0.05, 0.2, 0.3))
	match i:
		7: b("trol", Rect2i(0, 0, 184, 176), 290, 118)
		11: b("leu", Rect2i(17 * 200, 0, 200, 148), 272, 146)
		15: b("sfinx", Rect2i(10 * 200, 3 * 152, 200, 152), 262, 142)
		3: for l in ["wing_far", "body"]: b("dragon_" + l, Rect2i(208 * 3, 0, 208, 150), 246, 140)
	if i == 3: b("dragon_head", Rect2i(96 * 3, 0, 96, 80), 246 + 40 - 56, 140 + 46 - 40); b("dragon_wing", Rect2i(208 * 3, 0, 208, 150), 246, 140)
	var lift := 289.0 if ground and i != 13 else 284.0
	who("mitu", "charge" if i != 14 else "proud", 2, W[0] * 2, W[0] > 160, lift); who("gugu", "idle", 0, W[1] * 2, W[1] > 160, lift)
	if i == 4: rc(262, 268, 26, 7, Color("2b1d2e")); rc(263, 269, 24, 5, Color("e0a050")); for k in 4: rc(266 + k * 5, 269, 2, 3, Color("fce0a0"))
	if i == 5: whole("gondola_mare", 246, 250)
	if i == 13: for k in 4: b("barca_papirus", Rect2i([0, 1, 1, 2][k] * 64, 0, 64, 56), 240 + k * 32, 252)
	if i in [5, 13]: water(200 if i == 13 else 0, 440 if i == 13 else 640, 298)
	# timbrul cu lăbuță și ștampila poștei
	var S := Vector2(478, 90); rc(S.x, S.y, 40, 48, Color("fff4e0")); for k in range(0, 48, 6): rc(S.x, S.y + k, 2, 3, Color("c9b8e8")); rc(S.x + 38, S.y + k, 2, 3, Color("c9b8e8"))
	for k in range(0, 40, 6): rc(S.x + k, S.y, 3, 2, Color("c9b8e8")); rc(S.x + k, S.y + 46, 3, 2, Color("c9b8e8"))
	rc(S.x + 4, S.y + 4, 32, 40, Color("7b4bd6")); disc(S + Vector2(20, 29), 7, Color("ffd93d")); for q in [[10, 20], [16, 15], [24, 15], [30, 20]]: disc(S + Vector2(q[0], q[1]), 3, Color("ffd93d"))
	for a in 120: var q := a * TAU / 120; for rr in [19, 13]: rc(S.x - 6 + cos(q) * rr, S.y + 38 + sin(q) * rr, 1, 1, Color(0.17, 0.11, 0.18, 0.75))
	for k in 3: for x in 36: rc(S.x - 64 + x, S.y + 28 + k * 8 + sin(x * 0.35) * 2, 1, 1, Color(0.17, 0.11, 0.18, 0.75))
	# marginile ușor umbrite
	im.get_region(Rect2i(112, 80, 416, 240)).save_png("res://assets/cards/carte%d.png" % (i + 1))
