extends Control
## Meniuri, scor, bannere, premii și butoane tactile.
const Txt := preload("res://scripts/px_text.gd")
const Sp := preload("res://scripts/sprites.gd")
const Sim := preload("res://scripts/sim.gd")
const Menus := preload("res://scripts/menus.gd")
const Lang := preload("res://scripts/lang.gd")
const Modes := preload("res://scripts/mode_art.gd")
const Riddles := preload("res://scripts/riddles.gd")
const Levels := preload("res://scripts/levels.gd")
const GOLD := Color("ffd93d")
const LILAC := Color("c9b8e8")
const MINT := Color("8fe0c8")
const DEEP := Color("35207a")
var m
var items: Texture2D = preload("res://assets/sprites/items.png")
var prizes: Texture2D = preload("res://assets/sprites/prizes.png")
var halo: Texture2D = preload("res://assets/sprites/halo.png")
var st = 0.0          # secunde reale
var coin_pop = 0.0
var last_coins = 0
var shown_score = 0.0
var fingers = {}
var toast = {}         # mesajul „misiune îndeplinită”
var candy: Texture2D = preload("res://assets/sprites/bomboane.png")
const PADS := {"L": Vector2(52, 306), "R": Vector2(122, 306), "M": Vector2(520, 306), "J": Vector2(590, 290), "P": Vector2(612, 74)}
## în doi: Mițu în stânga, Gugu în dreapta
const PADS2 := {"L": Vector2(34, 320), "R": Vector2(98, 320), "M": Vector2(168, 326), "J": Vector2(232, 312), "L2": Vector2(606 - 64, 320), "R2": Vector2(606, 320), "M2": Vector2(472, 326), "J2": Vector2(408, 312), "P": Vector2(320, 74)}
func pads() -> Dictionary: return PADS2 if m.sim.two else PADS

func _ready() -> void: mouse_filter = Control.MOUSE_FILTER_IGNORE
func _process(d: float) -> void:
	st += d
	if m.sim.coin_count != last_coins: coin_pop = 1.0 if m.sim.coin_count > last_coins else 0.0; last_coins = m.sim.coin_count
	coin_pop = maxf(0, coin_pop - d * 5); shown_score = move_toward(shown_score, m.sim.score, maxf(200, absf(m.sim.score - shown_score) * 6) * d)
	if toast.is_empty() and Missions.toasts.size() and m.screen == "play": toast = {s = Missions.toasts.pop_front(), t = 2.8}
	elif not toast.is_empty() and m.screen in ["play", "path"]: toast.t -= d; if toast.t <= 0: toast = {}
	queue_redraw()

func _input(e: InputEvent) -> void:
	if not DisplayServer.is_touchscreen_available(): return
	if e is InputEventScreenTouch:
		if e.pressed: fingers[e.index] = e.position
		else: fingers.erase(e.index)
	elif e is InputEventScreenDrag: fingers[e.index] = e.position
	else: return
	var P := pads()
	for k in m.touch:
		var on = false
		if P.has(k): for f in fingers.values(): if f.distance_to(P[k]) < (24 if k == "P" else (36 if m.sim.two else 44)): on = true
		m.set_touch(k, on)

func box(x: float, y: float, w: float, h: float, c: Color) -> void: draw_rect(Rect2(roundf(x), roundf(y), roundf(w), roundf(h)), c)
func item(row: int, f: int, x: float, y: float, mod := Color.WHITE, sc := 1.0) -> void: draw_texture_rect_region(items, Rect2(x - 12 * sc, y - 12 * sc, 24 * sc, 24 * sc), Rect2(f * 24, row * 24, 24, 24), mod)
func glow(x: float, y: float, r: float, c: Color) -> void: draw_texture_rect(halo, Rect2(x - r, y - r, r * 2, r * 2), false, c)
func blink() -> bool: return fposmod(st, 1.0) < 0.6
func panel(y: float, h: float, c := Color(0.12, 0.08, 0.2, 0.84)) -> void:
	box(0, y, 640, h, c); box(0, y, 640, 2, Color("b388ff")); box(0, y + h - 2, 640, 2, Color("b388ff")); box(0, y + 3, 640, 1, Color(0.7, 0.53, 1, 0.35)); box(0, y + h - 4, 640, 1, Color(0.7, 0.53, 1, 0.35))
static func back_out(x: float) -> float:
	x = clampf(x, 0, 1) - 1.0
	return 1.0 + x * x * (2.6 * x + 1.6)

