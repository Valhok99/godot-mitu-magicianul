extends Node2D
## Nivelul: dalele fixe sunt lipite o singură dată într-o imagine; decorul care se mișcă e desenat pe cadru.
const S := 32
const ORDER := "KEAZQotGemRNlbrfg"   # ce se desenează întâi stă în spate
const Themes := preload("res://scripts/themes.gd")
const Modes := preload("res://scripts/mode_art.gd")
const Scenery := preload("res://scripts/noise.gd")
var m
var tex := {}
var baked: ImageTexture
var deco: Array = []
var T: Dictionary = Themes.of(0)   # cum arată lumea nivelului
var sheet: Texture2D
var modes := Modes.new()
var lit := []      # surse de lumină fixe, pentru light_view

func _ready() -> void:
	for n in ["tiles", "canopy", "trunk", "castle", "bush", "flowers", "grass", "items", "flag", "canopy_cires", "trunk_cires", "bambus", "brad", "felinar", "lampion", "eiffel", "cabana", "torii", "panda", "pagoda", "runa", "lada", "acacie", "palmier", "girafa", "elefant", "camila", "papirus", "obelisc", "torta", "flacara", "tiles_secret"]: tex[n] = load("res://assets/sprites/%s.png" % n)
	for T in Themes.ALL: tex["tiles" + T.tiles] = load("res://assets/sprites/tiles%s.png" % T.tiles)

func _process(_d: float) -> void: queue_redraw()

func bake() -> void:
	var sim = m.sim; T = Themes.of(sim.level_idx); modes.m = m
	if sim.secret: T = T.merged({tiles = "_secret", grass = false, sand = false, edge = Color("2e2348")}, true)
	sheet = tex["tiles" + T.tiles]; var src: Image = sheet.get_image(); src.convert(Image.FORMAT_RGBA8)
	var im := Image.create(sim.lw * S, sim.tiles.size() * S, false, Image.FORMAT_RGBA8)
	deco.clear(); lit.clear()
	for y in sim.tiles.size():
		for x in sim.lw:
			var t: String = sim.tiles[y][x]; var h := Scenery.hs(x, y); var at := Vector2i(x * S, y * S)
			match t:
				"#":
					var top: bool = sim.tile_at(x, y - 1) != "#"
					im.blit_rect(src, Rect2i((h % 4) * S, 0 if top else S, S, S), at)
					if y > 9: im.blend_rect(_shade(0.16), Rect2i(0, 0, S, S), at)
					_edges(im, x, y, "#", T.edge)
				"C":
					im.blit_rect(src, Rect2i((h % 4) * S, 64, S, S), at)
					if not (sim.tile_at(x, y - 1) in ["#", "C", "B"]): im.blend_rect(src, Rect2i((h % 3) * S, 96, S, S), at)
					if y > 9: im.blend_rect(_shade(0.18), Rect2i(0, 0, S, S), at)
					_edges(im, x, y, "C", Color("3a3154"))
				".": if T.sand and y >= 9: # gropile din Africa: întuneric tot mai adânc, ca să se vadă de departe
					for r in S: im.fill_rect(Rect2i(at.x, at.y + r, S, 1), Color(0.15, 0.07, 0.13, minf(0.9, 0.42 + ((y - 9) * 16 + r / 2) * 0.016)))
				"^": im.blend_rect(src, Rect2i(96, 96, S, S), at)
				"K", "t", "b", "f", "E", "A", "R", "Q", "N", "Z", "l", "G", "e", "m", "r", "o": deco.append([t, x, y, h])
			if T.grass and t in ["#", "C"] and not sim.solid(x, y - 1) and h % 3 != 0 and sim.tile_at(x, y - 1) == ".": deco.append(["grass", x, y - 1, h])
	deco.sort_custom(func(a, b): return ORDER.find(a[0][0]) < ORDER.find(b[0][0]))
	for d in deco:
		if d[0] == "K":
			for q in [[27, -151], [177, -151], [101, -182]]: lit.append([Vector2(d[1] * S + q[0] - 4, (d[2] + 1) * S + q[1]), 44.0, Color(1, 0.8, 0.35, 0.5)])
		var at := Vector2(d[1] * S, (d[2] + 1) * S); var warm := Color(1, 0.8, 0.35, 0.25 + 0.4 * T.night)
		match d[0]:
			"l": match T.lamp:
				"felinar": lit.append([at + Vector2(16, -65), 46.0, warm])
				"torta": lit.append([at + Vector2(16, -64), 52.0, Color(1, 0.55, 0.2, warm.a + 0.15)])
				_: lit.append([at + Vector2(36, -50), 46.0, Color(1, 0.45, 0.25, warm.a)])
			"A": for q in [[-27, -36], [27, -36], [0, -68]]: lit.append([at + Vector2(16 + q[0], q[1]), 34.0, warm])
			"Z": for q in [[0, -24, 40], [0, -64, 34], [0, -102, 28]]: lit.append([at + Vector2(16 + q[0], q[1]), float(q[2]), warm])
			"R": lit.append([at + Vector2(16, -30), 40.0, Color(0.35, 1, 0.8, 0.5)])
	if sim.secret: for x in [80, 320, 560]: if sim.tile_at(x / 32, 4) == ".": lit.append([Vector2(x, 146), 60.0, Color(1, 0.55, 0.2, 0.6)])
	baked = ImageTexture.create_from_image(im)

