extends "res://scripts/actor_view.gd"
## Pensulele poveștii: eroi, sat, stea, vreme și prim-planuri ca în desenele animate.
## Aceeași scenă e desenată de două ori: layer 0 (sub gri) și layer 1 (peste gri, mereu în culori).
const Rb := [Color("ff4d4d"), Color("ff8c3a"), Color("ffd93d"), Color("5ccf5c"), Color("4da6ff"), Color("b388ff")]
const GOLD := Color("ffd93d")
const GY := 272.0          # pământul
const CAP := 296.0         # de aici în jos e textul
var st                     # story.gd
var layer := 0
var tex := {}
var clip := PackedVector2Array()
var T := 0.0               # secunde, pentru animații
var puppet := {}           # dragonul din poveste

func _ready() -> void:
	super()
	for n in ["stea", "stea_mare", "stea_mica", "cioburi", "case", "deal", "obiecte", "carte", "camera", "acoperis", "portret_mitu", "portret_gugu", "portret_broscoi", "ochi"]: tex[n] = load("res://assets/story/%s.png" % n)
	for n in ["tiles", "tiles_paris", "tiles_alpi", "tiles_fiord", "tiles_zid", "tiles_templu", "tiles_bambus", "flowers", "eiffel", "pagoda", "torii", "canopy_cires", "trunk_cires", "canopy", "trunk", "brad", "halo", "lampion", "tiles_sfinx", "tiles_piramide", "palmier", "acacie", "girafa"]: tex[n] = load("res://assets/sprites/%s.png" % n)

func _draw() -> void:
	T = m.time; clip.clear(); var now: float = st.clock()
	if st.kind == "path":
		st.Scenes.path(self, now); return
	var a: Dictionary = st.at(now); if a.is_empty(): return
	var s: Dictionary = st.scenes[a.i]; s.draw.call(self, a.lt, a.d)
	if layer == 0: return
	for c in s.get("cuts", []): if a.lt >= c[0] and a.lt < c[0] + c[1]: c[2].call(self, a.lt - c[0], float(c[1])); clip.clear()
	_caption(s, a, now)

# ------------------------------------------------------------ textul de jos
func _caption(s: Dictionary, a: Dictionary, now: float) -> void:
	var f := maxf(1.0 - a.lt / st.FADE, (a.lt - a.d) / st.FADE + 1.0); if f > 0: px(0, 0, 640, CAP, Color(0.08, 0.05, 0.12, minf(1, f)))
	px(0, CAP, 640, 64, Color("170f24")); px(0, CAP, 640, 2, Color("b388ff"))
	var n: int = s.cap.size(); var pd: float = a.d / n; var i := mini(n - 1, int(a.lt / pd)); var left := int(maxf(0, a.lt - i * pd - 14) * 0.9)
	var words := Lang.t(s.cap[i]).replace("{P}", Lang.t(Save.NAMES[Save.p1_kind])).to_upper().split(" "); var lines := [""]
	for w in words:
		if lines[-1] != "" and (lines[-1] + " " + w).length() > 52: lines.append(w)
		else: lines[-1] = w if lines[-1] == "" else lines[-1] + " " + w
	for k in lines.size():
		var ln: String = lines[k]; if left > 0: Txt.draw(self, ln.left(left), 320 - floorf((ln.length() * 6 - 1)), [320.0, 308.0, 303.0][mini(2, lines.size() - 1)] + k * (22 if lines.size() < 3 else 17), 2, Color("fff4e0"))
		left -= ln.length()
	px(0, 357, 640, 3, Color("3d3060")); px(0, 357, 640 * minf(1, now / st.total()), 3, GOLD)
	if DisplayServer.is_touchscreen_available():
		px(524, 6, 110, 26, Color(0.08, 0.05, 0.12, 0.7)); Txt.draw(self, Lang.t("SĂRI PESTE") + " >>", 580, 14, 1, Color("fff4e0"), 1)
		if now < 400: Txt.draw(self, "ATINGE: MAI DEPARTE", 10, 10, 1, Color("c9b8e8"))
	else: Txt.draw(self, "> MAI DEPARTE   ESC: SĂRI PESTE", 632, 8, 1, Color("c9b8e8"), 2)

