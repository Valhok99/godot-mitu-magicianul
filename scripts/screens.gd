extends RefCounted
## Harta lumii, albumul cu cărți poștale și cartea văzută mare: taste, atingeri și desen (ca în menus.gd).
const Txt := preload("res://scripts/px_text.gd")
const Sp := preload("res://scripts/sprites.gd")
const Lang := preload("res://scripts/lang.gd")
const Levels := preload("res://scripts/levels.gd")
const Map := preload("res://scripts/map_data.gd")
const Cards := preload("res://scripts/cards.gd")
const Modes := preload("res://scripts/mode_art.gd")
const Menus := preload("res://scripts/menus.gd")
const Sim := preload("res://scripts/sim.gd")
const GOLD := Color("ffd93d")
const LILAC := Color("c9b8e8")
const MINT := Color("8fe0c8")
const PINK := Color("ff7aa2")
const INK := Color("2b1d2e")
const NIGHT := Color("1e1530")
const VIOLET := Color("b388ff")
const DEEP := Color("35207a")
const TOP := 30.0          # banda de sus
const BOT := 294.0         # banda de jos
var m
var land: Texture2D = preload("res://assets/bg/harta.png")
var land_gray: Texture2D = preload("res://assets/bg/harta_gri.png")
var stele: Texture2D = preload("res://assets/sprites/stele.png")
var flags: Texture2D = preload("res://assets/sprites/flag.png")
var art := {}

static func touch() -> bool: return DisplayServer.is_touchscreen_available()
static func count() -> int: return Levels.LEVELS.size()
## big: 44 px, altfel steluța mică; on = luată
func star(h, x: float, y: float, on: bool, big := false, sc := 1.0) -> void: h.draw_texture_rect_region(stele, Rect2(x - 22 * sc, y - 22 * sc, 44 * sc, 44 * sc), Rect2((0 if big else 88) + (0 if on else 44), 0, 44, 44))
static func stars_of(i: int) -> int: return int(Save.stars.get(i, 0)) | (1 if i < Missions.levels_done() else 0)
static func total_stars() -> int:
	var n := 0
	for i in count(): for b in [1, 2, 4]: if stars_of(i) & b: n += 1
	return n

# ------------------------------------------------------------ harta
var two := false
var sel := 0
var at := 0.0              # unde au ajuns personajele pe drum
var was := 0.0
var glow_x := 0.0          # până unde a revenit culoarea
var no := 0                # cât mai stă mesajul „termină întâi...”
static func done() -> int: return mini(count(), Missions.levels_done())
static func _edge(d: int) -> float: return float(Map.width()) if d >= count() - 1 else (Map.nodes[d].x + Map.nodes[d + 1].x) / 2.0
func open_map(both: bool, i := -1) -> void:
	two = both; var d := done(); sel = clampi(d if i < 0 else i, 0, mini(d, count() - 1)); at = maxf(0, sel - 1); was = at; glow_x = _edge(maxi(0, d - 1)); no = 0
	m.screen = "map"; m.fade = 1.0; m.sim.super_t = 0; Audio.duck(false); Audio.play("magic")
func _go(i: int) -> void:
	if i < 0 or i >= count() or i > done(): Audio.play("bump"); no = 40
	else: sel = i; no = 0; Audio.play("jump")
