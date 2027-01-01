extends Node2D
## Apa (cu shader), nuferii și iarba din fața personajelor.
const N := preload("res://scripts/noise.gd")
const Modes := preload("res://scripts/mode_art.gd")
const Themes := preload("res://scripts/themes.gd")
var m
var gondola: Texture2D = preload("res://assets/sprites/gondola.png")
var modes := Modes.new()
var boat: Texture2D = preload("res://assets/sprites/barca_papirus.png")
var hippo: Texture2D = preload("res://assets/sprites/hipopotam.png")
var items: Texture2D = preload("res://assets/sprites/items.png")
var water := Node2D.new()
var white: ImageTexture
var lily: Texture2D = preload("res://assets/sprites/lily.png")
var grass: Texture2D = preload("res://assets/sprites/grass.png")
var rects: Array = []
var over := Node2D.new()

func _ready() -> void:
	var im := Image.create(2, 2, false, Image.FORMAT_RGBA8); im.fill(Color.WHITE); white = ImageTexture.create_from_image(im)
	var mt := ShaderMaterial.new(); mt.shader = preload("res://shaders/water.gdshader"); water.material = mt
	add_child(water); add_child(over)
	water.draw.connect(_draw_water); over.draw.connect(_draw_over)

func bake() -> void:
	rects.clear(); modes.m = m; var sim = m.sim
	for y in sim.tiles.size():
		var x := 0
		while x < sim.lw:
			var wet := func(a: int, b: int) -> bool: return sim.tile_at(a, b) in ["w", "L"]
			if wet.call(x, y) and not wet.call(x, y - 1):
				var x1 := x
				while x1 < sim.lw and wet.call(x1, y) and not wet.call(x1, y - 1): x1 += 1
				rects.append(Rect2(x * 32, y * 32 + 8, (x1 - x) * 32, (sim.tiles.size() - y) * 32 - 8)); x = x1
			else: x += 1

func _process(_d: float) -> void:
	water.material.set_shader_parameter("t", m.time); water.queue_redraw(); over.queue_redraw()

func _draw_water() -> void:
	if m.in_menu(): return
	for r in rects:
		if r.end.x < m.cam_x or r.position.x > m.cam_x + 640: continue
		water.draw_texture_rect(white, Rect2(r.position - Vector2(0, 4), r.size + Vector2(0, 4)), false, Color(r.position.y / 1024.0, 0, 0))

func _draw_over() -> void:
	if m.in_menu(): return
	var sim = m.sim; var t: float = m.time; var T: Dictionary = Themes.of(sim.level_idx)
	for y in sim.tiles.size():
		for x in range(maxi(0, int(m.cam_x / 32) - 1), mini(sim.lw, int(m.cam_x / 32) + 23)):
			var c: String = sim.tiles[y][x]
			if c == "L" and T.gondola:
				# gondola: prova, mijloc, pupa; o singură dală ia mijlocul
				var a: bool = sim.tile_at(x - 1, y) == "L"; var b: bool = sim.tile_at(x + 1, y) == "L"; var v := 1 if a == b else (0 if b else 2); var x0 := x
				while sim.tile_at(x0 - 1, y) == "L": x0 -= 1
				over.draw_texture_rect_region(gondola, Rect2(x * 32 - 8, y * 32 - 34 + sin(t * 1.6 + x0) * 1.4, 48, 56), Rect2(v * 48, 0, 48, 56))
			elif c == "L" and T.nil:
				# trei dale sau mai multe = barcă de papirus; una sau două = hipopotami
				var x0 := x; var x1 := x
				while sim.tile_at(x0 - 1, y) == "L": x0 -= 1
				while sim.tile_at(x1 + 1, y) == "L": x1 += 1
				if x1 - x0 > 1: over.draw_texture_rect_region(boat, Rect2(x * 32 - 16, y * 32 - 36 + sin(t * 1.6 + x0) * 1.4, 64, 56), Rect2((0 if x == x0 else (2 if x == x1 else 1)) * 64, 0, 64, 56))
				else: over.draw_texture_rect_region(hippo, Rect2(x * 32 - 40, y * 32 - 36 + sin(t * 1.5 + x) * 1.5, 112, 56), Rect2((2 if fposmod(t + x * 0.7, 3.4) < 0.15 else int(t * 1.2 + x) % 2) * 112, 0, 112, 56))
			elif c == "L": over.draw_texture_rect_region(lily, Rect2(x * 32 - 4, y * 32 - 10 + sin(t * 1.8 + x) * 1.2, 40, 24), Rect2((x % 2) * 40, 0, 40, 24))
			elif T.grass and c == "#" and not sim.solid(x, y - 1) and N.hs(x, y + 50) % 3 == 0:
				over.draw_texture_rect_region(grass, Rect2(x * 32 + N.hs(x, 4) % 10, y * 32 - 9, 24, 16), Rect2((int(t * 6 + x * 2) % 8) * 24, 32, 24, 16))
	modes.front(over)
	if not sim.secret: _fall(T.air, t)

## fulgi, petale sau frunze care cad în fața nivelului
func _fall(air: String, t: float) -> void:
	if not air in ["zapada", "petale", "frunze"]: return
	var snow := air == "zapada"
	for i in 80 if snow else 30:
		var near := i % 3; var sp := (26.0 + (i * 7) % 20) * (0.7 + near * 0.35) * (1.0 if snow else 0.75)
		var x: float = fposmod(i * 83.0 + sin(t * (0.6 + near * 0.2) + i) * (12 if snow else 30) - t * (6 if snow else 14) - m.cam_x * (0.7 + near * 0.2), 680.0) - 20 + m.cam_x; var y := fposmod(i * 61.0 + t * sp, 370.0) - 14
		if snow: var s := 1.0 + near; over.draw_rect(Rect2(roundf(x), roundf(y), s, s), Color(1, 1, 1, 0.5 + near * 0.2))
		else:
			var cols: Array = [Color("ffd6e8"), Color("ff9ec4"), Color("fff0f6")] if air == "petale" else [Color("a0d860"), Color("6cb84c"), Color("d8e87c")]; var z := 11.0 + near * 4
			over.draw_texture_rect_region(items, Rect2(roundf(x), roundf(y), z, z), Rect2((1 + int(t * 4 + i) % 4) * 24, 120, 24, 24), Color(cols[i % 3], 0.9))