# ------------------------------------------------------------ unelte
static func ease3(k: float) -> float: return smoothstep(0.0, 1.0, k)
static func hop(lt: float, sp := 0.12, h := 20.0) -> float: return absf(sin(lt * sp)) * h
static func hs(a: int, b: int) -> int: return absi((a * 73856093) ^ (b * 19349663) ^ (a * b * 83492791)) >> 3
func glow(x: float, y: float, r: float, c: Color) -> void: draw_texture_rect(tex.halo, Rect2(x - r, y - r, r * 2, r * 2), false, c)
func shadow(cx: float, feet: float, w: float) -> void: px(cx - w / 2, feet - 1, w, 3, Color(0.1, 0.05, 0.2, 0.28)); px(cx - w / 2 + 4, feet + 2, w - 8, 1, Color(0.1, 0.05, 0.2, 0.18))
func sprite(n: String, i: int, w: float, h: float, x: float, y: float, sc := 1.0, rot_ := 0.0, mod := Color.WHITE) -> void: # centrat în (x, y)
	draw_set_transform(Vector2(x, y).round(), rot_, Vector2(sc, sc)); draw_texture_rect_region(tex[n], Rect2(-w / 2, -h / 2, w, h), Rect2(i * w, 0, w, h), mod); draw_set_transform(Vector2.ZERO)

# ------------------------------------------------------------ satul și natura
func ground(sheet := "tiles", off := 0.0, tint := Color.WHITE, y := GY) -> void:
	var o := fposmod(off, 128.0); for i in 25: draw_texture_rect_region(tex[sheet], Rect2(m.snap(i * 32 - o), y, 32, 32), Rect2((i % 4) * 32, 0, 32, 32), tint)
func village(lit: bool, x0 := 20.0, tint := Color.WHITE) -> void:
	for i in 4: draw_texture_rect_region(tex.case, Rect2(roundf(x0 + i * 82), GY - 94, 88, 96), Rect2(i * 88, 96 if lit else 0, 88, 96), tint)
	if lit: for i in 4: glow(x0 + i * 82 + 56, GY - 18, 34 + sin(T * 5 + i * 2) * 2, Color(1, 0.75, 0.3, 0.35))
func house(i: int, x: float, lit := false, tint := Color.WHITE, y := GY) -> void: draw_texture_rect_region(tex.case, Rect2(roundf(x), y - 94, 88, 96), Rect2(i * 88, 96 if lit else 0, 88, 96), tint)
func hill(tint := Color.WHITE) -> void: draw_texture(tex.deal, Vector2(340, GY + 10 - 112), tint)
func flower(x: float, y: float, v: int, grow := 1.0, wilt := 0.0) -> void:
	if grow <= 0: return
	draw_set_transform(Vector2(x, y).round(), wilt * 0.55 * (1 if v % 2 else -1), Vector2(grow, grow * (1.0 - wilt * 0.3)))
	draw_texture_rect_region(tex.flowers, Rect2(-12, -30, 24, 32), Rect2((int(T * 5 + x * 0.05) % 8) * 24, (v % 5) * 32, 24, 32)); draw_set_transform(Vector2.ZERO)
func flowers(n: int, grow = 1.0, wilt := 0.0, sd := 1, off := 0.0) -> void:
	for i in n: flower(fposmod(12 + (i + 0.5) * 616 / n + hs(i, sd) % 14 - 6 - off, 680) - 20, GY + 8 + hs(i, sd + 1) % 12, i, grow.call(i) if grow is Callable else grow, wilt)
func tree(x: float, cires := true, y := GY + 2) -> void:
	draw_texture_rect_region(tex.trunk_cires if cires else tex.trunk, Rect2(roundf(x) - 32, y - 71, 64, 72), Rect2(0, 0, 64, 72)); draw_texture_rect_region(tex.canopy_cires if cires else tex.canopy, Rect2(roundf(x + sin(T + x) * 1.5) - 64, y - 138, 128, 104), Rect2(0, 0, 128, 104))

