extends "res://scripts/sim_duel.gd"
## Camerele secrete: semnul ? din LEVELS e o ușă magică invizibilă; se văd doar câteva scântei. O lovești cu magia,
## apare și intri. Înăuntru e o carte poștală din locul acela. Cărțile găsite rămân în album (pe harta lumii).
## P = intrarea (tot pe acolo ieși), k = cartea poștală; câte o cameră pentru fiecare lume
const ROOMS := [
	["CCCCCCCCCCCCCCCCCCCC", "C..................C", "C..................C", "C..............k...C", "C..................C", "C.............CCC..C", "C..................C", "C.......CCC........C", "C.P................C", "CCCCCCCCCCCCCCCCCCCC", "CCCCCCCCCCCCCCCCCCCC"],
	["CCCCCCCCCCCCCCCCCCCC", "C..................C", "C...k..............C", "C..................C", "C..CCC..CCC........C", "C..................C", "C............CCC...C", "C..................C", "C.P..............C.C", "CCCCCCCCCCCCCCCCCCCC", "CCCCCCCCCCCCCCCCCCCC"],
	["CCCCCCCCCCCCCCCCCCCC", "C..................C", "C........k.........C", "C..................C", "C.......CCC........C", "C..................C", "C....CC.....CC.....C", "C..................C", "C.P................C", "CCCCCCCCCCCCCCCCCCCC", "CCCCCCCCCCCCCCCCCCCC"],
	["CCCCCCCCCCCCCCCCCCCC", "C..................C", "C..................C", "C..........k.......C", "C..................C", "C.........CCC......C", "C........CCCCC.....C", "C.......CCCCCCC....C", "C.P....CCCCCCCCC...C", "CCCCCCCCCCCCCCCCCCCC", "CCCCCCCCCCCCCCCCCCCC"],
]
const KEEP := ["tiles", "lw", "enemies", "coins", "hearts", "lollies", "bumps", "dragon", "statue", "flag", "duo", "cam"]
var card := {}             # cartea poștală găsită acum: {i, fresh}

static func world_of(i: int) -> int: return i / 4
func new_door(tx: int, ty: int) -> Dictionary: return {x = float(tx * T), y = float(ty * T), tx = tx, ty = ty, open = 0, done = false}
## magia care atinge ușa o face să apară: stele, pene, laser, limbă, petale, fulgere sau saltul-cutremur
func _door_hit() -> bool:
	var b := Rect2(door.x - 2, door.y - 10, 20, 26)
	var near := func(q, r: float) -> bool: return b.intersects(Rect2(q.x - r, q.y - r, r * 2, r * 2))
	return bolts.any(func(q): return near.call(q, 3.0)) or petals.any(func(q): return near.call(q, 2.0)) or strikes.any(func(s): return s.t > 0 and absf(s.x - door.x - 8) < 20) \
		or players.any(func(p): return (p.laser > 0 and b.intersects(laser_box(p))) or (p.tongue > 0 and p.tongue_reach > 0 and b.intersects(Rect2(p.x + p.w if p.face > 0 else p.x - p.tongue_reach, p.y + 3, p.tongue_reach, 5))) or (p.quake == 2 and absf(p.x - door.x) < 60))
func _at_door(p: Player, d: Dictionary) -> bool: return hit(p, d.x + 4, d.y - 4, 8, 20)
func _secret() -> void:
	if secret:
		var s: Dictionary = secret; s.t += 1
		if s.card and players.any(func(p): return hit(p, s.card.x - 8, s.card.y - 6, 16, 14)): _take_card(); return
		# ușa te lasă afară abia după ce te-ai îndepărtat o dată de ea
		for p in players: if absf(p.x - s.door.x) > 20: s.away[p.slot] = true
		if players.any(func(p): return s.away.has(p.slot) and p.on_ground and _at_door(p, s.door)): leave_secret()
		return
	if door == null or door.done: return
	if not door.open:
		if _door_hit(): door.open = 1; sfx.append("super_mitu"); puff(door.x + 8, door.y + 4, 26, SPARK, 2.4, 1.4); float_text("UȘĂ SECRETĂ!", clampf(door.x + 8, 30, lw * T - 30), door.y - 16)
		return
	if door.open < 30: door.open += 1; return
	if not (dragon and (not dragon.riddle.is_empty() or dragon.dead)) and players.any(func(p): return _at_door(p, door)): enter_secret()

func _place(x: float, foot: float) -> void:
	for p in players:
		p.x = x; p.safe_x = x; p.y = foot - p.h; p.safe_y = p.y; p.ox = p.x; p.oy = p.y; p.vx = 0.0; p.vy = 0.0
		p.jump_buf = 0; p.charge = 0; p.laser = 0; p.storm = 0; p.tongue = 0; p.quake = 0; p.face = 1
func _clear_shots() -> void:
	bolts = []; fireballs = []; petals = []; petal_gen = 0; petal_p = null; strikes = []; particles = []; floats = []
## la intrare, nivelul se pune deoparte așa cum e, iar la ieșire se întoarce la fel
func enter_secret() -> void:
	var back := {}; for k in KEEP: back[k] = get(k)
	secret = {back = back, t = 0, away = {}, card = null, door = null, had = level_idx in cards}
	tiles = ROOMS[world_of(level_idx)].map(func(r): return Array(r.split(""))); lw = 20
	enemies = []; coins = []; hearts = []; lollies = []; bumps = {}; dragon = null; statue = {}; flag = {}; duo = []; _clear_shots()
	for y in 11: for x in lw:
		if tiles[y][x] == "P": secret.door = new_door(x, y); secret.door.open = 30; tiles[y][x] = "."
		elif tiles[y][x] == "k": secret.card = {x = x * T + 8.0, y = y * T + 8.0}; tiles[y][x] = "."
	cam = 0.0; ocam = 0.0; banner = 0; flash_t = 5; sfx.append("magic"); map_id += 1
	_place(secret.door.x + 3, secret.door.y + T)
func leave_secret() -> void:
	for k in KEEP: set(k, secret.back[k])
	ocam = cam; secret = null; _clear_shots(); door.done = true; flash_t = 5; sfx.append("poof"); map_id += 1
	_place(door.x + 3, door.y + T)
	for p in players: p.inv = maxi(p.inv, dif().inv)   # puțin timp ca să te dezmeticești
	puff(door.x + 8, door.y + 4, 22, SPARK, 2, 1.2)
func _take_card() -> void:
	var fresh: bool = level_idx not in cards; secret.card = null
	if fresh: cards.append(level_idx)
	score += 1000 if fresh else 100; sfx.append("heart"); sfx.append("yay"); events.append("carte")
	card = {i = level_idx, fresh = fresh}; state = "card"
func coins_left() -> int: return (secret.back.coins if secret else coins).size()
