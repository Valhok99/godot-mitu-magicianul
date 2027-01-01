extends RefCounted
## Scenele poveștii: durata (pași de joc), muzica, textele, sunetele, fundalul, desenul și prim-planurile.
## draw(v, lt, d): v = pensula (story_view.gd), lt = timpul din scenă. v.layer 0 devine gri când lumea își pierde culorile, 1 nu.
const V := preload("res://scripts/story_view.gd")
const GY := 272.0
const STAR := Vector2(500, 144)      # locul stelei, pe deal
const DUSK := Color(0.82, 0.72, 0.98)
const NIGHT := Color(0.62, 0.58, 0.92)

static func s(n: String) -> void: Audio.play(n)
static func at(lt: int, when: int, n: String) -> void: if lt == when: s(n)
static func k3(x: float) -> float: return smoothstep(0.0, 1.0, x)
static func bow(u: float) -> float: return sin(clampf(u, 0, 1) * PI)

static func intro(two: bool) -> Array: return [
	{d = 1080, song = "calm", cap = ["DEMULT, ÎNTR-UN SĂTUC ASCUNS PRINTRE DEALURI, STRĂLUCEA STEAUA CURCUBEU.", "EA DĂDEA CULOARE FLORILOR, CERULUI ȘI TUTUROR VISELOR DIN LUME."],
		bg = func(lt, _d): return {a = "dusk", cx = lt * 0.2}, cuts = [[0, 300, V.cut_title("EPISODUL 1: STEAUA CURCUBEU")]],
		draw = func(v, lt, _d):
			if v.layer: return
			var k := k3((lt - 330) / 300)
			if k > 0: # curcubeul se ridică din stea
				for i in 6: v.draw_arc(Vector2(250, 262), 250 - i * 7, 0, -PI * k, 60, Color(V.Rb[i], 0.5), 7)
			v.hill(DUSK); v.star(STAR.x, STAR.y + sin(lt * 0.04) * 4); v.ground("tiles", 0, DUSK); v.village(true, 20, DUSK); v.flowers(16, 1.0, 0.0, 3); v.fireflies()},
	{d = 1080, song = "calm", cap = ["ÎN SĂTUC LOCUIA {P}, CEL MAI VESEL MAGICIAN DIN TOATE ȚINUTURILE.", "ÎN FIECARE SEARĂ EXERSA VRĂJI NOI: STELUȚE, SCÂNTEI ȘI FLORI CARE CRESC CÂT AI CLIPI."],
		cue = func(lt): if lt > 60: at(lt % 120, 90, "magic"); at(lt % 120, 20, "charged"),
		bg = func(lt, _d): return {a = "dusk", cx = 300 + lt * 0.1}, cuts = [[380, 200, V.cut_hero("p1", "det", "det")], [830, 170, V.cut_hero("p1", "happy", "happy", 1)]],
		draw = func(v, lt, _d):
			if v.layer: return
			v.ground("tiles", 0, DUSK); v.house(1, -30, true, DUSK); v.house(0, 60, true, DUSK); v.fireflies(8)
			var c := int(lt / 120); var p := fposmod(lt, 120); var hx := 240.0
			for i in mini(c, 9): v.flower(320 + i * 32, GY + 10, i, 1.2)
			var cast: bool = lt >= 60 and p < 30; v.hero(v.me(), hx, GY, 1, "walk" if lt < 60 else ("charge" if cast else "idle")); if cast: v.sparkles(hx, GY - 36, 34)
			if lt >= 60 and c < 9:
				var tx := 320.0 + c * 32
				if p >= 30 and p < 90: var k := (p - 30) / 60; var q := Vector2(lerpf(hx + 28, tx, k), GY - 40 - bow(k) * 60 + k * 44); for i in 3: v.item(2, int(v.T * 16 + i) % 6, q - Vector2(i * 9, -i * 3), Color(1, 1, 1, 1 - i * 0.3), false, 1 - i * 0.2)
				if p >= 90: v.flower(tx, GY + 10, c, minf(1.2, (p - 90) / 14)); v.sparkles(tx, GY - 4, 14 + (p - 90) * 0.6, 5)},
	{d = 1080, song = "calm", cap = ["PRIETENUL LUI CEL MAI BUN ERA GUGU, UN PORUMBEL CARE IUBEA BAGHETELE MAI MULT DECÂT ORICE.", "ÎMPĂRȚEAU MEREU BAGHETA PE JUMĂTATE ȘI PRIVEAU ÎMPREUNĂ STEAUA."],
		cue = func(lt): at(lt, 230, "coo"); at(lt, 420, "poof"); at(lt, 560, "yay"); if lt > 480 and lt < 700: at(lt % 30, 0, "step"),
		bg = func(lt, _d): return {a = "dusk", cx = 600 + lt * 0.1}, cuts = [[250, 190, V.cut_hero("pigeon", "happy", "happy", 1)], [640, 200, V.cut_duo("happy", "happy", "happy")]],
		draw = func(v, lt, _d):
			if v.layer: return
			v.star(536, 74, 1, 0.7); v.ground("tiles", 0, DUSK); v.flowers(10, 1.1, 0.0, 7); v.fireflies(8)
			var hx := 392.0; var k := minf(1, lt / 230); var gx := -40 + k * 340; var gy := 60 + (GY - 60) * k - bow(k) * 60; var down: bool = lt >= 230
			v.hero("pigeon", gx, gy, 1, "fly" if not down else ("walk" if lt > 480 and lt < 700 else "idle"), 0, down)
			var u := V.hop(lt - 560, 0.08, 16) if lt > 560 and lt < 640 else 0.0; v.hero(v.me(), hx, GY, 1 if lt > 720 else -1, "jump" if u > 4 else "idle", u)
			if lt < 420: v.thing(0, gx + 26, gy - 21)
			elif lt < 720:
				v.thing(1, gx + 24, gy - 26); v.thing(1, hx - 26, GY - 34)
				for i in 6: v.px(gx + 20 + i * 11, GY - 24 + fposmod(lt + i * 23, 50) * 0.5, 2, 2, Color("f2c879"))
			if lt > 420: v.hearts(lt, (gx + hx) / 2, GY - 64)},
	{d = 1140, song = "boss", cap = ["DAR ÎNTR-O NOAPTE A VENIT O FURTUNĂ CIUDATĂ, CU NORI NEGRI ȘI FULGERE.", "UN FULGER URIAȘ A LOVIT STEAUA, IAR EA S-A SPART ÎN PATRU CIOBURI!"],
		cue = func(lt): at(lt, 680, "thunder"); at(lt, 680, "boom"); if lt < 640: at(lt % 170, 120, "thunder"),
		bg = func(lt, _d): return {a = "dusk", b = "storm", k = k3(lt / 300), cx = 216 + lt * 0.1}, cuts = [[420, 130, V.cut_star(true)], [560, 110, V.cut_hero("p1", "shock", "shock")], [672, 24, V.cut_impact(500, 144)], [760, 220, V.cut_duo("shock", "shock", "shock")]],
		draw = func(v, lt, _d):
			if v.layer: return
			var dark := k3(lt / 300); var tint := DUSK.lerp(Color(0.5, 0.5, 0.68), dark); var hit := 680.0
			v.hill(tint); var sh: float = sin(lt * 0.9) * lt / hit * 3 if Save.opt.tremur and lt > 300 else 0.0
			if lt < hit: v.star(STAR.x + sh, STAR.y, 1, 1 - dark * 0.7, lt > 300)
			else:
				var k: float = (lt - hit) / 160; v.glow(STAR.x, STAR.y, maxf(0, 90 - (lt - hit) * 0.5), Color(1, 0.95, 0.75, 0.7))
				if k < 1.4: for i in 4: var q: Vector2 = [Vector2(-2.1, -0.9), Vector2(-0.7, -1.6), Vector2(0.5, -1.5), Vector2(1.2, -0.7)][i]; v.shard(STAR.x + q.x * k * 230, STAR.y + q.y * k * 180 + k * k * 80, i, 1.4)
			if dark > 0.4: v.rain(lt, int(110 * dark))
			v.ground("tiles", 0, tint); v.village(lt < hit + 60, 20, tint)
			var scared: bool = lt > hit and lt < hit + 80; var u := V.hop(lt, 0.15) if scared else 0.0
			v.hero(v.me(), 318, GY, 1, "hurt" if scared else "idle", u); v.hero("pigeon", 370, GY, -1, "fly" if scared else "idle", V.hop(lt + 7, 0.18, 24) if scared else 0.0)
			var b := fposmod(lt, 170); if lt < 640 and b >= 120 and b < 130: v.bolt(120 + V.hs(int(lt / 170), 1) % 330, 190, int(lt / 170)); v.flash(0.3 * (1 - (b - 120) / 10))
			if lt >= hit - 10 and lt < hit + 8: v.bolt(STAR.x, STAR.y - 14, 99); v.bolt(STAR.x + 5, STAR.y - 14, 98)
			if lt >= hit: v.flash(1 - (lt - hit) / 40)},
	{d = 1680, song = "boss", cap = ["PRIMUL CIOB A CĂZUT LÂNGĂ UN CASTEL, DREPT ÎN GHEARELE UNUI DRAGON.", "AL DOILEA A AJUNS ÎNTR-UN FIORD ÎNGHEȚAT, LA UN TROL CU SCUT DE LEMN.", "AL TREILEA A ATERIZAT ÎNTR-UN TEMPLU, PE CAPUL UNUI LEU DANSATOR.", "IAR AL PATRULEA A CĂZUT ÎN DEȘERT, ÎNTRE LABELE SFINXULUI CARE PUNE GHICITORI."],
		cue = func(lt): at(lt, 170, "roar"); at(lt, 600, "stomp"); at(lt, 1010, "coin"); at(lt, 1440, "splash"),
		bg = func(lt, _d): return {a = [3, 7, 11, 15][mini(3, int(lt / 420))], cx = fposmod(lt, 420) * 0.8}, cuts = [[190, 120, V.cut_eye(0, false)], [610, 120, V.cut_eye(1, false)], [1030, 120, V.cut_eye(2, false)], [1510, 120, V.cut_eye(3, false)]],
		draw = func(v, lt, _d):
			if v.layer: return
			var part := mini(3, int(lt / 420)); var p: float = lt - part * 420; v.ground(["tiles", "tiles_fiord", "tiles_templu", "tiles_sfinx"][part], p * 0.8 if part == 0 else 0.0, [NIGHT, Color(0.8, 0.84, 1), Color(1, 0.86, 0.88), Color(0.92, 0.86, 1)][part])
			match part:
				0:
					var x := 680 - k3(p / 170) * 380 - maxf(0, p - 260) * 2.8; var y := 80 + sin(p * 0.05) * 12 - maxf(0, p - 260) * 0.8
					if p < 170: v.shard(286, -20 + p / 170 * 190, 0, 1.4)
					v.dragon(x, y, -1, 0.14, 1.0 if p > 150 and p < 200 else 0.0); if p >= 170: v.shard(x + 30, y + 98, 0, 1.2)
				1:
					var x := 400 - minf(1, p / 120) * 70; var up: bool = p > 180; v.troll(x, GY, -1, 8 if up else 0, true, p < 120)
					v.shard(x + 34, -20 + minf(1, p / 180) * 148 + sin(p * 0.1) * 4 if not up else 124 + sin(p * 0.1) * 4, 1, 1.4); v.snow(lt)
				2:
					var x := 330 + sin(p * 0.03) * 60; var f := 1 if cos(p * 0.03) > 0 else -1; var u := V.hop(p, 0.1, 9); v.lion(x, GY, f, false, u); v.shard(x + f * 38, minf(-20 + p / 160 * 170, 150) - u, 2, 1.3)
				3:
					var got: bool = p > 180; v.sphinx(330, -1, 0 if p < 200 else 1); v.shard(262, 262 + sin(p * 0.1) * 3 if got else -20 + minf(1, p / 180) * 282, 3, 1.4)
					if got and p < 220: for i in 9: v.px(262 + cos(i * 0.39 - 3.14) * (p - 180) * 1.5, GY - 4 + sin(i * 0.39 - 3.14) * (p - 180), 4, 4, Color("f2d08a"))
			for i in 4: v.px(279 + i * 22, 14, 14, 14, Color("2b1d2e")); v.px(281 + i * 22, 16, 10, 10, V.GOLD if i <= part else Color("5e5478"))},
	{d = 1080, song = "sad", cap = ["DIMINEAȚA, CULORILE AU ÎNCEPUT SĂ DISPARĂ DIN SAT, UNA CÂTE UNA.", "FLORILE S-AU FĂCUT GRI ȘI NIMENI NU MAI AVEA CHEF DE JOACĂ."],
		bg = func(lt, d): return {a = "day", cx = lt * 0.05, gray = 1.0, edge = 760 - k3(lt / (d * 0.7)) * 900}, cuts = [[480, 220, V.cut_hero("p1", "sad", "sad")], [760, 170, V.cut_hero("pigeon", "sad", "sad", 1)]],
		draw = func(v, lt, d):
			var k := k3(lt / (d * 0.7))
			if v.layer: v.hero(v.me(), 268, GY); v.hero("pigeon", 322, GY, -1); return
			v.hill(); v.ground(); v.village(false); v.flowers(18, 1.0, k, 3)
			var b := Vector2(120 + lt * 0.3, 140 + sin(lt * 0.05) * 20); var w := 3.0 + absf(sin(v.T * 12)) * 6
			for f in [-1, 1]: v.fill([b, b + Vector2(f * w * 1.7, -9), b + Vector2(f * w * 1.9, -2)], Color("ff7aa2")); v.fill([b, b + Vector2(f * w * 1.7, 1), b + Vector2(f * w * 1.2, 8)], V.GOLD)
			v.px(b.x - 1, b.y - 5, 2, 10, Color("2b1d2e"))},
	{d = 1080, song = "calm", cap = ["{P} A DESCHIS CARTEA CEA VECHE DE VRĂJI, PLINĂ DE PRAF ȘI DE SECRETE.", "PE O HARTĂ, PATRU LUMINIȚE ARĂTAU UNDE SE ASCUND CIOBURILE STELEI."],
		cue = func(lt): at(lt, 120, "magic"); at(lt, 355, "coin"); at(lt, 450, "coin"); at(lt, 545, "coin"); at(lt, 640, "heart"),
		bg = func(_lt, _d): return {a = "night"}, cuts = [[720, 200, V.cut_hero("p1", "det", "calm")]],
		draw = func(v, lt, _d):
			if v.layer: return
			v.draw_texture(v.tex.camera, Vector2.ZERO); var fl := sin(lt * 0.3) * 1.5; v.glow(554, 164, 150 + fl * 3, Color(1, 0.75, 0.3, 0.4)); v.glow(554, 164, 40, Color(1, 0.85, 0.4, 0.8))
			for q in [[5, 8, "ff8c3a"], [3.4, 5, "ffd93d"], [1.8, 3, "fffbe0"]]: v.fill([Vector2(554 - q[0], 168), Vector2(554 + fl, 168 - q[1] * 2.4), Vector2(554 + q[0], 168), Vector2(554, 172)], Color(q[2]))
			v.hero(v.me(), 104, 222); v.hero("pigeon", 516, 222, -1, "fly" if fposmod(lt, 200) < 20 else "idle", bow(fposmod(lt, 200) / 20) * 10)
			var open := k3(lt / 120); v.draw_texture_rect(v.tex.carte, Rect2(320 - 152 * maxf(0.06, open), 74, 304 * maxf(0.06, open), 152), false)
			if open < 1: return
			var o := Vector2(168, 74); var P := [o + Vector2(195, 98), o + Vector2(214, 64), o + Vector2(250, 56), o + Vector2(258, 106), o + Vector2(228, 112)]; var pk := clampf((lt - 260) / 95, 0, 4)
			for i in mini(4, int(pk) + 1): for q in 11: if q / 10.0 <= pk - i: var c: Vector2 = P[i].lerp(P[i + 1], q / 10.0); v.px(c.x - 1, c.y - 1, 3, 3, Color("d94141"))
			for i in range(1, 5): if pk >= i - 0.05: var c: Color = [V.GOLD, Color("ff7aa2"), Color("3fd0b0"), Color("5f9aff")][i - 1]; v.glow(P[i].x, P[i].y, 16 + sin(v.T * 6 + i) * 3, c); v.draw_circle(P[i], 5, Color("2b1d2e")); v.draw_circle(P[i], 4, c); v.px(P[i].x - 2, P[i].y - 2, 2, 2, Color.WHITE)
			for i in 14: var u := fposmod(lt + i * 30, 160) / 160; v.px(220 + (i * 37) % 200 + sin((lt + i * 9) * 0.05) * 8, 80 - u * 70, 3, 3, Color([V.GOLD, Color("ff7aa2"), Color("b388ff"), Color("8fd3ff")][i % 4], 1 - u))},
	{d = 1080, song = "main", cap = ["GUGU ȘI-A UMFLAT PENELE: NU PLECI FĂRĂ MINE! MERGEM ÎMPREUNĂ!", "ÎN GHIOZDAN AU PUS HARTA, BAGHETA MAGICĂ ȘI... TREI BAGHETE DE PÂINE."] if two else ["GUGU A RĂMAS SĂ PĂZEASCĂ SATUL: AI GRIJĂ DE TINE, PRIETENE!", "ÎN GHIOZDAN, {P} A PUS HARTA, BAGHETA MAGICĂ ȘI O BAGHETĂ DE PÂINE DE LA GUGU."],
		cue = func(lt): at(lt, 60, "coo"); at(lt, 980, "yay"); if lt >= 560 and lt < (1060 if two else 860): at((lt - 560) % 100, 0, "coin"),
		bg = func(lt, _d): return {a = "day", cx = 400 + lt * 0.05, gray = 0.8}, cuts = [[40, 240, V.cut_hero("pigeon", "det", "det", 1)], [950, 130, V.cut_duo("happy", "happy", "happy")]] if two else [[60, 220, V.cut_hero("pigeon", "sad", "sad", 1)], [950, 130, V.cut_hero("p1", "det", "det")]],
		draw = func(v, lt, _d):
			if v.layer == 0: v.ground(); v.house(0, 420); v.house(1, 512); v.flowers(12, 1.0, 0.6, 11); return
			var bag := 300.0; var L: Array = [3, 4, 0, 0, 0] if two else [3, 4, 0]; v.shadow(bag, GY + 2, 50)
			var sq := 0.0; for i in L.size(): var u: float = lt - 560 - i * 100; if u > 0 and u < 16: sq = bow(u / 16) * 0.12
			v.draw_set_transform(Vector2(bag, GY + 2), 0, Vector2(1 + sq, 1 - sq)); v.draw_texture_rect_region(v.tex.obiecte, Rect2(-40, -78, 80, 80), Rect2(160, 0, 80, 80)); v.draw_set_transform(Vector2.ZERO)
			for i in L.size():
				var k: float = (lt - 500 - i * 100) / 60; if k > 1: continue
				k = maxf(0, k); var x0 := 130.0 + (i if i < 2 else 2) * 44; v.thing(L[i], lerpf(x0, bag, k), GY - 8 - (i - 2 if i > 2 else 0) * 9 - bow(k) * 80 - k * 44, k * 5)
			var glad: bool = lt > 960
			if two:
				if glad: v.joy("pigeon", 392, lt, -1); v.joy(v.me(), 70, lt + 8); v.hearts(lt, 300, GY - 90)
				else: v.hero("pigeon", 392, GY, -1, "charge" if lt < 300 else "idle", 0, true, 1.0 + (0.3 * minf(1, lt / 60) if lt < 300 else 0.0)); v.hero(v.me(), 70)
			else:
				v.hero("pigeon", 464, GY - 74, -1, "fly" if fposmod(lt, 90) < 50 else "idle", 0, false); v.hearts(lt, 464, GY - 130, 2)
				if glad: v.joy(v.me(), 70, lt)
				else: v.hero(v.me(), 70)},
	{d = 1080, song = "main", cap = ["LA RĂSĂRIT, {P} ȘI GUGU AU PORNIT LA DRUM, PRIN LUMEA FĂRĂ CULORI." if two else "LA RĂSĂRIT, {P} A PORNIT LA DRUM, PRIN LUMEA FĂRĂ CULORI.", "CINE ADUCE ÎNAPOI CELE PATRU CIOBURI VA DA LUMII ÎNAPOI CULORILE."],
		cue = func(lt): at(lt % 16, 0, "step"),
		bg = func(lt, _d): return {a = "dawn", cx = lt * 1.8, gray = 0.88}, cuts = [[560, 220, V.cut_duo("det", "det", "wind") if two else V.cut_hero("p1", "det", "wind")]],
		draw = func(v, lt, _d):
			var cx: float = lt * 1.8
			if v.layer == 0:
				v.ground("tiles", cx); var vx := 20 - cx; if vx > -400: v.village(false, vx)
				if vx > -400 and not two: v.hero("pigeon", vx + 370, GY, 1, "fly")
				var sx := 900 - cx; if sx > -60: v.sprite("obiecte", 5, 80, 80, sx, GY - 36)
				v.flowers(14, 1.0, 0.8, 19, cx); return
			for i in 26: v.px(322 - i * 11, GY + 6 + (i % 3) * 5, 5, 4, Color(V.Rb[i % 6], 1 - i / 26.0)) # în urma lor rămân culori
			v.hero(v.me(), 340, GY, 1, "walk"); if two: var fly := int(lt / 40) % 3 == 0; v.hero("pigeon", 280, GY, 1, "fly" if fly else "walk", 14.0 if fly else 0.0)},
	{d = 840, song = "main", cap = ["PRIMUL CIOB ESTE ÎN TURNUL DRAGONULUI. SĂ ÎNCEAPĂ AVENTURA!"],
		cue = func(lt): at(lt, 40, "start"); at(lt, 300, "super_mitu"),
		bg = func(_lt, _d): return {a = "starry"}, cuts = [[0, 840, V.cut_go(two)]], draw = func(_v, _lt, _d): pass},
]

