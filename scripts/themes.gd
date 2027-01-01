extends RefCounted
## Cum arată fiecare lume. Un nivel folosește intrarea cu același număr.
##   tint      culoarea aerului peste nivel         night   cât de tare se văd luminile (0..1)
##   orb       locul soarelui sau al lunii          rays    raze de soare (Color, a = tăria)
##   glow      strălucirea lui                      clouds  culoarea norilor (null = fără nori)
##   air       ce plutește: polen, scantei, licurici, zapada, petale, frunze
##   tiles     dalele: assets/sprites/tiles<nume>.png, edge = marginea pământului
##   tree      copac, cires, bambus, brad, acacie, palmier    lamp    felinar, lampion, torta
##   ride      pe ce stai pe apă: gondola, nil (bărci de papirus și hipopotami) sau nuferi    sand = gropile sunt întunecate
const DAY := {tint = Color.WHITE, orb = Vector2(540, 64), glow = Color(1, 0.96, 0.7, 0.55), clouds = Color.WHITE, night = 0.4, rays = Color(1, 0.94, 0.7, 1.0), air = "polen",
	tiles = "", edge = Color("5a2f26"), grass = true, tree = "copac", lamp = "felinar", moon = false, stars = false, dark = false, gondola = false, nil = false, sand = false, aurora = false, fireworks = false, far_dragon = Color(0.86, 0.9, 1)}
const DIFF := [
	{},
	{tint = Color(0.97, 1, 1), glow = Color(1, 1, 0.86, 0.5), rays = Color(1, 0.94, 0.7, 0.8), far_dragon = Color(0.84, 0.95, 0.98)},
	{tint = Color(1, 0.9, 0.88), orb = Vector2(500, 150), glow = Color(1, 0.75, 0.45, 0.75), clouds = Color(1, 0.78, 0.74, 0.9), night = 0.6, rays = Color(1, 0.66, 0.4, 1.1), air = "scantei", far_dragon = Color(0.86, 0.66, 0.78)},
	{tint = Color(0.80, 0.76, 1.0), glow = Color(0.75, 0.72, 1, 0.4), clouds = Color(0.42, 0.36, 0.66, 0.55), night = 1.0, rays = null, air = "licurici", moon = true, stars = true, dark = true, far_dragon = Color(0.6, 0.55, 0.85)},
	# Europa
	{glow = Color(1, 0.95, 0.8, 0.55), clouds = Color(1, 0.98, 1, 0.95), rays = Color(1, 0.94, 0.7, 0.7), tiles = "_paris", edge = Color("4c3a36")},
	{tint = Color(1, 0.95, 0.9), orb = Vector2(470, 118), glow = Color(1, 0.86, 0.5, 0.8), clouds = Color(1, 0.86, 0.78, 0.75), night = 0.6, rays = Color(1, 0.76, 0.45, 1.0), air = "scantei", tiles = "_venetia", edge = Color("5c3028"), grass = false, gondola = true},
	{tint = Color(0.97, 0.99, 1), glow = Color(1, 1, 0.92, 0.6), rays = Color(0.95, 0.98, 1, 0.7), air = "zapada", tiles = "_alpi", edge = Color("3a3450"), grass = false, tree = "brad"},
	{tint = Color(0.80, 0.84, 1.0), orb = Vector2(560, 60), glow = Color(0.7, 0.85, 1, 0.45), clouds = null, night = 1.0, rays = null, air = "zapada", tiles = "_fiord", edge = Color("241e38"), grass = false, tree = "brad", moon = true, stars = true, dark = true, aurora = true},
	# Asia
	{tint = Color(1, 0.98, 0.99), glow = Color(1, 0.94, 0.86, 0.6), clouds = Color(1, 0.96, 0.99, 0.95), rays = Color(1, 0.9, 0.85, 0.7), air = "petale", tree = "cires", lamp = "lampion"},
	{tint = Color(0.97, 1, 0.95), orb = Vector2(520, 70), glow = Color(1, 1, 0.82, 0.7), clouds = Color(1, 1, 1, 0.5), rays = Color(0.96, 1, 0.75, 1.2), air = "frunze", tiles = "_bambus", edge = Color("40281e"), tree = "bambus", lamp = "lampion"},
	{tint = Color(1, 0.96, 0.9), orb = Vector2(500, 110), glow = Color(1, 0.82, 0.5, 0.8), clouds = Color(1, 0.9, 0.82, 0.85), night = 0.5, rays = Color(1, 0.78, 0.45, 0.9), tiles = "_zid", grass = false, lamp = "lampion"},
	{tint = Color(1, 0.86, 0.88), orb = Vector2(110, 70), glow = Color(1, 0.55, 0.45, 0.5), clouds = Color(0.5, 0.2, 0.34, 0.5), night = 1.0, rays = null, air = "scantei", tiles = "_templu", edge = Color("340e14"), grass = false, lamp = "lampion", moon = true, stars = true, dark = true, fireworks = true},
	# Africa
	{tint = Color(1, 0.94, 0.86), orb = Vector2(476, 128), glow = Color(1, 0.72, 0.36, 0.8), clouds = Color(1, 0.84, 0.68, 0.8), night = 0.6, rays = Color(1, 0.72, 0.4, 1.0), tiles = "_savana", edge = Color("4a2014"), grass = false, tree = "acacie", lamp = "torta", sand = true},
	{tint = Color(1, 0.99, 0.95), orb = Vector2(520, 70), glow = Color(1, 0.96, 0.74, 0.6), clouds = Color(1, 0.99, 0.95, 0.85), rays = Color(1, 0.94, 0.7, 0.8), tiles = "_nil", edge = Color("5c4020"), grass = false, tree = "palmier", lamp = "torta", nil = true, sand = true},
	{tint = Color(1, 0.98, 0.9), orb = Vector2(440, 60), glow = Color(1, 0.94, 0.62, 0.75), clouds = null, rays = Color(1, 0.92, 0.62, 1.0), tiles = "_piramide", edge = Color("6a4820"), grass = false, tree = "palmier", lamp = "torta", sand = true},
	{tint = Color(0.86, 0.80, 0.98), orb = Vector2(520, 64), glow = Color(0.8, 0.78, 1, 0.45), clouds = null, night = 1.0, rays = null, air = "scantei", tiles = "_sfinx", edge = Color("3a2818"), grass = false, tree = "palmier", lamp = "torta", moon = true, stars = true, dark = true, sand = true},
]
static var ALL: Array = DIFF.map(func(d): return DAY.merged(d, true))
static func of(i: int) -> Dictionary: return ALL[clampi(i, 0, ALL.size() - 1)]