# ------------------------------------------------------------ steaua, cioburile, obiectele
## size: 0 mică, 1 obișnuită, 2 mare; rays = lungimea razelor curcubeu
func palm(x: float, v: int, y := GY + 2) -> void: draw_texture_rect_region(tex.palmier, Rect2(roundf(x) - 56, y - 128, 112, 128), Rect2(v * 112, 0, 112, 128))
func star(x: float, y: float, size := 1, rays := 1.0, sad := false, sc := 1.0) -> void:
	var r: float = [15.0, 30.0, 84.0][size] * sc
	if rays > 0:
		glow(x, y, r * 2.6, Color(1, 0.9, 0.5, minf(1, 0.5 * rays)))
		for i in 12:
			var a := i * TAU / 12 + T * 0.5; var d := Vector2.from_angle(a); var l := r * 1.25 + rays * (r * 0.55 + sin(T * 4.8 + i) * r * 0.14); var o := d.orthogonal()
			draw_colored_polygon(PackedVector2Array([Vector2(x, y) + d * r * 1.18 + o * 2.6 * maxf(1, r / 40), Vector2(x, y) + d * l, Vector2(x, y) + d * r * 1.18 - o * 2.6 * maxf(1, r / 40)]), Color(Rb[i % 6], 0.95))
	if size == 0: sprite("stea_mica", 0, 40, 40, x, y, sc); return
	var c: float = 72 if size == 1 else 192; sprite("stea" if size == 1 else "stea_mare", (2 if sad else 0) + (1 if fposmod(T, 3.1) < 0.12 else 0), c, c, x, y, sc, sin(T * 1.2) * 0.05)
func shard(x: float, y: float, i: int, sc := 1.0) -> void:
	glow(x, y, 26 * sc + sin(T * 7 + i) * 2, Color([GOLD, Color("ff7aa2"), Color("8fe0c8"), Color("8fb8ff")][i], 0.6)); sprite("cioburi", i, 40, 40, x, y, sc, sin(T * 2 + i * 2) * 0.2)
	if fposmod(T + i * 0.4, 0.9) < 0.12: glint(x + 8, y - 10, 7)
func thing(i: int, x: float, y: float, rot_ := 0.0) -> void: sprite("obiecte", i, 80, 80, x, y, 1.0, rot_)
func glint(x: float, y: float, s: float, c := Color.WHITE) -> void:
	for d in [[1, 0], [0, 1]]: var v := Vector2(d[0], d[1]); fill([Vector2(x, y) - v * s, Vector2(x, y) + v.orthogonal() * s * 0.16, Vector2(x, y) + v * s, Vector2(x, y) - v.orthogonal() * s * 0.16], c)

# ------------------------------------------------------------ personaje
func hero(kind: String, x: float, y := GY, face := 1, anim := "idle", up := 0.0, sh := true, sc := 1.0) -> void:
	if sh: shadow(x, y + 1, 26 * sc)
	Sp.draw(self, kind, anim, T * {"idle": 9, "walk": 14, "run": 16, "fly": 18, "charge": 12, "jump": 0, "hurt": 0}.get(anim, 12) + (3 if kind == "pigeon" else 0), Vector2(x, y + 1 - up), face, Vector2(sc, sc), 0, Color.WHITE, Save.acc[kind])
func me() -> String: return Save.p1_kind
## sare de bucurie: în aer altă poză decât pe pământ
func joy(kind: String, x: float, lt: float, face := 1, y := GY, h := 22.0) -> void: var u := hop(lt, 0.12, h); hero(kind, x, y, face, ("fly" if kind == "pigeon" else "jump") if u > 5 else "idle", u)
func dragon(x: float, y: float, face := -1, flap := 0.14, open := 0.0) -> void:
	if puppet.is_empty(): puppet.d = Sim.Dragon.new()
	var d: Sim.Dragon = puppet.d; d.x = x / 2; d.ox = d.x; d.y = y / 2; d.oy = d.y; d.face = face; d.active = open > 0; d.cd = int(28 - open * 28); d.phase = T * 60 * flap if flap > 0.05 else 0.6 + sin(T * 1.8) * 0.2; _dragon(d)
func troll(x: float, y := GY, face := -1, col := 0, shield := false, walk := false) -> void:
	shadow(x, y, 84); var bl := fposmod(T, 3.1) < 0.12; if walk: col = int(T * 12) % 8
	_boss(trol, TROL, col, 2 if bl else 0, Vector2(x, y), face, Color.WHITE, Vector2(1, 1.0 + sin(T * 2.5) * 0.01))
	if shield: draw_set_transform(Vector2(x + face * 42, y - 42), 0, Vector2(-face, 1)); draw_texture_rect_region(scut, Rect2(-40, -40, 80, 80), Rect2(0, 0, 80, 80)); draw_set_transform(Vector2.ZERO)
