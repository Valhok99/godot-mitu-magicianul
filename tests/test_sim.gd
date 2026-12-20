extends SceneTree
## Teste pentru reguli, fără fereastră:
##   godot --headless --path godot -s tests/test_sim.gd
const Sim := preload("res://scripts/sim.gd")
var fails := 0
func ok(c: bool, what: String) -> void:
	print(("  ok    " if c else "  GREȘIT ") + what)
	if not c: fails += 1

func _init() -> void:
	seed(7)
	maps(); jump(); charge(); duo(); lives_rules(); dragon_fight()
	for lv in 3: ok(bot(lv), "robotul termină nivelul %d" % (lv + 1))
	print("TOATE TESTELE AU TRECUT" if fails == 0 else "%d teste greșite" % fails)
	quit(fails)

func fresh(lv := 0, two := false, kind := "cat") -> Sim:
	var s := Sim.new(); s.start(two, kind, lv); return s
func run(s: Sim, n: int, c := {}, who := 0) -> void:
	for i in n:
		s.players[who].c.merge({L = false, R = false, RUN = false, JH = false, JP = false, MH = false, MP = false}, true)
		s.players[who].c.merge(c, true)
		if i > 0: s.players[who].c.JP = false; s.players[who].c.MP = false
		s.step()
		if s.players.size() <= who: return

func maps() -> void:
	for l in Sim.Levels.LEVELS:
		var same := true
		for r in l.map: if r.length() != l.map[0].length(): same = false
		ok(same and l.map.size() == 11, "harta %s are rânduri egale" % l.name)
func jump() -> void:
	var s := fresh(); run(s, 20)
	var y: float = s.players[0].y; var top := y
	ok(s.players[0].on_ground, "Mițu stă pe pământ")
	for i in 60:
		s.players[0].c.JP = i == 0; s.players[0].c.JH = true; s.step(); top = minf(top, s.players[0].y)
	# înălțimea din jocul original: suma vitezelor -6.3+0.36k
	var h := 0.0; var v := -6.3 + 0.36
	while v < 0: h -= v; v += 0.36
	ok(absf((y - top) - h) < 0.01, "săritura are înălțimea originală (%.1f)" % h)
	s = fresh(); s.enemies.clear(); run(s, 20); run(s, 60, {R = true}); ok(absf(s.players[0].vx - 1.9) < 0.01, "viteza de mers e 1.9")
	run(s, 40, {R = true, RUN = true}); ok(s.players[0].vx > 3.0, "Shift = fugă")
func charge() -> void:
	var s := fresh(); run(s, 20); run(s, 3, {MP = true, MH = true}); ok(s.bolts.size() == 1, "apăsare scurtă = o stea")
	run(s, 60, {MH = true}); run(s, 2); ok(s.super_t > 0, "ținut apăsat = SUPER MIȚU")
	run(s, 85); ok(s.players[0].laser > 0 and s.petals.size() > 0, "laser și petale după banner")
	s = fresh(1, false, "frog"); run(s, 20); run(s, 5, {MP = true, MH = true}); ok(s.players[0].tongue > 0, "Broscoiul atacă cu limba")
	run(s, 70, {MH = true}); run(s, 3); run(s, 82); var up: float = s.players[0].vy; run(s, 90); ok(up < -5 and s.players[0].quake == 0 and s.players[0].on_ground, "Saltul cutremur urcă și cade")
func duo() -> void:
	var s := fresh(0, true); ok(s.players.size() == 2 and s.players[1].kind == "pigeon", "doi jucători")
	s.enemies.clear(); run(s, 20); run(s, 300, {R = true, RUN = true}); ok(s.players[0].x - s.players[1].x <= Sim.MAXSPAN + 0.1, "nu se pot îndepărta prea tare")
	s = fresh(0, true); run(s, 10); run(s, 16, {JP = true, JH = true}, 1); run(s, 2, {JP = true, JH = true}, 1); ok(s.players[1].flaps == 1, "Gugu bate din aripi în aer")
	run(s, 40, {JH = true}, 1); ok(s.players[1].vy <= 1.11, "Gugu plutește")
	s = fresh(0, true); run(s, 20); s.enemies[0].x = s.players[1].x + 80; run(s, 60, {MH = true}, 1); run(s, 2, {}, 1); run(s, 120, {}, 1); ok(not s.enemies[0].alive, "fulgerul lui Gugu lovește broasca")
	ok(s.lives[0] == 3, "fulgerul nu-l atinge pe Mițu")
func lives_rules() -> void:
	var s := fresh(0, true); run(s, 20); s.lives[1] = 1; s.hurt(s.players[1], 0.0)
	ok(s.players.size() == 1 and s.state == "play", "cine rămâne fără vieți iese, celălalt continuă")
	s.load_level(1); ok(s.players.size() == 2 and s.lives[1] == 1, "revine la nivelul următor cu o viață")
	s = fresh(); run(s, 20); s.lives[0] = 1; s.hurt(s.players[0], 0.0); for i in 115: s.step()
	ok(s.state == "over", "GAME OVER fără vieți")
	s = fresh(); s.coin_count = 29; s.coins = [{x = s.players[0].x, y = s.players[0].y, ph = 0.0}]; run(s, 2); ok(s.lives[0] == 4, "30 de monede = o viață")
func dragon_fight() -> void:
	var s := fresh(3); s.lives[0] = 5
	for i in 60 * 90:
		if s.state != "play": break
		s.lives[0] = 5
		var p = s.players[0]
		p.c.merge({L = false, R = p.x < 120, RUN = false, JH = false, JP = false, MP = i % 20 == 0, MH = false}, true)
		if s.dragon: p.face = 1 if s.dragon.x + 32 > p.x else -1
		s.step()
	ok(s.dragon == null and s.state == "clear", "dragonul poate fi învins"); for i in 210: s.step()
	ok(s.state == "win" and s.winners == ["cat"], "ecranul de victorie după dragon")

## un jucător simplu: merge spre dreapta, sare peste gropi, ziduri, țepi și broaște
func bot(lv: int) -> bool:
	for attempt in 5:
		var s := fresh(lv); seed(attempt + 1)
		var hold := 0
		for i in 60 * 120:
			if s.state != "play": break
			var p = s.players[0]; var T := Sim.T
			var feet := Sim.fl(p.y + p.h + 2); var need := false
			for d in [10, 16]:
				var tx := Sim.fl(p.x + 5 + d)
				if not s.solid(tx, feet) or s.tile_at(tx, feet - 1) == "^" or s.solid(tx, feet - 1): need = true
			for e in s.enemies: if e.alive and e.x > p.x and e.x - p.x < 34 and absf(e.y - p.y) < 24: need = true
			var jp: bool = need and p.on_ground and hold <= 0
			if jp: hold = 22
			hold -= 1
			p.c.merge({L = false, R = true, RUN = lv == 2, JH = hold > 0, JP = jp, MP = i % 24 == 0, MH = false}, true)
			s.step()
		if s.state == "clear": print("    nivelul %d: încercarea %d, %d s, vieți %d" % [lv + 1, attempt + 1, s.frame / 60, s.lives[0]]); return true
		print("    nivelul %d: robotul s-a oprit la x=%d din %d" % [lv + 1, s.players[0].x / 16, s.lw])
	return false
