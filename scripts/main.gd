extends Node2D
## Pornește jocul: ecrane, taste, cameră. Regulile sunt în sim.gd, desenul în *_view.gd.
const Sim := preload("res://scripts/sim.gd")
const Themes := preload("res://scripts/themes.gd")
const Levels := preload("res://scripts/levels.gd")
const Menus := preload("res://scripts/menus.gd")
const Screens := preload("res://scripts/screens.gd")
const ModesMenu := preload("res://scripts/modes_menu.gd")
const Txt := preload("res://scripts/px_text.gd")
const Lang := preload("res://scripts/lang.gd")

var sim := Sim.new()
var screen := "title"      # title, wardrobe, missions, settings, map, album, card, raceMenu, duelMenu, story, path, play, pause
var time := 0.0            # secunde, pentru animații
var alpha := 0.0           # cât s-a scurs din pasul curent (0..1)
var cam_x := 0.0
var menu := 0
var p1_view := "cat"
var acc_view := {"cat": 0, "pigeon": 0, "frog": 0}
var keys := {}
var pressed := {}
var touch := {"L": false, "R": false, "J": false, "M": false, "P": false, "L2": false, "R2": false, "J2": false, "M2": false}
var held := {}              # de câți pași e ținută fiecare direcție pe ecranul tactil
var fade := 1.0            # tranziția dintre ecrane
var shown_level := -1
var shown_map := -1          # harta desenată acum (sim.map_id)
var menus := Menus.new()     # setările și misiunile
var screens := Screens.new() # harta, albumul, cărțile poștale
var modes := ModesMenu.new() # cursa și duelul
@onready var world: Node2D = $World
@onready var level_view: Node2D = $World/Level
@onready var front_view: Node2D = $World/Front
var release_on_blur := true   # eliberează tastele când fereastra pierde focusul (testele îl opresc)
var _shake := Vector2.ZERO

func _ready() -> void:
	for n in [$Background, $World/Level, $World/Actors, $World/Front, $World/Lights, $HUD/View]: n.m = self
	menus.m = self; screens.m = self; modes.m = self; Input.joy_connection_changed.connect(_joy_changed)
	load_progress(); $Story.setup(self); $Light/Rect.material = ShaderMaterial.new(); $Light/Rect.material.shader = preload("res://assets/lumina.gdshader")
	apply_settings()
	p1_view = Save.p1_kind; acc_view = Save.acc.duplicate()
	sim.start(false, Save.p1_kind)
	# pentru teste: godot --path godot -- --nivel=12 --jucatori=2
	var lv := 0; var two := false
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--nivel="): lv = clampi(int(a.get_slice("=", 1)), 1, Levels.LEVELS.size())
		if a == "--jucatori=2": two = true
		if a.begins_with("--cursa"): modes.daily = a.ends_with("zilei"); modes.race_go.call_deferred("--jucatori=2" in OS.get_cmdline_user_args())
		if a.begins_with("--duel="): modes.duel_go.call_deferred(clampi(int(a.get_slice("=", 1)), 0, 3) - 1)
	if lv > 0: start_game(two, lv - 1)
	elif two: menu = 1

## setările care țin de ecran
func apply_settings() -> void:
	Save.apply(); $Light.visible = Save.opt.lumina != 100; $Light/Rect.material.set_shader_parameter("k", Save.opt.lumina / 100.0)

## ce ține minte jocul între partide: cărțile, stelele, recordurile
func load_progress() -> void: sim.cards = Save.cards; sim.stars = Save.stars; sim.race_best = Save.race_best; sim.day_best = Save.day_best; sim.duel_wins = Save.duel_wins
func keep_progress() -> void: Save.race_best = sim.race_best; Save.day_best = sim.day_best; Save.store()
## din meniu: la primul joc pornești direct (cu povestea), apoi alegi nivelul pe hartă
func play_game(two: bool) -> void:
	if Missions.levels_done() > 0: screens.open_map(two)
	else: start_game(two)
func story(kind: String, two: bool, after: Callable) -> void:
	screen = "story"; fade = 1.0; pressed.clear(); $Story.start(kind, two, after)

func start_game(two: bool, lv := 0) -> void:
	sim.difficulty = Save.opt.dificultate
	sim.start(two, Save.p1_kind, lv); Audio.play("start"); enter_play()
	if lv == 0 and not Save.story_seen: Save.story_seen = true; Save.store(); story("intro", two, func(): screen = "play"; fade = 1.0)