static func outro(two: bool) -> Array: return [
	{d = 1080, song = "party", cap = ["TOATE GHICITORILE AU FOST DEZLEGATE, IAR SFINXUL A ZÂMBIT DUPĂ MII DE ANI.", "CA SĂ-ȘI CEARĂ IERTARE, LE-A DĂRUIT ULTIMUL CIOB AL STELEI."],
		cue = func(lt): at(lt, 760, "coin"); at(lt, 800, "heart"),
		bg = func(lt, _d): return {a = 15, cx = lt * 0.3}, cuts = [[0, 270, V.cut_title("ULTIMUL EPISOD: CULORILE SE ÎNTORC")], [320, 140, V.cut_eye(3, true)], [840, 190, V.cut_hero("p1", "happy", "happy")]],
		draw = func(v, lt, _d):
			if v.layer: return
			v.ground("tiles_sfinx", 0, Color(0.92, 0.86, 1)); var x := 440.0; v.sphinx(x); var k := k3((lt - 560) / 200)
			if lt < 800: v.shard(lerpf(x - 68, 220, k), lerpf(262, 178, k) - bow(k) * 90, 3, 1.4); v.hero(v.me(), 220); if two: v.hero("pigeon", 156)
			if lt >= 800: v.joy(v.me(), 220, lt); if two: v.joy("pigeon", 156, lt + 9)
			if lt >= 800: v.shard(220, 164 + sin(lt * 0.1) * 4, 3, 1.4); v.sparkles(220, 164)},
	{d = 1080, song = "calm", cap = ["{P} ȘI GUGU AU AȘEZAT CELE PATRU CIOBURI UNUL LÂNGĂ ALTUL..." if two else "{P} A AȘEZAT CELE PATRU CIOBURI UNUL LÂNGĂ ALTUL...", "...ȘI CU O VRAJĂ MICĂ, STEAUA CURCUBEU S-A LIPIT LA LOC!"],
		cue = func(lt): at(lt, 400, "charged"); at(lt, 640, "super_mitu"); at(lt, 700, "heart"),
		bg = func(lt, _d): return {a = "night", cx = lt * 0.2}, cuts = [[380, 220, V.cut_hero("p1", "det", "gold")], [628, 24, V.cut_impact(320, 120)], [700, 220, V.cut_star(false)]],
		draw = func(v, lt, _d):
			if v.layer: return
			v.ground("tiles", 0, NIGHT); var c := Vector2(320, 120); var x := 260.0 if two else 320.0
			if lt < 640:
				var k: float = lt / 640; var r := 120 * (1 - k3(k))
				for i in 4:
					var a: float = lt * (0.02 + k * 0.08) + i * TAU / 4
					for q in range(1, 9): var b := a - q * 0.12; v.px(c.x + cos(b) * r, c.y + sin(b) * r * 0.5, 4, 4, Color(V.Rb[(i * 2 + q) % 6], 1 - q / 9.0))
					v.shard(c.x + cos(a) * r, c.y + sin(a) * r * 0.5, i, 1.4)
				var cast: bool = lt > 380; v.hero(v.me(), x, GY, 1, "charge" if cast else "idle"); if cast: v.sparkles(x, GY - 36, 34)
				if two: v.hero("pigeon", 380, GY, -1)
			else:
				var g := k3((lt - 640) / 120); v.star(c.x, c.y + sin(lt * 0.04) * 4, 1, g * 1.3, false, 0.4 + g * 0.8); v.confetti(lt, int(50 * g)); v.joy(v.me(), x, lt); if two: v.joy("pigeon", 380, lt + 9, -1)
				v.flash(1 - (lt - 640) / 40)},
	{d = 1080, song = "main", cap = ["ATUNCI A APĂRUT DRAGONUL. NU MAI ERA SUPĂRAT DELOC.", "VREȚI SĂ VĂ DUC ACASĂ? URCAȚI PE SPATELE MEU!" if two else "VREI SĂ TE DUC ACASĂ? URCĂ PE SPATELE MEU!"],
		cue = func(lt): at(lt, 300, "stomp"); at(lt, 700, "jump"); at(lt, 900, "flap"); at(lt, 960, "flap"),
		bg = func(lt, _d): return {a = 14, cx = lt * 0.1}, cuts = [[320, 140, V.cut_eye(0, true)], [520, 150, V.cut_hero("p1", "shock", "shock")]],
		draw = func(v, lt, _d):
			if v.layer: return
			v.palm(70, 0); v.palm(570, 1); v.ground("tiles_piramide")
			var x := 300.0; var y := GY - 116
			if lt < 300: var k := k3(lt / 300); x = 760 - k * 460; y = -80 + k * (GY - 36)
			elif lt > 900: var k: float = (lt - 900) / 180; x = 300 - k * 480; y = GY - 116 - k * k * 320
			v.dragon(x, y, -1, 0.14 if lt < 300 or lt > 900 else 0.0, 0.0); _riders(v, x, y, two, lt)
			if lt > 300 and lt < 700: v.hearts(lt, x + 20, y - 4, 2)},
	{d = 1500, song = "main", cap = ["AU ZBURAT PESTE PIRAMIDE, PESTE GRĂDINI CU CIREȘI ȘI PESTE ZIDURI LUNGI DE PIATRĂ.", "DE PE UN MUNTE ÎNZĂPEZIT, TROLUL LE-A FĂCUT CU MÂNA. NU MAI ERA DE PIATRĂ!", "AU TRECUT ȘI PE LÂNGĂ UN TURN ÎNALT DE FIER, CARE STRĂLUCEA ÎN SOARE."],
		cue = func(lt): at(lt % 60, 0, "flap"); at(lt, 700, "yay"),
		bg = func(lt, _d):
			if lt < 320: return {a = 14, b = 8, k = k3((lt - 190) / 60), cx = -lt * 2.4}
			var a: Array = [8, 10] if lt < 500 else ([10, 6] if lt < 960 else [6, 4])
			return {a = a[0], b = a[1], k = k3((lt - 400) / 60) if lt < 500 else (k3((lt - 500) / 60) if lt < 960 else k3((lt - 1000) / 60)), cx = -lt * 2.4}, cuts = [[290, 170, V.cut_duo("happy", "happy", "wind") if two else V.cut_hero("p1", "happy", "wind")], [700, 150, V.cut_eye(1, true)], [1160, 170, V.cut_hero("p1", "calm", "wind", 1)]],
		draw = func(v, lt, _d):
			if v.layer: return
			var cx: float = lt * 2.4 # pământul trece spre dreapta, ei zboară spre stânga
			if lt < 225: for i in 4: v.palm(fposmod(i * 210 + cx, 840) - 100, i % 2)
			elif lt < 430: for i in 5: v.tree(fposmod(i * 160 + cx, 800) - 80)
			if lt >= 1010: v.draw_texture(v.tex.eiffel, Vector2(-220 + (lt - 1010) * 1.5, GY - 288)); for i in 3: v.house(i, fposmod(i * 280 + cx, 840) - 100)
			v.ground("tiles_piramide" if lt < 230 else "tiles" if lt < 430 else ("tiles_zid" if lt < 530 else ("tiles_alpi" if lt < 1010 else "tiles_paris")), -cx)
			if lt >= 530 and lt < 1010: v.troll(-90 + (lt - 530) * 1.55, GY, 1, 11 if int(lt / 16) % 2 else 0); v.snow(lt)
			if lt >= 220 and lt < 530: v.petals(lt)
			var x := 260 + sin(lt * 0.01) * 40; var y := 44 + sin(lt * 0.04) * 12; v.dragon(x, y); _riders(v, x, y, two, 9999)
			for i in 6: v.px(x + 150 + fposmod(lt * 6 + i * 62, 240), y + 24 + i * 13, 18, 2, Color(1, 1, 1, 0.6))},
	{d = 1080, song = "sad", cap = ["CÂND AU AJUNS ACASĂ, SATUL ERA ÎNCĂ GRI ȘI TRIST.", "{P} A URCAT PE DEAL ȘI A PUS STEAUA LA LOCUL EI." if two else "GUGU L-A AȘTEPTAT CU O BAGHETĂ, IAR {P} A PUS STEAUA LA LOCUL EI."],
		cue = func(lt): at(lt, 120, "stomp"); at(lt, 900, "magic"); if not two: at(lt, 300, "coo"),
		bg = func(lt, _d): return {a = "dusk", cx = lt * 0.05, gray = 0.92}, cuts = [[480, 210, V.cut_hero("p1", "det", "det")], [896, 24, V.cut_impact(STAR.x, STAR.y)]],
		draw = func(v, lt, _d):
			if v.layer == 0: v.hill(DUSK); v.ground("tiles", 0, DUSK); v.village(false, 20, DUSK); v.flowers(16, 1.0, 1.0, 3); return
			var k := k3(lt / 120); v.dragon(-160 + k * 130, GY - 116 - (1 - k) * 130, 1, 0.14 if lt < 120 else 0.0)
			var wk := clampf((lt - 340) / 420, 0, 1); var hx := 220 + wk * 236; var hy := _hill(hx); var go := wk > 0 and wk < 1; v.hero(v.me(), hx, hy, 1, "walk" if go else "idle")
			var q := k3((lt - 820) / 80); var a := Vector2(hx + 4, hy - 82); v.star(lerpf(a.x, STAR.x, q), lerpf(a.y, STAR.y, q) - bow(q) * 16, 1 if q > 0 else 0, 0.3 + q * 0.6, false, 0.5 + q * 0.5 if q > 0 else 1.0)
			if two: v.hero("pigeon", hx - 48, _hill(hx - 48), 1, "walk" if go else "idle")
			else:
				var g := clampf((lt - 160) / 140, 0, 1); var gx := 60 + g * 110 + wk * 230; var gy := _hill(gx) - (1 - g) * 90 - bow(g) * 20; v.hero("pigeon", gx, gy, 1, "fly" if g < 1 else ("walk" if go else "idle"), 0, g >= 1); v.thing(0, gx + 26, gy - 21); if lt > 300 and lt < 380: v.hearts(lt, gx, gy - 50, 2)},
	{d = 1080, song = "party", cap = ["O UNDĂ DE CURCUBEU A TRECUT PESTE DEALURI ȘI PESTE CASE...", "...ȘI TOATE CULORILE S-AU ÎNTORS ACASĂ, MAI FRUMOASE CA ORICÂND!"],
		cue = func(lt): at(lt, 60, "super_mitu"); at(lt, 560, "clear"); if lt > 100 and lt < 500: at(lt % 40, 0, "petal"),
		bg = func(lt, _d): return {a = "dusk", b = "day", k = k3(lt / 520), cx = 54 + lt * 0.05, gray = 0.92 if lt < 480 else 0.0, center = STAR, radius = maxf(0, (lt - 60) * 1.8)}, cuts = [[560, 230, V.cut_duo("happy", "happy", "happy")]],
		draw = func(v, lt, _d):
			var r := maxf(0, (lt - 60) * 1.8); var glad: bool = lt > 520
			if v.layer == 0:
				var c := DUSK.lerp(Color.WHITE, k3(lt / 520)); v.hill(c); v.ground("tiles", 0, c); v.village(false, 20, c)
				v.flowers(18, func(i): return 1.25 if Vector2(12 + (i + 0.5) * 616 / 18 - STAR.x, 130).length() < r else 0.6, 0.0, 3); return
			v.star(STAR.x, STAR.y + sin(lt * 0.04) * 4, 1, 1.2)
			if r < 760: for i in 6: if r - i * 8 > 0: v.draw_arc(STAR, r - i * 8, 0, TAU, 90, Color(V.Rb[i], clampf(1.2 - r / 700, 0, 1)), 8)
			v.px(0, 296, 640, 64, Color("170f24"))
			for q in [[v.me(), 404, 0], ["pigeon", 344, 9]]:
				if glad: v.joy(q[0], q[1], lt + q[2])
				else: v.hero(q[0], q[1])
			if glad: v.confetti(lt)},
	{d = 1260, song = "party", cap = ["ÎN SEARA ACEEA, TOT SATUL A FĂCUT O PETRECERE MARE.", "AU VENIT ȘI DRAGONUL, TROLUL, LEUL ȘI SFINXUL. ACUM ERAU TOȚI PRIETENI!"],
		cue = func(lt): at(lt % 170, 80, "boom"); at(lt % 180, 0, "yay"),
		bg = func(lt, _d): return {a = "night", cx = lt * 0.1}, cuts = [[300, 170, V.cut_hero("pigeon", "happy", "happy", 1)], [700, 170, V.cut_hero("p1", "wink", "happy")]],
		draw = func(v, lt, _d):
			if v.layer: return
			v.st.bg_a._fireworks_on(v, v.T); v.star(320, 56, 1, 0.8); v.ground("tiles", 0, NIGHT); v.village(true, 130, NIGHT.lightened(0.3))
			var a := Vector2(-10, 104); for i in 17: var b := Vector2(-10 + (i + 1) * 40, 112 + sin(i * 0.8) * 8); v.draw_line(a, b, Color("2b1d2e"), 2); v.glow(b.x, b.y + 8, 18, Color(V.Rb[i % 6], 0.6)); v.draw_circle(b + Vector2(0, 8), 6, Color("2b1d2e")); v.draw_circle(b + Vector2(0, 8), 5, V.Rb[i % 6]); v.px(b.x - 2, b.y + 5, 2, 2, Color.WHITE); a = b
			v.dragon(-24, GY - 118, 1, 0.0); v.sphinx(178, 1); v.troll(572, GY, -1, 11 if int(lt / 24) % 2 else 0); v.lion(430 + sin(lt * 0.05) * 20, GY + 6, -1, true, V.hop(lt, 0.1, 12)); v.joy(v.me(), 290, lt); v.joy("pigeon", 346, lt + 9, -1); v.confetti(lt, 50)},
	{d = 1080, song = "calm", cap = ["MAI TÂRZIU, {P} ȘI GUGU AU URCAT PE ACOPERIȘ CU O BAGHETĂ CALDĂ.", "STEAUA CURCUBEU STRĂLUCEA DEASUPRA LOR, MAI TARE CA NICIODATĂ."],
		cue = func(lt): at(lt, 500, "coo"),
		bg = func(lt, _d): return {a = "night", cx = 500 + lt * 0.1}, cuts = [[600, 260, V.cut_duo("calm", "calm", "calm")]],
		draw = func(v, lt, _d):
			if v.layer: return
			v.star(500, 84, 1, 1.0, false, 1.2); var q := fposmod(lt, 300); if q < 40: var p := Vector2(80 + q * 9, 20 + q * 3); v.draw_line(p - Vector2(60, 20), p, Color(1, 1, 1, 0.5), 2); v.item(2, 0, p, Color.WHITE, false, 0.6)
			for i in 3: var u := fposmod(lt + i * 50, 150) / 150; v.draw_circle(Vector2(426 + sin((lt + i * 50) * 0.04) * 8, 158 - u * 70), 5 + u * 8, Color(0.77, 0.74, 0.84, 0.7 * (1 - u)))
			v.draw_texture(v.tex.acoperis, Vector2(80, 140)); v.hero(v.me(), 284, 205, 1, "idle", 0, false); v.hero("pigeon", 344, 205, -1, "idle", 0, false); v.thing(0, 314, 180 + int(lt / 60) % 2 * 2); if lt > 400: v.hearts(lt, 314, 140, 2)},
	{d = 1560, song = "calm", cap = ["ȘI DE ATUNCI, CULORILE N-AU MAI LIPSIT NICIODATĂ DIN LUME.", "MULȚUMIM CĂ AȚI JUCAT!" if two else "MULȚUMIM CĂ AI JUCAT!"],
		cue = func(lt): at(lt, 30, "clear"),
		bg = func(lt, _d): return {a = "night", cx = lt * 0.6}, cuts = [[1000, 560, V.cut_end()]],
		draw = func(v, lt, _d):
			if v.layer: return
			v.st.bg_a._fireworks_on(v, v.T); v.ground("tiles", 0, NIGHT); v.flowers(20, 1.1, 0.0, 41); v.Txt.draw(v, "SFÂRȘIT", 320, 50, 7, V.GOLD, 1, Color("35207a"), Color("fff6c0"))
			var x: float = 690 - lt * 1.35; v.hero(v.me(), x, GY, -1, "walk"); v.hero("pigeon", x + 58, GY, -1, "walk"); v.sphinx(x + 170, -1, 2); v.lion(x + 330, GY, -1, true, V.hop(lt, 0.1, 6)); v.troll(x + 490, GY, -1, 0, false, true); v.dragon(x + 610, 120 + sin(lt * 0.04) * 8)},
]