func _draw() -> void:
	match m.screen:
		"title": _title()
		"wardrobe": _wardrobe()
		"missions": m.menus.draw_missions(self)
		"story", "path": pass
		"map": m.screens.draw_map(self)
		"album": m.screens.draw_album(self)
		"card": m.screens.draw_card(self)
		"raceMenu": m.modes.draw_race_menu(self)
		"duelMenu": m.modes.draw_duel_menu(self)
		"settings":
			if m.menus.back == "pause": _hud()
			m.menus.draw_settings(self)
		_:
			if m.sim.duel:
				_flash()
				if m.sim.state == "duelWin": m.modes.draw_duel_win(self)
				else: m.modes.draw_duel_hud(self)
				if m.sim.super_t > 0: _super(m.sim)
			else: _hud()
			_states()
	if DisplayServer.is_touchscreen_available() and m.screen == "play" and m.sim.state == "play": _pads()
	if Audio.muted: Txt.draw(self, "SUNET OPRIT", 632, 66 if m.screen == "title" else 52, 1, GOLD, 2)
	if not toast.is_empty() and m.screen in ["play", "path"]: _toast()
	if m.pad_note: var w := Txt.width(m.pad_note.s, 1) + 28; box(320 - w / 2, 322, w, 24, Color(0.12, 0.08, 0.2, 0.92)); box(320 - w / 2, 322, w, 2, MINT); Txt.draw(self, m.pad_note.s, 320, 331, 1, Color.WHITE, 1)
	if m.fade > 0: # cortină care se deschide din mijloc
		var h: float = 180 * m.fade * m.fade; box(0, 0, 640, h, Color("1e1530")); box(0, 360 - h, 640, h + 1, Color("1e1530"))

func _pads() -> void:
	var P := pads()
	for k0 in P:
		var k: String = k0[0]; var on: bool = m.touch[k0]; var c: Vector2 = P[k0]; var r = 27.0 if m.sim.two else 30.0
		if k == "P": draw_circle(c, 13, Color(0.29, 0.16, 0.6, 0.6)); box(c.x - 5, c.y - 5, 3, 10, Color.WHITE); box(c.x + 2, c.y - 5, 3, 10, Color.WHITE); continue
		draw_circle(c + Vector2(0, 0 if on else 3), r, Color(0.09, 0.06, 0.14, 0.5)); draw_circle(c, r - 3, Color({"L": Color("4b2a9a"), "R": Color("4b2a9a"), "M": Color("ffd93d"), "J": Color("ff7aa2")}[k], 0.85 if on else 0.5))
		if k == "M": item(2, 0, c.x, c.y)
		else: Txt.draw(self, {"L": "<", "R": ">", "J": "A"}[k], c.x + 1, c.y - 10, 3, Color.WHITE, 1)

func ground(gy: float, c: Color) -> void:
	var tiles: Texture2D = m.level_view.tex.tiles; var off: float = fposmod(m.cam_x, 128)
	for i in 25: draw_texture_rect_region(tiles, Rect2(m.snap(i * 32 - off), gy, 32, 32), Rect2(((i) % 4) * 32, 0, 32, 32), c); draw_texture_rect_region(tiles, Rect2(m.snap(i * 32 - off), gy + 32, 32, 32), Rect2((i % 4) * 32, 32, 32, 32), c.darkened(0.12))
func confetti() -> void:
	var C: Array = Sim.SPARK + Sim.PETALS
	for i in 90:
		var x = fposmod(i * 71.0 + sin(st * 1.8 + i) * 18, 640); var y = fposmod(i * 47.0 + st * (40 + (i % 5) * 16), 376) - 8; var w = 2 + absf(cos(st * 5 + i)) * 4
		box(x, y, w, 4, C[i % C.size()])
## rotița setărilor, sus în dreapta
const GEAR := Vector2(614, 26)
func gear(c: Vector2, on: bool) -> void:
	box(c.x - 20, c.y - 20, 40, 40, GOLD if on else Color("2b1d2e")); box(c.x - 18, c.y - 18, 36, 36, Color("4b2a9a")); box(c.x - 18, c.y - 18, 36, 2, Color("7b4bd6"))
	var ro: float = st * 1.2 if on else 0.0
	for p in [[2.0, Color("2b1d2e")], [0.0, Color("fff4e0") if on and blink() else GOLD]]:
		for i in 8: draw_set_transform(c, ro + i * PI / 4); draw_rect(Rect2(-3 - p[0] / 2, -13 - p[0] / 2, 6 + p[0], 7 + p[0]), p[1])
		draw_set_transform(Vector2.ZERO); Modes.disc(self, c, 9 + p[0], p[1])
	Modes.disc(self, c, 5, Color("2b1d2e")); Modes.disc(self, c, 3, Color("4b2a9a"))