func enter_play() -> void: screen = "play"; fade = 1.0; was_state = "play"; held.clear(); Audio.duck(false); _sync_level()
## din pauză: ieși, iar punctele strânse până acum rămân
func leave_game() -> void:
	Audio.duck(false)
	if sim.duel: modes.open_duel(); return
	Save.bank_score(sim.score); var two: bool = sim.two
	if sim.race: sim.start(false, Save.p1_kind); modes.open_race()
	else: screens.open_map(two, sim.level_idx)
var was_state := "play"

func _sync_level() -> void:
	shown_level = sim.level_idx; shown_map = sim.map_id; fade = 0.5 if sim.race else 1.0
	level_view.bake(); front_view.bake()

func theme() -> int:
	if screen == "raceMenu": return modes.race_theme()
	if screen == "duelMenu": return 8
	return 3 if in_menu() else (11 if sim.state == "duelWin" else sim.level_idx)
## ecranele care nu arată nivelul
func in_menu() -> bool: return screen in ["title", "wardrobe", "missions", "raceMenu", "duelMenu"] or (screen == "play" and sim.state == "duelWin") or (screen == "settings" and menus.back == "title")
## rotunjește la pixelii ecranului, ca mișcarea să fie lină, dar fără tremur
func snap(v: float) -> float:
	var s := get_viewport().get_screen_transform().get_scale().x
	return roundf(v * s) / s

# ------------------------------------------------------------ taste, controller, ecran tactil
func _input(e: InputEvent) -> void:
	var id = null; var down := false
	if e is InputEventKey:
		if e.echo: return
		Txt.pad = {}; id = e.physical_keycode if e.physical_keycode else e.keycode; down = e.pressed
		if id == KEY_SHIFT: id = "shift_r" if e.location == KEY_LOCATION_RIGHT else "shift_l"
	elif e is InputEventJoypadButton or e is InputEventJoypadMotion: _joy(e); return
	elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and e.pressed and not (screen == "play" and sim.state == "play"): pressed["tap"] = true; return
	if id != null: _press(id, down)

# Orice controller: apeși un buton și intră în joc. Primul e Mițu, al doilea Gugu; cu unul singur, celălalt rămâne pe tastatură.
var seats := [-1, -1]      # ce controller stă pe locul fiecărui jucător; -1 = nimeni
var freed := 0             # locul rămas liber ultima dată
var pad_note := {}         # mesajul despre controllere: {s, t}
var _dirs := {}            # de câți pași e ținută o direcție în meniuri
static func pad_kind(n: String) -> String:
	n = n.to_lower()
	for k in ["sony", "playstation", "dualshock", "dualsense", "ps3", "ps4", "ps5", "054c"]: if k in n: return "sony"
	for k in ["nintendo", "switch", "joy-con", "joycon", "057e"]: if k in n: return "nintendo"
	return "xbox"
func _pad_hints(dev: int) -> void: Txt.pad = Txt.PADS[pad_kind(Input.get_joy_name(dev))].duplicate(); Txt.pad.seats = seats.map(func(x): return x >= 0)
func _joy(e: InputEvent) -> void:
	var seat := seats.find(e.device)
	if seat < 0: # locul se ocupă la prima apăsare de buton, iar apăsarea aceea nu face nimic în joc
		if not (e is InputEventJoypadButton and e.pressed): return
		seat = freed if seats[freed] < 0 else seats.find(-1)
		if seat < 0: return
		seats[seat] = e.device; freed = 0; _pad_hints(e.device); Audio.play("yay")
		if sim.two and screen != "title": _tell_pairs()
		else: pad_note = {s = "CONTROLLER CONECTAT", t = 120}
		return
	var j := "j%d_" % seat
	if e is InputEventJoypadMotion:
		match e.axis:
			JOY_AXIS_LEFT_X: _press(j + "13", e.axis_value < -0.4); _press(j + "14", e.axis_value > 0.4)
			JOY_AXIS_LEFT_Y: _press(j + "11", e.axis_value < -0.5); _press(j + "12", e.axis_value > 0.5)
			JOY_AXIS_TRIGGER_LEFT, JOY_AXIS_TRIGGER_RIGHT: _press(j + "T%d" % e.axis, e.axis_value > 0.5)
		return
	if e.pressed: _pad_hints(e.device)
	if e.button_index == JOY_BUTTON_BACK:
		if e.pressed and (screen == "map" and screens.two or screen in ["play", "pause"] and sim.two): seats.reverse(); keys.clear(); _tell_pairs(); Audio.play("coin")
		return
	_press(j + str(e.button_index), e.pressed)