func _shade(a: float) -> Image:
	var s := Image.create(S, S, false, Image.FORMAT_RGBA8); s.fill(Color(0.14, 0.06, 0.2, a)); return s
func _edges(im: Image, x: int, y: int, t: String, c: Color) -> void:
	var sim = m.sim
	for side in [-1, 1]:
		var nx: int = x + side
		if nx < 0 or nx >= sim.lw or sim.tile_at(nx, y) == t: continue
		var px := x * S + (0 if side < 0 else S - 2)
		im.fill_rect(Rect2i(px, y * S + (2 if not sim.solid(x, y - 1) else 0), 2, S), c)
		if not sim.solid(x, y - 1): im.fill_rect(Rect2i(x * S if side < 0 else x * S + S - 1, y * S, 1, 2), Color(0, 0, 0, 0))
	if y + 1 < sim.tiles.size() and not (sim.tile_at(x, y + 1) in ["#", "C", "w"]): im.fill_rect(Rect2i(x * S, y * S + S - 2, S, 2), c)

func _smoke(o: Vector2, t: float) -> void:
	for k in 6:
		var u := fposmod(t * 0.35 + k / 6.0, 1.0); var s := 4 + u * 9
		draw_rect(Rect2(roundf(o.x + sin(u * 5 + k) * 5 + u * 16 - s / 2), roundf(o.y - u * 52 - s / 2), roundf(s), roundf(s)), Color(1, 1, 1, 0.6 * (1 - u)))
func _sway(tx: Texture2D, r: Rect2, foot: Vector2, t: float, k: float) -> void:
	draw_set_transform(foot, sin(t * 1.1 + foot.x * 0.02) * k + sin(t * 2.3 + foot.x) * k * 0.3)
	draw_texture_rect_region(tx, Rect2(-r.size.x / 2, 1 - r.size.y, r.size.x, r.size.y), r); draw_set_transform(Vector2.ZERO)

func _cell(tx: Texture2D, size: Vector2, n: int, o: Vector2, foot: Vector2, f: float, flip: bool) -> void:
	draw_set_transform(foot, 0, Vector2(-1 if flip else 1, 1)); draw_texture_rect_region(tx, Rect2(-o, size), Rect2(posmod(int(f), n) * size.x, 0, size.x, size.y)); draw_set_transform(Vector2.ZERO)

