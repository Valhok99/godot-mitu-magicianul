extends RefCounted
## Desenator de pixel art: forme cu umbre în câteva tonuri și contur închis.
## Coordonatele sunt relative la tălpile personajului (y negativ = în sus).

const INK := Color("2b1d2e")
const LIGHT := Vector3(-0.46, -0.68, 0.57)

var w: int
var h: int
var px: PackedColorArray
var org := Vector2.ZERO
var k := 1.0        # mărirea (portretele mari folosesc k > 1)
var sx := 1.0
var sy := 1.0
var lean := 0.0     # înclinare în față
var thick := 1.0    # grosimea liniei dintre piese

func _init(ww: int, hh: int, o: Vector2) -> void:
	w = ww; h = hh; org = o
	px.resize(w * h)
	px.fill(Color(0, 0, 0, 0))

func p(x: float, y: float) -> Vector2:
	return org + Vector2((x - y * lean) * sx, y * sy) * k

func put(x: int, y: int, c: Color) -> void:
	if x >= 0 and y >= 0 and x < w and y < h: px[y * w + x] = c

func at(x: int, y: int) -> Color:
	if x >= 0 and y >= 0 and x < w and y < h: return px[y * w + x]
	return Color(0, 0, 0, 0)

static func ramp(a: Array) -> Array:
	return a.map(func(s): return (Color(s) if s is String else s))

static func tone(r: Array, l: float) -> Color:
	var n := r.size()
	if n == 1: return r[0]
	if n == 2: return r[1] if l > 0.25 else r[0]
	if n == 3: return r[0] if l < 0.12 else (r[1] if l < 0.84 else r[2])
	return r[0] if l < -0.08 else (r[1] if l < 0.3 else (r[2] if l < 0.86 else r[3]))

## elipsă cu umbră de sferă; sep = linie închisă peste ce era dedesubt
func ell(x: float, y: float, rx: float, ry: float, r: Array, sep := true, rot := 0.0) -> void:
	var c := p(x, y)
	rx *= k * sx; ry *= k * sy
	var m := maxf(rx, ry) + thick + 1
	var cr := cos(-rot); var sr := sin(-rot)
	var edge: Color = r[0].darkened(0.42)
	for yy in range(floori(c.y - m), ceili(c.y + m) + 1):
		for xx in range(floori(c.x - m), ceili(c.x + m) + 1):
			var d := Vector2(xx + 0.5 - c.x, yy + 0.5 - c.y)
			var q := Vector2(d.x * cr - d.y * sr, d.x * sr + d.y * cr)
			var u := q.x / rx; var v := q.y / ry
			var s := u * u + v * v
			if s <= 1.0:
				var nx := d.x / maxf(rx, 0.1); var ny := d.y / maxf(ry, 0.1)
				put(xx, yy, tone(r, nx * LIGHT.x + ny * LIGHT.y + sqrt(1.0 - s) * LIGHT.z))
			elif sep and at(xx, yy).a > 0.5:
				var u2 := q.x / (rx + thick); var v2 := q.y / (ry + thick)
				if u2 * u2 + v2 * v2 <= 1.0: put(xx, yy, edge)

## capsulă care se subțiază de la a la b
func limb(ax: float, ay: float, bx: float, by: float, ra: float, rb: float, r: Array, sep := true) -> void:
	var a := p(ax, ay); var b := p(bx, by)
	ra *= k; rb *= k
	var m := maxf(ra, rb) + thick + 1
	var ab := b - a
	var l2 := maxf(ab.length_squared(), 0.001)
	var edge: Color = r[0].darkened(0.42)
	for yy in range(floori(minf(a.y, b.y) - m), ceili(maxf(a.y, b.y) + m) + 1):
		for xx in range(floori(minf(a.x, b.x) - m), ceili(maxf(a.x, b.x) + m) + 1):
			var q := Vector2(xx + 0.5, yy + 0.5)
			var t := clampf((q - a).dot(ab) / l2, 0.0, 1.0)
			var d := q - (a + ab * t)
			var rr := lerpf(ra, rb, t)
			var dl := d.length()
			if dl <= rr:
				var n := d / rr
				put(xx, yy, tone(r, n.x * LIGHT.x + n.y * LIGHT.y + sqrt(maxf(0.0, 1.0 - n.length_squared())) * LIGHT.z))
			elif sep and dl <= rr + thick and at(xx, yy).a > 0.5: put(xx, yy, edge)

func chain(pts: Array, r: Array, sep := true) -> void:
	# pts: [x, y, rază]; mai întâi liniile, apoi umplerea, ca să nu rămână cusături
	if sep:
		for i in pts.size() - 1: _limb_edge(pts[i], pts[i + 1], r[0].darkened(0.42))
	for i in pts.size() - 1:
		limb(pts[i][0], pts[i][1], pts[i + 1][0], pts[i + 1][1], pts[i][2], pts[i + 1][2], r, false)

