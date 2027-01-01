extends SceneTree
## Creează imaginile din assets/. Rulare:
##   godot --headless --path godot -s tools/gen_art.gd
const Rig := preload("res://tools/rig.gd")
const Chars := preload("res://tools/chars.gd")
const Scenery := preload("res://tools/scenery.gd")
const DragonArt := preload("res://tools/dragon_art.gd")
const WorldArt := preload("res://tools/world_art.gd")
const WorldBg := preload("res://tools/world_bg.gd")
const AfricaBg := preload("res://tools/africa_bg.gd")
const AfricaArt := preload("res://tools/africa_art.gd")
const FoesArt := preload("res://tools/foes_art.gd")
const RidesArt := preload("res://tools/rides_art.gd")
const SphinxArt := preload("res://tools/sphinx_art.gd")
const CardsArt := preload("res://tools/cards_art.gd")
const MapArt := preload("res://tools/map_art.gd")
const BossArt := preload("res://tools/boss_art.gd")
const StoryArt := preload("res://tools/story_art.gd")

const FW := 64
const FH := 64
var meta := {}

func _init() -> void:
	var only := OS.get_cmdline_user_args()
	if only.is_empty() or "chars" in only: characters()
	if only.is_empty() or "dragon" in only: DragonArt.build()
	if only.is_empty() or "scenery" in only: Scenery.build()
	if only.is_empty() or "worlds" in only: WorldArt.build()
	if only.is_empty() or "worldbg" in only: WorldBg.build()
	if only.is_empty() or "africa" in only: AfricaBg.build(); AfricaArt.build()
	if only.is_empty() or "foes" in only: FoesArt.build()
	if only.is_empty() or "rides" in only: RidesArt.build()
	if only.is_empty() or "bosses" in only: BossArt.build(); SphinxArt.build()
	if only.is_empty() or "story" in only: StoryArt.build()
	if only.is_empty() or "cards" in only: CardsArt.build()
	if only.is_empty() or "harta" in only: MapArt.build(); MapArt.stars()
	# doar o bucată: -- world_bg:paris boss_art:lion
	for a in only: if ":" in a: load("res://tools/%s.gd" % a.get_slice(":", 0)).call(a.get_slice(":", 1))
	quit()

static func cyc(i: int, n: int) -> float: return TAU * i / n

## pasul unui picior: f = fază 0..1; pe pământ alunecă înapoi, apoi se ridică și vine în față
static func foot(f: float, stride: float, lift: float, cx: float) -> Array:
	f = fposmod(f, 1.0)
	if f < 0.55: return [cx + lerpf(stride, -stride, f / 0.55), 0.0]
	var u := (f - 0.55) / 0.45
	return [cx + lerpf(-stride, stride, smoothstep(0.0, 1.0, u)), -sin(u * PI) * lift]