# ------------------------------------------------------------ ecranul de start
func _title() -> void:
	var t = st; var gy = 306.0
	glow(320, 60, 230, Color(0.55, 0.35, 1, 0.3))
	# pământ cu iarbă
	ground(gy, Color(0.72, 0.66, 0.95))
	var word = "MIȚU"; var sc = 7.0
	for i in 4:
		var y = 12 + sin(t * 2.2 + i * 0.6) * 4; var x = 320 - Txt.width(word, sc) / 2 + i * 6 * sc
		Txt.draw(self, word[i], x + 4, y + 5, sc, Color("1c1040"), 0, Color("1c1040"))
		Txt.draw(self, word[i], x, y, sc, Color("ffb52e"), 0, DEEP, Color("ffe56b"))
	Txt.draw(self, "MAGICIANUL", 320, 90, 3, Color.WHITE, 1, DEEP, Color("e6d8ff"))
	for i in 7:
		var a = t * 0.9 + i * 0.9; item(2, int(t * 10 + i) % 6, 320 + cos(a) * 170, 70 + sin(a * 1.0) * 44, Color(1, 1, 1, 0.35 + 0.45 * absf(sin(t * 2 + i))), 0.6 + 0.2 * sin(a))
	var me: String = Save.NAMES[Save.p1_kind]
	var opts = ["1 JUCĂTOR", Lang.join(["2 JUCĂTORI:", " ", me, " + GUGU"]), Lang.join([me, " ", "CONTRA", " GUGU"]), "CURSA NESFÂRȘITĂ", "PERSONAJE ȘI ACCESORII", "CATALOG DE MISIUNI"]
	for i in opts.size():
		var sel: bool = i == m.menu; var y = m.MENU_Y + i * m.MENU_DY
		if sel:
			var w = Txt.width(opts[i], 2) / 2 + 16; box(320 - w, y - 3, w * 2, 18, Color(0.36, 0.22, 0.75, 0.75)); box(320 - w, y - 3, w * 2, 1, GOLD); box(320 - w, y + 14, w * 2, 1, GOLD)
			item(2, int(t * 10) % 6, 320 - w - 12 + sin(t * 6) * 2, y + 6); item(2, int(t * 10) % 6, 320 + w + 12 - sin(t * 6) * 2, y + 6)
		Txt.draw(self, opts[i], 320, y, 2, GOLD if sel else LILAC, 1)
		if i == 5 and Missions.waiting() > 0: var x = 320 + Txt.width(opts[i], 2) / 2 + (38 if sel else 14); draw_circle(Vector2(x, y + 5), 8 + sin(t * 6), Color("ff4d6d")); Txt.draw(self, str(Missions.waiting()), x + 1, y, 1, Color.WHITE, 1)
	Txt.draw(self, Lang.join(["RECORD ", Save.best]), 10, 10, 2, GOLD); Txt.draw(self, Lang.join(["PUNCTE ", Save.wallet]), 10, 28, 2, GOLD)
	gear(GEAR, m.menu == 6); if m.menu == 6: Txt.draw(self, "SETĂRI", GEAR.x, 52, 1, GOLD, 1)
	# personajele merg pe loc, lumea curge
	var k1: String = Save.p1_kind
	Sp.draw(self, k1, "walk", t * 12, Vector2(300, gy + 1), 1, Vector2(1, 1) * 1.0, 0, Color.WHITE, Save.acc[k1]); glow(322, gy - 16, 26, Color(1, 0.85, 0.4, 0.35))
	Sp.draw(self, "pigeon", "walk", t * 12, Vector2(246, gy + 1), 1, Vector2.ONE, 0, Color.WHITE, Save.acc.pigeon)
	var h = fposmod(t * 1.1, 1.0); var air = h < 0.55
	Sp.draw(self, "enemy", ("jump" if h < 0.3 else "fall") if air else "idle", t * 8, Vector2(392 + sin(t * 0.5) * 14, gy + 1 - (sin(h / 0.55 * PI) * 22 if air else 0.0)), -1)
	if DisplayServer.is_touchscreen_available(): Txt.draw(self, "ATINGE O OPȚIUNE", 320, 345, 1, Color("fff4e0"), 1)
	else: Txt.draw(self, "ENTER START  1/2 JUCĂTORI  3 PERSONAJE  4 SETĂRI  5 MISIUNI", 10, 345, 1, Color("fff4e0")); Txt.draw(self, "6 CURSĂ  7 DUEL", 630, 345, 1, Color("fff4e0"), 2)

