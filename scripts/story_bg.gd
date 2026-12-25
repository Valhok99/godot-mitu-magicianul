extends "res://scripts/bg_view.gd"
## Fundalul unei scene din poveste: cerul unei lumi, peisajul alteia, colorate după moment.
const LOOK := {
	dusk = {sky = 2, land = 0, tint = Color(0.60, 0.50, 0.86), moon = true, stars = true, orb = Vector2(92, 62), glow = Color(1, 0.94, 0.8, 0.45), clouds = Color(0.62, 0.46, 0.76, 0.6)},
	night = {sky = 3, land = 0, tint = Color(0.40, 0.38, 0.72), moon = true, stars = true, orb = Vector2(92, 62), glow = Color(0.75, 0.72, 1, 0.45), clouds = Color(0.42, 0.36, 0.66, 0.5)},
	storm = {sky = 3, land = 0, skytint = Color(0.62, 0.62, 0.70), tint = Color(0.34, 0.34, 0.50), orb = null, stars = false, clouds = Color(0.26, 0.24, 0.36, 0.95)},
	day = {sky = 0, land = 0, orb = Vector2(560, 58)},
	dawn = {sky = 2, land = 0, tint = Color(1.0, 0.80, 0.84), orb = Vector2(500, 128), glow = Color(1, 0.8, 0.5, 0.85), clouds = Color(1, 0.8, 0.78, 0.9)},
	starry = {sky = 3, land = -1, moon = true, stars = true, orb = null, clouds = null},
}
var look := {}
var cx := 0.0
var dy := -24.0

func use(n) -> void: # numele unei imagini din LOOK sau numărul unei lumi
	look = LOOK[n].merged(Themes.of(0)) if n is String else Themes.of(n).merged({sky = n, land = n})

func _layer(n: String, th: int, c: float, y := 0.0) -> void:
	var off: float = m.snap(fposmod(c * PAR[n], 960.0))
	for k in 2: if k * 960 - off < 640: draw_texture(tex["%s%d" % [n, th]], Vector2(k * 960 - off, y), look.tint)

func _draw() -> void:
	if look.is_empty(): return
	var t: float = m.time
	draw_texture_rect(tex["sky%d" % look.sky], Rect2(0, 0, 640, 360), true, look.get("skytint", Color.WHITE))
	if look.stars:
		for i in 90: var s := 2.0 if i % 7 == 0 else 1.0; draw_rect(Rect2(posmod(i * 97 + i * i * 13, 640), posmod(i * 53 + i * i * 7, 190 if look.land >= 0 else 270), s, s), Color(1, 1, 0.92, 0.35 + 0.65 * absf(sin(t * (0.5 + (i % 5) * 0.22) + i * 1.7))))
	if look.aurora: _aurora(t)
	if look.fireworks: _fireworks(t)
	if look.orb != null:
		var r := 125.0 + sin(t * 0.8) * 4; draw_texture_rect(tex.halo, Rect2(look.orb - Vector2(r, r), Vector2(r, r) * 2), false, look.glow); draw_texture(tex.moon if look.moon else tex.sun, look.orb - Vector2(36, 36))
	for i in 6 if look.clouds != null else 0:
		var x := fposmod(i * 173.0 - t * (3.0 + (i % 3) * 2.2) - cx * (0.03 + (i % 3) * 0.02), 860.0) - 210
		draw_texture_rect_region(tex.clouds, Rect2(m.snap(x), 10 + (i * 47) % 92, 200, 60), Rect2((i % 3) * 200, 0, 200, 60), look.clouds)
	if look.land >= 0: for n in ["far", "mid", "near"]: _layer(n, look.land, cx, dy)
