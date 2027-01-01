extends RefCounted
## Harta lumii: unde stă fiecare nivel, drumul dintre ele și forma insulelor (în unități; insulele se desenează în tools/map_art.gd).
const Levels := preload("res://scripts/levels.gd")
## o lume nouă = un rând aici, cu numărul primului ei nivel (de la 0); ține până la următoarea
const WORLDS := [
	{n = "ȚINUTUL FERMECAT", from = 0, tree = "pin", c = ["2c7a52", "3f9a5a", "5fbf62", "7ed070", "a8f090"]},
	{n = "EUROPA", from = 4, tree = "copac", c = ["3a7f6a", "4f9a7a", "7cc48f", "98d8a0", "c4f0bc"]},
	{n = "ASIA", from = 8, tree = "cires", c = ["527a3c", "6a9a4a", "9ccc6a", "b6de80", "dcf6a8"]},
	{n = "AFRICA", from = 12, tree = "acacie", c = ["96702c", "b8923a", "e0c060", "ecd278", "faeaa0"]},
]
const WW := 300            # lățimea unei lumi
const CY := 88
const DY := [16, -8, 20, 0]
static func world_of(i: int) -> int:
	var w := 0
	while w + 1 < WORLDS.size() and WORLDS[w + 1].from <= i: w += 1
	return w
static var nodes: Array = _nodes()
static func _nodes() -> Array:
	var r := []; var n: int = Levels.LEVELS.size()
	for i in n:
		var w := world_of(i); var a: int = WORLDS[w].from; var e: int = (WORLDS[w + 1].from if w + 1 < WORLDS.size() else n) - a; var k := i - a
		r.append({x = roundi(w * WW + (56.0 + k * (WW - 112.0) / (e - 1) if e > 1 else WW / 2.0)), y = CY + DY[k % 4], boss = Levels.LEVELS[i].map.any(func(s): return "D" in s or "X" in s or "Y" in s or "S" in s)})
	return r
static func width() -> int: return WORLDS.size() * WW
## un punct pe drum; 2.5 = la jumătate între nivelul 3 și nivelul 4
static func xy(p: float) -> Vector2:
	var i := clampi(floori(p), 0, nodes.size() - 1); var a: Dictionary = nodes[i]; var b: Dictionary = nodes[mini(i + 1, nodes.size() - 1)]; var k := p - i
	return Vector2(lerpf(a.x, b.x, k), lerpf(a.y, b.y, k * k * (3 - 2 * k)))
## jumătate din înălțimea insulei la coloana x (0..WW); 0 = mare
static func isle(w: int, x: float) -> float:
	var u := (x - WW / 2.0) / (WW / 2.0 - 16)
	return 0.0 if absf(u) >= 1 else 47 * pow(1 - u * u, 0.32) + sin(x * 0.07 + w * 2) * 3 + sin(x * 0.17 + w) * 2
static func at_sea(q: Vector2) -> bool: return isle(floori(q.x / WW), fposmod(q.x, WW)) < 14
