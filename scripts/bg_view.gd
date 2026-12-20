extends Node2D
## Cerul și straturile de fundal, fiecare cu viteza lui.
var m
var tex := {}
const PAR := {"far": 0.10, "mid": 0.24, "near": 0.46}

func _ready() -> void:
	for n in ["sky", "far", "mid", "near"]:
		for i in 4: tex["%s%d" % [n, i]] = load("res://assets/bg/%s%d.png" % [n, i])
	for n in ["sun", "moon", "clouds"]: tex[n] = load("res://assets/bg/%s.png" % n)
	tex.halo = load("res://assets/sprites/halo.png"); tex.dragon = load("res://assets/sprites/dragon_small.png")

func _process(_d: float) -> void: queue_redraw()

func _layer(n: String, th: int, cx: float, dy := 0.0) -> void:
	var off: float = m.snap(fposmod(cx * PAR[n], 960.0))
	for k in 2:
		if k * 960 - off < 640: draw_texture(tex["%s%d" % [n, th]], Vector2(k * 960 - off, dy))

func _draw() -> void:
	var th: int = m.theme(); var t: float = m.time; var cx: float = m.cam_x
	draw_texture_rect(tex["sky%d" % th], Rect2(0, 0, 640, 360), true)
	if th == 3:
		for i in 70:
			var tw := 0.35 + 0.65 * absf(sin(t * (0.5 + (i % 5) * 0.22) + i * 1.7))
			var s := 2.0 if i % 9 == 0 else 1.0
			draw_rect(Rect2(posmod(i * 97 + (i * i * 13), 640), posmod(i * 53 + i * i * 7, 190), s, s), Color(1, 1, 0.92, tw))
	var orb := Vector2(540, 64) if th != 2 else Vector2(500, 150)
	var glow := [Color(1, 0.96, 0.7, 0.55), Color(1, 1, 0.86, 0.5), Color(1, 0.75, 0.45, 0.75), Color(0.75, 0.72, 1, 0.4)][th] as Color
	var r := 125.0 + sin(t * 0.8) * 4
	draw_texture_rect(tex.halo, Rect2(orb - Vector2(r, r), Vector2(r, r) * 2), false, glow)
	draw_texture(tex.moon if th == 3 else tex.sun, orb - Vector2(36, 36))
	var cc := [Color.WHITE, Color.WHITE, Color(1, 0.78, 0.74, 0.9), Color(0.42, 0.36, 0.66, 0.55)][th] as Color
	for i in 6:
		var sp := 3.0 + (i % 3) * 2.2
		var x := fposmod(i * 173.0 - t * sp - cx * (0.03 + (i % 3) * 0.02), 860.0) - 210
		var c := cc; c.a *= 0.7 + (i % 3) * 0.15
		draw_texture_rect_region(tex.clouds, Rect2(m.snap(x), 18 + (i * 47) % 92, 200, 60), Rect2((i % 3) * 200, 0, 200, 60), c)
	_layer("far", th, cx)
	if m.screen != "title" and m.screen != "wardrobe" and m.sim.dragon == null and m.sim.sky.wait <= 0: _sky_dragon(th)
	_layer("mid", th, cx)
	_layer("near", th, cx)

func _sky_dragon(th: int) -> void:
	# zboară în depărtare, între munți și dealuri
	var s: Dictionary = m.sim.sky; var x: float = lerpf(s.ox, s.x, m.alpha) * 2; var y: float = lerpf(s.oy, s.y, m.alpha) * 2 + 10
	var f := int(s.t * 0.1 / TAU * 16) % 16
	var tint := [Color(0.86, 0.9, 1), Color(0.84, 0.95, 0.98), Color(0.86, 0.66, 0.78), Color(0.6, 0.55, 0.85)][th] as Color
	draw_set_transform(Vector2(x + (114 if s.dir > 0 else 0), y), 0, Vector2(-1 if s.dir > 0 else 1, 1))
	draw_texture_rect_region(tex.dragon, Rect2(0, 0, 114, 82), Rect2(f * 114, 82 if s.puff > 0 else 0, 114, 82), tint)
	if s.puff > 0:
		var k: float = 24 - s.puff
		for i in 4: draw_rect(Rect2(-6 - k - i * 5, 28 + sin(i + k * 0.3) * 3, 5 - i * 0.7, 5 - i * 0.7), Color("ffd93d") if k + i * 4 < 12 else Color(1, 0.5, 0.2, 0.7))
	draw_set_transform(Vector2.ZERO)