func _home() -> void: m.screen = "title"; m.menu = 1 if two else 0; m.fade = 1.0; Audio.play("poof")
func cam() -> float: return roundf(clampf(Map.xy(lerpf(was, at, m.alpha)).x * 2 - 320, 0, Map.width() * 2 - 640))
func map() -> void:
	Audio.music("music_main"); no = maxi(0, no - 1); was = at
	if m._p(Menus.RIGHT): _go(sel + 1)
	elif m._p(Menus.LEFT): _go(sel - 1)
	if at != sel: var d := sel - at; var v := maxf(0.03, absf(d) * 0.05); at = float(sel) if absf(d) <= v else at + signf(d) * v; if Engine.get_physics_frames() % 12 == 0: Audio.play("step")
	glow_x += (_edge(done()) - glow_x) * 0.03
	var tap: bool = m.pressed.has("tap"); var q: Vector2 = m.menus.mouse()
	if m._p([KEY_ESCAPE, KEY_BACKSPACE, "j0_1"]): _home()
	elif m._p([KEY_C, "j0_3"]) or (tap and q.x < 150 and q.y > 32 and q.y < 66): open_album(sel)
	elif tap:
		if q.y >= BOT:
			if q.x < 112: _home()
			elif q.x > 528: m.start_game(two, sel)
			return
		var hit := -1; var best := 40.0
		for i in count(): var p := Vector2(Map.nodes[i].x, Map.nodes[i].y) * 2 - Vector2(cam(), 0); var d := Vector2(p.x - q.x, (p.y - q.y) * (0.6 if q.y < p.y else 1.0)).length(); if d < best: best = d; hit = i
		if hit == sel: m.start_game(two, sel)
		elif hit >= 0: _go(hit)
	elif m._p([KEY_ENTER, KEY_KP_ENTER, KEY_SPACE, "j0_0", "j0_6"]): m.start_game(two, sel)

func _button(h, x: float, y: float, w: float, hh: float, s: String, c := Color("4b2a9a"), tc := Color.WHITE) -> void:
	h.box(x - 1, y - 1, w + 2, hh + 2, INK); h.box(x, y, w, hh, c); h.box(x, y, w, 2, c.lightened(0.25)); Txt.draw(h, s, x + w / 2, y + hh / 2 - 3, 1, tc, 1, INK if tc.v > 0.5 else Color(0, 0, 0, 0))
