extends Control
## Meniuri, scor, bannere, premii și butoane tactile.
const Txt := preload("res://scripts/px_text.gd")
const Sp := preload("res://scripts/sprites.gd")
const Sim := preload("res://scripts/sim.gd")
const Menus := preload("res://scripts/menus.gd")
const Lang := preload("res://scripts/lang.gd")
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
const PADS := {"L": Vector2(52, 306), "R": Vector2(122, 306), "M": Vector2(520, 306), "J": Vector2(590, 290), "P": Vector2(612, 62)}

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
	for k in PADS:
		var on = false
		for f in fingers.values(): if f.distance_to(PADS[k]) < (24 if k == "P" else 44): on = true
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
		"settings":
			if m.menus.back == "pause": _hud()
			m.menus.draw_settings(self)
		_:
			_hud(); _states()
	if DisplayServer.is_touchscreen_available() and m.screen == "play" and m.sim.state == "play": _pads()
	if Audio.muted: Txt.draw(self, "SUNET OPRIT", 632, 34, 1, GOLD, 2)
	if not toast.is_empty() and m.screen in ["play", "path"]: _toast()
	if m.fade > 0: # cortină care se deschide din mijloc
		var h: float = 180 * m.fade * m.fade; box(0, 0, 640, h, Color("1e1530")); box(0, 360 - h, 640, h + 1, Color("1e1530"))

func _pads() -> void:
	for k in PADS:
		var on: bool = m.touch[k]; var c: Vector2 = PADS[k]; var r = 30.0
		if k == "P": draw_circle(c, 13, Color(0.29, 0.16, 0.6, 0.6)); box(c.x - 5, c.y - 5, 3, 10, Color.WHITE); box(c.x + 2, c.y - 5, 3, 10, Color.WHITE); continue
		draw_circle(c + Vector2(0, 0 if on else 3), r, Color(0.09, 0.06, 0.14, 0.5)); draw_circle(c, r - 3, Color({"L": Color("4b2a9a"), "R": Color("4b2a9a"), "M": Color("ffd93d"), "J": Color("ff7aa2")}[k], 0.85 if on else 0.5))
		if k == "M": item(2, 0, c.x, c.y)
		else: Txt.draw(self, {"L": "<", "R": ">", "J": "A"}[k], c.x + 1, c.y - 10, 3, Color.WHITE, 1)