func _tell_pairs() -> void:
	var who := func(i: int) -> String: return "CONTROLLER" if seats[i] >= 0 else Lang.t("TASTATURĂ")
	pad_note = {s = "%s: %s   GUGU: %s" % [Save.NAMES[Save.p1_kind], who.call(0), who.call(1)], t = 120}
## un controller deconectat (sau rămas fără baterie) pune jocul pe pauză
func _joy_changed(dev: int, on: bool) -> void:
	var i := seats.find(dev)
	if on or i < 0: return
	seats[i] = -1; freed = i; keys.clear(); Txt.pad = {}; pad_note = {s = "CONTROLLER DECONECTAT", t = 120}
	if screen == "play" and sim.state == "play": screen = "pause"; Audio.duck(true)
## în meniuri ascultă amândouă controllerele, iar o direcție ținută apăsat merge mai departe prin listă
func _pad_menu() -> void:
	if pad_note: pad_note.t -= 1; if pad_note.t <= 0: pad_note = {}
	for s in 2:
		for d in [11, 12, 13, 14]:
			var k := "j%d_%d" % [s, d]; _dirs[k] = int(_dirs.get(k, 0)) + 1 if keys.get(k, false) else 0
			if _dirs[k] > 24 and _dirs[k] % 8 == 0 and not (screen == "play"): pressed[k] = true
	if screen != "wardrobe" and not (screen == "play" and sim.state == "play"):
		for k in pressed.keys(): if k is String and k.begins_with("j1_"): pressed["j0" + k.substr(2)] = true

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
	return {L = [j + "13"], R = [j + "14"], RUN = [j + "9", j + "10", j + "T4", j + "T5"], J = [j + "0"], M = [j + "2", j + "1"]}

func _controls() -> void:
	var a := _pad(0)
	for k in touch: held[k] = int(held.get(k, 0)) + 1 if touch[k] else 0
	var K := {}
	if sim.two:
		var b := _pad(1)
		K = {0: {L = [KEY_A], R = [KEY_D], RUN = ["shift_l"], J = [KEY_W, KEY_SPACE, KEY_Z], M = [KEY_X, KEY_F]},
			1: {L = [KEY_LEFT], R = [KEY_RIGHT], RUN = ["shift_r"], J = [KEY_UP], M = [KEY_DOWN, KEY_ENTER]}}
		for k in a: K[0][k] += a[k]; K[1][k] += b[k]
	else:
		K = {0: {L = [KEY_LEFT, KEY_A], R = [KEY_RIGHT, KEY_D], RUN = ["shift_l", "shift_r"], J = [KEY_SPACE, KEY_UP, KEY_W, KEY_Z], M = [KEY_X, KEY_J, KEY_K]}}
		var b := _pad(1)
		for k in a: K[0][k] += a[k] + b[k]
	for p in sim.players:
		var q: Dictionary = K[p.slot]; var e: String = "2" if p.slot else ""   # butoanele lui Gugu pe ecranul tactil
		p.c.L = _h(q.L) or touch["L" + e]; p.c.R = _h(q.R) or touch["R" + e]; p.c.RUN = _h(q.RUN) or held["L" + e] > 25 or held["R" + e] > 25
		p.c.JH = _h(q.J) or touch["J" + e]; p.c.JP = _p(q.J) or pressed.has("tJ" + e)
		p.c.MH = _h(q.M) or touch["M" + e]; p.c.MP = _p(q.M) or pressed.has("tM" + e)

const OK := [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE, "tap", "j0_0", "j0_6", "tJ", "tJ2"]

static func is_fullscreen() -> bool: return DisplayServer.window_get_mode() in [DisplayServer.WINDOW_MODE_FULLSCREEN, DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN]
static func toggle_fullscreen() -> void: DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if is_fullscreen() else DisplayServer.WINDOW_MODE_FULLSCREEN)

