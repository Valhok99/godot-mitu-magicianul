extends Node2D
## Pornește jocul: ecrane, taste, cameră. Regulile sunt în sim.gd, desenul în *_view.gd.
const Sim := preload("res://scripts/sim.gd")
const Themes := preload("res://scripts/themes.gd")
const Levels := preload("res://scripts/levels.gd")
const Menus := preload("res://scripts/menus.gd")

var sim := Sim.new()
var screen := "title"      # title, wardrobe, missions, settings, story, path, play, pause
var time := 0.0            # secunde, pentru animații
var alpha := 0.0           # cât s-a scurs din pasul curent (0..1)
var cam_x := 0.0
var menu := 0
var p1_view := "cat"
var acc_view := {"cat": 0, "pigeon": 0, "frog": 0}
var keys := {}
var pressed := {}
var touch := {"L": false, "R": false, "J": false, "M": false, "P": false}
var fade := 1.0            # tranziția dintre ecrane
var shown_level := -1
var menus := Menus.new()     # setările și misiunile
@onready var world: Node2D = $World
@onready var level_view: Node2D = $World/Level
@onready var front_view: Node2D = $World/Front
var release_on_blur := true   # eliberează tastele când fereastra pierde focusul (testele îl opresc)
var _shake := Vector2.ZERO

func _ready() -> void:
	for n in [$Background, $World/Level, $World/Actors, $World/Front, $World/Lights, $HUD/View]: n.m = self
	menus.m = self; $Story.setup(self); $Light/Rect.material = ShaderMaterial.new(); $Light/Rect.material.shader = preload("res://assets/lumina.gdshader")
	apply_settings()
	p1_view = Save.p1_kind; acc_view = Save.acc.duplicate()
	sim.start(false, Save.p1_kind)
	# pentru teste: godot --path godot -- --nivel=12 --jucatori=2
	var lv := 0; var two := false
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--nivel="): lv = clampi(int(a.get_slice("=", 1)), 1, Levels.LEVELS.size())
		if a == "--jucatori=2": two = true
	if lv > 0: start_game(two, lv - 1)
	elif two: menu = 1

## setările care țin de ecran
func apply_settings() -> void:
	Save.apply(); $Light.visible = Save.opt.lumina != 100; $Light/Rect.material.set_shader_parameter("k", Save.opt.lumina / 100.0)

## din meniu: prima dată începe cu povestea
func play_game(two: bool) -> void:
	if Save.story_seen: start_game(two); return
	Save.story_seen = true; Save.store(); story("intro", two, func(): start_game(two))
func story(kind: String, two: bool, after: Callable) -> void:
	screen = "story"; fade = 1.0; pressed.clear(); $Story.start(kind, two, after)

func start_game(two: bool, lv := 0) -> void:
	sim.difficulty = Save.opt.dificultate
	sim.start(two, Save.p1_kind, lv); screen = "play"; fade = 1.0; Audio.play("start"); _sync_level()

func _sync_level() -> void:
	shown_level = sim.level_idx; fade = 1.0
	level_view.bake(); front_view.bake()

func theme() -> int: return 3 if in_menu() else sim.level_idx
## ecranele care nu arată nivelul
func in_menu() -> bool: return screen in ["title", "wardrobe", "missions"] or (screen == "settings" and menus.back == "title")
## rotunjește la pixelii ecranului, ca mișcarea să fie lină, dar fără tremur
func snap(v: float) -> float:
	var s := get_viewport().get_screen_transform().get_scale().x
	return roundf(v * s) / s

# ------------------------------------------------------------ taste, controller, ecran tactil
func _input(e: InputEvent) -> void:
	var id = null; var down := false
	if e is InputEventKey:
		if e.echo: return
		id = e.physical_keycode if e.physical_keycode else e.keycode; down = e.pressed
		if id == KEY_SHIFT: id = "shift_r" if e.location == KEY_LOCATION_RIGHT else "shift_l"
	elif e is InputEventJoypadButton: id = "j%d_%d" % [e.device, e.button_index]; down = e.pressed
	elif e is InputEventJoypadMotion and e.axis == JOY_AXIS_LEFT_X:
		_press("j%d_L" % e.device, e.axis_value < -0.4); _press("j%d_R" % e.device, e.axis_value > 0.4); return
	elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and e.pressed and not (screen == "play" and sim.state == "play"): pressed["tap"] = true; return
	if id != null: _press(id, down)

func _press(id, down: bool) -> void:
	if down and not keys.get(id, false): pressed[id] = true
	keys[id] = down