func lion(x: float, y := GY, face := -1, tame := true, up := 0.0) -> void:
	shadow(x, y, 100); if tame: _tame(Vector2(x, y - up), face)
	else: _boss(leu, LEU, int(T * 15) % 8, 0, Vector2(x, y - up), face)

## Sfinxul: doarme (mode 0), te privește (1), merge (2) sau e prieten (3)
func sphinx(x: float, face := -1, mode := 3) -> void:
	shadow(x, GY, 110); var feet := Vector2(x, GY)
	if mode == 3: _calm_sphinx(feet, face); return
	_boss(sfinx, SFINX, int(T * 9) % 8 if mode == 2 else 10 + int(T * (2 if mode == 0 else 3)) % 4, 2 if mode == 0 or fposmod(T, 3.1) < 0.12 else 0, feet, face, Color.WHITE, Vector2(1, 1.0 + sin(T * 2) * 0.01))
	if mode == 0: _zzz(feet + Vector2(face * 46, -92))

# ------------------------------------------------------------ vreme și sărbătoare
func hearts(lt: float, x: float, y: float, n := 3) -> void:
	for i in n: var u := fposmod(lt + i * 40, 120) / 90; if u < 1: item(1, 0, Vector2(x + sin((lt + i * 40) * 0.06) * 12 + (i - 1) * 16, y - u * 70), Color(1, 1, 1, 1 - u), false, 0.8)
func sparkles(x: float, y: float, r := 30.0, n := 6) -> void: for i in n: var a := T * 3.6 + i * TAU / n; item(2, int(T * 14 + i) % 6, Vector2(x + cos(a) * r, y + sin(a) * r * 0.6), Color.WHITE, false, 0.55)
func fireflies(n := 12) -> void:
	for i in n: var x := fposmod(hs(i, 31) % 640 + sin(T * 1.2 + i) * 28, 640); var y := 140 + hs(i, 32) % 120 + cos(T * 1.8 + i * 2) * 12; var a := maxf(0, sin(T * 2 + i * 1.7)); glow(x, y, 12, Color(0.8, 1, 0.45, a * 0.7)); px(x - 1, y - 1, 2, 2, Color(1, 1, 0.7, a))
func rain(lt: float, n: int) -> void: for i in n: var x := fposmod(hs(i, 21) % 700 - lt * 3, 700) - 30; var y := fposmod(hs(i, 22) % 300 + lt * 11, CAP); draw_line(Vector2(x, y), Vector2(x - 3, y + 10), Color(0.7, 0.78, 1, 0.45))
func confetti(lt: float, n := 60) -> void: for i in n: px(fposmod(i * 71 + sin(lt * 0.03 + i) * 20, 640), fposmod(i * 47 + lt * (1.0 + (i % 4) * 0.5), CAP + 10) - 8, 2 + absf(cos(T * 5 + i)) * 4, 4, Rb[i % 6])
func petals(lt: float, n := 26) -> void: for i in n: item(5, 1 + int(T * 4 + i) % 4, Vector2(fposmod(i * 97 - lt * 1.2 + sin(lt * 0.03 + i) * 20, 660) - 10, fposmod(i * 47 + lt * 1.4, 370)), Color("ffb3cf") if i % 2 else Color("ffd6e8"), false, 0.9)
func snow(lt: float, n := 60) -> void: for i in n: px(fposmod(i * 53 - lt * 1.2, 640), fposmod(i * 31 + lt * (1.2 + i % 3 * 0.4), CAP), 2 + i % 2, 2 + i % 2, Color(1, 1, 1, 0.85))
func bolt(x: float, y1: float, sd: int) -> void:
	var a := Vector2(x, 0); for i in 7: var b := Vector2(x + hs(sd, i) % 44 - 22 if i < 6 else x, y1 * (i + 1) / 7.0); draw_line(a, b, Color(0.7, 0.55, 1, 0.45), 10); draw_line(a, b, Color(0.85, 0.9, 1), 5); draw_line(a, b, Color.WHITE, 2); a = b