# ------------------------------------------------------------ garderoba
func _wardrobe() -> void:
	box(0, 0, 640, 360, Color(0.12, 0.08, 0.2, 0.55))
	Txt.draw(self, "PERSONAJE ȘI ACCESORII", 320, 12, 2, GOLD, 1, DEEP)
	Txt.draw(self, Lang.join(["PUNCTE DE CHELTUIT ", Save.wallet, "   TOTAL STRÂNSE ", Save.bank]), 320, 36, 1, Color.WHITE, 1)
	for side in 2:
		var k: String = m.p1_view if side == 0 else "pigeon"; var cx = 160 + side * 320
		var i: int = m.acc_view[k]; var a: Array = Save.ACC[k][i]
		var no: bool = k == "frog" and not Save.frog_owned; var locked: bool = not Save.unlocked(k, i)
		box(cx - 120, 54, 240, 266, Color(0.2, 0.13, 0.4, 0.75)); for q in [[-120, 54, 240, 2], [-120, 318, 240, 2], [-120, 54, 2, 266], [118, 54, 2, 266]]: box(cx + q[0], q[1], q[2], q[3], Color("7b4bd6"))
		Txt.draw(self, Save.NAMES[k], cx, 64, 2, MINT if side else GOLD, 1)
		if side == 0 and not no and Save.p1_kind == k: Txt.draw(self, "JUCĂTORUL 1", cx, 84, 1, Color("9af08a"), 1)
		glow(cx, 160, 100, Color(0.7, 0.5, 1, 0.35))
		box(cx - 62, 232, 124, 10, Color("2b1d2e")); box(cx - 60, 232, 120, 8, Color("5430b0")); box(cx - 60, 232, 120, 3, Color("a57cf2"))
		Sp.big(self, k, int(st * 9) % (12 if k != "frog" else 10), Vector2(cx - 4, 233), 1, Color(0.35, 0.3, 0.5) if no else Color.WHITE, i)
		for d in [-1, 1]: Txt.draw(self, "<" if d < 0 else ">", cx + d * (94 + sin(st * 5) * 3), 152, 3, GOLD, 1)
		if no:
			item(5, 0, cx, 160, Color.WHITE, 2); Txt.draw(self, "BROSCOIUL RĂU", cx, 252, 2, Color.WHITE, 1)
			if Save.FROG_FOR_POINTS: Txt.draw(self, Lang.join(["C: CUMPERI CU " if Save.wallet >= Save.FROG_PRICE else "PREȚ: ", Save.FROG_PRICE, " PUNCTE"]), cx, 274, 1, Color("ff7aa2"), 1)
			else: Txt.draw(self, "ÎN CURÂND ÎN MAGAZIN", cx, 274, 1, Color("ff7aa2"), 1)
		else:
			Txt.draw(self, a[0], cx, 252, 1 if Lang.t(a[0]).length() > 19 else 2, Color.WHITE, 1)
			if locked: item(5, 0, cx + 48, 200, Color.WHITE, 2); Txt.draw(self, Lang.join(["BLOCAT: ", a[1], " PUNCTE"]), cx, 274, 1, Color("ff7aa2"), 1)
			elif Save.acc[k] == i: Txt.draw(self, "PURTAT", cx, 274, 1, Color("9af08a"), 1)
			for j in Save.ACC[k].size(): box(cx - Save.ACC[k].size() * 7 + 3 + j * 14, 290, 8, 8, GOLD if j == i else (Color("b388ff") if Save.unlocked(k, j) else Color("4c3c60")))
		Txt.draw(self, "< > ACCESORIU" if side else "A D ACCESORIU   W S PERSONAJ", cx, 306, 1, LILAC, 1)
	Txt.draw(self, "ENTER: GATA", 320, 336, 2, Color("fff4e0"), 1)

# ------------------------------------------------------------ în joc
func _hearts(x: float, y: float, n: int) -> void:
	for i in maxi(3, n):
		var s = 1.0 + (0.15 * maxf(0, sin(st * 9)) if n == 1 and i == 0 else 0.0); item(1, 0 if i < n else 1, x + i * 18, y, Color.WHITE, s)
## bomboana pe care o are jucătorul; cea de aur are și o bară cu timpul rămas
func _sweet(x: float, y: float, slot: int) -> void:
	for p in m.sim.players:
		if p.slot != slot or not p.candy: continue
		draw_texture_rect_region(candy, Rect2(x - 8, y - 9, 26, 18), Rect2(0, 28 if p.candy_gold else 0, 40, 28))
		if p.gold > 0: box(x - 8, y + 10, 28, 4, Color("2b1d2e")); box(x - 7, y + 11, 26.0 * p.gold / Sim.GOLD_T, 2, GOLD)
func _toast() -> void:
	var k = minf(1, minf(toast.t / 0.2, (2.8 - toast.t) / 0.2)); var y = -44 + 72 * k; var w = maxf(Txt.width(toast.s, 1), Txt.width("MISIUNE ÎNDEPLINITĂ!", 2)) + 60
	box(320 - w / 2, y, w, 40, Color(0.12, 0.08, 0.2, 0.92)); box(320 - w / 2, y, w, 2, GOLD); box(320 - w / 2, y + 38, w, 2, GOLD); item(2, int(st * 12) % 6, 320 - w / 2 + 14, y + 20); item(2, int(st * 12) % 6, 320 + w / 2 - 14, y + 20)
	Txt.draw(self, "MISIUNE ÎNDEPLINITĂ!", 320, y + 7, 2, GOLD, 1); Txt.draw(self, toast.s, 320, y + 25, 1, Color.WHITE, 1)
func _keys(y: float, a := 1.0) -> void:
	if not Save.opt.comenzi or DisplayServer.is_touchscreen_available(): return
	Txt.draw(self, "JUCĂTORUL 1: A D, W, X, SHIFT STÂNGA     GUGU: SĂGEȚI, ENTER, SHIFT DREAPTA" if m.sim.two else "SĂGEȚI SAU A D: MERS   SPACE: SĂRITURĂ   X: MAGIE, ȚINE APĂSAT PENTRU SUPER   SHIFT: FUGĂ", 320, y, 1, Color(1, 0.96, 0.88, a), 1, Color(0.17, 0.11, 0.18, a))
