extends RefCounted
## Limbile jocului. Textele sunt scrise în română; cheia unei traduceri e textul românesc.
const NAMES := ["ROMÂNĂ", "ENGLISH", "ITALIANO"]
const DICT := [null, preload("res://assets/lang/en.json"), preload("res://assets/lang/it.json")]
static var lang := 0     # 0 română, 1 engleză, 2 italiană

## traduce un text întreg; spațiile de la margini rămân ("SCOR " → "SCORE ")
static func t(s: String) -> String:
	if lang == 0 or s == "": return s
	var k := s.strip_edges(); var d: Dictionary = DICT[lang].data
	return s.replace(k, d[k.to_upper()]) if d.has(k.to_upper()) else s

## text compus din bucăți traduse separat: join(["SCOR ", 120, "   RECORD ", 900])
static func join(parts: Array) -> String:
	var r := ""
	for p in parts: r += t(p) if p is String else str(p)
	return r

## limba sistemului (sau a browserului): italiană, engleză, altfel română
static func system() -> int:
	return {"en": 1, "it": 2}.get(OS.get_locale_language(), 0)
