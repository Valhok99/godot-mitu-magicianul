extends SceneTree
## Deschide jocul, îl conduce automat și salvează capturi de ecran:
##   godot --path godot -s tests/shots.gd -- <folder> [nume...]
var out := ""; var only := []
func _init() -> void:
	var a := OS.get_cmdline_user_args(); out = a[0]; only = a.slice(1)
	run.call_deferred()
## desenul stă oprit cât așteptăm (are nevoie de --fixed-fps 60; de scos dacă jocul capătă particule GPU)
func wait(n: int) -> void: RenderingServer.render_loop_enabled = false; for i in n: await physics_frame
func shot(n: String) -> void:
	RenderingServer.render_loop_enabled = true; for i in 3: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s.png" % [out, n])
func want(n: String) -> bool: return only.is_empty() or n in only
func run() -> void:
	root.unfocusable = true   # nu fura tastele utilizatorului
	var save = root.get_node("Save"); save.enabled = false; root.get_node("Audio").muted = true
	var m = load("res://main.tscn").instantiate(); root.add_child(m); m.set_process_input(false); m.get_node("HUD/View").set_process_input(false); await wait(60)
	var S = m.sim.get_script()
	if want("title"): await shot("title")
	for l in 3:
		if not want("meniu%d" % l): continue
		save.opt.limba = l; m.apply_settings(); await wait(3); await shot("l%d_title" % l); m._open_wardrobe(); await wait(40); await shot("l%d_ward" % l)
		m.menus.open_settings("title"); await wait(40); await shot("l%d_set" % l); m.menus.sel = 11; m.menus.asking = true; await wait(3); await shot("l%d_sigur" % l); m.menus.asking = false
		var ms = root.get_node("Missions"); ms.count = {"monede": 62, "dusmani": 12, "bomboane": 2, "super": 5, "niveluri": 1, "scor": 3120}; ms.done = {"monede50": 1, "super5": 1, "nivel1": 1}; ms.got = {"nivel1": 1}
		m.menus.open_missions(); await wait(40); await shot("l%d_mis" % l); m.menus.pick = 17; m.menus.top = 11; m.menus.msg = {s = "ACCESORIU NOU: X", t = 99}; await wait(3); await shot("l%d_mis2" % l)
		m.start_game(l == 1, 0); m.sim.banner = 0; for p in m.sim.players: p.candy = true
		m.sim.players[0].gold = 250; m.sim.players[0].candy_gold = true; ms.toasts.append("TERMINĂ 5 NIVELURI FĂRĂ SĂ FII LOVIT")
		for y in m.sim.tiles.size(): for x in m.sim.lw: if m.sim.tiles[y][x] == "O": m.sim.tiles[y][x] = "."
		m.sim.tiles[8][8] = "O"; m.sim.lollies = [{x = 180.0, y = 134.0, ox = 180.0, oy = 134.0, vy = 0.0, t = 0, rest = true, gold = false}, {x = 220.0, y = 134.0, ox = 220.0, oy = 134.0, vy = 0.0, t = 0, rest = true, gold = true}]
		await wait(50); await shot("l%d_joc" % l); m.screen = "pause"; await wait(4); await shot("l%d_pauza" % l); m.menus.open_settings("pause"); m.menus.sel = 4; save.opt.lumina = 60; m.apply_settings(); await wait(4); await shot("l%d_set2" % l)
	# poveștile: godot ... -- <folder> intro3 (scena 3, câteva momente), outro5, carare3, carare7; după nume se poate pune limba: intro3_1
	for w in only:
		var q: PackedStringArray = (w as String).split("_"); save.opt.limba = int(q[1]) if q.size() > 1 else 0; m.apply_settings(); var solo: bool = q.size() > 2
		if w.begins_with("carare"):
			m.p1_view = "cat"; m.screen = "path"; m.fade = 0; m.get_node("Story").start_path(int(q[0].substr(6)), not solo, func(): pass)
			for k in 8: m.get_node("Story").t = [20, 130, 190, 250, 320, 380, 440, 505][k]; await wait(3); await shot("%s_%d" % [w, k])
		elif w.begins_with("intro") or w.begins_with("outro"):
			m.screen = "story"; m.fade = 0; var st = m.get_node("Story"); st.start(q[0].left(5), not solo, func(): pass); var i := int(q[0].substr(5)); var c = st.scenes[i]
			var ts := [0.03, 0.16, 0.34, 0.5, 0.68, 0.8, 0.97].map(func(f): return int(f * c.d)); for cut in c.get("cuts", []): ts.append(cut[0] + cut[1] / 2)
			ts.sort(); for k in ts.size(): st.t = st.begin_of(i) + ts[k]; await wait(3); await shot("%s-%d" % [w, k])
	if want("ward"):
		save.bank = 9999; m._open_wardrobe(); m.acc_view = {"cat": 4, "pigeon": 3, "frog": 1}; await wait(40); await shot("ward1"); m.p1_view = "frog"; m.acc_view.pigeon = 2; await wait(3); await shot("ward2")
	for lv in 16:
		if not want("n%d" % (lv + 1)): continue
		m.start_game(lv != 2, lv); save.acc = {"cat": 0, "pigeon": 0, "frog": 0}
		await wait(45); await shot("n%d_start" % (lv + 1))
		m.sim.banner = 0
		for p in m.sim.players: p.x += [150, 200, 130, 60][lv % 4]
		m.keys[KEY_D] = true; m.keys["shift_l"] = true; await wait(16); m.keys[KEY_W] = true; m.pressed[KEY_W] = true; m.pressed[KEY_X] = true; m.pressed[KEY_UP] = true; await wait(14); await shot("n%d_fuga" % (lv + 1)); m.keys.clear()
		await wait(60); await shot("n%d_stat" % (lv + 1))
	if want("super"):
		m.start_game(true, 0); m.sim.banner = 0; await wait(20)
		m.sim.start_super(m.sim.players[0]); await wait(32); await shot("super_mitu"); await wait(70); await shot("laser")
		await wait(60); m.sim.start_super(m.sim.players[1]); await wait(32); await shot("super_gugu"); await wait(72); await shot("fulgere")
		m.sim.players[0].kind = "frog"; m.sim.start_super(m.sim.players[0]); await wait(32); await shot("super_broscoi")
	if want("dragon"):
		m.start_game(false, 3); m.sim.banner = 0; m.sim.players[0].x = 150; await wait(140); await shot("dragon1"); m.sim.dragon.hp = 10; await wait(95); await shot("dragon2"); m.sim.hit_dragon(20); await wait(40); await shot("dragon3")
	# plimbare prin tot nivelul: godot ... -- <folder> tur5
	for lv in 16:
		if not "tur%d" % (lv + 1) in only: continue
		m.start_game(false, lv); m.sim.banner = 0; var p = m.sim.players[0]; var k := 0; var x := 0.0
		if "gol" in only: m.sim.enemies.clear()
		while x < m.sim.lw * 16 - 200:
			p.x = x + 150; p.y = 60; p.inv = 999; p.vy = 0; m.sim.cam = x; m.sim.ocam = x; await wait(3); await shot("tur%d_%d" % [lv + 1, k]); x += 300; k += 1
	if want("trol"):
		m.start_game(false, 7); m.sim.banner = 0; var p = m.sim.players[0]; var d = m.sim.dragon; await wait(10); await shot("trol0"); d.active = true; p.x = d.x - 90; p.inv = 9999; d.face = -1
		await wait(50); await shot("trol1"); d.cd = 1; d.act = 0; d.mode = "walk"; await wait(12); await shot("trol2"); await wait(40); await shot("trol3"); m.sim.hit_dragon(5); d.cd = 1; d.act = 1; d.mode = "walk"; await wait(20); await shot("trol4"); await wait(35); await shot("trol5")
		m.sim.hit_dragon(99); d.hp = 9; await wait(20); await shot("trol6"); m.sim.hit_dragon(99); await wait(35); await shot("trol7"); await wait(110); await shot("trol8")
	if want("leu"):
		m.start_game(true, 11); m.sim.banner = 0; var d = m.sim.dragon; await wait(10); await shot("leu0"); d.active = true
		for p in m.sim.players: p.inv = 9999; p.x = d.x - 110
		for st in [["crouch", 25], ["charge", 30], ["throw", 24], ["throw", 60], ["pounce", 14], ["pounce", 50], ["roar", 40], ["dizzy", 20]]:
			d.x = 380; d.y = d.base_y; d.face = -1; d.act = {"crouch": 0, "charge": 0, "throw": 1, "pounce": 2, "roar": 3, "dizzy": 0}[st[0]]; if st[0] == "roar": d.hp = 5
			m.sim.fireballs.clear(); d.mode = "walk"; d.cd = 1; if st[0] in ["dizzy", "charge"]: d.mode = st[0]; d.mode_t = 60; d.vx = -4.0
			await wait(st[1]); await shot("leu_%s%d" % st)
		m.sim.hit_dragon(99); await wait(60); await shot("leu8"); await wait(100); await shot("leu9")
	if want("end"):
		m.start_game(true, 2); m.sim.banner = 0; for p in m.sim.players: p.x = 91 * 16; 
		m.sim.cam = 1270; m.sim.ocam = 1270; await wait(30); await shot("final"); for p in m.sim.players: p.x = 93 * 16
		await wait(40); await shot("bravo")
		m.sim.state = "win"; m.sim.winners = ["cat", "pigeon"]; save.new_unlocks.append("MIȚU: FUNDIȚĂ ROZ"); await wait(20); await shot("win2"); m.sim.winners = ["frog"]; await wait(20); await shot("win1")
		m.sim.state = "over"; await wait(5); await shot("over"); m.sim.state = "play"; m.screen = "pause"; await wait(5); await shot("pauza")
	quit()
