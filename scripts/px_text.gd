extends RefCounted
## Text cu fontul pixel propriu (A-Z, cifre, diacritice), cu contur. Textul e tradus în limba aleasă.
const ORDER := "!+,-./0123456789:<>?ABCDEFGHIJKLMNOPQRSTUVWXYZĂÂÎȘȚÀÈÉÌÒÙ'%()"
const FONT := preload("res://assets/sprites/font.png")
const Lang := preload("res://scripts/lang.gd")
const INK := Color("2b1d2e")

static func width(s: String, sc := 1.0) -> float: return (Lang.t(s).length() * 6 - 1) * sc

static func draw(ci: CanvasItem, text: String, x: float, y: float, sc := 1.0, col := Color.WHITE, align := 0, edge := INK, top := Color(0, 0, 0, 0)) -> void:
	var s := Lang.t(text).to_upper().replace("Ş", "Ș").replace("Ţ", "Ț")
	if align == 1: x -= floorf(width(s, sc) / 2)
	elif align == 2: x -= width(s, sc)
	for pass_ in 2:
		for i in s.length():
			var n := ORDER.find(s[i])
			if n < 0: continue
			var r := Rect2(x + (i * 6 - 2) * sc, y - 4 * sc, 9 * sc, 18 * sc)
			if pass_ == 0 and sc >= 3: # literele mari primesc un contur subțire, plus umbră
				var e := roundf(sc * 0.5)
				for o in [[-e, 0], [e, 0], [0, -e], [0, e], [-e, -e], [e, -e], [-e, e], [e, e], [0, e * 2], [e, e * 2], [-e, e * 2]]: ci.draw_texture_rect_region(FONT, Rect2(r.position + Vector2(o[0], o[1]), r.size), Rect2(n * 9, 0, 9, 18), edge)
			elif pass_ == 0: ci.draw_texture_rect_region(FONT, r, Rect2(n * 9, 18, 9, 18), edge)
			else:
				ci.draw_texture_rect_region(FONT, r, Rect2(n * 9, 0, 9, 18), col)
				# jumătatea de sus mai deschisă, pentru titluri
				if top.a > 0: ci.draw_texture_rect_region(FONT, Rect2(r.position, Vector2(r.size.x, 7 * sc)), Rect2(n * 9, 0, 9, 7), top)
