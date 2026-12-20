extends Node2D
## Apa (cu shader), nuferii și iarba din fața personajelor.
const N := preload("res://scripts/noise.gd")
var m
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
	rects.clear(); var sim = m.sim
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
	if m.screen == "title" or m.screen == "wardrobe": return
	for r in rects:
		if r.end.x < m.cam_x or r.position.x > m.cam_x + 640: continue
		water.draw_texture_rect(white, Rect2(r.position - Vector2(0, 4), r.size + Vector2(0, 4)), false, Color(r.position.y / 1024.0, 0, 0))

func _draw_over() -> void:
	if m.screen == "title" or m.screen == "wardrobe": return
	var sim = m.sim; var t: float = m.time
	for y in sim.tiles.size():
		for x in range(maxi(0, int(m.cam_x / 32) - 1), mini(sim.lw, int(m.cam_x / 32) + 23)):
			var c: String = sim.tiles[y][x]
			if c == "L": over.draw_texture_rect_region(lily, Rect2(x * 32 - 4, y * 32 - 10 + sin(t * 1.8 + x) * 1.2, 40, 24), Rect2((x % 2) * 40, 0, 40, 24))
			elif c == "#" and not sim.solid(x, y - 1) and N.hs(x, y + 50) % 3 == 0:
				over.draw_texture_rect_region(grass, Rect2(x * 32 + N.hs(x, 4) % 10, y * 32 - 9, 24, 16), Rect2((int(t * 6 + x * 2) % 8) * 24, 32, 24, 16))