func _physics_process(_d: float) -> void:
	_pad_menu()
	if pressed.has(KEY_M): Audio.muted = not Audio.muted
	if _p([KEY_F11]): toggle_fullscreen()
	match screen:
		"title": _title()
		"wardrobe": _wardrobe()
		"settings": menus.settings()
		"missions": menus.missions()
		"map": screens.map()
		"album": screens.album()
		"card": screens.card_step()
		"raceMenu": modes.race_menu()
		"duelMenu": modes.duel_menu()
		"story", "path": $Story.step()
		"pause":
			var q := get_viewport().get_mouse_position(); var tap := pressed.has("tap") and q.x > 200 and q.x < 440
			if _p([KEY_4, KEY_KP_4, "j0_3"]) or (tap and absf(q.y - 210) < 20): menus.open_settings("pause")
			elif _p([KEY_5, KEY_KP_5, "j0_2"]) or (tap and absf(q.y - 249) < 15): leave_game()
			elif _p([KEY_P, KEY_ESCAPE, KEY_ENTER, "tap", "tP", "j0_6"]): screen = "play"; Audio.duck(false)
		"play": _game()
	pressed.clear()

## rândurile: 1 jucător, 2 jucători, duelul, cursa, personajele, misiunile, iar al șaptelea e rotița setărilor
const ROWS := 7
const KEYS := [1, 2, 7, 6, 3, 5, 4]    # tasta fiecărui rând
func _title() -> void:
	Audio.music("music_main")
	if _p([KEY_DOWN, KEY_S, "j0_12"]): menu = (menu + 1) % ROWS; Audio.play("bump")
	if _p([KEY_UP, KEY_W, "j0_11"]): menu = (menu + ROWS - 1) % ROWS; Audio.play("bump")
	for i in ROWS: if _p([KEY_0 + KEYS[i], KEY_KP_0 + KEYS[i]]): menu = i; _choose(); return
	if pressed.has("tap"): _tap_title()
	elif _p(OK): _choose()
func _choose() -> void:
	match menu:
		0, 1: play_game(menu == 1)
		2: modes.open_duel()
		3: modes.open_race()
		4: _open_wardrobe()
		5: menus.open_missions()
		6: menus.open_settings("title")
const MENU_Y := 126.0
const MENU_DY := 20.0
func _tap_title() -> void:
	var q := get_viewport().get_mouse_position(); var i := floori((q.y - MENU_Y + 3) / MENU_DY)
	if q.x > 585 and q.y < 55: menu = 6; _choose()
	elif i >= 0 and i < ROWS - 1 and absf(q.x - 320) < 200: menu = i; _choose()
func _open_wardrobe() -> void:
	screen = "wardrobe"; fade = 1.0; acc_view = Save.acc.duplicate(); p1_view = Save.p1_kind; Audio.play("coin")

func _wardrobe() -> void:
	if _p([KEY_W, KEY_S, "j0_11", "j0_12", "j1_11", "j1_12"]):
		p1_view = "frog" if p1_view == "cat" else "cat"; Audio.play("jump")
		if p1_view == "cat" or Save.frog_owned: Save.p1_kind = p1_view
	if Save.FROG_FOR_POINTS and pressed.has(KEY_C) and p1_view == "frog" and not Save.frog_owned:
		if Save.wallet >= Save.FROG_PRICE: Save.wallet -= Save.FROG_PRICE; Save.frog_owned = true; Save.p1_kind = "frog"; Audio.play("heart"); Save.store()
		else: Audio.play("bump")
	if _p([KEY_A, "j0_13", "j1_9"]): _acc(p1_view, -1)
	if _p([KEY_D, "j0_14", "j1_10"]): _acc(p1_view, 1)
	if _p([KEY_LEFT, "j1_13", "j0_9"]): _acc("pigeon", -1)
	if _p([KEY_RIGHT, "j1_14", "j0_10"]): _acc("pigeon", 1)
	if pressed.has("tap"):
		var q := get_viewport().get_mouse_position()
		if q.y > 320: _leave_wardrobe()
		elif q.x < 320 and q.y > 50 and q.y < 80: pressed[KEY_W] = true; pressed.erase("tap"); _wardrobe()
		else: _acc(p1_view if q.x < 320 else "pigeon", 1 if fposmod(q.x, 320) > 160 else -1)
	elif _p([KEY_ENTER, KEY_KP_ENTER, KEY_ESCAPE, KEY_SPACE, "j0_0", "j0_1", "j0_6", "j1_0", "j1_1", "j1_6"]): _leave_wardrobe()
