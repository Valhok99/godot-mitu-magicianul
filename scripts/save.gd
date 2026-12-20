extends Node
## Puncte, record, accesorii (autoload). Se salvează în user://mitu.cfg
const PATH := "user://mitu.cfg"
## Broscoiul se va cumpăra dintr-un magazin care încă nu există; până atunci rămâne blocat.
## Pune true ca să poată fi cumpărat cu puncte (tasta C).
const FROG_FOR_POINTS := false
const FROG_PRICE := 1000
const NAMES := {"cat": "MIȚU", "pigeon": "GUGU", "frog": "BROSCOI"}
const ACC := {
	"cat": [["FĂRĂ ACCESORIU", 0], ["OCHELARI DE SOARE", 500], ["FUNDIȚĂ ROZ", 1500], ["EȘARFĂ DE IARNĂ", 3000], ["COROANĂ DE AUR", 6000]],
	"pigeon": [["FĂRĂ ACCESORIU", 0], ["ȘAPCĂ ROȘIE", 500], ["PAPION ALBASTRU", 1500], ["OCHELARI DE AVIATOR", 3000], ["COROANĂ DE AUR", 6000]],
	"frog": [["FĂRĂ ACCESORIU", 0], ["COIF DE VIKING", 800], ["PĂLĂRIE DE PIRAT", 2000], ["NUFĂR PE CAP", 4000], ["COROANĂ DE AUR", 8000]],
}
var bank := 0          # toate punctele strânse vreodată (deblochează accesorii)
var wallet := 0        # punctele de cheltuit
var best := 0
var frog_owned := false
var p1_kind := "cat"
var acc := {"cat": 0, "pigeon": 0, "frog": 0}
var new_unlocks: Array[String] = []
var enabled := true    # testele îl opresc, ca să nu strice salvarea

func _ready() -> void:
	var c := ConfigFile.new()
	if c.load(PATH) != OK: return
	bank = c.get_value("joc", "puncte", 0); wallet = c.get_value("joc", "portofel", bank); best = c.get_value("joc", "record", 0)
	frog_owned = c.get_value("joc", "broscoi", false)
	if frog_owned: p1_kind = c.get_value("joc", "personaj", "cat")
	for k in acc:
		var i: int = c.get_value("accesorii", k, 0)
		if i >= 0 and i < ACC[k].size() and unlocked(k, i): acc[k] = i

func unlocked(k: String, i: int) -> bool:
	return (k != "frog" or frog_owned) and ACC[k][i][1] <= bank

func store() -> void:
	if not enabled: return
	var c := ConfigFile.new()
	c.set_value("joc", "puncte", bank); c.set_value("joc", "portofel", wallet); c.set_value("joc", "record", best)
	c.set_value("joc", "broscoi", frog_owned); c.set_value("joc", "personaj", p1_kind)
	for k in acc: c.set_value("accesorii", k, acc[k])
	c.save(PATH)

## la final de joc, scorul se adaugă la punctele strânse
func bank_score(score: int) -> void:
	var before := bank
	best = maxi(best, score); bank += score; wallet += score; new_unlocks.clear()
	for k in ACC:
		if k == "frog" and not frog_owned: continue
		for a in ACC[k]: if a[1] > before and a[1] <= bank: new_unlocks.append(NAMES[k] + ": " + a[0])
	store()