func set_touch(k: String, down: bool) -> void:
	if down and not touch[k]: pressed["t" + k] = true
	touch[k] = down
func _notification(what: int) -> void:
	if release_on_blur and what in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_WM_WINDOW_FOCUS_OUT]: keys.clear()

func _h(a: Array) -> bool:
	for k in a: if keys.get(k, false): return true
	return false
func _p(a: Array) -> bool:
	for k in a: if pressed.has(k): return true
	return false

func _pad(d: int) -> Dictionary:
	var j := "j%d_" % d
	return {L = [j + "L", j + "13"], R = [j + "R", j + "14"], RUN = [j + "9", j + "10", j + "1"], J = [j + "0"], M = [j + "2", j + "3"]}

func _controls() -> void:
	var a := _pad(0)
	var K := {}
	if sim.two:
		var b := _pad(1)
		K = {0: {L = [KEY_A], R = [KEY_D], RUN = ["shift_l"], J = [KEY_W, KEY_SPACE, KEY_Z], M = [KEY_X, KEY_F]},
			1: {L = [KEY_LEFT], R = [KEY_RIGHT], RUN = ["shift_r"], J = [KEY_UP], M = [KEY_DOWN, KEY_ENTER]}}
		for k in a: K[0][k] += a[k]; K[1][k] += b[k]
	else:
		K = {0: {L = [KEY_LEFT, KEY_A], R = [KEY_RIGHT, KEY_D], RUN = ["shift_l", "shift_r"], J = [KEY_SPACE, KEY_UP, KEY_W, KEY_Z], M = [KEY_X, KEY_J, KEY_K]}}
		for k in a: K[0][k] += a[k]
	for p in sim.players:
		var q: Dictionary = K[p.slot]; var t: bool = p.slot == 0
		p.c.L = _h(q.L) or (t and touch.L); p.c.R = _h(q.R) or (t and touch.R); p.c.RUN = _h(q.RUN)
		p.c.JH = _h(q.J) or (t and touch.J); p.c.JP = _p(q.J) or (t and pressed.has("tJ"))
		p.c.MH = _h(q.M) or (t and touch.M); p.c.MP = _p(q.M) or (t and pressed.has("tM"))

const OK := [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE, "tap", "j0_0", "j0_6"]

static func is_fullscreen() -> bool: return DisplayServer.window_get_mode() in [DisplayServer.WINDOW_MODE_FULLSCREEN, DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN]
static func toggle_fullscreen() -> void: DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if is_fullscreen() else DisplayServer.WINDOW_MODE_FULLSCREEN)

func _physics_process(_d: float) -> void:
	if pressed.has(KEY_M): Audio.muted = not Audio.muted
	if _p([KEY_F11]): toggle_fullscreen()
	match screen:
		"title": _title()
		"wardrobe": _wardrobe()
		"settings": menus.settings()
		"missions": menus.missions()
		"story", "path": $Story.step()
		"pause":
			if _p([KEY_5, KEY_KP_5, "j0_3"]) or (pressed.has("tap") and absf(get_viewport().get_mouse_position().y - 226) < 14): menus.open_settings("pause")
			elif _p([KEY_P, KEY_ESCAPE, KEY_ENTER, "tap", "tP", "j0_6"]): screen = "play"; Audio.duck(false)
		"play": _game()
	pressed.clear()

func _title() -> void:
	Audio.music("music_main")
	if _p([KEY_DOWN, KEY_S, "j0_12"]): menu = (menu + 1) % 5; Audio.play("bump")
	if _p([KEY_UP, KEY_W, "j0_11"]): menu = (menu + 4) % 5; Audio.play("bump")
	for i in 5: if _p([KEY_1 + i, KEY_KP_1 + i]): menu = i; _choose(); return
	if pressed.has("tap"): _tap_title()
	elif _p(OK): _choose()
func _choose() -> void:
	match menu:
		0, 1: play_game(menu == 1)
		2: _open_wardrobe()
		3: menus.open_missions()
		4: menus.open_settings("title")
const MENU_Y := 130.0
const MENU_DY := 20.0
func _tap_title() -> void:
	var y := get_viewport().get_mouse_position().y
	var i := floori((y - MENU_Y + 3) / MENU_DY)
	if i >= 0 and i < 5: menu = i; _choose()
func _open_wardrobe() -> void:
	screen = "wardrobe"; fade = 1.0; acc_view = Save.acc.duplicate(); p1_view = Save.p1_kind; Audio.play("coin")

