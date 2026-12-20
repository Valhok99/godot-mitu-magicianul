extends RefCounted
## Desenează personajele din foile de sprite-uri, cu accesorii.
const KIND := {"cat": "mitu", "pigeon": "gugu", "frog": "broscoi", "enemy": "broasca"}
const ROW := {"cat": 0, "pigeon": 1, "frog": 2}
const ACC := preload("res://assets/sprites/acc.png")
const ACCB := preload("res://assets/sprites/acc_big.png")
const TEX := {
	"mitu": preload("res://assets/sprites/mitu.png"), "gugu": preload("res://assets/sprites/gugu.png"),
	"broscoi": preload("res://assets/sprites/broscoi.png"), "broasca": preload("res://assets/sprites/broasca.png"),
	"mitu_big": preload("res://assets/sprites/mitu_big.png"), "gugu_big": preload("res://assets/sprites/gugu_big.png"), "broscoi_big": preload("res://assets/sprites/broscoi_big.png")}
static var META: Dictionary = load("res://assets/sprites/meta.json").data

static func count(kind: String, anim: String) -> int: return int(META[KIND[kind]][anim].n)

## feet = poziția tălpilor
static func draw(ci: CanvasItem, kind: String, anim: String, frame: float, feet: Vector2, face := 1, scale := Vector2.ONE, rot := 0.0, mod := Color.WHITE, acc := 0) -> void:
	var n: String = KIND[kind]; var a: Dictionary = META[n][anim]; var f := posmod(int(frame), int(a.n))
	ci.draw_set_transform(feet, rot, Vector2(face * scale.x, scale.y))
	ci.draw_texture_rect_region(TEX[n], Rect2(-32, -59, 64, 64), Rect2(f * 64, a.row * 64, 64, 64), mod)
	if acc > 0:
		var h: Array = a.head[f]
		ci.draw_texture_rect_region(ACC, Rect2(h[0] - 32, h[1] - 32, 64, 64), Rect2((acc - 1) * 64, ROW[kind] * 64, 64, 64), mod)
	ci.draw_set_transform(Vector2.ZERO)

static func big(ci: CanvasItem, kind: String, frame: int, feet: Vector2, face := 1, mod := Color.WHITE, acc := 0, sc := 1.0) -> void:
	var n: String = KIND[kind] + "_big"; var a: Dictionary = META[n]; var f := posmod(frame, int(a.n))
	ci.draw_set_transform(feet, 0, Vector2(face, 1) * sc)
	ci.draw_texture_rect_region(TEX[n], Rect2(-66, -136, 144, 144), Rect2(f * 144, 0, 144, 144), mod)
	if acc > 0:
		var h: Array = a.head[f]
		ci.draw_texture_rect_region(ACCB, Rect2(h[0] - 72, h[1] - 72, 144, 144), Rect2((acc - 1) * 144, ROW[kind] * 144, 144, 144), mod)
	ci.draw_set_transform(Vector2.ZERO)