## orice sclipire pe tot ecranul se stinge lin; fără „tremurat și fulger” e abia vizibilă
func flash(k: float) -> void: if k > 0: px(0, 0, 640, CAP, Color(1, 1, 1, k * (0.85 if Save.opt.tremur else 0.25)))

# ------------------------------------------------------------ prim-planuri ca în desenele animate
const BG := {det = ["d8283c", "ff9a3a"], happy = ["ff7ab0", "ffd95c"], shock = ["1d2a6a", "4d6bd9"], sad = ["3c4a70", "8fa0c8"], wind = ["2f86e8", "a6dcff"], calm = ["6236c0", "b388ff"], gold = ["d88a10", "fff1a8"], night = ["120d2e", "3d2f7a"]}
func fill(poly: Array, c: Color) -> void:
	var p := PackedVector2Array(poly)
	if clip.is_empty(): draw_colored_polygon(p, c); return
	for q in Geometry2D.intersect_polygons(p, clip): if q.size() > 2 and not Geometry2D.triangulate_polygon(q).is_empty(): draw_colored_polygon(q, c)
func grad(bg: String) -> void:
	var p := clip if clip.size() else PackedVector2Array([Vector2.ZERO, Vector2(640, 0), Vector2(640, CAP), Vector2(0, CAP)]); var c := PackedColorArray()
	for v in p: c.append(Color(BG[bg][0]).lerp(Color(BG[bg][1]), clampf(v.y / CAP, 0, 1)))
	draw_polygon(p, c)
func speed(x: float, y: float, lt: float, c: Color, n := 44, r0 := 90.0) -> void: # linii care se strâng spre un punct
	var sd := int(lt / 5) if Save.opt.tremur else 0
	for i in n:
		var a := (i + (hs(i, sd) % 100) / 100.0) / n * TAU; var w := 0.012 + (hs(i, sd + 7) % 100) / 100.0 * 0.032; var r := r0 + hs(i, sd + 3) % 60; var o := Vector2(x, y)
		fill([o + Vector2.from_angle(a) * r, o + Vector2.from_angle(a - w) * 820, o + Vector2.from_angle(a + w) * 820], c)
func streaks(lt: float, n := 30, dir := -1) -> void:
	for i in n: var ln := 60.0 + hs(i, 5) % 180; var y := 30.0 + hs(i, 8) % 236; var x := fposmod(hs(i, 9) % 1040 + dir * lt * (12 + hs(i, 6) % 12), 1040) - 200; var h := 4.0 if i % 4 == 0 else 2.0; fill([Vector2(x, y), Vector2(x + ln, y), Vector2(x + ln, y + h), Vector2(x, y + h)], Color(1, 1, 1, 0.35 + (i % 3) * 0.2))
func bust(who: String, ex: String, x: float, by: float, lt: float, sc := 1.0) -> void:
	var n: String = {"cat": "portret_mitu", "pigeon": "portret_gugu", "frog": "portret_broscoi"}[who]; var e := ["det", "happy", "shock", "sad", "calm", "wink"].find(ex); var f := 0
	if ex in ["det", "shock", "sad", "calm", "wink"] and fposmod(lt + (40 if who == "pigeon" else 0), 170) < 6: f = 1
	if ex == "happy": f = int(lt / 10) % 2
	var r := Rect2(roundf(x - 116 * sc), roundf(by - 280 * sc + sin(lt * 0.08 + x) * 2.4), 232 * sc, 288 * sc); var src := Vector2(e * 232, f * 288); var t: Texture2D = tex[n]
	if clip.is_empty(): draw_texture_rect_region(t, r, Rect2(src, Vector2(232, 288))); return
	for q in Geometry2D.intersect_polygons(PackedVector2Array([r.position, r.position + Vector2(r.size.x, 0), r.end, r.position + Vector2(0, r.size.y)]), clip):
		var uv := PackedVector2Array(); for v in q: uv.append(((v - r.position) / sc + src) / t.get_size())
		draw_colored_polygon(q, Color.WHITE, uv, t)
