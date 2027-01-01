extends SceneTree
## Creează sunetele chiptune din assets/audio. Aceleași note ca în jocul original,
## plus armonie și tobe ușoare la muzică. Rulare: godot --headless --path godot -s tools/gen_audio.gd
## Doar câteva: ... -s tools/gen_audio.gd -- jump music_calm
const R := 44100
var buf: PackedFloat32Array

func tone(f: float, d: float, type := "sq", vol := 0.06, slide := 0.0, at := 0.0) -> void:
	var n := int((d + 0.01) * R); var o := int(at * R)
	if buf.size() < o + n: buf.resize(o + n)
	var f1 := maxf(30.0, f + slide); var ph := 0.0
	for i in n:
		var t := float(i) / R; var u := minf(1.0, t / d)
		var fr := f * pow(f1 / f, u) if slide != 0.0 else f
		ph += fr / R
		var p := fposmod(ph, 1.0); var s := 0.0
		match type:
			"sq": s = clampf(sin(p * TAU) * 6.0, -1, 1)
			"pl": s = 1.0 if p < 0.25 else -0.33
			"tri": s = 1.0 - 4.0 * absf(p - 0.5)
			"saw": s = 2.0 * p - 1.0
			"noise": s = randf() * 2.0 - 1.0
		buf[o + i] += s * vol * pow(0.0001 / vol, u) * minf(1.0, t / 0.002)

func seq(notes: Array, step: float, type := "sq", vol := 0.06, ln := 0.15) -> void:
	for i in notes.size(): tone(notes[i], ln, type, vol, 0, i * step)

func want(name: String) -> bool: return OS.get_cmdline_user_args().is_empty() or name in OS.get_cmdline_user_args()
func save(name: String, gain := 4.0) -> void:
	if not want(name): buf = PackedFloat32Array(); return
	var b := PackedByteArray(); b.resize(buf.size() * 2)
	for i in buf.size(): b.encode_s16(i * 2, int(clampf(buf[i] * gain, -0.98, 0.98) * 32767))
	var w := AudioStreamWAV.new(); w.format = AudioStreamWAV.FORMAT_16_BITS; w.mix_rate = R; w.data = b
	w.save_to_wav("res://assets/audio/%s.wav" % name)
	buf = PackedFloat32Array()

func midi(m: float) -> float: return 440.0 * pow(2.0, (m - 69.0) / 12.0)

func song(name: String, bpm: float, mel: Array, bass: Array, minor: bool) -> void:
	if not want(name): return
	var st := 60.0 / bpm / 2.0
	for rep in 2:
		for i in 32:
			var at := (rep * 32 + i) * st
			if mel[i]:
				tone(midi(mel[i]), st * 0.95, "sq" if rep == 0 else "pl", 0.02, 0, at)
				if rep == 1: tone(midi(mel[i] - (3 if minor else 4) if i % 4 == 0 else mel[i] - 12), st * 0.8, "tri", 0.018, 0, at)
			if i % 4 == 0: tone(midi(bass[i / 4]), st * 3.5, "tri", 0.05, 0, at)
			if i % 4 == 2: tone(midi(bass[i / 4] + 12), st * 1.6, "tri", 0.026, 0, at)
			var ch := [0, 7, 12, 15 if minor else 16]
			tone(midi(bass[i / 4] + 12 + ch[i % 4]), st * 0.7, "pl", 0.0065, 0, at)
			if i % 2 == 1: tone(8000, 0.03, "noise", 0.007, 0, at)
			if i % 8 == 0: tone(120, 0.12, "tri", 0.07, -85, at)
			if i % 8 == 4: tone(200, 0.09, "noise", 0.016, 0, at)
	buf.resize(int(64 * st * R))
	save(name, 5.0)