func _hud() -> void:
	var s = m.sim
	if s.state in ["win"]: return
	var cy = 38.0
	if not s.two: _hearts(18, 16, s.lives[0]); _sweet(24 + maxi(3, s.lives[0]) * 18, 16, 0)
	else:
		cy = 64.0
		for k in 2:
			var nm: String = Save.NAMES[s.p1_kind] if k == 0 else "GUGU"; var y = 16.0 + k * 24; var out: bool = s.lives[k] <= 0
			Txt.draw(self, nm, 10, y - 6, 2, Color("8f86aa") if out else (MINT if k else GOLD))
			var hx = 24 + Txt.width(nm, 2)
			if out: Txt.draw(self, "AFARĂ", hx - 6, y - 6, 2, Color("ff7aa2"))
			else: _hearts(hx, y, s.lives[k]); _sweet(hx + 6 + maxi(3, s.lives[k]) * 18, y, k)
	item(0, int(st * 12) % 12 if coin_pop > 0 else 0, 18, cy, Color.WHITE, 1 + coin_pop * 0.4); Txt.draw(self, "X%d" % s.coin_count, 32, cy - 6, 2)
	if s.race: m.modes.draw_race_hud(self)
	else:
		Txt.draw(self, "CAMERĂ SECRETĂ" if s.secret else Lang.join(["NIVEL ", s.level_idx + 1]), 320, 10, 2, Color.WHITE, 1); _stars_hud(s)
		if s.duo.size() and s.banner <= 0 and s.state == "play":
			var hint: String = s.duo_hint(); if hint != "": var w := Txt.width(hint, 1) + 20; box(320 - w / 2, 66, w, 20, Color(0.17, 0.11, 0.18, 0.78)); Txt.draw(self, hint, 320, 73, 1, Color("fff6b0"), 1)
	_ways(s)
	Txt.draw(self, Lang.t("SCOR ") + "%06d" % roundi(shown_score), 630, 10, 2, Color.WHITE, 2)
	if s.dragon and s.dragon.active and not s.dragon.dead:
		var d = s.dragon; var w = 220.0; Txt.draw(self, {"dragon": "DRAGONUL", "troll": "TROLUL", "lion": "LEUL CHINEZESC", "sphinx": "SFINXUL"}[d.kind], 320, 32, 1, Color("ff8a70"), 1)
		box(320 - w / 2 - 3, 44, w + 6, 12, Color("2b1d2e")); box(320 - w / 2 - 1, 46, w + 2, 8, Color("5e2a3a"))
		var f: float = w * d.hp / d.max_hp; box(320 - w / 2, 47, f, 6, Color("ff4d4d") if d.flash == 0 else Color.WHITE); box(320 - w / 2, 47, f, 2, Color("ffa08a"))
		if d.shield > 0: # scutul se sparge primul
			var g: float = w * d.shield / d.max_shield; box(320 - w / 2 - 3, 58, w + 6, 9, Color("2b1d2e")); box(320 - w / 2, 60, w, 5, Color("2a3a5e")); box(320 - w / 2, 60, g, 5, Color("5ca8f0") if d.flash == 0 else Color.WHITE); box(320 - w / 2, 60, g, 1, Color("b8e0ff")); Txt.draw(self, "SCUT", 320 - w / 2 - 10, 59, 1, Color("8fd3ff"), 2)
		if d.kind == "sphinx": # unde urmează câte o ghicitoare
			for i in range(1, 4): box(320 - w / 2 + roundf(w * i / 4.0) - 1, 44, 2, 12, Color("8fd3ff") if i <= 3 - d.asks else Color("5e5478"))
			if not d.riddle.is_empty(): _riddle(d.riddle)

## pergamentul Sfinxului: întrebarea se scrie singură, iar bara arată cât timp mai e
func _riddle(r: Dictionary) -> void:
	var q: String = Riddles.LIST[r.q][Lang.lang][0]; var lines := [q]; var sc := 2.0
	if Txt.width(q, sc) > 600: var c := q.rfind(" ", q.length() / 2); lines = [q.substr(0, c), q.substr(c + 1)]; sc = 2.0 if lines.all(func(l): return Txt.width(l, 2) < 600) else 1.0
	box(12, 62, 616, 72, Color("2b1d2e")); box(16, 64, 608, 68, Color("f2dca8")); box(16, 64, 608, 2, Color("fff0c8")); for x in [16, 614]: box(x, 64, 10, 68, Color("d9b06a")); box(x + 2, 64, 2, 68, Color("f0d090"))
	var left: float = r.t * 1.4; var y := 70.0 if lines.size() > 1 else 79.0
	for l in lines: Txt.draw(self, l.substr(0, maxi(0, int(left))), 320 - Txt.width(l, sc) / 2, y, sc, Color("4a2a1a"), 0, Color(0, 0, 0, 0)); left -= l.length(); y += 19
	Txt.draw(self, "SARI CU CAPUL ÎN RĂSPUNSUL BUN", 320, 111, 1, Color("a83a2a"), 1, Color(0, 0, 0, 0))
	box(32, 124, 576, 4, Color("c8a060")); box(32, 124, 576.0 * maxf(0, r.left) / r.time, 4, Color("ff4d4d") if r.left < 300 and fposmod(st, 0.33) < 0.17 else Color("2fa38a"))
