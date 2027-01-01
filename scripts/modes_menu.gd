extends RefCounted
## Cursa nesfârșită și duelul Mițu contra Gugu: meniurile, ce se vede pe ecran în joc și ecranele de la sfârșit.
const Txt := preload("res://scripts/px_text.gd")
const Sp := preload("res://scripts/sprites.gd")
const Lang := preload("res://scripts/lang.gd")
const Sim := preload("res://scripts/sim.gd")
const Menus := preload("res://scripts/menus.gd")
const Modes := preload("res://scripts/mode_art.gd")
const Levels := preload("res://scripts/levels.gd")
const GOLD := Color("ffd93d")
const LILAC := Color("c9b8e8")
const MINT := Color("8fe0c8")
const GREEN := Color("9af08a")
const PINK := Color("ff7aa2")
const INK := Color("2b1d2e")
const DEEP := Color("35207a")
const PURPLE := Color("4b2a9a")
const NONE := Color(0, 0, 0, 0)
const COL := [Color("ffd93d"), Color("8fe0c8")]
const BACK := [KEY_ESCAPE, KEY_BACKSPACE, "j0_1"]
var m
static func touch() -> bool: return DisplayServer.is_touchscreen_available()
func _title(i: int) -> void: m.screen = "title"; m.menu = i; m.fade = 1.0; Audio.play("poof")
## rândurile de ales: fiecare cu mijlocul la y
func _rows(h, rows: Array, ys: Array, pick: int, w: float) -> void:
	for i in rows.size():
		var on := i == pick; h.box(320 - w / 2 - 2, ys[i] - 15, w + 4, 30, GOLD if on else INK); h.box(320 - w / 2, ys[i] - 13, w, 26, PURPLE); h.box(320 - w / 2, ys[i] - 13, w, 2, Color("7b4bd6"))
		Txt.draw(h, rows[i], 320, ys[i] - 7, 2, GOLD if on else Color.WHITE, 1)
		if on: for s in [-1, 1]: h.item(2, int(h.st * 10) % 6, 320 + s * (w / 2 + 16 + sin(h.st * 6) * 2), ys[i])
func _foot(h) -> void: Txt.draw(h, "ATINGE AICI: ÎNAPOI" if touch() else "SĂGEȚI ALEGI   ENTER START   ESC ÎNAPOI", 320, 343, 1, Color("fff4e0"), 1)

# ------------------------------------------------------------ cursa: meniul
var daily := false
var race_pick := 0
const RACE_Y := [190, 226]
func open_race() -> void: m.screen = "raceMenu"; m.fade = 1.0; Audio.play("magic")
func race_theme() -> int: return Sim.RACE_WORLDS[int(m.time / 5) % Sim.RACE_WORLDS.size()]
func _daily(d: bool) -> void: if d != daily: daily = d; Audio.play("bump")
func race_go(both: bool) -> void:
	m.sim.difficulty = Save.opt.dificultate; m.sim.start_race(both, Save.p1_kind, daily); m.enter_play()
func race_menu() -> void:
	Audio.music("music_main"); var q: Vector2 = m.menus.mouse()
	if m._p(Menus.DOWN + Menus.UP): race_pick = 1 - race_pick; Audio.play("bump")
	if m._p(Menus.LEFT): _daily(false)
	elif m._p(Menus.RIGHT): _daily(true)
	if m._p(BACK): _title(3)
	elif m._p([KEY_1, KEY_KP_1]): race_pick = 0; race_go(false)
	elif m._p([KEY_2, KEY_KP_2]): race_pick = 1; race_go(true)
	elif m.pressed.has("tap"):
		if q.y > 320: _title(3)
		elif q.y > 66 and q.y < 104 and absf(q.x - 320) < 204: _daily(q.x > 320)
		else: for i in 2: if absf(q.y - RACE_Y[i]) < 18 and absf(q.x - 320) < 200: race_pick = i; race_go(i == 1)
	elif m._p(m.OK): race_go(race_pick == 1)