func _leave_wardrobe() -> void: Save.store(); screen = "title"; fade = 1.0
func _acc(k: String, d: int) -> void:
	var n: int = Save.ACC[k].size(); acc_view[k] = (acc_view[k] + d + n) % n
	if Save.unlocked(k, acc_view[k]): Save.acc[k] = acc_view[k]; Audio.play("coin")
	else: Audio.play("bump")

func _game() -> void:
	match sim.state:
		"over":
			sim.frame += 1
			if sim.race: modes.race_over()
			elif _p([KEY_ESCAPE, "j0_1"]): screen = "title"; fade = 1.0; sim.start(false, Save.p1_kind)
			elif _p(OK): screens.open_map(sim.two, sim.level_idx)
			return
		"win":
			sim.frame += 1
			if _p(OK): screen = "title"; fade = 1.0; sim.start(false, Save.p1_kind)
			return
		"duelWin": _song(); modes.duel_win(); return
		"duelEnd":
			modes.duel_end()
			if sim.duel == null or sim.state != "duelEnd" or screen != "play": return
	if sim.state == "play" and _p([KEY_P, KEY_ESCAPE, "tP", "j0_6", "j1_6"]): screen = "pause"; Audio.duck(true); return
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
	if sim.state == "duelEnd" and was != "duelEnd": Save.store()
	if sim.state == "card": keep_progress(); screens.show_card(sim.card.i, "play", sim.card.fresh)
	if sim.frame % 15 == 0 or sim.state == "over": if not sim.duel: Missions.reach("scor", sim.score)
	if sim.map_id != shown_map:
		var from := shown_level; _sync_level()
		if not sim.race and not sim.duel and not sim.secret and sim.level_idx > from and from in [3, 7, 11]: screen = "path"; $Story.start_path(from, sim.two, func(): screen = "play"; fade = 1.0)
	if sim.state == "over": Save.race_best = sim.race_best; Save.day_best = sim.day_best; modes.wait = 0; Save.bank_score(sim.score); Audio.music("")
	else: _song()
	var k := minf(sim.shake, 16) * 0.22
	_shake = Vector2(randf_range(-k, k), randf_range(-k, k)) if sim.shake > 0 and Save.opt.tremur else Vector2.ZERO

## muzica de acum: fiecare întâmplare are cântecul ei
func _song() -> void:
	if sim.duel: Audio.music("music_party", 205.0 / 168 if (sim.state == "play" and sim.duel.t < 600) or sim.duel.extra else 1.0)
	elif sim.race: Audio.music("music_party", (140 + 70 * clampf(sim.race_k(), 0, 1)) / 168.0)
	elif sim.secret: Audio.music("music_calm")
	elif sim.aval_on(): Audio.music("music_goana")
	elif sim.ride_on(): Audio.music("music_" + sim.ride.kind)
	elif sim.dragon: Audio.music("music_riddle" if not sim.dragon.riddle.is_empty() else "music_boss")
	else: Audio.music("music_main")

func _process(d: float) -> void:
	var frozen := screen == "pause" or (screen == "settings" and menus.back == "pause")
	if not frozen and not (screen == "play" and sim.super_t > 0): time += d
	alpha = Engine.get_physics_interpolation_fraction()
	if frozen or (screen == "play" and (sim.super_t > 0 or sim.state in ["over", "win"])): alpha = 1.0
	fade = maxf(0.0, fade - d * 2.4)
	if in_menu(): cam_x = time * 34
	else: cam_x = snap(lerpf(sim.ocam, sim.cam, alpha) * 2 + _shake.x)
	var tale := screen in ["story", "path"]; $Story.visible = tale; $Background.visible = not tale and not screen in ["map", "album", "card"]; world.visible = $Background.visible and not (sim.state == "duelWin" and screen == "play")
	world.position = Vector2.ZERO if in_menu() else Vector2(-cam_x, snap(8 + _shake.y))
	var tint: Color = Themes.of(theme()).tint
	level_view.modulate = tint; $World/Actors.modulate = tint.lerp(Color.WHITE, 0.45); front_view.modulate = tint
