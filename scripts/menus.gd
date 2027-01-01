extends RefCounted
## Ecranele de setări și de misiuni: taste, atingeri și desen. main.gd cheamă settings()/missions(), hud.gd cheamă draw_*().
const Txt := preload("res://scripts/px_text.gd")
const Sp := preload("res://scripts/sprites.gd")
const Sim := preload("res://scripts/sim.gd")
const Lang := preload("res://scripts/lang.gd")
const GOLD := Color("ffd93d")
const LILAC := Color("c9b8e8")
const MINT := Color("8fe0c8")
const PINK := Color("ff7aa2")
const DIM := Color("6b5d8e")
const DEEP := Color("35207a")
const VIOLET := Color("b388ff")
var m
var back := "title"        # de unde au fost deschise setările: title sau pause

# ------------------------------------------------------------ setări
## rândurile: cele cu lo/hi se schimbă din stânga-dreapta, restul cu Enter
const ROWS := [
	{k = "limba", n = "LIMBĂ", lo = 0, hi = 2, by = 1},
	{k = "muzica", n = "MUZICĂ", lo = 0, hi = 10, by = 1},
	{k = "efecte", n = "EFECTE SONORE", lo = 0, hi = 10, by = 1},
	{k = "lumina", n = "LUMINOZITATE", lo = 60, hi = 140, by = 10},
	{k = "dificultate", n = "DIFICULTATE", lo = 0, hi = 2, by = 1},
	{k = "tremur", n = "TREMURAT ȘI FULGER"},
	{k = "comenzi", n = "COMENZI ÎN JOC"},
	{k = "ecran", n = "ECRAN COMPLET"},
	{k = "intro", n = "POVESTEA DE LA ÎNCEPUT"},
	{k = "final", n = "POVESTEA DE LA FINAL"},
	{k = "implicit", n = "VALORI INIȚIALE"},
	{k = "sterge", n = "ȘTERGE PROGRESUL"},
	{k = "inapoi", n = "ÎNAPOI"},
]
const Y0 := 56.0
const DY := 20.0
const VX := 460.0          # mijlocul coloanei cu valori
const UP := [KEY_UP, KEY_W, "j0_11"]
const DOWN := [KEY_DOWN, KEY_S, "j0_12"]
const LEFT := [KEY_LEFT, KEY_A, "j0_13"]
const RIGHT := [KEY_RIGHT, KEY_D, "j0_14"]
const ENTER := [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE, "j0_0"]
const ESC := [KEY_ESCAPE, KEY_BACKSPACE, "j0_1", "j0_6"]
const SHUT := [KEY_4, KEY_KP_4]
var sel := 0
var asking := false        # fereastra „Sigur?”
var wiped := 0             # cât mai stă mesajul „progres șters”

func open_settings(from: String) -> void:
	back = from; m.screen = "settings"; sel = 0; asking = false; wiped = 0; Audio.play("magic"); Audio.duck(false)
	if from == "title": m.fade = 1.0
func _leave() -> void:
	Save.store(); m.screen = back; Audio.play("poof")
	if back == "title": m.menu = 6; m.fade = 1.0
	else: Audio.duck(true)

func mouse() -> Vector2: return m.get_viewport().get_mouse_position()
func settings() -> void:
	wiped = maxi(0, wiped - 1); var tap: bool = m.pressed.has("tap"); var q := mouse()
	if asking:
		var yes := tap and q.y > 180 and q.y < 220 and q.x < 320
		if yes or m._p([KEY_ENTER, KEY_KP_ENTER, "j0_0"]): asking = false; Save.reset_progress(); m.load_progress(); m.acc_view = Save.acc.duplicate(); wiped = 180; Audio.play("boom")
		elif tap or m._p(ESC): asking = false; Audio.play("poof")
		return
	if m._p(DOWN): sel = (sel + 1) % ROWS.size(); Audio.play("bump")
	if m._p(UP): sel = (sel + ROWS.size() - 1) % ROWS.size(); Audio.play("bump")
	var r: Dictionary = ROWS[sel]
	var turns: bool = r.has("lo") or Save.opt.get(r.k) is bool
	if turns and m._p(LEFT): change(r, -1)
	elif turns and m._p(RIGHT): change(r, 1)
	if m._p(ESC + SHUT): _leave(); return
	if m._p(ENTER): change(r, 1, true)
	elif tap:
		var i := floori((q.y - Y0 + 5) / DY)
		if i >= 0 and i < ROWS.size(): sel = i; change(ROWS[i], -1 if q.x < VX else 1)

