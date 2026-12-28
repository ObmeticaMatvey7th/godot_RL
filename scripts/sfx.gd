extends Node
## Автозагрузка Sfx: синтезированные звуки (assets/audio) и музыка с плавным переходом
var lib := {}
var pl: Array[AudioStreamPlayer] = []
var p3: Array[AudioStreamPlayer3D] = []
var i2 := 0
var i3 := 0
var mus: Array[AudioStreamPlayer] = []
var cur := 0
var combat := false
var last := {}
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for f in DirAccess.get_files_at("res://assets/audio"):
		var n := f.trim_suffix(".remap"); if n.ends_with(".res"): lib[n.get_basename()] = load("res://assets/audio/" + n)
	for i in 14: var a := AudioStreamPlayer.new(); add_child(a); pl.append(a)
	for i in 22: var a := AudioStreamPlayer3D.new(); a.unit_size = 14.0; a.max_distance = 60.0; a.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE; add_child(a); p3.append(a)
	for i in 2: var a := AudioStreamPlayer.new(); a.volume_db = -60; add_child(a); mus.append(a)
func _ok(n: String) -> bool:
	var t := Time.get_ticks_msec(); if t - last.get(n, -999) < 35 or not lib.has(n) or DisplayServer.get_name() == "headless": return false
	last[n] = t; return true
func vol() -> float: return linear_to_db(maxf(float(G.meta.vol), 0.0001))
func play(n: String, db := 0.0) -> void:
	if not _ok(n): return
	var a := pl[i2]; i2 = (i2 + 1) % pl.size(); a.stream = lib[n]; a.volume_db = db + vol() - 3.0; a.pitch_scale = randf_range(0.94, 1.06); a.play()
func at(n: String, p: Vector3, db := 0.0) -> void:
	if not _ok(n): return
	var a := p3[i3]; i3 = (i3 + 1) % p3.size(); a.stream = lib[n]; a.volume_db = db + vol(); a.pitch_scale = randf_range(0.88, 1.12); a.global_position = p; a.play()
func music(i: int) -> void:
	var s: String = ["mus_grove","mus_city","mus_crypt","mus_boss","mus_menu"][i]
	if not lib.has(s): return
	cur = 1 - cur; mus[cur].stream = lib[s]; mus[cur].volume_db = -50; mus[cur].play()
func _process(dt: float) -> void:
	var v := linear_to_db(maxf(float(G.meta.music) * 0.55, 0.0001))
	for i in 2: mus[i].volume_db = move_toward(mus[i].volume_db, v if i == cur else -60.0, dt * (24.0 if i == cur else 18.0)); if i != cur and mus[i].volume_db <= -59.0 and mus[i].playing: mus[i].stop()