func draw_map(h) -> void:
	var cx := cam(); var n := done(); var t: float = h.st; var f := t * 60
	for y in range(0, 360, 4): h.box(0, y, 640, 4, Color("2f66c4").lerp(Color("4f92ea"), 1.0 - absf(y - 150) / 210.0))
	for i in 64:
		var x := fposmod(i * 67.0 * 2 - cx + sin(t * 1.2 + i) * 8, 680) - 20; var y := TOP + (i * 83) % 260; h.box(x, y, 12 + i % 4 * 3, 2, Color("7fb4f6") if i % 3 else Color("c0deff")); if i % 3 == 0: h.box(x + 4, y + 2, 7, 1, Color("7fb4f6"))
	var all := glow_x >= Map.width() - 1; var e0 := glow_x * 2 - cx
	for y in range(0, 352, 4):
		var e := 640.0 if all else clampf(roundf(e0 + sin(y * 0.15 + t * 3) * 6 + (y * 37 % 11)), 0, 640)
		if e > 0: h.draw_texture_rect_region(land, Rect2(0, y, e, 4), Rect2(cx, y, e, 4))
		if e < 640: h.draw_texture_rect_region(land_gray, Rect2(e, y, 640 - e, 4), Rect2(cx + e, y, 640 - e, 4))
	if not all and e0 > -20 and e0 < 660: for i in 14: Modes.star(h, Vector2(e0 + sin(t * 3.6 + i * 2) * 12, TOP + 10 + fposmod(i * 41 + t * 30, 240)), t * 10 + i, 0.4 + 0.2 * (i % 3))
	for i in count():
		var x: float = Map.nodes[i].x * 2 - cx; var y: float = Map.nodes[i].y * 2
		if x < -50 or x > 690: continue
		var fin := i < n; var next := i == n; var on := i == sel
		if on: Modes.disc(h, Vector2(x, y), 20 + roundf(sin(t * 5)), Color("fff4e0"))
		elif next and h.blink(): Modes.disc(h, Vector2(x, y), 20, GOLD)
		var c: Array = ["2b8f78", "3fb59a", "8fe0c8"] if fin else (["b87410", "e8a317", "ffe070"] if next else ["45405c", "5a5470", "847ca6"])
		Modes.disc(h, Vector2(x, y), 17, INK); Modes.disc(h, Vector2(x, y), 15, Color(c[0])); Modes.disc(h, Vector2(x, y - 1), 14, Color(c[1])); h.box(x - 7, y - 13, 14, 2, Color(c[2]))
		if fin or next: Txt.draw(h, str(i + 1), x + 1, y - 7, 2, Color.WHITE if fin else Color("3a2418"), 1, INK if fin else Color(0, 0, 0, 0))
		else: h.box(x - 5, y - 8, 10, 3, LILAC); h.box(x - 6, y - 6, 3, 7, LILAC); h.box(x + 3, y - 6, 3, 7, LILAC); h.box(x - 8, y, 16, 10, LILAC); h.box(x - 1, y + 3, 2, 4, Color("45405c"))
		if i in Save.cards: Modes.mini_card(h, Rect2(x - 32, y - 24, 22, 15), i)
		if Map.nodes[i].boss: m.menus._icon(h, ["dragon", "troll", "lion", "sphinx"][Map.world_of(i)], x + 20, y + 14)
		elif fin: h.box(x + 13, y + 2, 2, 20, INK); h.box(x + 15, y + 2, 13, 9, INK); h.box(x + 15, y + 3, 12, 7, Color("9af08a")); h.box(x + 15, y + 8, 12, 2, Color("5ccf5c"))
		if fin: h.box(x - 26, y + 24, 52, 17, INK); h.box(x - 28, y + 27, 56, 11, INK); for k in 3: star(h, x - 17 + k * 17, y + 32, stars_of(i) & (1 << k), false, 0.8)
	_walkers(h, cx, t)
	_button(h, 8, 38, 136, 24, ("" if touch() else "C ") + "ALBUM %d/%d" % [Save.cards.size(), count()], Color("4b2a9a"), GOLD)
	h.box(0, 0, 640, TOP, NIGHT); h.box(0, BOT, 640, 360 - BOT, NIGHT); h.box(0, TOP - 2, 640, 2, VIOLET); h.box(0, BOT, 640, 2, VIOLET)
	Txt.draw(h, "HARTA LUMII", 12, 11, 1, LILAC); Txt.draw(h, Map.WORLDS[Map.world_of(sel)].n, 320, 8, 2, GOLD, 1); Txt.draw(h, Lang.join(["TERMINATE ", "%d/%d" % [n, count()]]), 628, 11, 1, MINT, 2)
	star(h, 462, 14, true, false, 0.8); Txt.draw(h, "%d/%d" % [total_stars(), count() * 3], 474, 11, 1, GOLD)
	Txt.draw(h, Lang.join(["NIVEL ", sel + 1]), 320, BOT + 8, 1, GOLD, 1); Txt.draw(h, Levels.LEVELS[sel].name, 320, BOT + 21, 2, Color.WHITE, 1)
	if no <= 0 and sel < n:
		var w := -14.0; for s in Sim.STAR_NAMES: w += Txt.width(s, 1) + 32
		var x := 320 - w / 2
		for k in 3: var on: bool = stars_of(sel) & (1 << k); star(h, x + 7, BOT + 50, on, false, 0.8); Txt.draw(h, Sim.STAR_NAMES[k], x + 18, BOT + 47, 1, GOLD if on else Color("a39bb8")); x += Txt.width(Sim.STAR_NAMES[k], 1) + 32
	else: Txt.draw(h, "TERMINĂ ÎNTÂI NIVELUL DE DINAINTE" if no > 0 else "AICI AI AJUNS", 320, BOT + 47, 1, PINK if no > 0 else LILAC, 1)
	for b in [[8, "ÎNAPOI", "ESC", Color("4b2a9a"), Color.WHITE], [536, "JOACĂ", "ENTER", GOLD, INK]]:
		h.box(b[0], BOT + 10, 96, 46, b[3]); h.box(b[0], BOT + 10, 96, 2, b[3].lightened(0.3)); Txt.draw(h, b[1], b[0] + 48, BOT + (27 if touch() else 18), 2, b[4], 1, Color(0, 0, 0, 0)); if not touch(): Txt.draw(h, b[2], b[0] + 48, BOT + 40, 1, b[4], 1, Color(0, 0, 0, 0))
