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
func run() -> void:
	root.unfocusable = true
	var save = root.get_node("Save"); save.enabled = false; root.get_node("Audio").muted = true
	save.bank = 0; save.wallet = 0; save.best = 0; save.p1_kind = "cat"
	m = load("res://main.tscn").instantiate(); root.add_child(m); m.release_on_blur = false; await wait(30)
	ok(m.screen == "title", "pornește în meniu")
	await tap(KEY_DOWN); await tap(KEY_DOWN); await tap(KEY_ENTER); ok(m.screen == "wardrobe", "meniul deschide garderoba")
	await tap(KEY_D); ok(m.acc_view.cat == 1 and save.acc.cat == 0, "accesoriul blocat se vede, dar nu se poartă")
	await tap(KEY_W); ok(m.p1_view == "frog" and save.p1_kind == "cat", "Broscoiul rămâne blocat")
	await tap(KEY_ENTER); ok(m.screen == "title", "înapoi în meniu")
	await tap(KEY_2); ok(m.screen == "play" and m.sim.two, "2 pornește jocul în doi")
	var a = m.sim.players[0]; var b = m.sim.players[1]; m.sim.enemies.clear(); var ax: float = a.x; var bx: float = b.x
	key(KEY_D, true); await wait(30); key(KEY_D, false); ok(a.x > ax + 20 and absf(b.x - bx) < 2, "D mișcă doar jucătorul 1"); await wait(20)
	ax = a.x; key(KEY_LEFT, true); await wait(8); key(KEY_LEFT, false); ok(b.x < bx and absf(a.x - ax) < 2, "săgeata mișcă doar jucătorul 2")
	key(KEY_SHIFT, true, KEY_LOCATION_RIGHT); key(KEY_RIGHT, true); await wait(12); ok(b.running and not a.running, "Shift dreapta: fuge doar jucătorul 2"); key(KEY_RIGHT, false); key(KEY_SHIFT, false, KEY_LOCATION_RIGHT); await wait(20)
	key(KEY_W, true); await wait(5); ok(a.vy < 0 and b.on_ground, "W sare"); key(KEY_W, false); await wait(60)
	await tap(KEY_X); ok(m.sim.bolts.size() > 0, "X trage vraja")
	key(KEY_X, true); await wait(100); key(KEY_X, false); await wait(5); ok(m.sim.super_t > 0, "X ținut apasă pornește SUPER MIȚU"); await wait(90); ok(a.laser > 0, "laserul pornește după banner"); await wait(90)
	await tap(KEY_P); var f: int = m.sim.frame; await wait(20); ok(m.screen == "pause" and m.sim.frame == f, "P pune pauză"); await tap(KEY_P); ok(m.screen == "play", "P continuă")
	# cât de lin e: poziția desenată trebuie să înainteze în fiecare cadru
	m.sim.load_level(0); await wait(5); m.sim.enemies.clear(); m.sim.coins.clear(); a = m.sim.players[0]; key(KEY_D, true); await wait(40)
	var av = m.get_node("World/Actors"); var steps := []; await RenderingServer.frame_post_draw; var last: float = av.pos(a).x; var t0 := Time.get_ticks_usec()
	for i in 90:
		await RenderingServer.frame_post_draw   # după ce s-a desenat cadrul
		var x: float = av.pos(a).x; steps.append(x - last); last = x
		if a.x > 230: break
	var dt := (Time.get_ticks_usec() - t0) / 1e6 / steps.size(); key(KEY_D, false)
	print("  cadre/s: %.0f, pas pe cadru: min %.2f max %.2f px" % [1.0 / dt, steps.min(), steps.max()])
	ok(steps.min() >= 0.0 and steps.max() < 8.0, "mișcarea desenată nu dă înapoi și nu sare")
	for lv in 4:
		ok(m.sim.level_idx == lv and m.shown_level == lv, "nivelul %d e încărcat" % (lv + 1))
		for p in m.sim.players: p.inv = 9999
		if lv < 3:
			m.sim.enemies.clear(); for p in m.sim.players: p.x = m.sim.flag.x - 30; p.y = m.sim.flag.y - 20
			key(KEY_D, true); key(KEY_RIGHT, true); await wait(70); key(KEY_D, false); key(KEY_RIGHT, false); ok(m.sim.state == "clear", "steagul termină nivelul"); await wait(200)
		else:
			m.sim.dragon.active = true; m.sim.hit_dragon(99); await wait(400)
	ok(m.sim.state == "win", "dragonul învins aduce victoria"); ok(save.bank == m.sim.score and save.best == m.sim.score, "punctele se adună o singură dată (%d)" % save.bank)
	await tap(KEY_ENTER); ok(m.screen == "title", "Enter duce la meniu")
	print("JOCUL MERGE CAP-COADĂ" if bad == 0 else "PICATE: %d" % bad); quit(bad)