## înălțimea dealului sub x (la fel ca în tools/story_art.gd)
static func _hill(x: float) -> float:
	var u := (x - 500) / 158.0; return GY if absf(u) >= 1 else minf(GY, GY + 10 - 78 * pow(cos(u * PI / 2), 1.25))
## eroii pe spatele dragonului; până la lt 780 sar de pe pământ
static func _riders(v, x: float, y: float, two: bool, lt: float) -> void:
	for i in 2 if two else 1:
		var k := clampf((lt - 680 - i * 20) / 80, 0, 1); var o := Vector2(170.0 - i * 60, GY); var to := Vector2(x + 62 + i * 34, y + 40); var q := o.lerp(to, k) - Vector2(0, bow(k) * 60)
		var kind: String = "pigeon" if i else v.me(); v.hero(kind, q.x, q.y, 1 if k < 1 else -1, "idle" if k in [0.0, 1.0] else ("fly" if i else "jump"), 0, k == 0)

# ------------------------------------------------------------ cărarea dintre lumi
static func path_k(t: float) -> float: return k3((t - 90) / 200)
static func path_bg(st, t: float) -> Dictionary: return {a = st.from, b = st.from + 1, k = path_k(t), cx = minf(t, 330) * 2.6, dy = -16.0}
static func path(v, t: float) -> void:
	if v.layer: return
	var from: int = v.st.from; var k := path_k(t); var walk := minf(t, 330); var cx := walk * 2.6; var y := 280.0; var Th: GDScript = v.st.bg_a.Themes
	var mark := 760 - minf(1, t / 330) * 250 # reperul lumii noi: turnul Eiffel, pagoda și poarta torii sau o girafă
	if from == 3: v.draw_texture(v.tex.eiffel, Vector2(mark - 100, y - 284), Color(1, 1, 1, minf(1, k * 1.5)))
	elif from == 11:
		var c := Color(1, 1, 1, minf(1, k * 1.5)); v.draw_texture_rect_region(v.tex.acacie, Rect2(mark - 30, y - 128, 160, 128), Rect2(0, 0, 160, 128), c); v.draw_texture_rect_region(v.tex.girafa, Rect2(mark - 90, y - 139, 96, 140), Rect2(int(v.T * 2.5) % 4 * 96, 0, 96, 140), c)
	else: v.draw_texture(v.tex.pagoda, Vector2(mark + 20, y - 160), Color(1, 1, 1, minf(1, k * 1.5))); v.draw_texture(v.tex.torii, Vector2(mark - 100, y - 108), Color(1, 1, 1, minf(1, k * 1.5)))
	for w in 2:
		var T: Dictionary = Th.of(from + w); var c := Color(T.tint, 1.0 if w == 0 else k); if c.a <= 0: continue
		v.ground("tiles" + T.tiles, cx, c, y); var o := fposmod(cx, 128.0)
		for r in 2: for i in 25: v.draw_texture_rect_region(v.tex["tiles" + T.tiles], Rect2(v.m.snap(i * 32 - o), y + 32 + r * 32, 32, 32), Rect2((i % 4) * 32, 32, 32, 32), c)
	var P := [Color("8a6440"), Color("c9a06a"), Color("e8c890")]; if from == 7: P = [Color("8a86a8").lerp(P[0], k), Color("c4cce4").lerp(P[1], k), Color("eef4ff").lerp(P[2], k)]
	v.px(0, y + 12, 640, 26, P[1]); v.px(0, y + 12, 640, 3, P[2]); v.px(0, y + 36, 640, 3, P[0])
	for i in 26: v.px(fposmod(i * 53 + 17 - cx, 690) - 24, y + 18 + (i * 5) % 14, 5, 3, Color(P[0], 0.6))
	for i in 14: v.flower(fposmod(i * 71 + 9 - cx * 1.15, 700) - 30, y + 62 + (i * 7) % 14, 1 if from == 7 and i % 2 else i, k if from == 7 else 1.0)
	if from == 7: v.petals(t, int(26 * k))
	var step := t - 330; var bx := 200 + clampf(step, 0, 70) * 1.7; var cast: Array = [v.me(), "pigeon"] if v.st.two else [v.me()]
	for i in cast.size():
		var x := bx - i * 62; var fly: bool = cast[i] == "pigeon" and int((t + 9) / 40) % 3 == 0
		if step > 80 and step < 150:
			v.joy(cast[i], x, step + i * 9, 1, y + 28)
			if fposmod(t, 10) < 5: v.item(2, int(v.T * 12) % 6, Vector2(x + 14, y - 44))
		else: v.hero(cast[i], x, y + 28, 1, ("fly" if fly else "walk") if step < 70 else "idle", 10.0 if fly and step < 70 else 0.0)
	var f := maxf(1 - t / 24, (t - 490) / 30); if f > 0: v.px(0, 0, 640, 360, Color(0.08, 0.05, 0.12, minf(1, f)))
	if t > 20 and fposmod(v.T, 1.0) < 0.65: v.Txt.draw(v, "ATINGE: SĂRI PESTE" if DisplayServer.is_touchscreen_available() else "ENTER: SĂRI PESTE", 630, 344, 1, Color("fff4e0"), 2)
