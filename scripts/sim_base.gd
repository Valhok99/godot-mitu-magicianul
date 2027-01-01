extends RefCounted
## Regulile jocului, fără desen. Un pas = 1/60 s, coordonate în "unități" (dala = 16).
## Portat din jocul de browser; valorile de fizică sunt aceleași.

const Levels := preload("res://scripts/levels.gd")
const Lang := preload("res://scripts/lang.gd")
const W := 320.0
const H := 176.0
const T := 16
const GRAV := 0.36
const MAXFALL := 7.0
const SPEED := 1.9
const SUPER_T := 80
const CHARGE_FULL := 55    # pași de ținut apăsat pentru atacul încărcat (~1 secundă)
const LASER_T := 34
const MAXSPAN := W - 44    # cât de departe pot fi cei doi jucători unul de altul
const SOLID := "#BC=LO|_"   # O = lada cu bomboana, | = poartă, _ = raft (camerele în doi)
const TROLL_H := 58.0
const LION_H := 44.0
const SPHINX_H := 52.0
const GOLD_LEVELS := [11, 15]   # la leu și la Sfinx bomboana e de aur
const NAMES := {"cat": "MIȚU", "pigeon": "GUGU", "frog": "BROSCOI"}
const JUMP := {"cat": -6.3, "pigeon": -5.7, "frog": -7.3}

## dificultatea: vieți la start, câte vieți poți avea, cât ești invincibil după o lovitură,
## cât de des și cât de departe sar broaștele, cât de rar atacă boșii
const DIFF := [
	{name = "UȘOR", lives = 5, top = 7, inv = 130, wait = 110, rnd = 60, sp = 0.8, fire = 1.4},
	{name = "NORMAL", lives = 3, top = 5, inv = 90, wait = 70, rnd = 50, sp = 1.1, fire = 1.0},
	{name = "GREU", lives = 2, top = 4, inv = 70, wait = 45, rnd = 40, sp = 1.4, fire = 0.75},
]
const GOLD_T := 300        # bomboana de aur: 5 secunde de invincibilitate
const CANDY := [Color("5ccf5c"), Color.WHITE, Color("9af08a"), Color("ffd93d")]
const GOLDEN := [Color("ffd93d"), Color("fff6b0"), Color("e8a317"), Color.WHITE]

const SPARK := [Color("ffd93d"), Color("ff7aa2"), Color("b388ff"), Color.WHITE]
const WATER := [Color("8fd3ff"), Color("cfeeff"), Color.WHITE]
const PETALS := [Color("ff7aa2"), Color("ffb3cf"), Color.WHITE, Color("ff4d8d"), Color("ffd1e8"), Color("b388ff")]
const STORM := [Color("8fd3ff"), Color.WHITE, Color("ffd93d"), Color("b388ff")]
const FEATHERS := [Color("d6dbe6"), Color("9aa3b8"), Color("3fb59a"), Color.WHITE]
const DUST := [Color("fff4e0"), Color("e8d8c8")]
const ROCK := [Color("8f8aa6"), Color("c4bcd6"), Color("5e5878")]
const PARTY := [Color("ff4d4d"), Color("ffd93d"), Color.WHITE]
const FIRE := [Color("ff6b1a"), Color("ffd93d")]

class Player:
	var x := 0.0; var y := 0.0; var ox := 0.0; var oy := 0.0
	var w := 10.0; var h := 14.0
	var vx := 0.0; var vy := 0.0
	var kind := "cat"; var slot := 0; var face := 1
	var on_ground := false; var running := false; var out := false
	var coyote := 0; var jump_buf := 0; var inv := 0; var anim := 0.0
	var safe_x := 0.0; var safe_y := 0.0
	var cast_cd := 0; var cast_t := 0; var flaps := 0; var storm := 0
	var charge := 0; var laser := 0; var beam_len := 0.0; var proud := 0
	var tongue := 0; var tongue_reach := 0.0; var tongue_hit := false; var quake := 0
	var candy := false; var air_jumps := 0; var gold := 0; var candy_gold := false   # bomboana: dublă săritură; cea de aur: invincibil
	var flap_t := 0        # doar pentru animație
	var squash := 0.0; var squash_v := 0.0
	var snow := 0; var roll := 0.0; var roll_y := 0.0      # prins de avalanșă: se rostogolește în bulgăre
	var hover := 0; var rd := {}                           # cursa: balonul; călătoriile: locul pe vehicul
	var stun := 0; var bub := 0; var wings := false        # duelul
	var c := {"L": false, "R": false, "RUN": false, "JH": false, "JP": false, "MH": false, "MP": false}