func mitu_anims() -> Dictionary:
	var A := {}
	A.idle = range(12).map(func(i: int):
		var a := cyc(i, 12)
		return {bob = sin(a) * 0.9, tail = a, hat = sin(a - 0.8) * 0.5, cape = sin(a) * 0.5, eye = "blink" if i == 9 else "open", arm = [8, -9 + sin(a - 0.6) * 0.5]})
	A.walk = range(10).map(func(i: int):
		var f := i / 10.0; var a := cyc(i, 10)
		return {bob = absf(sin(a)) * 1.6, lean = 0.04, tail = a, hat = sin(a * 2 - 1) * 0.8, cape = 2.0 + sin(a * 2), legs = [foot(f + 0.5, 6, 4, -1), foot(f, 6, 4, 1)], arm = [8 + sin(a) * 1.8, -9 - absf(cos(a)) * 0.8]})
	A.run = range(10).map(func(i: int):
		var f := i / 10.0; var a := cyc(i, 10)
		return {bob = absf(sin(a + 0.5)) * 2.8, lean = 0.2, tail = a, hat = 1.6 + sin(a * 2) * 0.9, cape = 6.0 + sin(a * 2) * 1.8, legs = [foot(f + 0.5, 10, 7, -2), foot(f, 10, 7, 0)], arm = [9 + sin(a) * 3, -11 + cos(a) * 1.5], wand = [6, -2]})
	A.jump = range(3).map(func(i: int): return {sq = [1.06, 1.1, 1.04][i], bob = 1.0, lean = 0.06, tail = 3.6 + i * 0.3, hat = [2.2, 1.6, 0.6][i], cape = [-1.0, 0.0, 2.0][i], legs = [[-6, 1 - i], [5, -4 + i * 0.5]], arm = [9, -14], wand = [4, -6]})
	A.fall = range(4).map(func(i: int):
		var a := cyc(i, 4)
		return {sq = 1.03, bob = 1.0, tail = 1.2 + sin(a) * 0.4, hat = -2.6 + sin(a) * 0.5, cape = 5.0 + sin(a) * 1.4, legs = [[-5, -1], [6, -2]], arm = [10, -15 + sin(a)], wand = [5, -5], eye = "wide"})
	A.charge = range(8).map(func(i: int):
		var a := cyc(i, 8)
		return {bob = sin(a * 2) * 1.0, lean = sin(a) * 0.07, tail = a, hat = sin(a - 0.6) * 1.2, cape = 2 + sin(a), eye = "happy", arm = [9, -13], wand = [4, -7], bigstar = i % 2 == 0})
	A.cast = range(4).map(func(i: int): return {lean = [0.16, 0.14, 0.08, 0.03][i], tail = i * 0.5, hat = [1.6, 1.2, 0.5, 0.0][i], cape = [5, 4, 2.5, 1][i], arm = [[13, -13], [12.5, -13], [11, -12], [9, -10]][i], wand = [[8, 0], [8, -1], [7, -3], [6, -5]][i], bigstar = i < 2, mouth = 0.6 if i < 3 else 0.0, legs = [[-6, 0], [5, 0]]})
	A.blast = range(4).map(func(i: int):
		var a := cyc(i, 4)
		return {lean = -0.08 + sin(a) * 0.02, tail = a, hat = 2.4 + sin(a) * 1.2, cape = 8 + sin(a) * 2, arm = [13, -11], wand = [8, 0], bigstar = true, eye = "squint", mouth = 1.1, legs = [[-8, 0], [6, 0]]})
	A.proud = range(8).map(func(i: int):
		var a := cyc(i, 8)
		return {bob = absf(sin(a)) * 1.6, tail = a, hat = sin(a), eye = "happy", mouth = 0.8, arm = [9, -16], wand = [3, -7], bigstar = i % 4 < 2})
	A.hurt = [{sq = 0.95, lean = -0.15, tail = 2.0, hat = -2.5, cape = 3.0, eye = "squint", mouth = 1.0, legs = [[-7, -2], [7, -3]], arm = [11, -15], wand = [5, -5]}]
	return A

func gugu_anims() -> Dictionary:
	var A := {}
	A.idle = range(12).map(func(i: int):
		var a := cyc(i, 12)
		return {bob = sin(a) * 0.6, head = [0.0, sin(a - 0.6) * 0.7], eye = "blink" if i == 5 else "open"})
	A.walk = range(10).map(func(i: int):
		var f := i / 10.0; var a := cyc(i, 10)
		return {bob = absf(sin(a)) * 0.9, head = [sin(a * 2) * 2.2, 0.0], legs = [foot(f + 0.5, 5, 3, -1), foot(f, 5, 3, 1)]})
	A.run = range(10).map(func(i: int):
		var f := i / 10.0; var a := cyc(i, 10)
		return {bob = 1.0 + absf(sin(a)) * 1.8, lean = 0.16, head = [1.5 + sin(a * 2) * 1.5, 1.0], legs = [foot(f + 0.5, 8, 5, -1), foot(f, 8, 5, 1)], tuck = false, wing = 0.35 + sin(a * 2) * 0.35})
	A.fly = range(8).map(func(i: int):
		var a := cyc(i, 8)
		return {bob = 1.5 - sin(a) * 1.2, lean = 0.06, legs = [[-6, -5], [-2, -4]], tuck = false, wing = cos(a), head = [1.0, 0.0]})
	A.jump = A.fly
	A.fall = range(4).map(func(i: int): return {bob = 1.5, legs = [[-3, -3], [2, -2]], tuck = false, wing = 0.75 + sin(cyc(i, 4)) * 0.2, head = [0.5, 1.0]})
	A.glide = range(4).map(func(i: int): return {bob = 1.5, lean = 0.08, legs = [[-6, -5], [-3, -5]], tuck = false, wing = 0.3 + sin(cyc(i, 4)) * 0.16, head = [1.5, 0.5]})
	A.charge = range(8).map(func(i: int):
		var a := cyc(i, 8)
		return {bob = 1.0 + sin(a * 2) * 0.8, eye = "angry", tuck = false, wing = 0.6 + sin(a * 2) * 0.3})
	A.cast = range(4).map(func(i: int): return {lean = [0.2, 0.15, 0.08, 0.02][i], bob = 0.5, tuck = i == 3, wing = [-0.6, -0.2, 0.2, 0][i], head = [2.0 - i * 0.5, 0.5], eye = "angry"})
	A.hurt = [{sq = 0.95, lean = -0.2, tuck = false, wing = 1.0, eye = "blink", legs = [[-6, -2], [5, -3]]}]
	return A

