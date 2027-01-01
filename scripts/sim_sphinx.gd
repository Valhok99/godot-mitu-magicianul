extends "res://scripts/sim_boss.gd"
## Sfinxul (boss final, cu ghicitori): lovește nisipul cu laba (valuri pe jos), cheamă coloane de nisip de sub
## picioarele tale și trimite scarabei zburători. De trei ori se apără cu un scut de lumină și pune o ghicitoare:
## sari cu capul în răspunsul bun și Sfinxul amețește (loviturile dor dublu). La un răspuns greșit se supără,
## apoi întreabă din nou, cu un răspuns mai puțin.
const Riddles := preload("res://scripts/riddles.gd")
const RIDDLE_TIME := [2100, 1500, 1080]   # pași pentru un răspuns: ușor, normal, greu
const TAB_W := 78.0
const TAB_H := 20.0
const TAB_Y := 74.0
const SAND := [Color("f2d08a"), Color("d9ac64"), Color("fff4e0")]
var riddle_deck := [0]     # prima ghicitoare e mereu cea din legendă, apoi vin la întâmplare, fără să se repete

func start_riddle(d: Dragon) -> void:
	if riddle_deck.is_empty(): riddle_deck = range(Riddles.LIST.size()).filter(func(i): return i != d.last_ask); riddle_deck.shuffle()
	if d.ask.is_empty(): var o := [1, 2, 3]; o.shuffle(); d.ask = {q = riddle_deck.pop_front(), order = o}; d.last_ask = d.ask.q
	var c := clampf(roundf(d.x + 32 - W / 2), 0, lw * T - W); var time: int = RIDDLE_TIME[difficulty]; var tabs := []
	for i in 3: tabs.append({a = d.ask.order[i], x = c + W / 2 + (i - 1) * 90 - TAB_W / 2, y = TAB_Y, w = TAB_W, h = TAB_H, broken = d.ask.order[i] in d.wrong})
	d.riddle = {q = d.ask.q, t = 0, left = time, time = time, cam = c, tabs = tabs}
	d.mode = "riddle"; fireballs.clear(); d.geysers = []; sfx.append("magic"); sfx.append("charged")

func end_riddle(d: Dragon, tab) -> void:
	var good: bool = tab != null and tab.a == 1; var mid := d.x + 32; d.riddle = {}
	if good:
		d.asks += 1; d.want = false; d.mode = "dizzy"; d.mode_t = 230; score += 1000; shake = maxi(shake, 12)
		sfx.append("super_mitu"); sfx.append("boom"); float_text("CORECT!", tab.x + tab.w / 2, tab.y - 2); puff(tab.x + tab.w / 2, tab.y + 10, 26, SPARK, 3); puff(mid, d.y + 20, 20, WATER + [Color("ffd93d")], 3)
		events.append("ghicitori")
	else:
		if tab: d.wrong.append(tab.a); puff(tab.x + tab.w / 2, tab.y + 10, 22, [SAND[1], Color("8a6430"), SAND[0]], 2.6)
		float_text("GREȘIT!" if tab else "TIMPUL A EXPIRAT!", tab.x + tab.w / 2 if tab else mid, TAB_Y + 14)
		sfx.append("over"); sfx.append("roar"); d.mode = "cast"; d.mode_t = 44; d.spell = "sand"; d.cd = 200

func _riddle(d: Dragon) -> void:
	var r := d.riddle; r.t += 1; r.left -= 1
	# toți jucătorii rămân în fața întrebării
	for q in players:
		if q.x < r.cam + 2: q.x = minf(r.cam + 2, q.x + 4); q.safe_x = maxf(q.safe_x, r.cam + 4)
		elif q.x + q.w > r.cam + W - 2: q.x = maxf(r.cam + W - 2 - q.w, q.x - 4)
	if r.left < 300 and r.left % 60 == 0: sfx.append("bump")
	if r.t > 40:
		for q in players:
			for b in r.tabs:
				if b.broken or q.vy >= 0 or not hit(q, b.x, b.y, b.w, b.h) or q.y < b.y + b.h - 11: continue
				q.y = b.y + b.h; q.vy = 1.0; end_riddle(d, b); return
	if r.left <= 0: end_riddle(d, null)