## sus în dreapta: steaua „fără lovituri” și steaua monedelor
func _stars_hud(s) -> void:
	var all: bool = s.coins_left() == 0; var n := "%d/%d" % [s.lvl_coins - s.coins_left(), s.lvl_coins]; var x := 628 - Txt.width(n, 1)
	box(x - 80, 27, 640 - x + 76, 22, Color(0.12, 0.08, 0.2, 0.8)); item(1, 0, x - 66, 38, Color.WHITE, 0.8); m.screens.star(self, x - 48, 38, not s.was_hit); item(0, 0, x - 28, 38, Color.WHITE, 0.8); m.screens.star(self, x - 10, 38, all); Txt.draw(self, n, 630, 35, 1, GOLD if all else Color.WHITE, 2)
## bara de jos: cât mai e din drum (chase = de unde vine urmăritorul)
func _way(part: Callable, chase) -> void:
	var at := func(v: float) -> float: return 220 + roundf(clampf(part.call(v), 0, 1) * 200)
	box(216, 340, 210, 10, Color("2b1d2e")); box(220, 342, 202, 6, Color("5e5478")); if chase != null: box(220, 342, at.call(chase) - 218, 6, Color.WHITE)
	for p in m.sim.players: box(at.call(p.x) - 3, 337, 7, 16, Color("2b1d2e")); box(at.call(p.x) - 2, 338, 5, 14, MINT if p.slot else GOLD)
	for i in 7: box(428 - i, 334 + i, 2 + i * 2, 1, Color("d94141")); box(422, 341, 14, 10, Color("a0623a")); box(427, 345, 4, 6, Color("2b1d2e"))
func _ways(s) -> void:
	if s.secret or s.state != "play" or s.super_t > 0: return
	var a = s.aval
	if a and a.mode == "run":
		if a.t < 100: if int(a.t) % 16 < 11: Txt.draw(self, "AVALANȘĂ!", 320, 72, 5, GOLD, 1, Color("a3283a"), Color("fff0a0"))
		if a.t < 100: Txt.draw(self, "FUGIȚI SPRE CABANĂ!" if s.two else "FUGI SPRE CABANĂ!", 320, 120, 2, GOLD, 1)
		_way(func(v): return (v - a.at) / (a.end - a.at), a.x)
	var r = s.ride
	if r and r.mode == "run":
		if r.t < 130: if int(r.t) % 16 < 12: Txt.draw(self, r.def.title, 320, 72, 4, GOLD, 1, DEEP, Color("fff0a0"))
		if r.t < 130: Txt.draw(self, r.def.tip, 320, 108, 1, Color.WHITE, 1)
		_way(func(v): return (v - r.at) / (r.end - r.at), null)
	elif r and r.mode == "done" and r.back > 8: Txt.draw(self, "ȚINE APĂSAT ȘI TE ÎNTORCI LA PLECARE", 320, 84, 1, GOLD, 1)
func _flash() -> void: if m.sim.flash_t > 0 and Save.opt.tremur: box(0, 0, 640, 360, Color(0.9, 0.95, 1, 0.1 * m.sim.flash_t))