func change(r: Dictionary, d: int, wrap := false) -> void:
	match r.k:
		"inapoi": _leave(); return
		"sterge": asking = true; Audio.play("bump"); return
		"ecran": m.toggle_fullscreen(); Audio.play("jump"); return
		"intro", "final": _tale(r.k); return
		"implicit": Save.defaults(); m.apply_settings(); Audio.play("heart"); return
	if r.has("lo"):
		var v: int = Save.opt[r.k] + d * r.by
		if wrap and r.hi == 2: v = posmod(v, 3) # Enter trece prin limbi și dificultăți în cerc
		v = clampi(v, r.lo, r.hi)
		if v == Save.opt[r.k]: Audio.play("bump"); return
		Save.opt[r.k] = v
	else: Save.opt[r.k] = not Save.opt[r.k]
	m.apply_settings(); Save.store(); Audio.play("coin")
## finalul se poate revedea după ce ai salvat lumea măcar o dată
func won() -> bool: return int(Missions.count.get("lume", 0)) > 0
func _tale(k: String) -> void:
	if k == "final" and not won(): Audio.play("bump"); return
	var from := back; var s := sel; Audio.duck(false)
	m.story("intro" if k == "intro" else "outro", m.sim.two if from == "pause" else false, func(): open_settings(from); sel = s)

func _show(r: Dictionary) -> Array: # [text, culoare]
	var v = Save.opt.get(r.k)
	match r.k:
		"limba": return [Lang.NAMES[v], Color.WHITE]
		"lumina": return ["%d%%" % v, Color.WHITE]
		"dificultate": return [Sim.DIFF[v].name, [MINT, Color.WHITE, PINK][v]]
		"tremur", "comenzi": return ["DA", MINT] if v else ["NU", PINK]
		"ecran": return ["DA", MINT] if m.is_fullscreen() else ["NU", PINK]
		"final": return ["ENTER", LILAC] if won() else ["BLOCAT", DIM]
		"inapoi": return ["", LILAC]
	return ["ENTER", LILAC]

func draw_settings(h) -> void:
	h.box(0, 0, 640, 360, Color(0.1, 0.06, 0.2, 0.45)); _frame(h, 60, 8, 520, 344)
	Txt.draw(h, "SETĂRI", 320, 20, 3, GOLD, 1, DEEP, Color("fff0a0"))
	for i in ROWS.size():
		var r: Dictionary = ROWS[i]; var y := Y0 + i * DY; var on := i == sel; var col := GOLD if on else LILAC
		if on: h.box(70, y - 4, 500, DY - 1, Color(0.7, 0.53, 1, 0.2)); Txt.draw(h, ">", 78 + sin(h.st * 6) * 2, y, 2, GOLD)
		Txt.draw(h, r.n, 98, y, 2, col); var v := _show(r)
		if r.has("lo"):
			Txt.draw(h, "<", VX - 84, y, 2, col if Save.opt[r.k] > r.lo else DIM, 1); Txt.draw(h, ">", VX + 84, y, 2, col if Save.opt[r.k] < r.hi else DIM, 1)
		if r.k in ["muzica", "efecte"]:
			if Save.opt[r.k] == 0: Txt.draw(h, "OPRITĂ" if r.k == "muzica" else "OPRITE", VX, y, 2, PINK, 1)
			else:
				for j in 10:
					var hh := 5.0 + j * 0.9; h.box(VX - 64 + j * 13, y + 13 - hh, 10, hh, (MINT if j < 6 else (GOLD if j < 8 else PINK)) if j < Save.opt[r.k] else Color("3d3060"))
		else: Txt.draw(h, v[0], VX, y, 2, v[1], 1)
	var note := "PROGRES ȘTERS. O LUĂM DE LA ÎNCEPUT!" if wiped > 0 else ("VIEȚILE SE SCHIMBĂ LA JOCUL URMĂTOR" if ROWS[sel].k == "dificultate" and back == "pause" else ("ROMÂNĂ / ENGLISH / ITALIANO" if ROWS[sel].k == "limba" else "SUS/JOS ALEGI   < > SCHIMBI   ESC ÎNAPOI"))
	Txt.draw(h, note, 320, 326, 1, GOLD if wiped > 0 else LILAC, 1)
	if asking:
		h.box(0, 0, 640, 360, Color(0.06, 0.04, 0.1, 0.7)); _frame(h, 110, 90, 420, 146, PINK)
		Txt.draw(h, "SIGUR?", 320, 104, 3, PINK, 1); Txt.draw(h, "SE ȘTERG PUNCTELE, RECORDUL", 320, 144, 1, Color.WHITE, 1); Txt.draw(h, "ACCESORIILE ȘI HARTA", 320, 160, 1, Color.WHITE, 1)
		h.box(136, 184, 176, 32, Color("d94141")); h.box(328, 184, 176, 32, Color("4b2a9a")); Txt.draw(h, "DA: ENTER", 224, 194, 2, Color.WHITE, 1); Txt.draw(h, "NU: ESC", 416, 194, 2, Color.WHITE, 1)

