extends "res://scripts/sim_duo.gd"
## Avalanșa din Alpi: pe vârf, la semnul V, muntele se trezește, iar avalanșa vine din urmă până la gardul de lângă
## cabană (semnul v). Cât ține goana, toți aleargă singuri repede, fără Shift. Cine e prins pierde o viață și devine
## bulgăre: se rostogolește în față până dă de pământ bun. După ce se oprește, drumul rămâne liber.
## Pe UȘOR, NORMAL, GREU: sp = viteza (în fugă, Mițu are 3.5), gap = de la ce distanță se grăbește
const AVAL := [{sp = 2.2, gap = 135}, {sp = 2.7, gap = 120}, {sp = 3.0, gap = 105}]
const SNOW_T := 45
const SNOW_COL := [Color.WHITE, Color("dcebfa"), Color("bcd4ec")]

func new_aval(tx: int, ty: int) -> void: aval = {at = tx * T, y = ty * T, end = lw * T, mode = "wait", x = 0.0, ox = 0.0, t = 0, hold = 0, frogs = 0, caught = 0}
func in_aval(tx: int) -> bool:
	for a in [aval, ride]: if a and tx * T > a.at - (4 if a == ride else 12) * T and tx * T < a.end + 3 * T: return true
	return false
func aval_back(x: float) -> void: aval.x = minf(aval.x, x - 130); aval.hold = 25

func _aval() -> void:
	if aval == null or secret: return
	var a: Dictionary = aval; a.t += 1; a.ox = a.x
	if a.mode == "wait":
		if not players.any(func(p): return p.x > a.at): return
		a.mode = "run"; a.t = 0; a.hold = 20; a.x = players.map(func(p): return p.x).min() - 105; a.ox = a.x
		shake = 40; sfx.append("boom"); sfx.append("roar"); return
	if a.mode == "done": return
	if a.t % 14 == 0:
		sfx.append("rumble")
		if a.t % 28 == 0: shake = maxi(shake, 3)
	var free := players.filter(func(p): return p.snow <= 0)
	var rear: float = (free if free.size() else players).map(func(p): return p.x).min()
	var v: float = AVAL[difficulty].sp
	if a.hold > 0: a.hold -= 1; v = 0.4
	elif free.size() < players.size(): v = 1.2            # cât se rostogolește cineva, avalanșa mai răsuflă
	elif rear - a.x > AVAL[difficulty].gap: v = 4.0       # nu rămâne niciodată prea în urmă
	# laserul lui Mițu o topește puțin
	for p in players:
		if p.laser > 0 and p.face < 0 and laser_box(p).position.x <= a.x:
			v = -1.6
			if frame % 2: puff(a.x, p.y + 6, 2, [Color("8fd3ff"), Color.WHITE], 1.8)
	a.x += v
	for i in range(bolts.size() - 1, -1, -1): if bolts[i].x < a.x - 4: puff(bolts[i].x, bolts[i].y, 8, SNOW_COL, 1.6); bolts.remove_at(i); sfx.append("poof")
	for e in enemies:
		if e.alive and e.x + 6 < a.x and e.x > a.x - 60:
			e.alive = false; e.squish = 0; sfx.append("poof"); puff(e.x + 6, e.y + 4, 12, SNOW_COL, 2)
			if e.kind == "": a.frogs += 1
	if frame % 2 == 0: part(a.x + randf() * 14, 40 + randf() * 110, 1 + randf() * 2.5, -randf() * 1.5, 18 + randf() * 14, SNOW_COL[frame % 3])
	for p in players.duplicate():
		if p.snow <= 0 and p.x + 3 < a.x:
			_snow_catch(p)
			if state != "play": return
	if a.x >= a.end - 6 and not players.any(func(p): return p.snow > 0):
		a.mode = "done"; a.t = 0; a.x = a.end - 6.0; shake = 18; sfx.append("boom"); sfx.append("yay"); score += 1000
		float_text(Lang.t("AȚI SCĂPAT!" if two else "AI SCĂPAT!") + " +1000", players[0].x + 5, players[0].y - 12); puff(a.x, 100, 40, SNOW_COL, 3.4, 1.4)
	a.x = minf(a.x, a.end - 6)

func _snow_catch(p: Player) -> void:
	aval.caught += 1; sfx.append("splash"); puff(p.x + 5, p.y + 6, 18, SNOW_COL, 2.4)
	if p.inv <= 0 and p.gold <= 0:
		lives[p.slot] -= 1; was_hit = true; shake = 10; sfx.append("hurt")
		if lives[p.slot] <= 0: knock_out(p); return
	p.snow = SNOW_T; p.roll = 0.0; p.laser = 0; p.storm = 0; p.charge = 0; p.tongue = 0; p.quake = 0; p.jump_buf = 0; p.running = false; p.face = 1; p.roll_y = p.y + p.h
## rândul de sus al pământului dintr-o coloană (-1 = groapă); blocurile din aer nu se pun
func ground_row(tx: int) -> int:
	var y := -1; var ty := tiles.size() - 1
	while ty >= 0 and SOLID.contains(tile_at(tx, ty)): y = ty; ty -= 1
	return y
func snow_roll(p: Player) -> void:
	var o := other(p); var v := 3.7
	if o and p.x + v - o.x > MAXSPAN: v = maxf(0, o.x + MAXSPAN - p.x)
	p.snow = maxi(1, p.snow - 1); p.x += v; p.vx = v; p.roll += v; p.vy = 0.0; p.on_ground = false
	var tx := fl(p.x + 5); var g := ground_row(tx)
	p.roll_y += ((8 if g < 0 else g) * T - p.roll_y) * 0.3
	p.y = p.roll_y - p.h - absf(sin(p.roll * 0.05)) * 12
	if frame % 3 == 0: puff(p.x + 2, p.y + p.h, 2, SNOW_COL, 1)
	# iese din bulgăre numai pe pământ neted, fără țepi și fără groapă chiar în față
	if p.snow > 1 or g < 0: return
	for k in range(-1, 4): if ground_row(tx + k) != g or tile_at(tx + k, g - 1) == "^": return
	p.snow = 0; p.y = g * T - p.h; p.safe_x = p.x; p.safe_y = p.y; p.vx = SPEED; p.vy = -3.0; p.inv = dif().inv
	sfx.append("jump"); puff(p.x + 5, p.y + 6, 22, SNOW_COL, 2.6)
	if aval.x > p.x - 100: aval_back(p.x + 20)