func bars(e: float) -> void: px(0, 0, 640, CAP, Color(0.04, 0.02, 0.08, 0.4 * e)); px(0, 0, 640, 24 * e, Color.BLACK); px(0, CAP - 24 * e, 640, 24 * e, Color.BLACK)
static func inout(p: float, d: float, f := 10.0) -> float: return ease3(minf(p / f, (d - p) / f))
func panel(x0: float, x1: float, slide: float, inner: Callable) -> void:
	clip = PackedVector2Array([Vector2(x0 + 34 + slide, 32), Vector2(x1 + 34 + slide, 32), Vector2(x1 - 34 + slide, 264), Vector2(x0 - 34 + slide, 264)]); inner.call(); var c := clip.duplicate(); c.append(c[0]); c.append(c[1]); clip.clear()
	draw_polyline(c, Color("1a1022"), 12); draw_polyline(c, Color.WHITE, 7)

static func cut_hero(who: String, ex: String, bg: String, side := -1) -> Callable:
	return func(v, p: float, d: float):
		var e := inout(p, d); var w: String = v.me() if who == "p1" else who; v.bars(e)
		v.panel(58, 582, (1 - e) * side * 680, func():
			v.grad(bg)
			if bg == "wind": v.streaks(p, 34, side)
			else: v.speed(320 + side * 80, 140, p, Color(1, 1, 1, 0.22 if bg == "sad" else 0.5))
			if bg in ["happy", "gold"]: for i in 8: v.glint(110 + (i * 94) % 440, 60 + (i * 58) % 170, 6 + fposmod(p + i * 9, 30) / 2.5)
			v.bust(w, ex, 320 - side * 20, 300, p))
static func cut_duo(a: String, b: String, bg: String) -> Callable:
	return func(v, p: float, d: float):
		var e := inout(p, d); v.bars(e)
		for i in 2: v.panel(24 + i * 304, 308 + i * 304, (1 - e) * (-460 if i == 0 else 460), func():
			v.grad(bg)
			if bg == "wind": v.streaks(p + i * 9)
			else: v.speed(166 + i * 304, 140, p + i * 5, Color(1, 1, 1, 0.45), 30, 80)
			v.bust(v.me() if i == 0 else "pigeon", a if i == 0 else b, 166 + i * 304, 300, p + i * 20))
		if bg == "happy": for i in 7: v.glint(50 + i * 90, 50 + (i % 3) * 78, 5 + fposmod(p + i * 11, 24) / 2.2)
static func cut_eye(k: int, friendly: bool) -> Callable: # 0 dragonul, 1 trolul, 2 leul, 3 Sfinxul
	return func(v, p: float, d: float):
		var e := inout(p, d, 8); var h := roundf(112 * e); v.px(0, 0, 640, CAP, Color(0, 0, 0, 0.55 * e)); if h < 2: return
		v.draw_texture_rect_region(v.tex.ochi, Rect2(0, 140 - h / 2, 640, h), Rect2(sin(p * 0.05) * 3, (k * 2 + (1 if friendly else 0)) * 112 + 56 - h / 2, 640, h))
		v.px(0, 140 - h / 2 - 5, 640, 5, Color.WHITE); v.px(0, 140 + h / 2, 640, 5, Color.WHITE)
static func cut_impact(x: float, y: float) -> Callable:
	return func(v, p: float, d: float):
		if not Save.opt.tremur: v.flash(1.0 - p / d); return
		var lite := p < 9; v.px(0, 0, 640, CAP, Color("fffbe8") if lite else Color("1a1022")); v.clip = PackedVector2Array([Vector2.ZERO, Vector2(640, 0), Vector2(640, CAP), Vector2(0, CAP)]); v.speed(x, y, 0, Color("1a1022") if lite else Color("fff4c8"), 60, 20 + p * 5); v.clip.clear(); v.glow(x, y, 120, Color(1, 0.95, 0.7, 0.9))
static func cut_star(sad: bool) -> Callable:
	return func(v, p: float, d: float):
		var e := inout(p, d); v.clip = PackedVector2Array([Vector2(0, 148 - 124 * e), Vector2(640, 148 - 124 * e), Vector2(640, 148 + 124 * e), Vector2(0, 148 + 124 * e)]); v.px(0, 0, 640, CAP, Color(0, 0, 0, 0.7 * e)); if e < 0.05: return
		v.grad("night" if sad else "gold"); v.speed(320, 148, p, Color(1, 1, 1, 0.25 if sad else 0.55), 50, 120); v.clip.clear(); if e < 0.9: return
		v.star(320, 150, 2, 0.35 if sad else 1.0, sad); for i in 8: v.glint(320 + cos(i * TAU / 8 + p * 0.02) * 170, 148 + sin(i * TAU / 8 + p * 0.02) * 96, 5 + fposmod(p + i * 7, 20) / 2.0)