func _draw() -> void:
	if m.in_menu() or baked == null: return
	var sim = m.sim; var t: float = m.time
	var x0: float = m.cam_x - 230; var x1: float = m.cam_x + 660
	for d in deco:
		var x: float = d[1] * S; var by: float = (d[2] + 1) * S; var h: int = d[3]
		if x < x0 or x > x1: continue
		match d[0]:
			"K": draw_texture(tex.castle, Vector2(x - 4, by - 262))
			"E": draw_texture(tex.eiffel, Vector2(x - 20, by - 291))
			"A": draw_texture(tex.cabana, Vector2(x - 56, by - 123)); _smoke(Vector2(x + 48, by - 112), t)
			"Z": draw_texture(tex.pagoda, Vector2(x - 48, by - 167))
			"Q": draw_texture(tex.torii, Vector2(x - 48, by - 115))
			"R": draw_texture(tex.runa, Vector2(x - 8, by - 71))
			"N": draw_texture_rect_region(tex.panda, Rect2(x - 18, by - 75, 72, 76), Rect2((int(t * 5 + h) % 4 if fposmod(t + h % 5, 5.0) < 3.4 else 0) * 72, 0, 72, 76))
			"o": draw_texture(tex.obelisc, Vector2(x - 8, by - 155))
			"G": _cell(tex.girafa, Vector2(96, 140), 4, Vector2(44, 139), Vector2(x + 16, by), t * 2.5 + h, h % 2 == 1)
			"e": _cell(tex.elefant, Vector2(124, 88), 4, Vector2(56, 87), Vector2(x + 16, by), t * 3 + h, false)
			"m": _cell(tex.camila, Vector2(108, 96), 4, Vector2(48, 95), Vector2(x + 16, by), t * 2.5 + h, false)
			"r": _cell(tex.papirus, Vector2(56, 64), 8, Vector2(28, 63), Vector2(x + 16, by), t * 5 + h, false)
			"l" when T.lamp == "torta": draw_texture(tex.torta, Vector2(x - 4, by - 71)); _cell(tex.flacara, Vector2(40, 48), 6, Vector2(20, 44), Vector2(x + 16, by - 58), t * 12 + x, false)
			"l": draw_texture(tex[T.lamp], Vector2(x - 4 if T.lamp == "felinar" else x - 2.0, by - 87))
			"t" when T.tree == "bambus": _sway(tex.bambus, Rect2((h % 2) * 80, 0, 80, 144), Vector2(x + 16, by), t, 0.012)
			"t" when T.tree == "acacie": _sway(tex.acacie, Rect2((h % 2) * 160, 0, 160, 128), Vector2(x + 16, by), t, 0.004)
			"t" when T.tree == "palmier": _sway(tex.palmier, Rect2((h % 2) * 112, 0, 112, 128), Vector2(x + 16, by), t, 0.012)
			"t" when T.tree == "brad": _sway(tex.brad, Rect2((h % 2) * 88, 0, 88, 128), Vector2(x + 16, by), t, 0.005)
			"t":
				var can: Texture2D = tex.canopy_cires if T.tree == "cires" else tex.canopy; var trk: Texture2D = tex.trunk_cires if T.tree == "cires" else tex.trunk
				var v: int = [0, 1, 0, 2][h % 4] if sim.level_idx != 2 else [2, 1][h % 2]
				var sw := sin(t * 1.1 + x * 0.02) * 1.6 + sin(t * 2.3 + x) * 0.5
				draw_texture_rect_region(trk, Rect2(x - 16, by - 71, 64, 72), Rect2(v * 64, 0, 64, 72))
				draw_set_transform(Vector2(x + 16, by - 60), sw * 0.006, Vector2(1.0 + sin(t * 1.4 + x) * 0.006, 1))
				draw_texture_rect_region(can, Rect2(-64 + sw * 0.5, -78, 128, 104), Rect2(v * 128, 0, 128, 104))
				draw_set_transform(Vector2.ZERO)
			"b":
				draw_set_transform(Vector2(x + 16, by), 0, Vector2(1.0 + sin(t * 1.6 + x) * 0.012, 1.0 - sin(t * 1.6 + x) * 0.012))
				draw_texture_rect_region(tex.bush, Rect2(-36, -37, 72, 40), Rect2((h % 2) * 72, 0, 72, 40)); draw_set_transform(Vector2.ZERO)
			"f":
				for k in 2:
					var f := int(t * 5 + x * 0.05 + k * 2) % 8; var v := (h >> (k * 5)) % 5
					draw_texture_rect_region(tex.flowers, Rect2(x - 6 + k * 15 + (h >> (k * 3)) % 4, by - 31, 24, 32), Rect2(f * 24, v * 32, 24, 32))
			"grass" when sim.solid(d[1], d[2] + 1): draw_texture_rect_region(tex.grass, Rect2(x + h % 9, by - 15, 24, 16), Rect2((int(t * 6 + x * 0.06) % 8) * 24, (h % 2) * 16, 24, 16))
	if sim.duel and sim.duel.k == 1: # blocurile pot să cadă, deci se desenează pe rând
		for y in sim.tiles.size(): for x in sim.lw: if sim.tiles[y][x] in ["#", "C"]: draw_texture_rect_region(baked, Rect2(x * S, y * S, S, S), Rect2(x * S, y * S, S, S))
	else: draw_texture(baked, Vector2.ZERO)
	for y in sim.tiles.size():
		for x in range(maxi(0, int(m.cam_x / S) - 1), mini(sim.lw, int(m.cam_x / S) + 23)):
			if sim.tiles[y][x] == "B":
				var b: float = sim.bumps.get(Vector2i(x, y), 0)
				draw_texture_rect_region(sheet, Rect2(x * S, y * S - sin(b / 10.0 * PI) * 9, S, S), Rect2(160, 96, S, S))
			elif sim.tiles[y][x] == "O": # lada; din când în când tresare, ca să se vadă că ascunde ceva
				var w := sin(t * 40) * 1.5 if fposmod(t, 3.0) < 0.25 else 0.0
				draw_texture(tex.lada, Vector2(x * S + w, y * S))
			elif sim.tiles[y][x] == "=":
				draw_rect(Rect2(x * S, y * S - 15, S, 2), Color("7a4a2a")); draw_rect(Rect2(x * S, y * S - 13, S, 1), Color("43261c"))
				if x % 2 == 0: draw_rect(Rect2(x * S + 2, y * S - 18, 6, 18), Color("43261c")); draw_rect(Rect2(x * S + 3, y * S - 17, 3, 17), Color("a8703e"))
				draw_texture_rect_region(sheet, Rect2(x * S, y * S, S, 11), Rect2(128, 96, S, 11))
	if sim.secret: for x in [80, 320, 560]: if sim.tile_at(x / 32, 4) == ".": draw_texture(tex.torta, Vector2(x - 20, 146 - 14)); _cell(tex.flacara, Vector2(40, 48), 6, Vector2(20, 44), Vector2(x, 146), t * 12 + x, false)
	modes.back(self)
	if not sim.flag.is_empty():
		var fx: float = sim.flag.x * 2; var ty := 70.0; var b: float = sim.flag.y * 2 + S
		draw_rect(Rect2(fx - 2, ty, 7, b - ty), Color("2b1d2e")); draw_rect(Rect2(fx - 1, ty, 5, b - ty), Color("b9b0d2")); draw_rect(Rect2(fx, ty, 2, b - ty), Color.WHITE)
		draw_rect(Rect2(fx - 9, b - 8, 21, 8), Color("2b1d2e")); draw_rect(Rect2(fx - 8, b - 7, 19, 7), Color("8d82ae")); draw_rect(Rect2(fx - 8, b - 7, 19, 2), Color("d8d0ea"))
		draw_texture_rect_region(tex.flag, Rect2(fx + 1, ty, 48, 40), Rect2((int(t * 9) % 8) * 48, 0, 48, 40))
		draw_texture_rect_region(tex.items, Rect2(fx - 10.5, ty - 16, 24, 24), Rect2((int(t * 5) % 6) * 24, 48, 24, 24))
	modes.secret(self)
	for c in sim.coins: draw_texture_rect_region(tex.items, Rect2(c.x * 2 - 4, c.y * 2 - 4 + sin(t * 3.4 + c.ph) * 3, 24, 24), Rect2((int(t * 13 + c.ph * 1.5) % 12) * 24, 0, 24, 24))
	for h in sim.hearts: draw_texture_rect_region(tex.items, Rect2(h.x * 2 - 5, h.y * 2 - 6 + sin(t * 4) * 3, 24, 24), Rect2(48 if sin(t * 6) > 0.6 else 0, 24, 24, 24))
