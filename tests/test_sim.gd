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
	maps(); jump(); charge(); duo(); lives_rules(); dragon_fight(); troll(); lion(); difficulty(); crates(); candy(); missions()
	for lv in [0, 1, 2, 4, 5, 6, 8, 9, 10]: ok(bot(lv), "robotul termină nivelul %d" % (lv + 1))
	print("TOATE TESTELE AU TRECUT" if fails == 0 else "%d teste greșite" % fails)
	quit(fails)

func fresh(lv := 0, two := false, kind := "cat", crate := false) -> Sim: # fără ladă, dacă testul nu e despre ea
	var s := Sim.new(); s.start(two, kind, lv)
	if not crate: no_crate(s)
	return s
func no_crate(s: Sim) -> void:
	for y in s.tiles.size(): for x in s.lw: if s.tiles[y][x] == "O": s.tiles[y][x] = "."
func run(s: Sim, n: int, c := {}, who := 0) -> void:
	for i in n:
		s.players[who].c.merge({L = false, R = false, RUN = false, JH = false, JP = false, MH = false, MP = false}, true)
		s.players[who].c.merge(c, true)
		if i > 0: s.players[who].c.JP = false; s.players[who].c.MP = false
		s.step()
		if s.players.size() <= who: return

func maps() -> void:
	ok(Sim.Levels.LEVELS.size() == 12, "sunt 12 niveluri")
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
	ok(s.state == "play" and s.level_idx == 4, "după dragon urmează Parisul")

## se apropie până se trezește bossul, apoi sare și trage spre el
func fight(lv: int, seconds: int) -> Sim:
	var s := fresh(lv)
	for i in 60 * seconds:
		if s.state != "play": break
		s.lives[0] = 5
		var p = s.players[0]
		if s.dragon: p.face = 1 if s.dragon.x + 32 > p.x else -1
		p.c.merge({L = false, R = s.dragon != null and not s.dragon.active, RUN = false, JH = i % 50 < 20, JP = i % 50 == 0, MP = i % 20 == 0, MH = false}, true)
		s.step()
	if s.dragon: print("    boss: viață %d, scut %d, mod %s, x=%d, jucător x=%d y=%d, stare %s, după %d s" % [s.dragon.hp, s.dragon.shield, s.dragon.mode, s.dragon.x, s.players[0].x if s.players.size() else -1.0, s.players[0].y, s.state, s.frame / 60])
	return s
func troll() -> void:
	var s := fresh(7); s.enemies.clear(); s.hit_dragon(5)
	ok(s.dragon.shield == 9 and s.dragon.hp == 32, "scutul trolului oprește loviturile")
	s.hit_dragon(20); ok(s.dragon.shield == 0 and s.dragon.hp == 32, "scutul se sparge"); s.hit_dragon(1); ok(s.dragon.hp == 31, "fără scut, trolul pierde viață")
	var d: Sim.Dragon = s.dragon; d.active = true; var seen := {}
	for i in 900:
		s.lives[0] = 5; s.players[0].inv = 90; s.step(); seen[d.mode] = true
		for f in s.fireballs: seen[f.k] = true
	ok(seen.has("throw") and seen.has("jump") and seen.has("rock") and seen.has("wave"), "trolul aruncă bolovani și sare")
	s = fight(7, 120); ok(s.state == "clear" and s.beaten == "troll" and s.statue.kind == "troll", "trolul poate fi învins și rămâne statuie")
	for i in 225: s.step()
	ok(s.level_idx == 8 and s.statue.is_empty(), "după trol urmează Grădina Cireșilor")
func lion() -> void:
	var s := fresh(11); var d: Sim.Dragon = s.dragon; d.active = true; d.hp = 20; var seen := {}
	for i in 1500:
		s.lives[0] = 5; s.players[0].inv = 90; s.step(); seen[d.mode] = true
		for f in s.fireballs: seen[f.k] = true
	ok(["crouch", "charge", "dizzy", "pounce", "throw", "roar", "cracker", "spark", "fire", "wave"].all(func(k): return seen.has(k)), "leul are toate atacurile")
	d.mode = "charge"; d.hp = 20; s.hit_dragon(4); ok(d.hp == 18, "în fugă, leul e lovit pe jumătate")
	s = fight(11, 180); ok(s.state == "clear" and s.beaten == "lion", "leul poate fi îmblânzit")
	for i in 225: s.step()
	ok(s.state == "win" and s.winners == ["cat"], "ecranul de victorie după leu")

