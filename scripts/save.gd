extends Node
## Puncte, record, accesorii, setări (autoload). Se salvează în user://mitu.cfg
const Lang := preload("res://scripts/lang.gd")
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
const SET_DEF := {"muzica": 8, "efecte": 8, "lumina": 100, "dificultate": 1, "tremur": true, "comenzi": true}
var opt := SET_DEF.duplicate()     # setările; "limba" vine după limba sistemului
var story_seen := false            # povestea de început a fost văzută
var enabled := true    # testele îl opresc, ca să nu strice salvarea

func _ready() -> void:
	opt.limba = Lang.system(); _load(); apply()

func _load() -> void:
	var c := ConfigFile.new()
	if c.load(PATH) != OK: return
	bank = c.get_value("joc", "puncte", 0); wallet = c.get_value("joc", "portofel", bank); best = c.get_value("joc", "record", 0)
	frog_owned = c.get_value("joc", "broscoi", false)
	if frog_owned: p1_kind = c.get_value("joc", "personaj", "cat")
	for k in acc:
		var i: int = c.get_value("accesorii", k, 0)
		if i >= 0 and i < ACC[k].size() and unlocked(k, i): acc[k] = i
	for k in opt: opt[k] = c.get_value("setari", k, opt[k])
	opt.limba = clampi(opt.limba, 0, Lang.NAMES.size() - 1)
	story_seen = c.get_value("joc", "poveste", false)
	Missions.count = c.get_value("misiuni", "contoare", {}); Missions.done = c.get_value("misiuni", "gata", {}); Missions.got = c.get_value("misiuni", "primit", {})

## setările intră în vigoare imediat
func apply() -> void:
	Lang.lang = opt.limba; Audio.volumes(opt.muzica, opt.efecte)

## valorile inițiale; limba rămâne
func defaults() -> void:
	for k in SET_DEF: opt[k] = SET_DEF[k]
	apply(); store()

## șterge punctele, recordul, accesoriile și misiunile (broscoiul cumpărat rămâne al tău)
func reset_progress() -> void:
	bank = 0; wallet = 0; best = 0; new_unlocks.clear(); acc = {"cat": 0, "pigeon": 0, "frog": 0}
	Missions.reset(); store()

func unlocked(k: String, i: int) -> bool:
	return (k != "frog" or frog_owned) and ACC[k][i][1] <= bank

func store() -> void:
	if not enabled: return
	var c := ConfigFile.new()
	c.set_value("joc", "puncte", bank); c.set_value("joc", "portofel", wallet); c.set_value("joc", "record", best)
	c.set_value("joc", "broscoi", frog_owned); c.set_value("joc", "personaj", p1_kind)
	for k in acc: c.set_value("accesorii", k, acc[k])
	for k in opt: c.set_value("setari", k, opt[k])
	c.set_value("joc", "poveste", story_seen)
	c.set_value("misiuni", "contoare", Missions.count); c.set_value("misiuni", "gata", Missions.done); c.set_value("misiuni", "primit", Missions.got)
	c.save(PATH)

## la final de joc, scorul se adaugă la punctele strânse
func bank_score(score: int) -> void: best = maxi(best, score); add_points(score); store()
func add_points(n: int) -> void:
	var before := bank
	bank += n; wallet += n; new_unlocks.clear()
	for k in ACC:
		if k == "frog" and not frog_owned: continue
		for a in ACC[k]: if a[1] > before and a[1] <= bank: new_unlocks.append(Lang.t(NAMES[k]) + ": " + Lang.t(a[0]))