static func day_text(d: String) -> String: var p := d.split("-"); return "%d.%02d" % [int(p[2]), int(p[1])] if p.size() > 2 else d
func draw_race_menu(h) -> void:
	h.ground(300, Color.WHITE); h.panel(14, 262)
	var today: String = Sim.today()
	Txt.draw(h, Lang.join(["CURSA ZILEI", " ", day_text(today)]) if daily else "CURSA NESFÂRȘITĂ", 320, 28, 4, GOLD, 1, DEEP, Color("fff0a0"))
	for i in 2:
		var on := daily == (i == 1); var x := 117 + i * 205; h.box(x, 74, 201, 26, GOLD if on else INK); if not on: h.box(x + 2, 76, 197, 22, PURPLE)
		Txt.draw(h, ["LA ÎNTÂMPLARE", "CURSA ZILEI"][i], x + 100, 80, 2, PURPLE if on else LILAC, 1, NONE if on else INK)
	Txt.draw(h, Lang.join(["RECORD AZI ", m.sim.day_record(today, race_pick == 1), " M"] if daily else ["RECORD ", Save.race_best, " M"]), 320, 112, 2, GREEN, 1)
	Txt.draw(h, "ACELAȘI DRUM PENTRU TOȚI, PÂNĂ LA MIEZUL NOPȚII" if daily else "ALERGI SINGUR, TOT MAI REPEDE. SARI PESTE OBSTACOLE!", 320, 138, 1, Color.WHITE, 1)
	Txt.draw(h, "< FRÂNEZI   > GRĂBEȘTI", 320, 156, 1, LILAC, 1)
	_rows(h, ["1 JUCĂTOR", Lang.join(["2 JUCĂTORI:", " ", Save.NAMES[Save.p1_kind], " + GUGU"])], RACE_Y, race_pick, 380)
	Sp.draw(h, Save.p1_kind, "run", h.st * 16, Vector2(334, 301), 1, Vector2.ONE, 0, Color.WHITE, Save.acc[Save.p1_kind])
	if race_pick: Sp.draw(h, "pigeon", "walk", h.st * 18, Vector2(274, 301), 1, Vector2.ONE, 0, Color.WHITE, Save.acc.pigeon)
	_foot(h)

# ------------------------------------------------------------ cursa: în joc și la sfârșit
func draw_race_hud(h) -> void:
	var s = m.sim; var R: Dictionary = s.race; var rec: int = s.race_record(); var k := clampf(s.race_k(), 0.03, 1)
	Txt.draw(h, "%d M" % R.m, 320, 8, 3, GOLD, 1); h.box(266, 36, 108, 10, INK); h.box(268, 38, roundf(104 * k), 6, GREEN if k < 0.4 else (GOLD if k < 0.75 else Color("ff6b6b"))); h.box(268, 38, roundf(104 * k), 2, Color(1, 1, 1, 0.4))
	Txt.draw(h, Lang.join(["RECORD AZI " if R.day != "" else "RECORD ", maxi(rec, R.m), " M"]), 630, 34, 1, GREEN if R.m > rec else LILAC, 2)
	if s.state == "play" and s.banner > 0: Txt.draw(h, Levels.LEVELS[s.level_idx].name if R.stage or s.banner < 40 else ("CURSA ZILEI" if R.day != "" else "CURSA NESFÂRȘITĂ"), 320, 68, 2 if R.stage else 4, Color.WHITE, 1, INK)
