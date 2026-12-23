class_name Sfx extends Node
var _s := {}
var _pool: Array[AudioStreamPlayer3D] = []
var _i := 0
var music: AudioStreamPlayer
var wind: AudioStreamPlayer
func _ready() -> void:
	for n in ["swing1", "swing2", "swing_heavy", "clash1", "clash2", "clash3", "parry", "hit1", "hit2", "hit3", "hit_heavy", "guard_break", "dodge", "veil", "azure", "crimson", "step1", "step2", "step3", "thud", "gong", "ui", "quake"]:
		_s[n] = load("res://assets/audio/%s.wav" % n)
	for i in 18:
		var p := AudioStreamPlayer3D.new(); p.unit_size = 14.0; p.max_db = 3.0; p.panning_strength = 0.6; add_child(p); _pool.append(p)
	music = _loop("music", -13.0); wind = _loop("wind", -20.0)
func _loop(n: String, db: float) -> AudioStreamPlayer:
	var a: AudioStreamWAV = load("res://assets/audio/%s.wav" % n)
	a.loop_mode = AudioStreamWAV.LOOP_FORWARD; a.loop_begin = 0; a.loop_end = int(a.get_length() * a.mix_rate)
	var p := AudioStreamPlayer.new(); p.stream = a; p.volume_db = db; add_child(p); p.play(); return p
func play(n: String, at := Vector3.ZERO, pitch := 1.0) -> void:
	Net.put("sfx", [n, at, pitch])
	var p := _pool[_i]; _i = (_i + 1) % _pool.size()
	p.stream = _s[n]; p.position = at + Vector3(0, 1, 0); p.pitch_scale = pitch
	p.volume_db = {step1 = -16.0, step2 = -16.0, step3 = -16.0, swing1 = -7.0, swing2 = -7.0, swing_heavy = -5.0, dodge = -7.0, gong = -3.0}.get(n, -2.0)
	p.play()