## personajele merg pe drum; între insule trec cu barca
func _walkers(h, cx: float, t: float) -> void:
	var p := lerpf(was, at, m.alpha); var moving := at != sel; var q := Map.xy(p); var sea := Map.at_sea(q); var face := -1 if sel < at else 1; var stand := 1 - minf(1, absf(sel - p) * 4)
	for kind in (["pigeon", Save.p1_kind] if two else [Save.p1_kind]):
		var mate: bool = kind == "pigeon" and two; var side := (14.0 if mate else (-14.0 if two else 0.0)) + (20.0 if mate else (-20.0 if two else -34.0)) * stand
		var foot := Vector2(q.x * 2 - cx + side, q.y * 2 + 6 + 12 * stand); var fly := mate and moving
		h.box(foot.x - 12, foot.y - 1, 24, 3, Color(0.1, 0.05, 0.2, 0.3))
		if fly: foot.y -= 14
		elif not moving: foot.y -= absf(sin(t * 4.8 + side)) * 5
		Sp.draw(h, kind, "fly" if fly else ("walk" if moving and not sea else "idle"), t * 12, foot, face, Vector2.ONE, 0, Color.WHITE, Save.acc[kind])
		if sea and not mate:
			var x := foot.x; var y := foot.y; h.box(x - 27, y - 9, 54, 9, INK); h.box(x - 22, y, 44, 4, INK); h.box(x - 25, y - 7, 50, 6, Color("a86a3a")); h.box(x - 25, y - 7, 50, 2, Color("d09058")); h.box(x - 21, y - 1, 42, 3, Color("7a4a2a")); h.box(x - 32, y + 3, 64, 2, Color(0.9, 0.97, 1, 0.8))

# ------------------------------------------------------------ cartea poștală văzută mare
var card := {}             # {i, t, from, fresh}
func show_card(i: int, from: String, fresh := false) -> void: card = {i = i, t = 0, from = from, fresh = fresh}; m.screen = "card"
func card_step() -> void:
	Audio.music("music_calm"); card.t += 1
	if card.t < 25 or not m._p(m.OK + [KEY_ESCAPE, KEY_BACKSPACE, "j0_1", "j1_0"]): return
	Audio.play("poof"); m.screen = card.from
	if card.from == "play": m.sim.state = "play"
func _art(i: int) -> Texture2D:
	if not art.has(i): art[i] = load("res://assets/cards/carte%d.png" % (i + 1))
	return art[i]
func _tr(a: Array) -> String: return a[Lang.lang]
func draw_card(h) -> void:
	h.box(0, 0, 640, 360, NIGHT); for y in 12: for x in 20: if (x + y) % 2 == 0: h.box(x * 32, y * 32, 32, 32, Color("2a1f4a"))
	var c: Array = Cards.LIST[card.i]; var k := minf(1, (card.t + m.alpha) / 22.0); var w := maxf(4, 432 * sin(k * PI / 2)); var x := 320 - w / 2
	h.box(x + 8, 20, w, 256, Color(0, 0, 0, 0.4)); h.box(x, 12, w, 256, Color("fff4e0")); h.box(x, 264, w, 4, Color("d8c8b0"))
	if w < 20: return
	h.draw_texture_rect(_art(card.i), Rect2(x + 8, 20, w - 16, 240), false)
	if k < 1: return
	Txt.draw(h, _tr(c[0]), 124, 32, 2, Color.WHITE); Txt.draw(h, _tr(c[1]), 124, 56, 2 if Txt.width(_tr(c[1]), 3) > 250 else 3, GOLD, 0, INK, Color("fff0a0"))
	Txt.draw(h, _tr(c[2]), 320, 282, 1 if Txt.width(_tr(c[2]), 2) > 620 else 2, Color.WHITE, 1)
	if card.from == "play":
		Txt.draw(h, Lang.join(["CARTE POȘTALĂ NOUĂ ", "%d/%d" % [Save.cards.size(), count()]]) if card.fresh else "O AI DEJA ÎN ALBUM", 320, 304, 2, GOLD, 1)
		if card.fresh: Txt.draw(h, "ALBUMUL E PE HARTA LUMII", 320, 324, 1, LILAC, 1)
	if h.blink(): Txt.draw(h, "ATINGE ECRANUL CA SĂ CONTINUI" if touch() else "ENTER CONTINUĂ", 320, 340, 1, MINT, 1)

