extends Node2D
## Cerul și straturile de fundal, fiecare cu viteza lui.
const Themes := preload("res://scripts/themes.gd")
var m
var tex := {}
const PAR := {"far": 0.10, "mid": 0.24, "near": 0.46}

func _ready() -> void:
	for n in ["sky", "far", "mid", "near"]:
		for i in Themes.ALL.size(): tex["%s%d" % [n, i]] = load("res://assets/bg/%s%d.png" % [n, i])
	tex.room = load("res://assets/bg/camera.png")
	for n in ["sun", "moon", "clouds"]: tex[n] = load("res://assets/bg/%s.png" % n)
	tex.halo = load("res://assets/sprites/halo.png"); tex.dragon = load("res://assets/sprites/dragon_small.png")

func _process(_d: float) -> void: queue_redraw()

func _layer(n: String, th: int, cx: float, dy := 0.0) -> void:
	var off: float = m.snap(fposmod(cx * PAR[n], 960.0))
	for k in 2:
		if k * 960 - off < 640: draw_texture(tex["%s%d" % [n, th]], Vector2(k * 960 - off, dy))

func _draw() -> void:
	var th: int = m.theme(); var T: Dictionary = Themes.of(th); var t: float = m.time; var cx: float = m.cam_x
	var room: bool = not m.in_menu() and m.sim.secret != null
	if room: cx = m.sim.level_idx * 194.0
	draw_texture_rect(tex["sky%d" % th], Rect2(0, 0, 640, 360), true)
	if T.stars:
		for i in 70:
			var tw := 0.35 + 0.65 * absf(sin(t * (0.5 + (i % 5) * 0.22) + i * 1.7))
			var s := 2.0 if i % 9 == 0 else 1.0
			draw_rect(Rect2(posmod(i * 97 + (i * i * 13), 640), posmod(i * 53 + i * i * 7, 190), s, s), Color(1, 1, 0.92, tw))
	if T.aurora: _aurora(t)
	if T.fireworks: _fireworks(t)
	var orb: Vector2 = T.orb
	var r := 125.0 + sin(t * 0.8) * 4
	draw_texture_rect(tex.halo, Rect2(orb - Vector2(r, r), Vector2(r, r) * 2), false, T.glow)
	draw_texture(tex.moon if T.moon else tex.sun, orb - Vector2(36, 36))
	for i in 6 if T.clouds != null else 0:
		var sp := 3.0 + (i % 3) * 2.2
		var x := fposmod(i * 173.0 - t * sp - cx * (0.03 + (i % 3) * 0.02), 860.0) - 210
		var c: Color = T.clouds; c.a *= 0.7 + (i % 3) * 0.15
		draw_texture_rect_region(tex.clouds, Rect2(m.snap(x), 18 + (i * 47) % 92, 200, 60), Rect2((i % 3) * 200, 0, 200, 60), c)
	_layer("far", th, cx)
	if not m.in_menu() and m.sim.level_idx < 3 and m.sim.sky.wait <= 0 and not m.sim.duel: _sky_dragon(T.far_dragon)
	_layer("mid", th, cx)
	_layer("near", th, cx)
	if room: draw_texture(tex.room, Vector2.ZERO)

func _sky_dragon(tint: Color) -> void:
	# zboară în depărtare, între munți și dealuri
	var s: Dictionary = m.sim.sky; var x: float = lerpf(s.ox, s.x, m.alpha) * 2; var y: float = lerpf(s.oy, s.y, m.alpha) * 2 + 10
	var f := int(s.t * 0.1 / TAU * 16) % 16
	draw_set_transform(Vector2(x + (114 if s.dir > 0 else 0), y), 0, Vector2(-1 if s.dir > 0 else 1, 1))
	draw_texture_rect_region(tex.dragon, Rect2(0, 0, 114, 82), Rect2(f * 114, 82 if s.puff > 0 else 0, 114, 82), tint)
	if s.puff > 0:
		var k: float = 24 - s.puff
		for i in 4: draw_rect(Rect2(-6 - k - i * 5, 28 + sin(i + k * 0.3) * 3, 5 - i * 0.7, 5 - i * 0.7), Color("ffd93d") if k + i * 4 < 12 else Color(1, 0.5, 0.2, 0.7))
	draw_set_transform(Vector2.ZERO)

## aurora boreală: două perdele de lumină care se unduiesc
func _aurora(t: float) -> void:
	for k in 2:
		for x in range(0, 640, 4):
			var y := roundf((66 + k * 34 + sin(x * 0.010 + t * 0.55 + k * 2.0) * 24 + sin(x * 0.027 - t * 0.9 + k) * 10) / 2) * 2
			var a := (0.55 + 0.45 * sin(x * 0.05 + t * 1.3 + k * 3.0) * sin(x * 0.013 - t * 0.4)) * (0.8 if k == 0 else 0.55); var h := 60.0 + 22 * sin(x * 0.03 + t * 0.7)
			draw_rect(Rect2(x, y - h * 0.5, 4, h * 0.5), Color(0.66, 0.42, 1, 0.16 * a)); draw_rect(Rect2(x, y - h * 0.2, 4, h * 0.2), Color(0.5, 0.6, 1, 0.18 * a))
			draw_rect(Rect2(x, y, 4, h * 0.22), Color(0.36, 1, 0.66, 0.5 * a)); draw_rect(Rect2(x, y + h * 0.22, 4, h * 0.26), Color(0.32, 0.95, 0.66, 0.28 * a)); draw_rect(Rect2(x, y + h * 0.48, 4, h * 0.3), Color(0.3, 0.9, 0.7, 0.12 * a))

func _fireworks(t: float) -> void: _fireworks_on(self, t)
func _fireworks_on(ci: CanvasItem, t: float) -> void:
	for k in 4:
		var tt := t + k * 0.83; var n := int(tt / 3.3); var u := fposmod(tt, 3.3)
		var c := Vector2(50 + posmod(n * 197 + k * 151, 540), 44 + posmod(n * 71 + k * 37, 96)); var col := [Color("ffd93d"), Color("ff7aa2"), Color("8fe0c8"), Color("ff5c4c"), Color("b8a0ff")][(n + k) % 5] as Color
		if u < 0.5:
			for q in 5: ci.draw_rect(Rect2(c.x, c.y + (0.5 - u) * 300 + q * 5, 2, 4), Color(1, 0.85, 0.4, 0.9 - q * 0.17))
		elif u < 2.0:
			var v := (u - 0.5) / 1.5; var r := 62.0 * (1.0 - pow(1.0 - v, 3)); var a := minf(1, (1.0 - v) * 1.8)
			ci.draw_texture_rect(tex.halo, Rect2(c - Vector2(80, 80), Vector2(160, 160)), false, Color(col, 0.35 * (1.0 - v)))
			for ring in 3:
				for i in 18:
					var d := Vector2.from_angle(i * TAU / 18 + ring * 0.17); var rr: float = r * [1.0, 0.72, 0.42][ring]; var s := 3.0 if v < 0.5 and ring == 0 else 2.0
					var q: Vector2 = c + d * rr + Vector2(0, v * v * 22)
					ci.draw_rect(Rect2(roundf(q.x), roundf(q.y), s, s), Color(col.lerp(Color.WHITE, 0.6 if (i + int(t * 14)) % 3 == 0 else 0.0), a)); if ring == 0: q -= d * 6; ci.draw_rect(Rect2(roundf(q.x), roundf(q.y), 2, 2), Color(col, a * 0.45))