func _wardrobe() -> void:
	if _p([KEY_W, KEY_S, "j0_11", "j0_12"]):
		p1_view = "frog" if p1_view == "cat" else "cat"; Audio.play("jump")
		if p1_view == "cat" or Save.frog_owned: Save.p1_kind = p1_view
	if Save.FROG_FOR_POINTS and pressed.has(KEY_C) and p1_view == "frog" and not Save.frog_owned:
		if Save.wallet >= Save.FROG_PRICE: Save.wallet -= Save.FROG_PRICE; Save.frog_owned = true; Save.p1_kind = "frog"; Audio.play("heart"); Save.store()
		else: Audio.play("bump")
	if _p([KEY_A, "j0_13"]): _acc(p1_view, -1)
	if _p([KEY_D, "j0_14"]): _acc(p1_view, 1)
	if _p([KEY_LEFT, "j1_13"]): _acc("pigeon", -1)
	if _p([KEY_RIGHT, "j1_14"]): _acc("pigeon", 1)
	if pressed.has("tap"):
		var q := get_viewport().get_mouse_position()
		if q.y > 320: _leave_wardrobe()
		else: _acc(p1_view if q.x < 320 else "pigeon", 1 if fposmod(q.x, 320) > 160 else -1)
	elif _p([KEY_ENTER, KEY_KP_ENTER, KEY_ESCAPE, KEY_SPACE, "j0_0", "j0_1", "j0_6"]): _leave_wardrobe()
func _leave_wardrobe() -> void: Save.store(); screen = "title"; fade = 1.0
func _acc(k: String, d: int) -> void:
	var n: int = Save.ACC[k].size(); acc_view[k] = (acc_view[k] + d + n) % n
	if Save.unlocked(k, acc_view[k]): Save.acc[k] = acc_view[k]; Audio.play("coin")
	else: Audio.play("bump")

func _game() -> void:
	if sim.state in ["over", "win"]:
		if _p(OK): screen = "title"; fade = 1.0; sim.start(false, Save.p1_kind)
		sim.frame += 1; return
	if sim.state == "play" and sim.super_t == 0 and _p([KEY_P, KEY_ESCAPE, "tP", "j0_6"]): screen = "pause"; Audio.duck(true); return
	_controls()
	var was: String = sim.state
	sim.step()
	if sim.state == "win": # întâi povestea de final, apoi premiile
		Save.bank_score(sim.score); Missions.reach("scor", sim.score); Missions.world_saved(sim); sim.sfx.clear(); Audio.music("")
		story("outro", sim.two, func(): screen = "play"; fade = 1.0; Audio.music(""); Audio.play("clear")); return
	for s in sim.sfx: Audio.play(s)
	sim.sfx.clear()
	for e in sim.events: Missions.add(e)
	sim.events.clear()
	if sim.state == "clear" and was != "clear": Missions.level_cleared(sim)
	if sim.frame % 15 == 0 or sim.state == "over": Missions.reach("scor", sim.score)
	if sim.level_idx != shown_level:
		var from := shown_level; _sync_level()
		if sim.level_idx > from and from in [3, 7]: screen = "path"; $Story.start_path(from, sim.two, func(): screen = "play"; fade = 1.0)
	if sim.state == "over": Save.bank_score(sim.score); Audio.music("")
	else: Audio.music("music_boss" if sim.dragon else "music_main")
	var k := minf(sim.shake, 16) * 0.22
	_shake = Vector2(randf_range(-k, k), randf_range(-k, k)) if sim.shake > 0 and Save.opt.tremur else Vector2.ZERO

func _process(d: float) -> void:
	var frozen := screen == "pause" or (screen == "settings" and menus.back == "pause")
	if not frozen and not (screen == "play" and sim.super_t > 0): time += d
	alpha = Engine.get_physics_interpolation_fraction()
	if frozen or (screen == "play" and (sim.super_t > 0 or sim.state in ["over", "win"])): alpha = 1.0
	fade = maxf(0.0, fade - d * 2.4)
	if in_menu(): cam_x = time * 34
	else: cam_x = snap(lerpf(sim.ocam, sim.cam, alpha) * 2 + _shake.x)
	var tale := screen in ["story", "path"]; world.visible = not tale; $Background.visible = not tale; $Story.visible = tale
	world.position = Vector2.ZERO if in_menu() else Vector2(-cam_x, snap(8 + _shake.y))
	var tint: Color = Themes.of(theme()).tint
	level_view.modulate = tint; $World/Actors.modulate = tint.lerp(Color.WHITE, 0.45); front_view.modulate = tint