func _states() -> void:
	var s = m.sim
	if not s.duel: _flash()
	if s.super_t > 0 and not s.duel: _super(s); return
	if m.screen == "pause":
		box(0, 0, 640, 360, Color(0.1, 0.06, 0.2, 0.4)); panel(112, 180); Txt.draw(self, "PAUZĂ", 320, 124, 5, Color.WHITE, 1, DEEP, LILAC); Txt.draw(self, "P PENTRU A CONTINUA", 320, 178, 1, GOLD, 1); 
		gear(Vector2(262, 210), false); Txt.draw(self, "SETĂRI" if DisplayServer.is_touchscreen_available() else "4 SETĂRI", 294, 204, 2, LILAC)
		var w := ["HARTA LUMII", "5 HARTA LUMII"] if not (s.race or s.duel) else (["TERMINĂ CURSA", "5 TERMINĂ CURSA"] if s.race else ["TERMINĂ DUELUL", "5 TERMINĂ DUELUL"])
		box(208, 236, 224, 26, Color("2b1d2e")); box(210, 238, 220, 22, Color("4b2a9a")); box(210, 238, 220, 2, Color("7b4bd6")); Txt.draw(self, w[0 if DisplayServer.is_touchscreen_available() else 1], 320, 243, 2, GOLD, 1); _keys(280); return
	if s.level_idx == 0 and not s.race and not s.duel and s.frame < 720 and s.state == "play": _keys(345, minf(1, (720 - s.frame) / 60.0))
	if s.state == "play" and s.banner > 0 and not s.race and not s.duel:
		var k = minf(1, minf((130 - s.banner) / 12.0, s.banner / 12.0)); var h = 78 * k
		panel(150 - h / 2, h)
		if k > 0.9: Txt.draw(self, Lang.join(["NIVEL ", s.level_idx + 1]), 320, 122, 4, GOLD, 1, DEEP, Color("fff0a0")); Txt.draw(self, Levels.LEVELS[s.level_idx].name, 320, 162, 2, Color.WHITE, 1)
	if s.state == "clear":
		panel(72, 138); var last: bool = s.level_idx == Levels.LEVELS.size() - 1
		var z = back_out(s.star_run.t / 18.0); Txt.draw(self, "VICTORIE!" if last else "BRAVO!", 320, 100 - 17 * z, maxf(0.2, 5 * z), GOLD, 1, DEEP, Color("fff0a0"))
		Txt.draw(self, {3: "DRAGONUL A FOST ÎNVINS", 7: "TROLUL S-A FĂCUT PIATRĂ", 11: "LEUL A FOST ÎMBLÂNZIT", 15: "TAINA SFINXULUI E DEZLEGATĂ"}.get(s.level_idx, "NIVEL TERMINAT"), 320, 128, 2, Color.WHITE, 1)
		for k in 3: # cele trei stele apar pe rând
			var x := 160.0 + k * 160; var q: float = s.star_run.t + m.alpha - Sim.STAR_AT[k]; var now: bool = s.star_run.now & (1 << k); var on: bool = s.star_run.all & (1 << k) and q >= 0
			m.screens.star(self, x, 168, false, true)
			if on: m.screens.star(self, x, 168, true, true, 1 + maxf(0, 1 - q / 10.0)); glow(x, 168, 40, Color(1, 0.85, 0.3, 0.35))
			if on and q < 24: for i in 6: var u := i * 1.05 + k; var e := 20 + q * 1.4; item(2, int(q / 2 + i) % 6, x + cos(u) * e, 168 + sin(u) * e * 0.6, Color.WHITE, 0.6)
			Txt.draw(self, Lang.join(["MONEDE ", "%d/%d" % [s.lvl_coins - s.coins_left(), s.lvl_coins]]) if k == 1 and not now else Sim.STAR_NAMES[k], x, 194, 1, Color.WHITE if now else Color("a39bb8"), 1)
	if s.state == "over" and s.race: m.modes.draw_race_over(self)
	elif s.state == "over":
		box(0, 0, 640, 360, Color(0.1, 0.06, 0.2, 0.45)); panel(96, 156); Txt.draw(self, "GAME OVER", 320, 112, 5, Color("ff7aa2"), 1, Color("4a1230"), Color("ffc0d4"))
		Txt.draw(self, Lang.join(["SCOR ", s.score]), 320, 164, 2, Color.WHITE, 1); Txt.draw(self, Lang.join(["RECORD ", Save.best, "   PUNCTE STRÂNSE ", Save.bank]), 320, 188, 1, GOLD, 1); _unlocks(204)
		if blink(): Txt.draw(self, "ENTER PENTRU HARTĂ", 320, 226, 2, Color.WHITE, 1)
	if s.state == "win": _win(s)

func _unlocks(y: float) -> void:
	if Save.new_unlocks.size(): Txt.draw(self, Lang.t("ACCESORIU NOU: ") + Save.new_unlocks[int(st / 1.5) % Save.new_unlocks.size()], 320, y, 1, MINT, 1)

func _win(s) -> void:
	box(0, 0, 640, 360, Color(0.12, 0.08, 0.2, 0.88))
	glow(320, 180, 330, Color(0.6, 0.35, 1, 0.35))
	confetti()
	var both: bool = s.winners.size() > 1; var w0: String = s.winners[0]
	Txt.draw(self, "AȚI CÂȘTIGAT!" if both else "AI CÂȘTIGAT!", 320, 26 + sin(st * 3) * 2, 5, GOLD, 1, DEEP, Color("fff0a0"))
	Txt.draw(self, Lang.join([Save.NAMES[w0], " ȘI ", Save.NAMES[s.winners[1]], " AU SALVAT LUMEA"] if both else ["MIȚU MAGICIANUL" if w0 == "cat" else Save.NAMES[w0], " A SALVAT LUMEA"]), 320, 74, 2, Color.WHITE, 1)
	for j in s.winners.size():
		var k: String = s.winners[j]; var gx = 320.0 + ((j * 2 - 1) * 154 if both else 0); var by = 264.0; var pr: int = {"cat": 0, "pigeon": 1, "frog": 2}[k]
		for i in 10:
			var a = st * 0.5 + i * TAU / 10; var c = Vector2(gx + 58, by - 62); var d = Vector2(cos(a), sin(a)); var o = Vector2(-d.y, d.x)
			draw_colored_polygon([c + d * 20, c + d * 96 + o * 11, c + d * 96 - o * 11], Color(1, 0.85, 0.3, 0.13))
		box(gx - 124, by, 248, 8, Color("2b1d2e")); box(gx - 122, by, 244, 6, Color("5430b0")); box(gx - 122, by, 244, 2, Color("a57cf2"))
		draw_texture_rect_region(prizes, Rect2(gx + 10, by - 117, 96, 120), Rect2(pr * 96, 0, 96, 120))
		Sp.big(self, k, (12 + int(st * 12) % 8) if k != "frog" else 12 + int(st * 12) % 8, Vector2(gx - 58, by + 1 - absf(sin(st * 5 + j * 1.6)) * 16), 1, Color.WHITE, Save.acc[k])
		Txt.draw(self, {"cat": "GHEM DE LÂNĂ", "pigeon": "CUPA CU BAGHETĂ", "frog": "MUSCĂ DE AUR"}[k], gx, by + 16, 2, {"cat": Color("c9a8ff"), "pigeon": GOLD, "frog": Color("c9e07a")}[k], 1)
	_unlocks(304); Txt.draw(self, Lang.join(["SCOR ", s.score, "   MONEDE ", s.coin_count, "   RECORD ", Save.best]), 320, 318, 1, Color.WHITE, 1)
	if blink(): Txt.draw(self, "ENTER PENTRU MENIU", 320, 334, 2, GOLD, 1)