func draw_race_over(h) -> void:
	var s = m.sim; var R: Dictionary = s.race; h.box(0, 0, 640, 360, Color(0.1, 0.06, 0.2, 0.4)); h.panel(64, 212)
	if R.day != "": Txt.draw(h, Lang.join(["CURSA ZILEI", " ", day_text(R.day), " - ", "2 JUCĂTORI" if s.two else "1 JUCĂTOR"]), 320, 78, 2, MINT, 1)
	Txt.draw(h, "%d M" % R.m, 320, 104, 6, GOLD, 1, DEEP, Color("fff0a0"))
	if R.is_new: Txt.draw(h, "RECORD NOU!", 320, 160, 3, GREEN if h.blink() else Color.WHITE, 1)
	else: Txt.draw(h, Lang.join(["RECORD AZI " if R.day != "" else "RECORD ", s.race_record(), " M"]), 320, 162, 2, GREEN, 1)
	Txt.draw(h, Lang.join(["SCOR ", s.score, "   PUNCTE STRÂNSE ", Save.bank]), 320, 194, 1, Color.WHITE, 1); h._unlocks(214); _again(h, 240, true)
## „din nou” sau „meniu”; single = nu mai urmează altă rundă
func _again(h, y: float, single: bool) -> void:
	if touch() and single: Txt.draw(h, "< MENIU", 160, y, 2, LILAC, 1); Txt.draw(h, "DIN NOU >", 480, y, 2, GOLD, 1)
	else:
		var last: bool = m.sim.duel and m.sim.duel_last()
		Txt.draw(h, "ENTER: DIN NOU   ESC: MENIU" if single else (("PREMIUL >" if last else "RUNDA URMĂTOARE >") if touch() else ("ENTER: PREMIUL" if last else "ENTER: RUNDA URMĂTOARE")), 320, y, 2, Color.WHITE if h.blink() else LILAC, 1)
## puțin timp ca să nu repornești din greșeală cât încă apeși săritura
var wait := 0
func _left() -> bool: return m.pressed.has("tap") and m.menus.mouse().x < 320
func race_over() -> void:
	wait += 1
	if wait < 30: return
	if m._p(BACK) or _left(): m.sim.start(false, Save.p1_kind); _title(3)
	elif m._p(m.OK): race_go(m.sim.two)

# ------------------------------------------------------------ duelul: meniul
const DUEL_Y := [120, 156, 192, 228]
var duel_pick := 0
func open_duel() -> void: m.screen = "duelMenu"; m.fade = 1.0; Audio.duck(false); Audio.play("magic"); if m.sim.duel: m.sim.start(false, Save.p1_kind)
func duel_go(only: int) -> void: m.sim.difficulty = Save.opt.dificultate; m.sim.start_duel(only, Save.p1_kind); m.enter_play()
func duel_menu() -> void:
	Audio.music("music_main"); var q: Vector2 = m.menus.mouse()
	if m._p(Menus.DOWN): duel_pick = (duel_pick + 1) % 4; Audio.play("bump")
	if m._p(Menus.UP): duel_pick = (duel_pick + 3) % 4; Audio.play("bump")
	if m._p(BACK): _title(2)
	elif m.pressed.has("tap"):
		if q.y > 320: _title(2)
		else: for i in 4: if absf(q.y - DUEL_Y[i]) < 17 and absf(q.x - 320) < 180: duel_pick = i; duel_go(i - 1)
	elif m._p(m.OK): duel_go(duel_pick - 1)
func name_of(slot: int) -> String: return "GUGU" if slot else Save.NAMES[Save.p1_kind]
func face(h, slot: int, x: float, y: float, fr := -1) -> void:
	var k: String = "pigeon" if slot else Save.p1_kind; Sp.big(h, k, int(h.st * 9) % (10 if k == "frog" else 12) if fr < 0 else fr, Vector2(x, y), -1 if slot else 1, Color.WHITE, Save.acc[k])
func draw_duel_menu(h) -> void:
	h.ground(300, Color.WHITE); h.panel(12, 276)
	Txt.draw(h, Lang.join([name_of(0), " ", "CONTRA", " GUGU"]), 320, 26, 4, GOLD, 1, DEEP, Color("fff0a0"))
	Txt.draw(h, Lang.join(["RUNDE CÂȘTIGATE", ": ", name_of(0), " %d - %d GUGU" % Save.duel_wins]), 320, 74, 2, GREEN, 1)
	_rows(h, ["TOATE TREI RUNDELE"] + Sim.DUELS.map(func(d): return d.n), DUEL_Y, duel_pick, 300)
	for i in 2: face(h, i, 574 if i else 70, 302 - absf(sin(h.st * 5.4 + i * 1.5)) * 14)
	Txt.draw(h, Sim.DUELS[duel_pick - 1].rule if duel_pick else "UN MINUT DE FIECARE. CINE CÂȘTIGĂ MAI MULTE RUNDE?", 320, 264, 1, Color.WHITE, 1); _foot(h)

