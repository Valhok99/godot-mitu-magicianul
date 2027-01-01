extends SceneTree
## Joacă prin jocul adevărat cu taste simulate: meniu, garderobă, pauză, toate nivelurile, victorie.
##   godot --path godot -s tests/test_game.gd
var bad := 0
var m
func _init() -> void: run.call_deferred()
func ok(c: bool, n: String) -> void:
	print(("  ok   " if c else "  PICAT ") + n); if not c: bad += 1
func wait(n: int) -> void: for i in n: await physics_frame
func key(k: int, down: bool, loc := KEY_LOCATION_UNSPECIFIED) -> void:
	var e := InputEventKey.new(); e.physical_keycode = k; e.keycode = k; e.pressed = down; e.location = loc; Input.parse_input_event(e)
func tap(k: int) -> void: key(k, true); await wait(3); key(k, false); await wait(3)
func pad(dev: int, b: int) -> void:
	for down in [true, false]: var e := InputEventJoypadButton.new(); e.device = dev; e.button_index = b; e.pressed = down; Input.parse_input_event(e); await wait(3)
## lada cu bomboane cade unde se nimerește; o scoatem din drum
func no_crates() -> void: for r in m.sim.tiles: for x in r.size(): if r[x] == "O": r[x] = "."
func run() -> void:
	root.unfocusable = true
	var save = root.get_node("Save"); save.enabled = false; root.get_node("Audio").muted = true
	save.bank = 0; save.wallet = 0; save.best = 0; save.p1_kind = "cat"; save.opt.merge(save.SET_DEF, true); save.opt.limba = 0; save.story_seen = false
	var ms = root.get_node("Missions"); ms.reset()
	m = load("res://main.tscn").instantiate(); root.add_child(m); m.release_on_blur = false; await wait(30)
	ok(m.screen == "title", "pornește în meniu"); words()
	for i in 4: await tap(KEY_DOWN)
	await tap(KEY_ENTER); ok(m.screen == "wardrobe", "meniul deschide garderoba")
	await tap(KEY_D); ok(m.acc_view.cat == 1 and save.acc.cat == 0, "accesoriul blocat se vede, dar nu se poartă")
	await tap(KEY_W); ok(m.p1_view == "frog" and save.p1_kind == "cat", "Broscoiul rămâne blocat")
	await tap(KEY_ENTER); ok(m.screen == "title", "înapoi în meniu")
	await tap(KEY_5); ok(m.screen == "missions", "5 deschide misiunile"); ms.add("monede", 50); ok(ms.waiting() == 1, "50 de monede îndeplinesc o misiune")
	await tap(KEY_ENTER); ok(save.bank == 300 and ms.waiting() == 0, "Enter ridică premiul (300 de puncte)"); await tap(KEY_ENTER); ok(save.bank == 300, "premiul se ridică o singură dată"); await tap(KEY_ESCAPE); ok(m.screen == "title", "Esc închide misiunile"); ms.reset(); ms.toasts.clear(); save.bank = 0; save.wallet = 0
	await tap(KEY_4); ok(m.screen == "settings", "4 deschide setările"); await tap(KEY_RIGHT); ok(save.opt.limba == 1 and load("res://scripts/lang.gd").t("SETĂRI") == "SETTINGS", "limba se schimbă pe loc"); await tap(KEY_LEFT); ok(save.opt.limba == 0, "și înapoi în română")
	await tap(KEY_ESCAPE); ok(m.screen == "title", "Esc închide setările")
	await tap(KEY_2); ok(m.screen == "story", "prima dată începe povestea"); var st = m.get_node("Story"); await wait(25); await tap(KEY_SPACE); ok(st.at(st.t).lt >= st.scenes[0].d - 24 or st.at(st.t).i == 1, "Spațiu trece la scena următoare")
	for i in st.scenes.size(): st.t = st.begin_of(i) + 200; await wait(4)
	st.t = st.total() - 5; await wait(12); ok(m.screen == "play" and m.sim.two and save.story_seen, "după poveste începe jocul în doi"); m.screen = "title"; await wait(3)
	await tap(KEY_2); ok(m.screen == "play" and m.sim.two, "a doua oară jocul pornește direct")
	var a = m.sim.players[0]; var b = m.sim.players[1]; no_crates(); m.sim.enemies.clear(); var ax: float = a.x; var bx: float = b.x
	key(KEY_D, true); await wait(30); key(KEY_D, false); ok(a.x > ax + 20 and absf(b.x - bx) < 2, "D mișcă doar jucătorul 1"); await wait(20)
	ax = a.x; key(KEY_LEFT, true); await wait(8); key(KEY_LEFT, false); ok(b.x < bx and absf(a.x - ax) < 2, "săgeata mișcă doar jucătorul 2")
	key(KEY_SHIFT, true, KEY_LOCATION_RIGHT); key(KEY_RIGHT, true); await wait(12); ok(b.running and not a.running, "Shift dreapta: fuge doar jucătorul 2"); key(KEY_RIGHT, false); key(KEY_SHIFT, false, KEY_LOCATION_RIGHT); await wait(20)
	key(KEY_W, true); await wait(5); ok(a.vy < 0 and b.on_ground, "W sare"); key(KEY_W, false); await wait(60)
	await tap(KEY_X); ok(m.sim.bolts.size() > 0, "X trage vraja")
	key(KEY_X, true); await wait(100); key(KEY_X, false); await wait(5); ok(m.sim.super_t > 0, "X ținut apasă pornește SUPER MIȚU"); await wait(90); ok(a.laser > 0, "laserul pornește după banner"); await wait(90)
	await tap(KEY_P); var f: int = m.sim.frame; await wait(20); ok(m.screen == "pause" and m.sim.frame == f, "P pune pauză"); await tap(KEY_P); ok(m.screen == "play", "P continuă")
	await tap(KEY_P); await tap(KEY_4); ok(m.screen == "settings", "4 deschide setările din pauză"); await tap(KEY_ESCAPE); ok(m.screen == "pause", "și înapoi în pauză")
	await tap(KEY_5); ok(m.screen == "map" and m.screens.two, "5 duce din pauză la harta lumii"); await tap(KEY_RIGHT); ok(m.screens.sel == 0, "nivelul încă închis nu se alege"); await tap(KEY_ENTER); ok(m.screen == "play" and m.sim.level_idx == 0, "de pe hartă pornește nivelul ales")
	# cât de lin e: poziția desenată trebuie să înainteze în fiecare cadru
	m.sim.load_level(0); await wait(5); no_crates(); m.sim.enemies.clear(); m.sim.coins.clear(); a = m.sim.players[0]; key(KEY_D, true); await wait(40)
	var av = m.get_node("World/Actors"); var steps := []; await RenderingServer.frame_post_draw; var last: float = av.pos(a).x; var t0 := Time.get_ticks_usec()
	for i in 90:
		await RenderingServer.frame_post_draw   # după ce s-a desenat cadrul
		var x: float = av.pos(a).x; steps.append(x - last); last = x
		if a.x > 230: break
	var dt := (Time.get_ticks_usec() - t0) / 1e6 / steps.size(); key(KEY_D, false)
	print("  cadre/s: %.0f, pas pe cadru: min %.2f max %.2f px" % [1.0 / dt, steps.min(), steps.max()])
	ok(steps.min() >= 0.0 and steps.max() < 8.0 and steps.max() > 1.0, "mișcarea desenată nu dă înapoi și nu sare")
	var was: int = save.bank; var Lv = load("res://scripts/levels.gd").LEVELS; var saw := {}
	for lv in Lv.size():
		if lv in [4, 8, 12]: ok(m.screen == "path", "cărarea dintre lumi înainte de nivelul %d" % (lv + 1)); await wait(30); await tap(KEY_ENTER); ok(m.screen == "play", "Enter sare peste cărare")
		ok(m.sim.level_idx == lv and m.shown_level == lv, "nivelul %d e încărcat: %s" % [lv + 1, Lv[lv].name])
		for p in m.sim.players: p.inv = 99999
		await wait(20)
		if m.sim.dragon == null:
			for z in [m.sim.ride, m.sim.aval]: if z: z.mode = "done" # călătoriile și avalanșa au testele lor
			m.sim.enemies.clear(); for p in m.sim.players: p.x = m.sim.flag.x - 30; p.y = m.sim.flag.y - 20
			key(KEY_D, true); key(KEY_RIGHT, true); await wait(70); key(KEY_D, false); key(KEY_RIGHT, false); ok(m.sim.state == "clear", "steagul termină nivelul"); await wait(200)
		else:
			# lasă bossul să atace, ca să fie desenate toate mișcările lui, apoi îl învinge
			var d = m.sim.dragon; d.active = true; if d.kind == "lion": d.hp = d.max_hp / 2
			for i in {"dragon": 60, "sphinx": 1100}.get(d.kind, 700):
				await physics_frame; saw[d.kind + " " + d.mode] = true
				for fb in m.sim.fireballs: saw[fb.k] = true
				if d.kind == "sphinx" and i == 800: m.sim.start_riddle(d)
			ok(m.sim.state == "play", "lupta cu bossul (%s) merge" % d.kind)
			if d.shield > 0: m.sim.hit_dragon(99); ok(d.shield == 0 and d.hp == d.max_hp, "scutul trolului se sparge primul")
			if d.kind == "sphinx":
				for k in 3:
					d.riddle = {}; d.ask = {}; d.wrong = []; m.sim.start_riddle(d); m.sim.hit_dragon(5); ok(not d.dead and not d.riddle.is_empty(), "scutul Sfinxului ține cât întreabă"); await wait(3); m.sim.end_riddle(d, d.riddle.tabs.filter(func(t): return t.a == 1)[0])
				ok(d.asks == 3 and d.mode == "dizzy", "trei răspunsuri bune îl amețesc pe Sfinx")
			m.sim.hit_dragon(999); m.sim.hit_dragon(999); await wait(125); ok(m.sim.beaten == d.kind, "bossul e învins: %s" % d.kind); await wait(260)
	for k in ["troll throw", "troll jump", "rock", "wave", "lion crouch", "lion charge", "lion dizzy", "lion pounce", "lion throw", "lion roar", "cracker", "spark", "sphinx cast", "sphinx riddle"]: ok(saw.has(k), "s-a văzut: " + k)
	ok(m.screen == "story" and m.get_node("Story").kind == "outro", "după Sfinx vine povestea de final"); await wait(30); await tap(KEY_ESCAPE); ok(m.screen == "play", "Esc sare peste poveste")
	for k in ["dragon", "trol", "leu", "lume", "lume2", "doi"]: ok(ms.done.has(k), "misiune îndeplinită: " + k)
	ok(m.sim.state == "win", "Sfinxul împăcat aduce victoria"); ok(save.bank == was + m.sim.score and save.best == m.sim.score, "punctele se adună o singură dată (%d)" % save.bank)
	await tap(KEY_ENTER); ok(m.screen == "title", "Enter duce la meniu")
	# harta cu toate nivelurile, albumul, cursa, duelul, controllerele
	await tap(KEY_1); ok(m.screen == "map" and m.screens.total_stars() >= 16, "harta arată stelele (%d)" % m.screens.total_stars())
	save.cards.append(3); await tap(KEY_C); ok(m.screen == "album", "C deschide albumul"); m.screens.pick = 3; await tap(KEY_ENTER); ok(m.screen == "card", "cartea poștală se vede mare"); await wait(30); await tap(KEY_ESCAPE); ok(m.screen == "album", "și înapoi în album"); await tap(KEY_ESCAPE); ok(m.screen == "map", "Esc duce la hartă"); await tap(KEY_ESCAPE); ok(m.screen == "title", "apoi la meniu")
	await tap(KEY_6); ok(m.screen == "raceMenu", "6 deschide cursa"); await tap(KEY_RIGHT); ok(m.modes.daily, "cursa zilei se alege cu săgeata"); await tap(KEY_1); ok(m.screen == "play" and m.sim.race and m.sim.race.day != "", "cursa zilei pornește")
	m.sim.players[0].inv = 9999; await wait(120); ok(m.sim.race.m > 5, "aleargă singur (%d m)" % m.sim.race.m); m.sim.lives[0] = 1; m.sim.knock_out(m.sim.players[0]); await wait(160); ok(m.sim.state == "over", "cursa se termină"); await tap(KEY_ENTER); ok(m.screen == "play" and m.sim.state == "play" and m.sim.race, "Enter: din nou"); ok(save.day_best.size() > 0, "recordul zilei se ține minte")
	await tap(KEY_P); await tap(KEY_5); ok(m.screen == "raceMenu", "din pauză se iese la meniul cursei"); await tap(KEY_ESCAPE)
	await tap(KEY_7); ok(m.screen == "duelMenu", "7 deschide duelul"); await tap(KEY_ENTER); ok(m.screen == "play" and m.sim.duel and m.sim.duel.list.size() == 3, "trei runde")
	await tap(KEY_W); await tap(KEY_UP); ok(m.sim.duel.ready == [true, true], "amândoi sar ca să înceapă"); await wait(150)
	for k in 3: m.sim.duel_end(0); await wait(80); ok(m.sim.state == "duelEnd", "runda %d se termină" % (k + 1)); await tap(KEY_ENTER)
	ok(m.sim.state == "duelWin", "după trei runde vine podiumul"); await wait(80); await tap(KEY_ESCAPE); ok(m.screen == "duelMenu" and save.duel_wins[0] == 3, "rundele câștigate se țin minte"); await tap(KEY_ESCAPE); ok(m.screen == "title", "înapoi la meniu")
	await pad(3, JOY_BUTTON_A); ok(m.seats == [3, -1] and m.screen == "title", "prima apăsare doar conectează controllerul"); m.menu = 1; await pad(3, JOY_BUTTON_A); ok(m.screen == "map", "apoi alege din meniu"); await pad(5, JOY_BUTTON_X); ok(m.seats == [3, 5], "al doilea controller e al lui Gugu")
	await pad(3, JOY_BUTTON_A); m.screen = "play"; await wait(40); await pad(5, JOY_BUTTON_A); ok(not m.sim.players[1].on_ground and m.sim.players[0].on_ground, "controllerul 2 mișcă doar pe Gugu"); await pad(3, JOY_BUTTON_BACK); ok(m.seats == [5, 3], "Select schimbă controllerele între ei")
	m._joy_changed(5, false); await wait(3); ok(m.screen == "pause" and m.seats == [-1, 3], "un controller deconectat pune pauză")
	print("JOCUL MERGE CAP-COADĂ" if bad == 0 else "PICATE: %d" % bad); quit(bad)
func words() -> void:
	var ids := {}; var miss := []; var all := []
	for f in ["en", "it"]: all.append(JSON.parse_string(FileAccess.get_file_as_string("res://assets/lang/%s.json" % f)))
	for mi in root.get_node("Missions").LIST: ids[mi.id] = true; for d in all: if not d.has(mi.n): miss.append(mi.n)
	for two in [false, true]: for k in ["intro", "outro"]: for sc in load("res://scripts/story_scenes.gd").call(k, two): for c in sc.cap: for d in all: if not d.has(c): miss.append(c)
	ok(ids.size() == 20, "sunt 20 misiuni"); ok(miss.is_empty(), "misiunile și poveștile sunt traduse în engleză și italiană %s" % [miss])