# ------------------------------------------------------------ ecranul de start
func _title() -> void:
	var t = st; var gy = 306.0
	glow(320, 60, 230, Color(0.55, 0.35, 1, 0.3))
	# pământ cu iarbă
	var tiles: Texture2D = m.level_view.tex.tiles; var off: float = fposmod(m.cam_x, 128)
	for i in 25: draw_texture_rect_region(tiles, Rect2(m.snap(i * 32 - off), gy, 32, 32), Rect2(((i) % 4) * 32, 0, 32, 32), Color(0.72, 0.66, 0.95)); draw_texture_rect_region(tiles, Rect2(m.snap(i * 32 - off), gy + 32, 32, 32), Rect2((i % 4) * 32, 32, 32, 32), Color(0.6, 0.54, 0.85))
	var word = "MIȚU"; var sc = 7.0
	for i in 4:
		var y = 12 + sin(t * 2.2 + i * 0.6) * 4; var x = 320 - Txt.width(word, sc) / 2 + i * 6 * sc
		Txt.draw(self, word[i], x + 4, y + 5, sc, Color("1c1040"), 0, Color("1c1040"))
		Txt.draw(self, word[i], x, y, sc, Color("ffb52e"), 0, DEEP, Color("ffe56b"))
	Txt.draw(self, "MAGICIANUL", 320, 90, 3, Color.WHITE, 1, DEEP, Color("e6d8ff"))
	for i in 7:
		var a = t * 0.9 + i * 0.9; item(2, int(t * 10 + i) % 6, 320 + cos(a) * 170, 70 + sin(a * 1.0) * 44, Color(1, 1, 1, 0.35 + 0.45 * absf(sin(t * 2 + i))), 0.6 + 0.2 * sin(a))
	var opts = ["1 JUCĂTOR", Lang.join(["2 JUCĂTORI:", " ", Save.NAMES[Save.p1_kind], " + GUGU"]), "PERSONAJE ȘI ACCESORII", "CATALOG DE MISIUNI", "SETĂRI"]
	for i in 5:
		var sel: bool = i == m.menu; var y = m.MENU_Y + i * m.MENU_DY
		if sel:
			var w = Txt.width(opts[i], 2) / 2 + 16; box(320 - w, y - 3, w * 2, 18, Color(0.36, 0.22, 0.75, 0.75)); box(320 - w, y - 3, w * 2, 1, GOLD); box(320 - w, y + 14, w * 2, 1, GOLD)
			item(2, int(t * 10) % 6, 320 - w - 12 + sin(t * 6) * 2, y + 6); item(2, int(t * 10) % 6, 320 + w + 12 - sin(t * 6) * 2, y + 6)
		Txt.draw(self, opts[i], 320, y, 2, GOLD if sel else LILAC, 1)
		if i == 3 and Missions.waiting() > 0: var x = 320 + Txt.width(opts[i], 2) / 2 + (38 if sel else 14); draw_circle(Vector2(x, y + 5), 8 + sin(t * 6), Color("ff4d6d")); Txt.draw(self, str(Missions.waiting()), x + 1, y, 1, Color.WHITE, 1)
	Txt.draw(self, Lang.join(["RECORD ", Save.best, "   PUNCTE ", Save.wallet]), 320, 233, 1, GOLD, 1)
	# personajele merg pe loc, lumea curge
	var k1: String = Save.p1_kind
	Sp.draw(self, k1, "walk", t * 12, Vector2(300, gy + 1), 1, Vector2(1, 1) * 1.0, 0, Color.WHITE, Save.acc[k1]); glow(322, gy - 16, 26, Color(1, 0.85, 0.4, 0.35))
	Sp.draw(self, "pigeon", "walk", t * 12, Vector2(246, gy + 1), 1, Vector2.ONE, 0, Color.WHITE, Save.acc.pigeon)
	var h = fposmod(t * 1.1, 1.0); var air = h < 0.55
	Sp.draw(self, "enemy", ("jump" if h < 0.3 else "fall") if air else "idle", t * 8, Vector2(392 + sin(t * 0.5) * 14, gy + 1 - (sin(h / 0.55 * PI) * 22 if air else 0.0)), -1)
	Txt.draw(self, "ENTER: START   1/2: JUCĂTORI   3: PERSONAJE   4: MISIUNI   5: SETĂRI   M: SUNET", 320, 345, 1, Color("fff4e0"), 1)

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
			for j in Save.ACC[k].size(): box(cx - 34 + j * 14, 290, 8, 8, GOLD if j == i else (Color("b388ff") if Save.unlocked(k, j) else Color("4c3c60")))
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
	Txt.draw(self, Lang.join(["NIVEL ", s.level_idx + 1]), 320, 10, 2, Color.WHITE, 1)
	Txt.draw(self, Lang.t("SCOR ") + "%06d" % roundi(shown_score), 630, 10, 2, Color.WHITE, 2)
	if s.dragon and s.dragon.active and not s.dragon.dead:
		var d = s.dragon; var w = 220.0; Txt.draw(self, {"dragon": "DRAGONUL", "troll": "TROLUL", "lion": "LEUL CHINEZESC"}[d.kind], 320, 32, 1, Color("ff8a70"), 1)
		box(320 - w / 2 - 3, 44, w + 6, 12, Color("2b1d2e")); box(320 - w / 2 - 1, 46, w + 2, 8, Color("5e2a3a"))
		var f: float = w * d.hp / d.max_hp; box(320 - w / 2, 47, f, 6, Color("ff4d4d") if d.flash == 0 else Color.WHITE); box(320 - w / 2, 47, f, 2, Color("ffa08a"))
		if d.shield > 0: # scutul se sparge primul
			var g: float = w * d.shield / d.max_shield; box(320 - w / 2 - 3, 58, w + 6, 9, Color("2b1d2e")); box(320 - w / 2, 60, w, 5, Color("2a3a5e")); box(320 - w / 2, 60, g, 5, Color("5ca8f0") if d.flash == 0 else Color.WHITE); box(320 - w / 2, 60, g, 1, Color("b8e0ff")); Txt.draw(self, "SCUT", 320 - w / 2 - 10, 59, 1, Color("8fd3ff"), 2)