class Enemy:
	var x := 0.0; var y := 0.0; var ox := 0.0; var oy := 0.0
	var w := 12.0; var h := 10.0
	var vx := 0.0; var vy := 0.0
	var alive := true; var squish := 0; var on_ground := false; var t := 0; var dir := -1
	var kind := ""; var mode := ""                         # "" = broască; altfel bat, thief, snow, monkey, scorp
	var hx := 0.0; var hy := 0.0; var ph := 0.0; var loot := 0; var roll := 0.0; var tail := 0.0

## Boșii: kind = "dragon", "troll", "lion" sau "sphinx"
class Dragon:
	var kind := "dragon"; var w := 64.0; var h := 46.0
	var shield := 0; var max_shield := 0                  # scutul trolului
	var mode := "walk"; var mode_t := 0; var act := 0     # ce face acum trolul sau leul
	var vx := 0.0; var vy := 0.0; var walk := 0
	var calm := 0.0                                       # 0..1: trolul se face piatră, leul se îmblânzește
	var x := 0.0; var y := 0.0; var ox := 0.0; var oy := 0.0; var base_y := 0.0
	var hp := 24; var max_hp := 24; var t := 0; var flash := 0; var cd := 150
	var dir := -1; var face := -1; var active := false; var dead := false; var death_t := 0; var fire_t := 0
	var phase := 0.0
	# Sfinxul: câte ghicitori a pus, dacă vrea să pună una, ghicitoarea de acum, coloanele de nisip
	var asks := 0; var want := false; var riddle := {}; var geysers := []; var spell := ""; var wrong := []; var ask := {}; var last_ask := -1

var state := "play"        # play, dying, clear, over, win, card, duelEnd, duelWin
var frame := 0
var level_idx := 0
var tiles: Array = []
var lw := 0
var two := false
var p1_kind := "cat"
var players: Array = []
var enemies: Array = []
var coins: Array = []
var hearts: Array = []
var flag: Dictionary = {}
var particles: Array = []
var floats: Array = []
var bumps := {}
var bolts: Array = []
var fireballs: Array = []
var petals: Array = []
var strikes: Array = []
var ghosts: Array = []
var dragon: Dragon = null
var statue := {}           # bossul învins rămâne pe loc: {kind, x, y, face}
var beaten := ""           # ce boss a fost învins în nivelul acesta
var cam := 0.0
var ocam := 0.0
var shake := 0
var timer := 0
var banner := 0
var super_t := 0
var super_p: Player = null
var flash_t := 0
var petal_gen := 0
var petal_p: Player = null
var sky := {}
var score := 0
var lives := [3, 3]
var coin_count := 0
var winners: Array = ["cat"]
var sfx: Array[String] = []    # sunete de redat la acest pas
var events: Array[String] = [] # pentru misiuni: monede, dusmani, bomboane, super
var difficulty := 1
var was_hit := false           # ai fost lovit în nivelul acesta?
var lollies: Array = []        # bomboanele ieșite din lăzi

# ------------------------------------------------------------ moduri și camere (câte un fișier pentru fiecare)
var map_id := 0                # crește când se schimbă harta: nivelul se desenează din nou
var coin_peak := 0             # monedele furate și luate înapoi nu dau vieți de două ori
var lvl_coins := 0             # câte monede are nivelul
var duo := []                  # camerele cu porți, când jucați în doi
var aval = null                # avalanșa: {mode: wait, run, done}
var ride = null                # gondola, struțul, zmeul
var race = null                # cursa nesfârșită
var duel = null                # Mițu contra Gugu
var door = null                # ușa secretă din nivel
var secret = null              # camera secretă în care ești
var star_run := {now = 0, all = 0, t = 0}   # stelele de pe ecranul de final
# ținute de save.gd; aici doar citite sau completate (Array și Dictionary se împart)
var cards := []                # cărțile poștale găsite, după numărul nivelului
var stars := {}                # {nivel: suma stelelor}
var race_best := 0
var day_best := {d = "", b = [0, 0]}
var duel_wins := [0, 0]

# funcții scrise în fișierele care urmează
func update_player(_p: Player) -> void: pass
func fall_reset(_p: Player, _water: bool) -> void: pass
func load_level(_i: int) -> void: pass
func aval_back(_x: float) -> void: pass
func foe_dead(_e: Enemy) -> void: pass
func raise_stars() -> void: pass

func aval_on() -> bool: return aval != null and aval.mode == "run"
func ride_on() -> bool: return ride != null and ride.mode == "run"
func extra_vx() -> float: return race.v if race else (ride.v if ride_on() else 0.0)

func dif() -> Dictionary: return DIFF[1 if race and race.day != "" else difficulty]   # cursa zilei e mereu pe NORMAL
func total_lives() -> int: return lives[0] + lives[1] if two else lives[0]
func part(x: float, y: float, vx: float, vy: float, life: float, c: Color) -> void:
	particles.append({x = x, y = y, ox = x, oy = y, vx = vx, vy = vy, life = life, max = life, c = c})