# ------------------------------------------------------------ duelul: în joc
func draw_duel_hud(h) -> void:
	var s = m.sim; var D: Dictionary = s.duel; var dark := Color(0.12, 0.08, 0.2, 0.62)
	for i in 2:
		var x := 628.0 if i else 12.0; var d := -1 if i else 1; h.box(516 if i else 0, 0, 124, 50, dark)
		Txt.draw(h, name_of(i), x, 8, 2, COL[i], 2 if i else 0)
		if D.k == 1:
			if not D.extra: for k in Sim.DUEL_HEARTS: h.item(1, 0 if k < D.pts[i] else 1, x + d * (8 + k * 18), 36)
		else: Txt.draw(h, str(D.pts[i]), x, 28, 2, Color.WHITE, 2 if i else 0)
		if D.list.size() > 1: for k in D.won[i]: m.screens.star(h, x + d * (Txt.width(name_of(i), 2) + 14 + k * 18), 15, true)
	var sec := maxi(0, ceili(D.t / 60.0)); var hot: bool = sec <= 10 and not D.extra; var w := 290 if D.extra else 88
	h.box(320 - w / 2.0, 0, w, 34, dark)
	if D.extra: Txt.draw(h, "CADE TOT!" if D.k == 1 else "URMĂTORUL PUNCT CÂȘTIGĂ!", 320, 11, 1 if D.k != 1 else 2, PINK if h.blink() else GOLD, 1)
	else: Txt.draw(h, "%d:%02d" % [sec / 60, sec % 60], 320, 7, 3, (Color("ff6b6b") if fposmod(h.st, 0.5) < 0.25 else GOLD) if hot else Color.WHITE, 1)
	if s.state == "duelEnd": _duel_end(h)
	if s.state != "play" or m.screen != "play": return
	if not (D.ready[0] and D.ready[1]):
		h.panel(62, 134); Txt.draw(h, Lang.join(["RUNDA ", "%d / %d" % [D.i + 1, D.list.size()]]) if D.list.size() > 1 else "O SINGURĂ RUNDĂ", 320, 72, 1, MINT, 1)
		Txt.draw(h, D.g.n, 320, 88, 3, GOLD, 1, DEEP, Color("fff0a0")); Txt.draw(h, D.g.rule, 320, 122, 2 if Txt.width(D.g.rule, 2) < 620 else 1, Color.WHITE, 1); Txt.draw(h, D.g.tip, 320, 146, 1, LILAC, 1)
		Txt.draw(h, "SĂRIȚI AMÂNDOI CA SĂ ÎNCEPEM!", 320, 168, 2, Color.WHITE if h.blink() else GOLD, 1)
		for p in s.players:
			var ok: bool = D.ready[p.slot]; var x: float = p.x * 2 + 10; Txt.draw(h, "GATA!" if ok else "?", x, 214, 2 if ok else 3, GREEN if ok else COL[p.slot], 1)
			if not ok and not touch() and m.seats[p.slot] < 0: Txt.draw(h, "SĂGEATA SUS" if p.slot else "TASTA W", x, 200, 1, Color.WHITE, 1)
	elif D.wait > 0: Txt.draw(h, str(ceili(D.wait / 45.0)), 320, 104, 10, GOLD, 1, DEEP, Color("fff0a0"))