func _frame(h, x: float, y: float, w: float, hh: float, c := VIOLET) -> void:
	h.box(x, y, w, hh, c); h.box(x + 2, y + 2, w - 4, hh - 4, Color(0.12, 0.08, 0.2, 0.96))

# ------------------------------------------------------------ misiuni
const SEEN := 7            # rânduri vizibile
const MY := 44.0
const MDY := 40.0
var pick := 0
var top := 0
var msg := {}

func open_missions() -> void:
	m.screen = "missions"; m.fade = 1.0; msg = {}; Audio.play("coin")
	for i in Missions.LIST.size(): if Missions.ready_to_claim(Missions.LIST[i]): pick = i; break
	_scroll(0)
func _scroll(d: int) -> void:
	var n: int = Missions.LIST.size(); pick = posmod(pick + d, n); top = clampi(top, maxi(0, pick - SEEN + 1), mini(pick, n - SEEN))
	if d: Audio.play("bump")
func _home() -> void: m.screen = "title"; m.menu = 5; m.fade = 1.0; Audio.play("poof")
func _claim(ms: Dictionary) -> void:
	if not Missions.ready_to_claim(ms): Audio.play("bump"); return
	var a: Array = Missions.claim(ms); Audio.play("yay"); Audio.play("heart")
	msg = {s = Lang.t("ACCESORIU NOU: ") + a[0] if a.size() else "+%d%s" % [ms.r, Lang.t(" PUNCTE")], t = 150}
func missions() -> void:
	if not msg.is_empty(): msg.t -= 1; if msg.t <= 0: msg = {}
	if m._p(DOWN): _scroll(1)
	if m._p(UP): _scroll(-1)
	if m._p(ESC): _home()
	elif m._p(ENTER): _claim(Missions.LIST[pick])
	elif m.pressed.has("tap"): _tap_missions(mouse())
func _tap_missions(q: Vector2) -> void:
	if q.y > 326:
		if q.x < 210: _scroll(-1)
		elif q.x > 430: _scroll(1)
		else: _home()
		return
	var i := top + floori((q.y - MY) / MDY)
	if q.y < MY or i >= Missions.LIST.size(): return
	if i == pick or Missions.ready_to_claim(Missions.LIST[i]): pick = i; _claim(Missions.LIST[i])
	else: pick = i; Audio.play("bump")

func _icon(h, ic: String, x: float, y: float) -> void:
	match ic:
		"coin": h.item(0, int(h.st * 10) % 12, x, y)
		"frog": Sp.draw(h, "enemy", "idle", h.st * 8, Vector2(x, y + 13), 1, Vector2(0.75, 0.75))
		"heart": h.item(1, 0, x, y)
		"star": h.item(2, int(h.st * 10) % 6, x, y)
		"gugu": Sp.draw(h, "pigeon", "idle", h.st * 9, Vector2(x, y + 14), 1, Vector2(0.6, 0.6))
		"candy": h.draw_texture_rect_region(h.candy, Rect2(x - 17, y - 12, 34, 24), Rect2((int(h.st * 8) % 8) * 40, 0, 40, 28))
		"flag": h.box(x - 8, y - 12, 3, 25, Color("2b1d2e")); h.box(x - 7, y - 11, 1, 23, Color.WHITE); h.box(x - 5, y - 12, 15, 12, Color("2b1d2e")); h.box(x - 5, y - 11, 14, 10, Color("9af08a")); h.box(x - 5, y - 4, 14, 3, Color("5ccf5c"))
		"cup": for b in [[-9, -11, 18, 10, "2b1d2e"], [-8, -10, 16, 8, "ffd93d"], [-6, -9, 2, 5, "fff4e0"], [-5, -2, 10, 5, "2b1d2e"], [-4, -2, 8, 4, "e8a317"], [-2, 3, 4, 4, "e8a317"], [-7, 7, 14, 5, "2b1d2e"], [-6, 8, 12, 3, "ffd93d"]]: h.box(x + b[0], y + b[1], b[2], b[3], Color(b[4]))
		_: # coroana unui boss, în culoarea lui
			var c: Color = {"dragon": Color("ff5c4c"), "troll": Color("7fb36a"), "lion": Color("ffb03a"), "sphinx": Color("8fd3ff")}[ic]
			var pts := PackedVector2Array([Vector2(-12, 11), Vector2(-13, -8), Vector2(-5, 0), Vector2(0, -12), Vector2(5, 0), Vector2(13, -8), Vector2(12, 11)]); var o := Vector2(x, y)
			h.draw_colored_polygon(PackedVector2Array(Array(pts).map(func(p): return p + o)), Color("2b1d2e")); h.draw_colored_polygon(PackedVector2Array(Array(pts).map(func(p): return p * 0.8 + o)), c); h.box(x - 9, y + 4, 18, 3, c.lightened(0.45)); h.box(x - 2, y - 2, 4, 4, Color.WHITE)

