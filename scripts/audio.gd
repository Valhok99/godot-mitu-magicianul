extends Node
## Sunete și muzică (autoload).
var muted := false: set = _set_muted
var _pool: Array[AudioStreamPlayer] = []
var _music: AudioStreamPlayer
var _cache := {}
var _song := ""
var _last := {}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in 14:
		var p := AudioStreamPlayer.new(); add_child(p); _pool.append(p)
	_music = AudioStreamPlayer.new(); _music.volume_db = -3.0; add_child(_music)

func _stream(n: String) -> AudioStream:
	if not _cache.has(n): _cache[n] = load("res://assets/audio/%s.wav" % n)
	return _cache[n]

func play(n: String) -> void:
	if muted: return
	var now := Time.get_ticks_msec()
	if now - int(_last.get(n, -999)) < 25: return
	_last[n] = now
	for p in _pool:
		if not p.playing:
			p.stream = _stream(n)
			p.pitch_scale = randf_range(0.96, 1.04) if n in ["coin", "stomp", "step", "petal", "buzz", "feather", "magic", "poof", "ribbit"] else 1.0
			p.play(); return

func music(n: String) -> void:
	if n == _song: return
	_song = n
	if n == "": _music.stop(); return
	var s := _stream(n) as AudioStreamWAV
	s.loop_mode = AudioStreamWAV.LOOP_FORWARD; s.loop_begin = 0; s.loop_end = int(s.get_length() * s.mix_rate)
	_music.stream = s
	if not muted: _music.play()

func duck(on: bool) -> void:
	_music.stream_paused = on

func _set_muted(v: bool) -> void:
	muted = v
	if v: _music.stop()
	elif _song != "": _music.play()