func _duel_end(h) -> void:
	var D: Dictionary = m.sim.duel; var w: int = D.res.w; h.panel(70, 126); Txt.draw(h, D.g.n, 320, 80, 1, MINT, 1)
	Txt.draw(h, "EGALITATE!" if w < 0 else Lang.join([name_of(w), " ", "CÂȘTIGĂ!"]), 320, 100, 4, Color.WHITE if w < 0 else COL[w], 1, DEEP)
	if D.k != 1: Txt.draw(h, "%s %d - %d GUGU" % [name_of(0), D.pts[0], D.pts[1]], 320, 144, 2, Color.WHITE, 1)
	else: Txt.draw(h, "AȚI CĂZUT AMÂNDOI ODATĂ!" if w < 0 else "A RĂMAS ULTIMUL SUS!", 320, 144, 2, Color.WHITE, 1)
	if D.res.t >= 70: _again(h, 172, D.list.size() == 1)
func duel_end() -> void:
	var D: Dictionary = m.sim.duel; D.res.t = int(D.res.t)
	if D.res.t < 70: return
	var single: bool = D.list.size() == 1; var go: bool = m._p(m.OK)
	if m._p(BACK) or (single and _left()): open_duel()
	elif go and single: duel_go(D.k)
	elif go and not m.sim.duel_last(): D.i += 1; m.sim.duel_round(); m.fade = 0.5
	elif go: m.sim.state = "duelWin"; D.res.t = 0; m.fade = 1.0; Audio.play("clear"); Audio.play("super_mitu")
func duel_win() -> void:
	var D: Dictionary = m.sim.duel; D.res.t += 1
	if D.res.t < 70: return
	if m._p(BACK) or _left(): open_duel()
	elif m._p(m.OK): duel_go(-1)
## podiumul: câștigătorul sus, lângă premiul lui; la egalitate stau la aceeași înălțime
func draw_duel_win(h) -> void:
	var D: Dictionary = m.sim.duel; var a: int = D.won[0]; var b: int = D.won[1]; var w := -1 if a == b else (0 if a > b else 1); h.box(0, 0, 640, 360, Color(0.12, 0.08, 0.2, 0.45)); h.confetti()
	Txt.draw(h, "EGALITATE!" if w < 0 else Lang.join([name_of(w), " ", "E CAMPION!"]), 320, 20, 5, Color.WHITE if w < 0 else COL[w], 1, DEEP)
	Txt.draw(h, Lang.join(["RUNDE", ": ", name_of(0), " %d - %d GUGU" % [a, b]]), 320, 68, 2, Color.WHITE, 1)
	if w < 0: Txt.draw(h, "PRIETENI LA FEL DE BUNI!", 320, 90, 2, PINK, 1)
	for i in 2:
		var win := w == i or w < 0; var hh := 74.0 if win else 36.0; var x := 324.0 if i else 116.0; var y := 306 - hh; h.glow(x + 100, y - 50, 120, Color(1, 0.85, 0.4, 0.3 if win else 0.0))
		h.box(x - 2, y - 2, 204, hh + 4, INK); h.box(x, y, 200, hh, Color("e8a317") if win else Color("8f86aa")); h.box(x, y, 200, 8, GOLD if win else Color("c4bcd6")); h.box(x, y, 200, 2, Color("fff6c0") if win else Color.WHITE); h.box(x + 188, y + 8, 12, hh - 8, Color(0, 0, 0, 0.14))
		Txt.draw(h, "1" if win else "2", x + 100, y + (24 if win else 14), 4 if win else 2, PURPLE, 1, NONE)
		var k: String = "pigeon" if i else Save.p1_kind; face(h, i, x + (52 if win else 100), y + 2 - (absf(sin(h.st * 5.4 + i)) * 16 if win else 0.0), 12 + int(h.st * 12) % 8 if win else 0)
		if win: h.draw_texture_rect_region(h.prizes, Rect2(x + 100, y - 116, 96, 120), Rect2({"cat": 0, "pigeon": 1, "frog": 2}[k] * 96, 0, 96, 120))
	if D.res.t >= 70: _again(h, 326, true)
