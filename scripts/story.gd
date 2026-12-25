extends Node2D
## Poveștile animate (începutul, finalul) și cărarea dintre lumi: timpul, tastele și straturile.
## Scenele sunt în story_scenes.gd, pensulele în story_view.gd, fundalul în story_bg.gd.
const Bg := preload("res://scripts/story_bg.gd")
const View := preload("res://scripts/story_view.gd")
const Scenes := preload("res://scripts/story_scenes.gd")
const FADE := 24.0         # cât durează trecerea dintre scene
const PATH_LEN := 520      # cărarea dintre lumi, în pași
var m
var kind := "intro"        # intro, outro, path
var two := false
var t := 0
var scenes := []
var after: Callable
var from := 3              # cărarea: nivelul de la care pleacă
var bg_a: Bg; var bg_b: Bg; var group: CanvasGroup
var back: View; var front: View
var gray: ColorRect

func setup(main) -> void:
	m = main; bg_a = Bg.new(); bg_b = Bg.new(); group = CanvasGroup.new(); back = View.new(); front = View.new(); gray = ColorRect.new()
	for b in [bg_a, bg_b, back, front]: b.m = main
	for v in [back, front]: v.st = self
	back.layer = 0; front.layer = 1
	var copy := BackBufferCopy.new(); copy.copy_mode = BackBufferCopy.COPY_MODE_VIEWPORT
	gray.size = Vector2(640, 296); gray.mouse_filter = Control.MOUSE_FILTER_IGNORE; gray.material = ShaderMaterial.new(); gray.material.shader = preload("res://assets/gri.gdshader")
	group.add_child(bg_b)
	for n in [bg_a, group, back, copy, gray, front]: add_child(n)

func start(k: String, both: bool, f: Callable) -> void:
	kind = k; two = both; after = f; t = 0; scenes = Scenes.intro(both) if k == "intro" else Scenes.outro(both); _sync()
func start_path(lv: int, both: bool, f: Callable) -> void:
	kind = "path"; from = lv; two = both; after = f; t = 0; Audio.music("music_main"); _sync()

func total() -> int: return scenes.reduce(func(s, c): return s + c.d, 0)
func begin_of(i: int) -> int: return scenes.slice(0, i).reduce(func(s, c): return s + c.d, 0)
## scena la momentul tt: {i, lt, d}; gol după sfârșit
func at(tt: float) -> Dictionary:
	var a := 0
	for i in scenes.size():
		if tt < a + scenes[i].d: return {i = i, lt = tt - a, d = float(scenes[i].d)}
		a += scenes[i].d
	return {}

func _end() -> void: m.pressed.clear(); m.fade = 1.0; after.call()
func step() -> void:
	t += 1; var tap: bool = m.pressed.has("tap"); var q: Vector2 = m.get_viewport().get_mouse_position()
	if kind == "path":
		if t >= PATH_LEN or (t > 20 and (tap or m._p([KEY_ENTER, KEY_KP_ENTER, KEY_SPACE, KEY_ESCAPE, "j0_0", "j0_1", "j0_6"]))): _end()
		return
	var now := at(t)
	if now.is_empty(): _end(); return
	var s: Dictionary = scenes[now.i]; Audio.music("music_" + s.song)
	if s.has("cue"): s.cue.call(int(now.lt))
	if t < 20: return
	if m._p([KEY_ENTER, KEY_KP_ENTER, KEY_ESCAPE, "j0_1", "j0_6"]) or (tap and q.x > 500 and q.y < 44): Audio.play("poof"); _end(); return
	if tap or m._p([KEY_SPACE, KEY_RIGHT, KEY_D, "j0_0", "j0_14"]):
		var next := begin_of(now.i + 1); t = int(next - FADE) if t < next - FADE else next

func _process(_d: float) -> void: if visible: _sync()
## pregătește fundalul și griul pentru cadrul de acum
func _sync() -> void:
	var b := {}
	if kind == "path": b = Scenes.path_bg(self, clock())
	else:
		var now := at(clock()); if now.is_empty(): return
		b = scenes[now.i].bg.call(now.lt, now.d)
	bg_a.use(b.a); bg_a.cx = b.get("cx", 0.0); bg_a.dy = b.get("dy", -24.0)
	var k: float = b.get("k", 0.0); group.visible = k > 0
	if k > 0: bg_b.use(b.b); bg_b.cx = bg_a.cx; bg_b.dy = bg_a.dy; group.self_modulate.a = k
	var g: float = b.get("gray", 0.0); gray.visible = g > 0
	if g > 0:
		gray.material.set_shader_parameter("a", g); gray.material.set_shader_parameter("marginea", b.get("edge", -100.0))
		gray.material.set_shader_parameter("centru", b.get("center", Vector2.ZERO)); gray.material.set_shader_parameter("raza", b.get("radius", -1.0))
func clock() -> float: return maxf(0.0, t - 1 + m.alpha)