func _states() -> void:
	var s = m.sim
	if s.flash_t > 0 and Save.opt.tremur: box(0, 0, 640, 360, Color(0.9, 0.95, 1, 0.1 * s.flash_t))
	if s.super_t > 0: _super(s); return
	if m.screen == "pause":
		box(0, 0, 640, 360, Color(0.1, 0.06, 0.2, 0.4)); panel(124, 120); Txt.draw(self, "PAUZĂ", 320, 138, 5, Color.WHITE, 1, DEEP, LILAC); Txt.draw(self, "P PENTRU A CONTINUA", 320, 200, 1, GOLD, 1); Txt.draw(self, "5: SETĂRI", 320, 220, 2, LILAC, 1); _keys(262); return
	if s.level_idx == 0 and s.frame < 720 and s.state == "play": _keys(345, minf(1, (720 - s.frame) / 60.0))
	if s.state == "play" and s.banner > 0:
		var k = minf(1, minf((130 - s.banner) / 12.0, s.banner / 12.0)); var h = 78 * k
		panel(150 - h / 2, h)
		if k > 0.9: Txt.draw(self, Lang.join(["NIVEL ", s.level_idx + 1]), 320, 122, 4, GOLD, 1, DEEP, Color("fff0a0")); Txt.draw(self, Levels.LEVELS[s.level_idx].name, 320, 162, 2, Color.WHITE, 1)
	if s.state == "clear":
		var boss: bool = s.beaten != ""; panel(112, 86)
		var z = back_out(((170 if not boss else (200 if s.beaten == "dragon" else 220)) - s.timer) / 18.0); Txt.draw(self, "VICTORIE!" if boss else "BRAVO!", 320, 144 - 17 * z, maxf(0.2, 5 * z), GOLD, 1, DEEP, Color("fff0a0"))
		Txt.draw(self, {"dragon": "DRAGONUL A FOST ÎNVINS", "troll": "TROLUL S-A FĂCUT PIATRĂ", "lion": "LEUL A FOST ÎMBLÂNZIT"}.get(s.beaten, "NIVEL TERMINAT"), 320, 174, 2, Color.WHITE, 1)
	if s.state == "over":
		box(0, 0, 640, 360, Color(0.1, 0.06, 0.2, 0.45)); panel(96, 156); Txt.draw(self, "GAME OVER", 320, 112, 5, Color("ff7aa2"), 1, Color("4a1230"), Color("ffc0d4"))
		Txt.draw(self, Lang.join(["SCOR ", s.score]), 320, 164, 2, Color.WHITE, 1); Txt.draw(self, Lang.join(["RECORD ", Save.best, "   PUNCTE STRÂNSE ", Save.bank]), 320, 188, 1, GOLD, 1); _unlocks(204)
		if blink(): Txt.draw(self, "ENTER PENTRU MENIU", 320, 226, 2, Color.WHITE, 1)
	if s.state == "win": _win(s)

func _unlocks(y: float) -> void:
	if Save.new_unlocks.size(): Txt.draw(self, Lang.t("ACCESORIU NOU: ") + Save.new_unlocks[int(st / 1.5) % Save.new_unlocks.size()], 320, y, 1, MINT, 1)

func _win(s) -> void:
	box(0, 0, 640, 360, Color(0.12, 0.08, 0.2, 0.88))
	glow(320, 180, 330, Color(0.6, 0.35, 1, 0.35))
	var C: Array = Sim.SPARK + Sim.PETALS
	for i in 90:
		var x = fposmod(i * 71.0 + sin(st * 1.8 + i) * 18, 640); var y = fposmod(i * 47.0 + st * (40 + (i % 5) * 16), 376) - 8; var w = 2 + absf(cos(st * 5 + i)) * 4
		box(x, y, w, 4, C[i % C.size()])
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