## un jucător simplu: merge spre dreapta, sare peste gropi, ziduri, țepi și broaște
func bot(lv: int) -> bool:
	for attempt in 5:
		seed(attempt + 1); var s := fresh(lv, false, "cat", true)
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
			p.c.merge({L = false, R = true, RUN = (lv == 2) != (attempt % 2 == 1), JH = hold > 0, JP = jp, MP = i % 24 == 0, MH = false}, true)
			s.step()
		if s.state == "clear": print("    nivelul %d: încercarea %d, %d s, vieți %d" % [lv + 1, attempt + 1, s.frame / 60, s.lives[0]]); return true
		print("    nivelul %d: robotul s-a oprit la x=%d din %d" % [lv + 1, s.players[0].x / 16, s.lw])
	return false

func difficulty() -> void:
	var lives := []; var fire := []
	for d in 3:
		var s := Sim.new(); s.difficulty = d; s.start(false, "cat", 0); lives.append(s.lives[0]); fire.append(s.rest(100)); s.hurt(s.players[0], 1); lives.append(s.players[0].inv)
	ok(lives == [5, 130, 3, 90, 2, 70], "viețile și invincibilitatea pe UȘOR, NORMAL, GREU"); ok(fire == [140, 100, 75], "boșii atacă mai rar pe ușor și mai des pe greu")
func crates() -> void:
	var good := true; var places := {}
	for lv in 12: for k in 12:
		seed(k); var s := fresh(lv, false, "cat", true); var n := 0
		for y in s.tiles.size(): for x in s.lw: if s.tiles[y][x] == "O":
			n += 1; places[Vector3i(lv, x, y)] = true
			if s.tiles[y + 1][x] not in ["#", "C"] or (not s.flag.is_empty() and x * 16 > s.flag.x): good = false
		if n != 1: good = false
	ok(good, "fiecare nivel are exact o ladă, pe pământ, înaintea steagului"); ok(places.size() > 40, "lada apare mereu în alt loc (%d locuri)" % places.size())
	for how in ["alergare", "vrajă", "săritură de jos"]:
		var s := fresh(); s.enemies.clear(); s.coins.clear(); run(s, 20); var p = s.players[0]; var x := Sim.fl(p.x) + 4; var y := Sim.fl(p.y + p.h - 2)
		if how == "săritură de jos": x = Sim.fl(p.x + 5); y -= 3
		s.tiles[y][x] = "O"; run(s, 90, {"alergare": {R = true, RUN = true}, "vrajă": {MP = true}, "săritură de jos": {JP = true, JH = true}}[how])
		ok(s.tiles[y][x] == "." and (s.lollies.size() == 1 or p.candy), "lada se sparge prin " + how)
	var w := fresh(); w.enemies.clear(); run(w, 20); var q = w.players[0]; var tx := Sim.fl(q.x) + 3; w.tiles[Sim.fl(q.y + q.h - 2)][tx] = "O"; run(w, 60, {R = true})
	ok(w.lollies.is_empty() and q.x < tx * 16, "mersul la pas nu sparge lada")
func candy() -> void:
	var tops := []
	for has in [false, true]:
		var s := fresh(); s.enemies.clear(); run(s, 20); var p = s.players[0]; p.candy = has; var y0: float = p.y; var top: float = y0; run(s, 1, {JP = true, JH = true}); run(s, 14, {JH = true}); run(s, 4)
		run(s, 1, {JP = true, JH = true}); for i in 40: run(s, 1, {JH = true}); top = minf(top, p.y)
		tops.append(y0 - top)
	ok(tops[1] > tops[0] + 20, "bomboana dă dublă săritură (%d față de %d)" % [tops[1], tops[0]])
	for lv in [0, 11]:
		var s := fresh(lv); run(s, 10); var p = s.players[0]; s.lollies.append({x = p.x, y = p.y, ox = p.x, oy = p.y, vy = 0.0, t = 0, rest = true, gold = lv == 11}); run(s, 2)
		var l: int = s.lives[0]; s.hurt(p, 1); ok(p.candy and s.events.has("bomboane") and (s.lives[0] == l) == (lv == 11), "bomboana de aur te face invincibil" if lv == 11 else "bomboana verde nu te apără de lovituri")
		if lv == 11: p.inv = 9999; run(s, 305); p.inv = 0; s.hurt(p, 1); ok(s.lives[0] == l - 1, "după 5 secunde nu mai ești invincibil")
func missions() -> void:
	var s := fresh(); run(s, 10); var p = s.players[0]; s.coins.clear(); s.coins.append({x = p.x, y = p.y}); run(s, 2); ok(s.events.has("monede"), "monedele se numără pentru misiuni")
	s.enemies[0].x = p.x; s.enemies[0].y = p.y; s.bolts.clear(); s.start_super(p); ok(s.events.has("super"), "atacul SUPER se numără pentru misiuni"); s.hurt(p, 1); ok(s.was_hit, "jocul ține minte dacă ai fost lovit")
