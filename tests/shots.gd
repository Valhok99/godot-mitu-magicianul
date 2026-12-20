extends SceneTree
## Deschide jocul, îl conduce automat și salvează capturi de ecran:
##   godot --path godot -s tests/shots.gd -- <folder> [nume...]
var out := ""; var only := []
func _init() -> void:
	var a := OS.get_cmdline_user_args(); out = a[0]; only = a.slice(1)
	run.call_deferred()
func wait(n: int) -> void: for i in n: await physics_frame
func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s.png" % [out, n])
func want(n: String) -> bool: return only.is_empty() or n in only
func run() -> void:
	root.unfocusable = true   # nu fura tastele utilizatorului
	var save = root.get_node("Save"); save.enabled = false; root.get_node("Audio").muted = true
	var m = load("res://main.tscn").instantiate(); root.add_child(m); m.set_process_input(false); m.get_node("HUD/View").set_process_input(false); await wait(60)
	var S = m.sim.get_script()
	if want("title"): await shot("title")
	if want("ward"):
		save.bank = 9999; m._open_wardrobe(); m.acc_view = {"cat": 4, "pigeon": 3, "frog": 1}; await wait(40); await shot("ward1"); m.p1_view = "frog"; m.acc_view.pigeon = 2; await wait(3); await shot("ward2")
	for lv in 4:
		if not want("n%d" % (lv + 1)): continue
		m.start_game(lv != 2, lv); save.acc = {"cat": 0, "pigeon": 0, "frog": 0}
		await wait(45); await shot("n%d_start" % (lv + 1))
		m.sim.banner = 0
		for p in m.sim.players: p.x += [150, 200, 130, 60][lv]
		m.keys[KEY_D] = true; m.keys["shift_l"] = true; await wait(16); m.keys[KEY_W] = true; m.pressed[KEY_W] = true; m.pressed[KEY_X] = true; m.pressed[KEY_UP] = true; await wait(14); await shot("n%d_fuga" % (lv + 1)); m.keys.clear()
		await wait(60); await shot("n%d_stat" % (lv + 1))
	if want("super"):
		m.start_game(true, 0); m.sim.banner = 0; await wait(20)
		m.sim.start_super(m.sim.players[0]); await wait(32); await shot("super_mitu"); await wait(70); await shot("laser")
		await wait(60); m.sim.start_super(m.sim.players[1]); await wait(32); await shot("super_gugu"); await wait(72); await shot("fulgere")
		m.sim.players[0].kind = "frog"; m.sim.start_super(m.sim.players[0]); await wait(32); await shot("super_broscoi")
	if want("dragon"):
		m.start_game(false, 3); m.sim.banner = 0; m.sim.players[0].x = 150; await wait(140); await shot("dragon1"); m.sim.dragon.hp = 10; await wait(95); await shot("dragon2"); m.sim.hit_dragon(20); await wait(40); await shot("dragon3")
	if want("end"):
		m.start_game(true, 2); m.sim.banner = 0; for p in m.sim.players: p.x = 91 * 16; 
		m.sim.cam = 1270; m.sim.ocam = 1270; await wait(30); await shot("final"); for p in m.sim.players: p.x = 93 * 16
		await wait(40); await shot("bravo")
		m.sim.state = "win"; m.sim.winners = ["cat", "pigeon"]; save.new_unlocks.append("MIȚU: FUNDIȚĂ ROZ"); await wait(20); await shot("win2"); m.sim.winners = ["frog"]; await wait(20); await shot("win1")
		m.sim.state = "over"; await wait(5); await shot("over"); m.sim.state = "play"; m.screen = "pause"; await wait(5); await shot("pauza")
	quit()