func _new_player(x: float, y: float, kind: String, slot: int) -> Player:
	var p := Player.new()
	p.x = x; p.y = y; p.ox = x; p.oy = y; p.safe_x = x; p.safe_y = y; p.kind = kind; p.slot = slot
	p.h = 12.0 if kind == "pigeon" else (10.0 if kind == "frog" else 14.0)
	return p

# ------------------------------------------------------------ ajutoare
func tile_at(tx: int, ty: int) -> String:
	return "." if ty < 0 or ty >= tiles.size() or tx < 0 or tx >= lw else tiles[ty][tx]
func solid(tx: int, ty: int) -> bool:
	if tx < 0 or tx >= lw: return true
	if ty < 0: return tiles[0][tx] == "|"   # peste poarta unei camere în doi nu se poate zbura
	if ty >= tiles.size(): return false
	return SOLID.contains(tiles[ty][tx])
static func fl(v: float) -> int: return floori(v / T)
func height() -> float: return tiles.size() * T
func other(p: Player) -> Player:
	for q in players: if q != p: return q
	return null
func nearest(x: float) -> Player:
	var b: Player = players[0]
	for p in players: if absf(p.x - x) < absf(b.x - x): b = p
	return b
static func hit(a, bx: float, by: float, bw: float, bh: float) -> bool:
	return a.x < bx + bw and a.x + a.w > bx and a.y < by + bh and a.y + a.h > by
static func hitr(r: Rect2, a) -> bool:
	return r.position.x < a.x + a.w and r.end.x > a.x and r.position.y < a.y + a.h and r.end.y > a.y

## în pași de cel mult o dală, ca nimeni să nu treacă prin ziduri când aleargă foarte repede
func move_x(o) -> bool:
	var n := maxi(1, ceili(absf(o.vx) / T)); var top := fl(o.y); var bot := fl(o.y + o.h - 0.01)
	for k in n:
		o.x += o.vx / n
		if o.vx > 0:
			var tx := fl(o.x + o.w)
			for ty in range(top, bot + 1): if solid(tx, ty): o.x = tx * T - o.w; return true
		elif o.vx < 0:
			var tx := fl(o.x)
			for ty in range(top, bot + 1): if solid(tx, ty): o.x = (tx + 1) * T; return true
	return false

## întoarce dala lovită cu capul, sau (-1, -1)
func move_y(o) -> Vector2i:
	o.y += o.vy; o.on_ground = false
	var l := fl(o.x); var r := fl(o.x + o.w - 0.01)
	if o.vy > 0:
		var ty := fl(o.y + o.h)
		for tx in range(l, r + 1):
			if solid(tx, ty): o.y = ty * T - o.h; o.vy = 0.0; o.on_ground = true; break
	elif o.vy < 0:
		var ty := fl(o.y); var cx := fl(o.x + o.w / 2)
		for tx in range(l, r + 1):
			if solid(tx, ty):
				o.y = (ty + 1) * T; o.vy = 0.0
				return Vector2i(cx, ty) if solid(cx, ty) else Vector2i(tx, ty)
	return Vector2i(-1, -1)

func in_water(o) -> bool:
	var b := fl(o.y + o.h - 0.01)
	for tx in range(fl(o.x), fl(o.x + o.w - 0.01) + 1):
		if tile_at(tx, b) == "w":
			var surf := not (tile_at(tx, b - 1) in ["w", "L"])
			if o.y + o.h > b * T + (7 if surf else 0): return true
	return false

func puff(x: float, y: float, n: int, colors: Array, spd := 1.5, up := 1.0) -> void:
	for i in n:
		var life := 20 + randf() * 20
		particles.append({x = x, y = y, ox = x, oy = y, vx = (randf() - 0.5) * spd * 2, vy = -randf() * spd * up, life = life, max = life, c = colors[i % colors.size()]})
func float_text(s: String, x: float, y: float) -> void: floats.append({s = s, x = x, y = y, oy = y, life = 50})
func break_crate(tx: int, ty: int) -> bool:
	if tile_at(tx, ty) != "O": return false
	tiles[ty][tx] = "."; sfx.append("crack"); sfx.append("stomp"); score += 100
	puff(tx * T + 8, ty * T + 8, 18, [Color("b07a4a"), Color("8a5a3a"), Color("e0b07a"), Color("5e3a22")], 2.2, 1.3)
	# la leul chinezesc și la Sfinx bomboana e de aur
	var x := tx * T + 4.0; var y := ty * T + 2.0
	lollies.append({x = x, y = y, ox = x, oy = y, vy = -3.2, t = 0, rest = false, gold = level_idx in GOLD_LEVELS})
	float_text("100", tx * T + 8, ty * T); return true
func crates_in(r: Rect2) -> void:
	for ty in range(fl(r.position.y), fl(r.end.y) + 1):
		for tx in range(fl(r.position.x), fl(r.end.x) + 1): break_crate(tx, ty)
