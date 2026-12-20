extends Node2D
## Nivelul: dalele fixe sunt lipite o singură dată într-o imagine; decorul care se mișcă e desenat pe cadru.
const S := 32
const Scenery := preload("res://scripts/noise.gd")
var m
var tex := {}
var baked: ImageTexture
var deco: Array = []
var lit := []      # surse de lumină fixe, pentru light_view

func _ready() -> void:
	for n in ["tiles", "canopy", "trunk", "castle", "bush", "flowers", "grass", "items", "flag"]: tex[n] = load("res://assets/sprites/%s.png" % n)

func _process(_d: float) -> void: queue_redraw()

func bake() -> void:
	var sim = m.sim; var src: Image = tex.tiles.get_image(); src.convert(Image.FORMAT_RGBA8)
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
					_edges(im, x, y, "#", Color("5a2f26"))
				"C":
					im.blit_rect(src, Rect2i((h % 4) * S, 64, S, S), at)
					if not (sim.tile_at(x, y - 1) in ["#", "C", "B"]): im.blend_rect(src, Rect2i((h % 3) * S, 96, S, S), at)
					if y > 9: im.blend_rect(_shade(0.18), Rect2i(0, 0, S, S), at)
					_edges(im, x, y, "C", Color("3a3154"))
				"^": im.blend_rect(src, Rect2i(96, 96, S, S), at)
				"K", "t", "b", "f": deco.append([t, x, y, h])
			if t in ["#", "C"] and not sim.solid(x, y - 1) and h % 3 != 0 and sim.tile_at(x, y - 1) == ".": deco.append(["grass", x, y - 1, h])
	deco.sort_custom(func(a, b): return "Ktbfg".find(a[0][0]) < "Ktbfg".find(b[0][0]))
	for d in deco:
		if d[0] == "K":
			for q in [[27, -151], [177, -151], [101, -182]]: lit.append([Vector2(d[1] * S + q[0] - 4, (d[2] + 1) * S + q[1]), 44.0, Color(1, 0.8, 0.35, 0.5)])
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

func _draw() -> void:
	if m.screen == "title" or m.screen == "wardrobe" or baked == null: return
	var sim = m.sim; var t: float = m.time
	var x0: float = m.cam_x - 230; var x1: float = m.cam_x + 660
	for d in deco:
		var x: float = d[1] * S; var by: float = (d[2] + 1) * S; var h: int = d[3]
		if x < x0 or x > x1: continue
		match d[0]:
			"K": draw_texture(tex.castle, Vector2(x - 4, by - 262))
			"t":
				var v: int = [0, 1, 0, 2][h % 4] if sim.level_idx != 2 else [2, 1][h % 2]
				var sw := sin(t * 1.1 + x * 0.02) * 1.6 + sin(t * 2.3 + x) * 0.5
				draw_texture_rect_region(tex.trunk, Rect2(x - 16, by - 71, 64, 72), Rect2(v * 64, 0, 64, 72))
				draw_set_transform(Vector2(x + 16, by - 60), sw * 0.006, Vector2(1.0 + sin(t * 1.4 + x) * 0.006, 1))
				draw_texture_rect_region(tex.canopy, Rect2(-64 + sw * 0.5, -78, 128, 104), Rect2(v * 128, 0, 128, 104))
				draw_set_transform(Vector2.ZERO)
			"b":
				draw_set_transform(Vector2(x + 16, by), 0, Vector2(1.0 + sin(t * 1.6 + x) * 0.012, 1.0 - sin(t * 1.6 + x) * 0.012))
				draw_texture_rect_region(tex.bush, Rect2(-36, -37, 72, 40), Rect2((h % 2) * 72, 0, 72, 40)); draw_set_transform(Vector2.ZERO)
			"f":
				for k in 2:
					var f := int(t * 5 + x * 0.05 + k * 2) % 8; var v := (h >> (k * 5)) % 5
					draw_texture_rect_region(tex.flowers, Rect2(x - 6 + k * 15 + (h >> (k * 3)) % 4, by - 31, 24, 32), Rect2(f * 24, v * 32, 24, 32))
			"grass": draw_texture_rect_region(tex.grass, Rect2(x + h % 9, by - 15, 24, 16), Rect2((int(t * 6 + x * 0.06) % 8) * 24, (h % 2) * 16, 24, 16))
	draw_texture(baked, Vector2.ZERO)
	for y in sim.tiles.size():
		for x in range(maxi(0, int(m.cam_x / S) - 1), mini(sim.lw, int(m.cam_x / S) + 23)):
			if sim.tiles[y][x] == "B":
				var b: float = sim.bumps.get(Vector2i(x, y), 0)
				draw_texture_rect_region(tex.tiles, Rect2(x * S, y * S - sin(b / 10.0 * PI) * 9, S, S), Rect2(160, 96, S, S))
			elif sim.tiles[y][x] == "=":
				draw_rect(Rect2(x * S, y * S - 15, S, 2), Color("7a4a2a")); draw_rect(Rect2(x * S, y * S - 13, S, 1), Color("43261c"))
				if x % 2 == 0: draw_rect(Rect2(x * S + 2, y * S - 18, 6, 18), Color("43261c")); draw_rect(Rect2(x * S + 3, y * S - 17, 3, 17), Color("a8703e"))
				draw_texture_rect_region(tex.tiles, Rect2(x * S, y * S, S, 11), Rect2(128, 96, S, 11))
	if not sim.flag.is_empty():
		var fx: float = sim.flag.x * 2; var ty := 70.0; var b: float = sim.flag.y * 2 + S
		draw_rect(Rect2(fx - 2, ty, 7, b - ty), Color("2b1d2e")); draw_rect(Rect2(fx - 1, ty, 5, b - ty), Color("b9b0d2")); draw_rect(Rect2(fx, ty, 2, b - ty), Color.WHITE)
		draw_rect(Rect2(fx - 9, b - 8, 21, 8), Color("2b1d2e")); draw_rect(Rect2(fx - 8, b - 7, 19, 7), Color("8d82ae")); draw_rect(Rect2(fx - 8, b - 7, 19, 2), Color("d8d0ea"))
		draw_texture_rect_region(tex.flag, Rect2(fx + 1, ty, 48, 40), Rect2((int(t * 9) % 8) * 48, 0, 48, 40))
		draw_texture_rect_region(tex.items, Rect2(fx - 10.5, ty - 16, 24, 24), Rect2((int(t * 5) % 6) * 24, 48, 24, 24))
	for c in sim.coins: draw_texture_rect_region(tex.items, Rect2(c.x * 2 - 4, c.y * 2 - 4 + sin(t * 3.4 + c.ph) * 3, 24, 24), Rect2((int(t * 13 + c.ph * 1.5) % 12) * 24, 0, 24, 24))
	for h in sim.hearts: draw_texture_rect_region(tex.items, Rect2(h.x * 2 - 5, h.y * 2 - 6 + sin(t * 4) * 3, 24, 24), Rect2(48 if sin(t * 6) > 0.6 else 0, 24, 24, 24))