# bannerul atacului încărcat, pe toată lățimea
func _super(s) -> void:
	var t: float = Sim.SUPER_T - s.super_t + Engine.get_physics_interpolation_fraction(); var kind: String = s.super_p.kind
	var op = minf(1, minf(t / 8.0, s.super_t / 8.0)); var h = 124 * op; var y = 180 - h / 2
	var th: Dictionary = {"cat": [Color("5b2480"), Color("7d35a0"), Color("ff7aa2"), "SUPER MIȚU!", "FURTUNA DE PETALE", GOLD, Color("ffd1e8"), Color("2a0c3c")],
		"pigeon": [Color("16245c"), Color("243a8c"), GOLD, "SUPER GUGU!", "FURTUNA DE FULGERE", GOLD, Color("8fd3ff"), Color("0b1238")],
		"frog": [Color("164c34"), Color("236a48"), Color("c9e07a"), "SUPER BROSCOI!", "SALTUL CUTREMUR", Color("c9e07a"), Color.WHITE, Color("0b2a18")]}
	var c: Array = th[kind]
	box(0, 0, 640, 360, Color(0.1, 0.05, 0.16, 0.5 * op))
	if h < 4: return
	box(0, y, 640, h, c[0])
	for i in 14: # dungi care alunecă
		var x = fposmod(i * 56.0 + t * 5, 784) - 110; draw_colored_polygon([Vector2(x + h * 0.5, y), Vector2(x + h * 0.5 + 24, y), Vector2(x + 24, y + h), Vector2(x, y + h)], c[1])
	var e = back_out(t / 16.0)
	if op > 0.95:
		for i in 60:
			var sp = 7.0 + (i % 5) * 2.4; var x = fposmod(i * 53.0 + t * sp, 690) - 25; var yy = y + 8 + fposmod(i * 29.0, h - 18) + sin(t * 0.15 + i) * 7
			match kind:
				"cat": item(5, 1 + int(t * 0.3 + i) % 4, x, yy, Sim.PETALS[i % 6], 1.0 + (i % 3) * 0.35)
				"pigeon": box(640 - x * 1.1, yy, 50 + (i % 4) * 22, 1 + i % 2, Color(0.7, 0.88, 1, 0.5 if i % 3 else 0.9))
				"frog": box(640 - x, yy, 4, 6, Color("8fd3ff")) if i % 3 else box(640 - x, yy, 14, 5, Color("5ccf5c"))
		if kind == "pigeon" and int(t) % 12 < 6:
			for bx in [420, 500, 590]: draw_polyline([Vector2(bx, y + 4), Vector2(bx - 14, y + 34), Vector2(bx + 4, y + 36), Vector2(bx - 16, y + 78)], GOLD, 4)
		if kind == "cat":
			var r = 40 * back_out((t - 10) / 14.0); var fc = Vector2(574, 180)
			for k in 6: var a = k * TAU / 6 + t * 0.04; draw_circle(fc + Vector2(cos(a), sin(a)) * r * 0.62, maxf(0, r * 0.44), Color("ff7aa2") if k % 2 else Color("ffb3cf"))
			draw_circle(fc, maxf(0, r * 0.36), GOLD)
	var bx = -150 + e * 246; glow(bx, 180, 110 * op, Color(1, 1, 1, 0.3))
	var fr = 0
	match kind:
		"cat": fr = 12 + int(t / 5) % 8 if t < 46 else 20 + int(t / 4) % 4
		"pigeon": fr = 12 + int(t / 3) % 8
		"frog": fr = 10 + int(t / 8) % 2
	if h > 110: Sp.big(self, kind, fr, Vector2(bx, 238 + sin(t * 0.3) * 3 + (8 if t >= 46 else 0)), 1, Color.WHITE, Save.acc[kind])
	var tx = 680 - back_out((t - 6) / 14.0) * 480
	if t > 6: Txt.draw(self, c[3], tx, 148, 4, c[5], 0, c[7], Color.WHITE.lerp(c[5], 0.5)); Txt.draw(self, c[4], tx + 4, 192, 2, c[6], 0, c[7])
	for q in [y, y + h - 4]: box(0, q, 640, 4, c[2])
	box(0, y + 4, 640, 2, Color.WHITE); box(0, y + h - 6, 640, 2, Color.WHITE)