func _limb_edge(a0: Array, b0: Array, col: Color) -> void:
	var a := p(a0[0], a0[1]); var b := p(b0[0], b0[1])
	var ra: float = a0[2] * k + thick; var rb: float = b0[2] * k + thick
	var m := maxf(ra, rb) + 1
	var ab := b - a
	var l2 := maxf(ab.length_squared(), 0.001)
	for yy in range(floori(minf(a.y, b.y) - m), ceili(maxf(a.y, b.y) + m) + 1):
		for xx in range(floori(minf(a.x, b.x) - m), ceili(maxf(a.x, b.x) + m) + 1):
			var q := Vector2(xx + 0.5, yy + 0.5)
			var t := clampf((q - a).dot(ab) / l2, 0.0, 1.0)
			if (q - (a + ab * t)).length() <= lerpf(ra, rb, t) and at(xx, yy).a > 0.5: put(xx, yy, col)

## poligon umbrit ca un cilindru pe fiecare rând
func poly(pts: Array, r: Array, sep := true, flat := -9.0) -> void:
	var v: Array = pts.map(func(q): return p(q[0], q[1]))
	var y0 := 1e9; var y1 := -1e9
	for q in v: y0 = minf(y0, q.y); y1 = maxf(y1, q.y)
	var edge: Color = r[0].darkened(0.42)
	var rows := {}
	for yy in range(floori(y0), ceili(y1) + 1):
		var yc := yy + 0.5
		var xs: Array = []
		for i in v.size():
			var a: Vector2 = v[i]; var b: Vector2 = v[(i + 1) % v.size()]
			if (a.y <= yc and b.y > yc) or (b.y <= yc and a.y > yc): xs.append(a.x + (yc - a.y) / (b.y - a.y) * (b.x - a.x))
		xs.sort()
		rows[yy] = xs
	if sep:
		for yy in rows:
			for i in range(0, rows[yy].size() - 1, 2):
				for xx in range(roundi(rows[yy][i]), roundi(rows[yy][i + 1])):
					for o in [[-1, 0], [1, 0], [0, -1], [0, 1]]:
						if at(xx + o[0], yy + o[1]).a > 0.5: put(xx + o[0], yy + o[1], edge)
	for yy in rows:
		for i in range(0, rows[yy].size() - 1, 2):
			var a := roundi(rows[yy][i]); var b := roundi(rows[yy][i + 1])
			for xx in range(a, b):
				var u := (xx + 0.5 - a) / maxf(1.0, b - a) * 2.0 - 1.0
				var l := flat if flat > -5.0 else u * LIGHT.x * 1.3 + sqrt(maxf(0.0, 1.0 - u * u)) * 0.62
				put(xx, yy, tone(r, l))

func line(ax: float, ay: float, bx: float, by: float, c: Color, th := 1.0) -> void:
	var a := p(ax, ay); var b := p(bx, by)
	var n := maxi(1, ceili(maxf(absf(b.x - a.x), absf(b.y - a.y))))
	var t := maxi(1, roundi(th * k))
	for i in n + 1:
		var q := a.lerp(b, float(i) / n)
		for j in t:
			for jj in t: put(floori(q.x - t * 0.5 + 0.5) + j, floori(q.y - t * 0.5 + 0.5) + jj, c)

func dot(x: float, y: float, ww: float, hh: float, c: Color) -> void:
	var a := p(x, y)
	for j in maxi(1, roundi(hh * k)):
		for i in maxi(1, roundi(ww * k)): put(floori(a.x) + i, floori(a.y) + j, c)

func star(x: float, y: float, r: float, c := Color("ffd93d"), core := Color("fff6c0")) -> void:
	var o := p(x, y)
	r *= k
	for yy in range(floori(o.y - r), ceili(o.y + r) + 1):
		for xx in range(floori(o.x - r), ceili(o.x + r) + 1):
			var d := Vector2(xx + 0.5, yy + 0.5) - o
			var a := atan2(d.x, -d.y)
			var seg := TAU / 5.0
			a = absf(fposmod(a + seg / 2, seg) - seg / 2) / (seg / 2)
			if d.length() <= lerpf(r, r * 0.45, a): put(xx, yy, core if d.length() < r * 0.38 else c)

func outline(c := INK) -> void:
	var src := px.duplicate()
	for y in h:
		for x in w:
			if src[y * w + x].a > 0.5: continue
			if (x > 0 and src[y * w + x - 1].a > 0.5) or (x < w - 1 and src[y * w + x + 1].a > 0.5) \
			or (y > 0 and src[(y - 1) * w + x].a > 0.5) or (y < h - 1 and src[(y + 1) * w + x].a > 0.5):
				px[y * w + x] = c

func image() -> Image:
	var im := Image.create(w, h, false, Image.FORMAT_RGBA8)
	for y in h:
		for x in w: im.set_pixel(x, y, px[y * w + x])
	return im