func _init() -> void:
	tone(320, 0.14, "sq", 0.05, 420); save("jump")
	tone(520, 0.06, "tri", 0.06, 300); tone(620, 0.06, "tri", 0.04, 300, 0.05); save("flap")
	tone(330, 0.1, "tri", 0.07, -40); tone(300, 0.16, "tri", 0.07, -40, 0.12); save("coo")
	tone(1200, 0.12, "tri", 0.05, -500); save("feather")
	seq([1319, 1760, 2093], 0.04, "sq", 0.04, 0.08); save("charged")
	tone(1400, 0.55, "saw", 0.045, -900); tone(2100, 0.5, "sq", 0.025, -1200, 0.02); tone(90, 0.5, "saw", 0.07, -30); save("laser")
	tone(1800, 0.05, "sq", 0.015); save("buzz")
	seq([523, 659, 784, 1047, 1319, 1568], 0.05, "tri", 0.07, 0.12); seq([784, 1047], 0.12, "sq", 0.03, 0.15); save("super_mitu")
	tone(2000, 0.05, "tri", 0.02, 300); save("petal")
	tone(180, 0.03, "tri", 0.05, -60); save("step")
	tone(500, 0.08, "sq", 0.04, 600); tone(300, 0.06, "sq", 0.04, -100, 0.1); save("tongue")
	seq([196, 262, 330, 392, 523], 0.06, "sq", 0.06, 0.12); save("super_frog")
	tone(900, 0.05, "sq", 0.02, 800); save("zap")
	seq([392, 523, 659, 784, 1047, 1319], 0.05, "sq", 0.05, 0.1); tone(330, 0.12, "tri", 0.08, -40, 0.35); tone(300, 0.2, "tri", 0.08, -40, 0.48); save("super_gugu")
	tone(2600, 0.06, "sq", 0.05, -2200); tone(110, 0.6, "saw", 0.12, -60); tone(70, 0.7, "tri", 0.15, -30, 0.05); tone(100, 0.5, "noise", 0.05); save("thunder")
	seq([1047, 1319], 0.07, "tri", 0.06, 0.1); save("yay")
	tone(988, 0.07, "sq", 0.05); tone(1319, 0.22, "sq", 0.05, 0, 0.07); save("coin")
	tone(220, 0.14, "sq", 0.08, -160); save("stomp")
	tone(420, 0.3, "saw", 0.06, -320); save("hurt")
	tone(130, 0.08, "tri", 0.14); save("bump")
	seq([1047, 1397, 1760], 0.035, "tri", 0.08, 0.09); save("magic")
	tone(900, 0.12, "tri", 0.06, -600); save("poof")
	tone(700, 0.3, "tri", 0.09, -600); tone(700, 0.22, "noise", 0.03); save("splash")
	tone(160, 0.05, "sq", 0.025, 60); tone(170, 0.05, "sq", 0.025, 60, 0.08); save("ribbit")
	tone(200, 0.35, "saw", 0.05, -120); tone(200, 0.3, "noise", 0.025); save("fire")
	tone(110, 0.6, "saw", 0.08, -50); save("roar")
	tone(300, 0.1, "sq", 0.08, -200); save("dhit")
	tone(1800, 0.06, "sq", 0.04, -900); tone(420, 0.05, "tri", 0.05, -120); save("clank")
	tone(900, 0.05, "sq", 0.03, 800); tone(160, 0.12, "sq", 0.06, -80); tone(200, 0.1, "noise", 0.03); save("crack")
	tone(660, 0.08, "sq", 0.05, 500); tone(990, 0.1, "tri", 0.05, 400, 0.05); save("double")
	tone(90, 0.9, "saw", 0.12, -60); tone(60, 1.2, "tri", 0.15, -30, 0.1); tone(90, 0.8, "noise", 0.06); save("boom")
	seq([523, 659, 784, 1047], 0.07, "sq", 0.05, 0.12); save("heart")
	seq([523, 659, 784, 1047, 784, 1047, 1319], 0.11, "sq", 0.05, 0.16); save("clear")
	seq([392, 330, 262, 196], 0.2, "tri", 0.12, 0.25); save("over")
	seq([659, 784, 1047, 1319], 0.08, "sq", 0.05, 0.12); save("start")
	# dușmanii, călătoriile, cursa, duelul și ghicitorile
	tone(1500, 0.05, "tri", 0.05, 500); save("shield")
	tone(1900, 0.06, "sq", 0.03, 500); tone(2300, 0.06, "sq", 0.03, 400, 0.08); save("bat")
	tone(700, 0.08, "sq", 0.05, -300); tone(420, 0.12, "sq", 0.05, -200, 0.08); save("steal")
	tone(67, 0.25, "tri", 0.1, -15); tone(80, 0.22, "noise", 0.012); save("rumble")
	tone(900, 0.06, "sq", 0.04, 300); tone(1100, 0.06, "sq", 0.04, 300, 0.09); save("monkey")
	tone(500, 0.1, "tri", 0.06, 400); save("throw")
	tone(260, 0.12, "saw", 0.035, 200); save("aim")
	tone(700, 0.08, "saw", 0.045, -450); save("sting")
	tone(200, 0.05, "sq", 0.03, 30); tone(120, 0.05, "tri", 0.05); save("gate")
	tone(1500, 0.3, "sq", 0.02, 500); tone(3000, 0.3, "noise", 0.008); save("fuse")
	tone(150, 0.12, "tri", 0.1, -60); save("drop")
	tone(420, 0.04, "tri", 0.05, 200); save("flop")
	tone(660, 0.08, "sq", 0.05); save("tick")
	tone(990, 0.08, "sq", 0.05); save("tick2")
	for k in 3: tone(660 + k * 220, 0.1, "tri", 0.07, 120); tone(990 + k * 330, 0.14, "tri", 0.05, 0, 0.06); save("star%d" % (k + 1))
	song("music_main", 150, [72,0,76,79, 77,76,74,0, 72,74,76,72, 74,0,67,0, 72,0,76,79, 81,79,77,76, 74,76,77,74, 72,0,0,0], [48,53,48,55,48,53,55,48], false)
	song("music_boss", 170, [69,0,72,76, 75,0,72,0, 69,72,71,69, 68,0,64,0, 69,0,72,76, 77,76,74,72, 71,72,74,71, 69,0,64,0], [45,45,41,40,45,45,41,40], true)
	# melodiile din povești
	song("music_calm", 100, [72,0,0,76, 79,0,76,0, 77,0,0,74, 72,0,0,0, 69,0,72,0, 76,0,74,0, 72,0,71,0, 72,0,0,0], [48,45,41,43,48,45,43,48], false)
	song("music_sad", 88, [69,0,0,72, 71,0,69,0, 67,0,0,64, 65,0,0,0, 64,0,65,0, 67,0,69,0, 71,0,68,0, 69,0,0,0], [45,45,41,41,43,43,40,40], true)
	song("music_party", 168, [76,79,84,79, 76,79,84,0, 77,81,84,81, 77,0,74,0, 76,79,84,79, 88,86,84,81, 79,81,83,79, 84,0,0,0], [48,48,53,53,55,55,48,48], false)
	song("music_riddle", 104, [64,0,65,68, 0,69,68,65, 64,0,0,0, 60,62,64,0, 64,0,65,68, 71,0,69,68, 65,68,65,64, 64,0,0,0], [40,40,41,40,40,43,41,40], true)
	song("music_goana", 200, [76,76,0,76, 79,0,76,0, 74,74,0,74, 77,0,74,0, 72,72,0,72, 76,0,79,0, 81,80,79,78, 77,76,75,74], [45,45,43,43,41,41,40,40], true)
	song("music_gondola", 210, [76,0,79,76, 0,79,84,0, 83,81,79,0, 77,0,74,0, 74,0,77,74, 0,77,83,0, 81,79,77,0, 76,0,72,0], [48,43,48,43,43,50,43,48], false)
	song("music_strut", 196, [67,67,0,72, 0,67,76,0, 74,72,0,74, 0,72,67,0, 65,65,0,69, 0,72,77,0, 76,74,72,74, 72,0,67,0], [48,48,55,48,41,41,43,48], false)
	song("music_zmeu", 138, [79,0,81,84, 86,0,84,81, 79,0,76,0, 74,76,79,0, 81,0,84,86, 88,0,86,84, 81,79,76,74, 72,0,0,0], [48,45,48,43,45,41,43,48], false)
	quit()