func frog_anims(player: bool) -> Dictionary:
	var A := {}
	A.idle = range(10).map(func(i: int):
		var a := cyc(i, 10)
		return {throat = maxf(0.0, sin(a)) * 1.5, sq = 1.0 - sin(a) * 0.025, eye = "blink" if i == 7 else "open"})
	A.crouch = [{sq = 0.86}, {sq = 0.74}]
	A.walk = range(8).map(func(i: int): return {sq = 1.0 + sin(cyc(i, 8) * 2) * 0.06, step = sin(cyc(i, 8)) * 3, lean = 0.05})
	A.run = range(8).map(func(i: int):
		var f := sin(i / 8.0 * PI)
		return {air = f * 0.9, sq = 1.0 + f * 0.06, lean = 0.12})
	A.jump = [{air = 0.6, sq = 1.1, lean = 0.1}, {air = 1.0, sq = 1.06, lean = 0.1}]
	A.fall = [{air = 0.8, sq = 1.0}, {air = 0.6, sq = 1.02, lean = -0.04}]
	A.charge = range(8).map(func(i: int): return {sq = 0.84 + sin(cyc(i, 8) * 2) * 0.05, eye = "happy", throat = 1.5})
	A.cast = range(4).map(func(i: int): return {mouth = [1.0, 1.0, 1.0, 0.5][i], lean = 0.06})
	A.hurt = [{sq = 0.9, air = 0.5, eye = "blink", mouth = 1.0}]
	A.proud = range(8).map(func(i: int): return {air = absf(sin(cyc(i, 8))) * 0.6, eye = "happy"})
	for n in A:
		for f in A[n]: f.player = player
	return A

func sheet(name: String, anims: Dictionary, fn: Callable) -> void:
	var cols := 0
	for n in anims: cols = maxi(cols, anims[n].size())
	var im := Image.create(cols * FW, anims.size() * FH, false, Image.FORMAT_RGBA8)
	var m := {}
	var row := 0
	for n in anims:
		var heads := []
		for i in anims[n].size():
			var g := Rig.new(FW, FH, Vector2(FW / 2.0, FH - 5))
			var hp: Vector2 = fn.call(g, anims[n][i])
			heads.append([roundi(hp.x) - FW / 2, roundi(hp.y) - (FH - 5)])
			im.blit_rect(g.image(), Rect2i(0, 0, FW, FH), Vector2i(i * FW, row * FH))
		m[n] = {row = row, n = anims[n].size(), head = heads}
		row += 1
	im.save_png("res://assets/sprites/%s.png" % name)
	meta[name] = m

func portrait(name: String, poses: Array, fn: Callable) -> void:
	var im := Image.create(poses.size() * 144, 144, false, Image.FORMAT_RGBA8)
	var heads := []
	for i in poses.size():
		var g := Rig.new(144, 144, Vector2(66, 136))
		g.k = 2.5; g.thick = 1.4
		var hp: Vector2 = fn.call(g, poses[i])
		heads.append([roundi(hp.x) - 66, roundi(hp.y) - 136])
		im.blit_rect(g.image(), Rect2i(0, 0, 144, 144), Vector2i(i * 144, 0))
	im.save_png("res://assets/sprites/%s_big.png" % name)
	meta[name + "_big"] = {n = poses.size(), head = heads}

func characters() -> void:
	var ma := mitu_anims(); var ga := gugu_anims(); var fa := frog_anims(true)
	sheet("mitu", ma, Chars.mitu)
	sheet("gugu", ga, Chars.gugu)
	sheet("broscoi", fa, Chars.frog)
	sheet("broasca", frog_anims(false), Chars.frog)
	portrait("mitu", ma.idle + ma.charge + ma.blast, Chars.mitu)
	portrait("gugu", ga.idle + ga.fly, Chars.gugu)
	portrait("broscoi", fa.idle + fa.jump + fa.charge, Chars.frog)
	var f := FileAccess.open("res://assets/sprites/meta.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(meta))