# ------------------------------------------------------------ albumul, deschis de pe hartă
const COLS := 4
const ROWS := 4
const AX := 48.0
const AY := 36.0
const ADX := 136.0
const ADY := 70.0
var pick := 0
var top := 0
func open_album(i: int) -> void: pick = mini(i, count() - 1); _show(); m.screen = "album"; Audio.play("magic")
func _show() -> void: var r := pick / COLS; top = clampi(top, maxi(0, r - ROWS + 1), r)
func _pick(i: int) -> void:
	if i < 0 or i >= count(): Audio.play("bump")
	else: pick = i; _show(); Audio.play("jump")
func _see() -> void:
	if pick in Save.cards: show_card(pick, "album"); Audio.play("magic")
	else: Audio.play("bump")
func _to_map() -> void: m.screen = "map"; Audio.play("poof")
func album() -> void:
	Audio.music("music_calm"); var q: Vector2 = m.menus.mouse()
	if m._p(Menus.RIGHT): _pick(pick + 1)
	elif m._p(Menus.LEFT): _pick(pick - 1)
	elif m._p(Menus.DOWN): _pick(pick + COLS)
	elif m._p(Menus.UP): _pick(pick - COLS)
	elif m._p(Menus.ESC + [KEY_C, "j0_3"]): _to_map()
	elif m.pressed.has("tap"):
		if q.y > 322: _to_map(); return
		var c := floori((q.x - AX) / ADX); var r := floori((q.y - AY) / ADY); var i := (r + top) * COLS + c
		if c >= 0 and c < COLS and r >= 0 and r < ROWS and i < count():
			if i == pick: _see()
			else: _pick(i)
	elif m._p(Menus.ENTER): _see()
func draw_album(h) -> void:
	h.box(0, 0, 640, 360, Color("5a3a24")); h.box(6, 6, 628, 348, Color("8a5a3a")); h.box(6, 6, 628, 2, Color("b07c54")); h.box(6, 352, 628, 2, Color("6e4630"))
	h.box(18, 30, 608, 292, Color("6e4630")); h.box(16, 28, 608, 292, Color("f0dcb8")); h.box(16, 28, 608, 2, Color("fff4dc")); h.box(312, 28, 16, 292, Color(0.72, 0.58, 0.38, 0.25)); h.box(319, 28, 2, 292, Color("c8aa78"))
	Txt.draw(h, "ALBUMUL CU CĂRȚI POȘTALE", 20, 11, 2, GOLD); Txt.draw(h, "%d/%d" % [Save.cards.size(), count()], 620, 11, 2, Color.WHITE, 2)
	for k in ROWS * COLS:
		var i := top * COLS + k
		if i >= count(): break
		var x := AX + (k % COLS) * ADX + 12; var y := AY + (k / COLS) * ADY + 2; var on := i == pick
		h.box(x - 4, y - 4, 116, 68, (PINK if h.blink() else Color("c9184a")) if on else Color("b89a6a"))
		if i in Save.cards: h.box(x - 2, y - 2, 112, 64, Color.WHITE); h.draw_texture_rect(_art(i), Rect2(x, y, 108, 60), false)
		else: h.box(x - 2, y - 2, 112, 64, Color("e0c898")); Txt.draw(h, "?", x + 55, y + 16, 4, Color("b89a6a"), 1, Color("c9ae80")); Txt.draw(h, str(i + 1), x + 4, y + 4, 1, Color("8a6a40"), 0, Color(0, 0, 0, 0))
	var own := pick in Save.cards
	Txt.draw(h, _tr(Cards.LIST[pick][1]) if own else Lang.join(["NIVEL ", pick + 1, ": ", "CAUTĂ SCÂNTEILE ASCUNSE ȘI FOLOSEȘTE MAGIA"]), 320, 325, 1, GOLD if own else Color.WHITE, 1)
	Txt.draw(h, "ATINGE AICI PENTRU HARTĂ" if touch() else "ENTER VEZI   ESC HARTA", 320, 340, 1, Color("f0dcb8"), 1)