func draw_missions(h) -> void:
	h.box(0, 0, 640, 360, Color(0.12, 0.08, 0.2, 0.72)); var L: Array = Missions.LIST
	Txt.draw(h, "CATALOG DE MISIUNI", 320, 8, 2, GOLD, 1, DEEP)
	Txt.draw(h, Lang.join(["ÎNDEPLINITE ", Missions.done.size(), "/%d" % L.size(), "   PUNCTE ", Save.wallet]), 320, 28, 1, Color.WHITE, 1)
	for r in SEEN:
		var i := top + r; var ms: Dictionary = L[i]; var y := MY + r * MDY; var on := i == pick; var done: bool = Missions.done.has(ms.id); var got: bool = Missions.got.has(ms.id); var ready := done and not got
		h.box(16, y, 600, MDY - 4, Color("4b2a9a") if on else Color(0.29, 0.16, 0.6, 0.38))
		if on: h.box(16, y, 4, MDY - 4, GOLD)
		if ready: h.box(16, y, 600, MDY - 4, Color(1, 0.85, 0.24, 0.12 + 0.1 * sin(h.st * 6)))
		_icon(h, ms.ic, 42, y + 18)
		var nm := Lang.t(ms.n); Txt.draw(h, nm, 68, y + 5, 2 if nm.length() < 36 else 1, Color("9af08a") if got else (Color.WHITE if on else LILAC))
		var v: int = Missions.value(ms); var c := Color("9af08a") if done else VIOLET
		h.box(68, y + 25, 304, 7, Color("2b1d2e")); h.box(70, y + 27, 300.0 * v / ms.goal, 3, c); Txt.draw(h, "%d/%d" % [v, ms.goal], 382, y + 23, 1, c if done else LILAC)
		Txt.draw(h, "PRIMIT" if got else "+%d" % ms.r, 606, y + 5, 2, Color("9af08a") if got else GOLD, 2)
		if ready: Txt.draw(h, "ATINGE: RIDICĂ" if DisplayServer.is_touchscreen_available() else "ENTER: RIDICĂ", 606, y + 23, 1, GOLD if h.blink() else Color.WHITE, 2)
	var sh := SEEN * MDY - 4; var th := sh * SEEN / L.size(); h.box(624, MY, 4, sh, Color(0.7, 0.53, 1, 0.3)); h.box(624, MY + (sh - th) * top / (L.size() - SEEN), 4, th, VIOLET)
	if not msg.is_empty(): _frame(h, 70, 150, 500, 50, GOLD); Txt.draw(h, msg.s, 320, 168, 2 if msg.s.length() < 38 else 1, MINT, 1)
	if DisplayServer.is_touchscreen_available():
		for d in [-1, 1]: h.draw_colored_polygon(PackedVector2Array([Vector2(320 + d * 210 - 9, 344 - d * 5), Vector2(320 + d * 210 + 9, 344 - d * 5), Vector2(320 + d * 210, 344 + d * 6)]), LILAC)
		Txt.draw(h, "ÎNAPOI", 320, 337, 2, Color("fff4e0"), 1)
	else: Txt.draw(h, "SUS/JOS ALEGI   ENTER RIDICI PREMIUL   ESC ÎNAPOI", 320, 341, 1, Color("fff4e0"), 1)