static func full(v, bg: String, x: float, y: float, p: float, c: Color) -> void: v.clip = PackedVector2Array([Vector2.ZERO, Vector2(640, 0), Vector2(640, CAP), Vector2(0, CAP)]); v.grad(bg); v.speed(x, y, p, c, 54, 70); v.clip.clear()
static func cut_title(sub: String) -> Callable:
	return func(v, p: float, d: float):
		full(v, "calm", 320, 128, p, Color(1, 1, 1, 0.3)); v.glow(320, 110, 240, Color(1, 0.8, 0.95, 0.5)); v.clip = PackedVector2Array([Vector2.ZERO, Vector2(640, 0), Vector2(640, CAP), Vector2(0, CAP)])
		v.bust(v.me(), "det" if p > 90 else "happy", 108, 304, p, 0.85); v.bust("pigeon", "happy", 536, 304, p + 30, 0.85); v.clip.clear()
		var s := 4.0 + 4.0 * minf(1, p / 22); Txt.draw(v, "MIȚU", 320, 68 - s * 6, s, Color("ffb52e"), 1, Color("35207a"), Color("ffe56b"))
		if p > 30: Txt.draw(v, "MAGICIANUL", 320, 122, 3, Color.WHITE, 1, Color("35207a"), Color("e6d8ff"))
		if p > 50: var w := Txt.width(sub, 1) + 28; v.px(320 - w / 2, 170, w, 22, Color(0.1, 0.06, 0.14, 0.85)); Txt.draw(v, sub, 320, 176, 1, Color("ffd1e8"), 1)
		for i in 6: v.glint(60 + i * 104, 200 + (i % 2) * 40, 5 + fposmod(p + i * 9, 26) / 2.2)
		if d - p < 16: v.px(0, 0, 640, CAP, Color(0.08, 0.05, 0.12, 1.0 - (d - p) / 16))
static func cut_go(two: bool) -> Callable:
	return func(v, p: float, _d: float):
		full(v, "det", 320, 300, p, Color(1, 1, 1, 0.35)); v.glow(320, 240, 260, Color(1, 0.95, 0.6, 0.6))
		for i in 4: var a := p * 0.03 + i * TAU / 4; v.shard(320 + cos(a) * 250, 170 + sin(a) * 40, i, 1.3)
		v.clip = PackedVector2Array([Vector2.ZERO, Vector2(640, 0), Vector2(640, CAP), Vector2(0, CAP)]); v.bust(v.me(), "det", 208 if two else 320, 342, p); if two: v.bust("pigeon", "det", 446, 330, p + 20)
		v.clip.clear(); var s := 2.0 + minf(1, p / 20) * 2; Txt.draw(v, "AVENTURA ÎNCEPE!", 320, 34, s, GOLD, 1, Color("35207a"), Color("fff6c0"))
static func cut_end() -> Callable:
	return func(v, p: float, d: float):
		var a := minf(1, p / 30); if a < 1: v.px(0, 0, 640, CAP, Color(0.07, 0.05, 0.18, a)); return
		full(v, "night", 320, 80, 0, Color(1, 1, 1, 0.06)); for i in 80: v.px(hs(i, 3) % 640, hs(i, 5) % 280, 1 + i % 2, 1 + i % 2, Color(1, 1, 0.9, 0.3 + 0.7 * absf(sin(v.T + i))))
		v.star(320, 76, 1, 1.0); v.clip = PackedVector2Array([Vector2.ZERO, Vector2(640, 0), Vector2(640, CAP), Vector2(0, CAP)]); v.bust(v.me(), "happy", 112, 304, p, 0.85); v.bust("pigeon", "calm", 532, 304, p + 20, 0.85); v.clip.clear()
		Txt.draw(v, "SFÂRȘIT", 320, 150, 6, GOLD, 1, Color("35207a"), Color("fff6c0")); for i in 8: v.glint(40 + i * 80, 40 + (i % 3) * 60, 4 + fposmod(p + i * 9, 30) / 3)
		if d - p < 1: v.px(0, 0, 640, CAP, Color.BLACK)