func sphinx(d: Dragon, p: Player) -> void:
	# nu ajunge până la margini, ca să nu te prindă în colț
	var angry := d.asks >= 2; var min_x := 4.0 * T; var max_x := lw * T - 64.0 - 4 * T; var gy := d.base_y + SPHINX_H
	# coloanele de nisip: întâi tremură pământul, apoi țâșnesc
	for i in range(d.geysers.size() - 1, -1, -1):
		var g: Dictionary = d.geysers[i]; g.t += 1
		if g.t < 50:
			if g.t > 0 and g.t % 4 == 0: puff(g.x + (randf() - 0.5) * 12, gy - 1, 1, SAND.slice(0, 2), 0.8)
			continue
		if g.t == 50: sfx.append("splash")
		if g.t % 3 == 0: puff(g.x, gy - 42, 2, SAND, 1.4)
		for q in players.duplicate():
			if not q.out and hit(q, g.x - 6, gy - 42, 12, 42):
				hurt(q, g.x)
				if state != "play": return
		if g.t > 76: d.geysers.remove_at(i)
	match d.mode:
		"riddle": _riddle(d)
		"dizzy":
			d.mode_t -= 1
			if d.mode_t <= 0: d.mode = "walk"; d.cd = rest(50)
		"leap", "center":
			d.vy += 0.35; d.y += d.vy; d.x = clampf(d.x + d.vx, min_x, max_x)
			if d.y < d.base_y: return
			d.y = d.base_y; d.vx = 0.0; shake = maxi(shake, 12); sfx.append("stomp"); puff(d.x + 32, gy - 2, 16, SAND, 2.4)
			if d.mode == "center": d.face = -1; start_riddle(d); return
			for dir in [-1, 1]: shot("wave", d.x + 32 + dir * 22, gy, dir * (2.3 if angry else 1.9), 0, 150)
			d.mode = "walk"; d.cd = rest(45 if angry else 70)
		"cast":
			d.mode_t -= 1
			if d.mode_t == 20:
				if d.spell == "sand":
					var n := 2 if angry else 1; sfx.append("boom"); shake = maxi(shake, 8)
					for q in players: for k in range(-n, n + 1): d.geysers.append({x = clampf(q.x + 5 + k * 46, T + 8, lw * T - T - 8), t = -absi(k) * 14})
				else:
					var n := 3 if angry else 2; sfx.append("magic")
					for k in n: shot("scarab", d.x + 32 + d.face * 26, gy - 12 - k * 24, d.face * (1.3 + (n - k) * 0.35), 0, 300); fireballs[-1].y0 = gy - 12 - k * 24
			if d.mode_t <= 0: d.mode = "walk"; d.cd = maxi(150 if d.want else 0, rest(55 if angry else 80))
		_: # merge încet, cu demnitate, spre tine
			d.face = -1 if p.x + 5 < d.x + 32 else 1
			var dist := p.x + 5 - (d.x + 32)
			if absf(dist) > 34:
				d.x = clampf(d.x + signf(dist) * (0.9 if angry else 0.65), min_x, max_x); d.walk += 1
				if d.walk % 26 == 0: sfx.append("step")
			d.cd -= 1
			if d.cd > 0: return
			if d.want: d.mode = "center"; d.vy = -7.0; d.vx = (lw * T / 2.0 - 32 - d.x) / 40; sfx.append("jump"); return
			var k: String = ["sand", "leap", "scarab"][d.act % 3]; d.act += 1
			if k == "leap": d.mode = "leap"; d.vy = -7.0; d.vx = clampf(dist / 42, -2.8, 2.8); sfx.append("jump")
			else: d.mode = "cast"; d.mode_t = 36 if angry else 46; d.spell = k; sfx.append("roar")
