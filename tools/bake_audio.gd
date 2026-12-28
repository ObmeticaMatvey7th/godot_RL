extends SceneTree
## Синтез звуков и музыки: godot --headless --path . -s tools/bake_audio.gd
const SR := 22050
var jobs: Array = []
var out: Array = []
func _init() -> void: run.call_deferred()
## p: dur, f0, f1, tone, noise, lp0, lp1, decay, [обертоны], drive
static func syn(p: Dictionary) -> PackedFloat32Array:
	var r := RandomNumberGenerator.new(); r.seed = 5; var n := int(p.dur * SR); var o := PackedFloat32Array(); o.resize(n); var ph := 0.0; var lp := 0.0; var lp2 := 0.0; var hp := 0.0; var hs: Array = p.get("h", [1.0]); var at: float = p.get("at", 0.003)
	for i in n:
		var t := float(i) / n; var s := float(i) / SR; var f: float = p.f0 * pow(p.f1 / p.f0, t); ph += f / SR; var v := 0.0
		for k in hs.size(): v += sin(TAU * ph * hs[k]) / (k + 1.0)
		var c: float = p.lp0 * pow(p.lp1 / p.lp0, t); var a := 1.0 - exp(-TAU * c / SR); lp += (r.randf_range(-1, 1) - lp) * a; lp2 += (lp - lp2) * a; hp += (lp2 - hp) * 0.02; var env := minf(1.0, s / at) * exp(-t * p.dec)
		v = v * p.tone * exp(-t * p.get("td", 0.0)) + (lp2 - hp) * p.noise * 3.0; o[i] = tanh(v * p.get("dr", 1.2)) * env
	return o
static func mix(a: Array) -> PackedFloat32Array:
	var n := 0; for q in a: n = maxi(n, q[0].size() + int(q[1] * SR))
	var o := PackedFloat32Array(); o.resize(n)
	for q in a:
		var d := int(q[1] * SR); var s: PackedFloat32Array = q[0]
		for i in s.size(): o[i + d] += s[i] * q[2]
	return o
static func sfx(n: String) -> PackedFloat32Array:
	match n:
		"swing": return syn({dur=0.22,f0=300,f1=120,tone=0.0,noise=1.0,lp0=900,lp1=3800,dec=3.5,at=0.05})
		"swing_heavy": return syn({dur=0.4,f0=120,f1=60,tone=0.15,noise=1.2,lp0=350,lp1=1700,dec=3.2,at=0.1})
		"hit": return mix([[syn({dur=0.2,f0=190,f1=60,tone=0.9,noise=0.8,lp0=5000,lp1=500,dec=7}),0,0.9],[syn({dur=0.12,f0=900,f1=300,tone=0.2,noise=0.8,lp0=7000,lp1=2000,dec=9}),0,0.4]])
		"hit_heavy": return mix([[syn({dur=0.4,f0=120,f1=34,tone=1.1,noise=0.8,lp0=3500,lp1=200,dec=6,dr=2.0}),0,1.0],[syn({dur=0.2,f0=1200,f1=300,tone=0.2,noise=1.0,lp0=8000,lp1=1500,dec=8}),0,0.4]])
		"crit": return mix([[sfx("hit_heavy"),0,0.8],[syn({dur=0.45,f0=1500,f1=1450,tone=0.5,noise=0.2,lp0=8000,lp1=3000,dec=7,h=[1.0,2.76,5.4]}),0,0.35]])
		"parry": return syn({dur=0.8,f0=1750,f1=1720,tone=0.8,noise=0.5,lp0=9000,lp1=1500,dec=6,h=[1.0,1.51,2.76,4.1]})
		"dodge": return syn({dur=0.32,f0=80,f1=60,tone=0.0,noise=1.1,lp0=1800,lp1=300,dec=4,at=0.04})
		"shoot": return mix([[syn({dur=0.16,f0=420,f1=130,tone=0.6,noise=0.3,lp0=3000,lp1=600,dec=8}),0,0.7],[sfx("swing"),0.01,0.6]])
		"bolt": return mix([[syn({dur=0.25,f0=150,f1=50,tone=1.0,noise=0.9,lp0=6000,lp1=400,dec=8,dr=2.0}),0,0.9],[syn({dur=0.1,f0=2200,f1=1500,tone=0.3,noise=0.4,lp0=8000,lp1=4000,dec=9}),0,0.4]])
		"magic": return syn({dur=0.5,f0=520,f1=880,tone=0.5,noise=0.3,lp0=4000,lp1=1500,dec=5,h=[1.0,1.5,2.01,3.02],at=0.02})
		"fire": return syn({dur=0.8,f0=90,f1=45,tone=0.5,noise=1.6,lp0=2600,lp1=300,dec=4.5,at=0.02,dr=1.8})
		"ice": return mix([[syn({dur=0.6,f0=2600,f1=2100,tone=0.35,noise=0.5,lp0=9000,lp1=4000,dec=7,h=[1.0,1.34,2.2,3.7]}),0,0.6],[syn({dur=0.5,f0=3400,f1=3300,tone=0.3,noise=0.2,lp0=9000,lp1=5000,dec=8,h=[1.0,1.7]}),0.06,0.4]])
		"zap": return syn({dur=0.3,f0=1900,f1=180,tone=0.5,noise=1.5,lp0=9000,lp1=2500,dec=6,h=[1.0,3.0,5.0,7.0],dr=3.0})
		"wood": return syn({dur=0.12,f0=260,f1=150,tone=0.8,noise=0.6,lp0=2500,lp1=700,dec=8})
		"stone": return syn({dur=0.14,f0=700,f1=350,tone=0.3,noise=1.0,lp0=5000,lp1=1200,dec=8})
		"break_wood": return mix([[syn({dur=0.3,f0=220,f1=90,tone=0.6,noise=1.3,lp0=4200,lp1=700,dec=6,dr=1.8}),0,0.9],[sfx("wood"),0.07,0.7],[sfx("wood"),0.15,0.5],[sfx("wood"),0.24,0.35]])
		"break_stone": return mix([[syn({dur=0.6,f0=80,f1=36,tone=0.9,noise=1.5,lp0=3000,lp1=250,dec=5,dr=1.8}),0,0.9],[sfx("stone"),0.1,0.6],[sfx("stone"),0.2,0.5],[sfx("stone"),0.33,0.35]])
		"break_clay": return mix([[syn({dur=0.22,f0=1300,f1=600,tone=0.4,noise=1.3,lp0=9000,lp1=2500,dec=7,h=[1.0,1.6,2.3]}),0,0.8],[syn({dur=0.15,f0=2100,f1=1600,tone=0.4,noise=0.4,lp0=9000,lp1=4000,dec=8,h=[1.0,1.4]}),0.09,0.4],[syn({dur=0.12,f0=1700,f1=1500,tone=0.4,noise=0.3,lp0=9000,lp1=4000,dec=8}),0.17,0.3]])
		"coin": return mix([[syn({dur=0.12,f0=2400,f1=2400,tone=0.6,noise=0,lp0=9000,lp1=9000,dec=6,h=[1.0,2.4]}),0,0.5],[syn({dur=0.25,f0=3200,f1=3200,tone=0.6,noise=0,lp0=9000,lp1=9000,dec=7,h=[1.0,2.4]}),0.05,0.5]])
		"pickup": return mix([[syn({dur=0.5,f0=660,f1=660,tone=0.5,noise=0,lp0=9000,lp1=9000,dec=6,h=[1.0,2.0]}),0,0.5],[syn({dur=0.7,f0=990,f1=990,tone=0.5,noise=0,lp0=9000,lp1=9000,dec=6,h=[1.0,2.0]}),0.1,0.5]])
		"heal": return mix([[syn({dur=0.9,f0=440,f1=446,tone=0.4,noise=0.1,lp0=3000,lp1=3000,dec=4,h=[1.0,2.0,3.0],at=0.05}),0,0.5],[syn({dur=0.9,f0=659,f1=665,tone=0.4,noise=0.1,lp0=3000,lp1=3000,dec=4,h=[1.0,2.0],at=0.05}),0.12,0.5]])
		"hurt": return syn({dur=0.35,f0=170,f1=80,tone=0.8,noise=0.9,lp0=1800,lp1=300,dec=6,h=[1.0,1.5,2.1],dr=2.0})
		"death": return mix([[syn({dur=2.6,f0=65,f1=40,tone=1.0,noise=0.4,lp0=600,lp1=120,dec=2.6,h=[1.0,1.5,2.0],at=0.05}),0,0.9],[syn({dur=2.4,f0=196,f1=185,tone=0.4,noise=0,lp0=900,lp1=300,dec=3,h=[1.0,1.19,2.0]}),0.1,0.4]])
		"levelup": return mix([[syn({dur=1.0,f0=392,f1=392,tone=0.5,noise=0,lp0=9000,lp1=9000,dec=4,h=[1,2,3]}),0,0.4],[syn({dur=1.0,f0=523,f1=523,tone=0.5,noise=0,lp0=9000,lp1=9000,dec=4,h=[1,2,3]}),0.12,0.4],[syn({dur=1.4,f0=784,f1=784,tone=0.5,noise=0,lp0=9000,lp1=9000,dec=4,h=[1,2,3]}),0.24,0.45]])
		"ui": return syn({dur=0.07,f0=520,f1=420,tone=0.5,noise=0.3,lp0=3000,lp1=1500,dec=6})
		"boom": return syn({dur=1.0,f0=75,f1=26,tone=1.3,noise=1.5,lp0=1800,lp1=90,dec=5,dr=2.6})
		"step": return syn({dur=0.1,f0=110,f1=60,tone=0.4,noise=1.0,lp0=1200,lp1=350,dec=7})
		"roar": return syn({dur=1.4,f0=95,f1=58,tone=0.9,noise=1.6,lp0=1100,lp1=280,dec=2.6,h=[1.0,1.03,1.51,2.07,3.1],at=0.12,dr=3.5})
		"growl": return syn({dur=0.5,f0=120,f1=80,tone=0.7,noise=1.0,lp0=900,lp1=350,dec=4,h=[1.0,1.06,2.1],at=0.05,dr=3.0})
		"bell": return syn({dur=3.0,f0=220,f1=220,tone=0.7,noise=0.05,lp0=3000,lp1=500,dec=4.5,h=[1.0,2.0,2.4,3.0,4.5,5.33]})
		"goblin": return mix([[syn({dur=0.13,f0=520,f1=900,tone=0.8,noise=0.2,lp0=3000,lp1=2000,dec=3,h=[1.0,2.0,3.0],dr=2.5}),0,0.5],[syn({dur=0.16,f0=850,f1=480,tone=0.8,noise=0.2,lp0=3000,lp1=2000,dec=3,h=[1.0,2.0,3.0],dr=2.5}),0.14,0.5]])
		"grass": return syn({dur=0.16,f0=100,f1=90,tone=0,noise=0.9,lp0=7000,lp1=3500,dec=5,at=0.02})
		"flesh": return syn({dur=0.16,f0=140,f1=70,tone=0.4,noise=1.2,lp0=1500,lp1=400,dec=6,dr=2.0})
		"bone": return syn({dur=0.13,f0=900,f1=500,tone=0.6,noise=0.7,lp0=5000,lp1=2000,dec=7,h=[1.0,1.7]})
		"die": return syn({dur=0.7,f0=180,f1=60,tone=0.6,noise=0.9,lp0=1200,lp1=200,dec=4,h=[1.0,1.1,1.9],dr=2.0})
		"chest": return mix([[syn({dur=0.5,f0=140,f1=230,tone=0.5,noise=0.5,lp0=900,lp1=1500,dec=3,h=[1.0,2.7,3.1],at=0.05}),0,0.6],[sfx("pickup"),0.35,0.7]])
	return PackedFloat32Array()
## Музыка: пад + щипковая мелодия + низкий пульс. ch — аккорды (полутоны), bpm, набор
static func song(root: float, chords: Array, scale: Array, bpm: float, pulse: float, dark: float, seed_: int) -> PackedFloat32Array:
	var r := RandomNumberGenerator.new(); r.seed = seed_; var bar := 240.0 / bpm; var n := int(bar * chords.size() * SR); var o := PackedFloat32Array(); o.resize(n); var bn := int(bar * SR)
	for c in chords.size():
		for k in chords[c].size():
			var f: float = root * pow(2.0, chords[c][k] / 12.0); var w := TAU * f / SR; var w2 := w * 1.004; var ln := int(bn * 1.35); var g: float = 0.085 / (1.0 + k * 0.25); var st := c * bn
			for i in ln:
				var e := sin(PI * float(i) / ln); var s := sin(w * i) + 0.6 * sin(w2 * i) + dark * 0.35 * sin(w * 2.0 * i) + dark * 0.22 * sin(w * 3.01 * i); o[(st + i) % n] += s * e * g
	var bt := bar / 4.0
	for b in chords.size() * 8:
		if r.randf() < 0.42: continue
		var f: float = root * 4.0 * pow(2.0, scale[r.randi() % scale.size()] / 12.0); var st := int(b * bt * 0.5 * SR); var ln := int(1.9 * SR); var w := TAU * f / SR; var g := r.randf_range(0.05, 0.10)
		for i in ln: var e := exp(-3.6 * i / ln * 1.6); o[(st + i) % n] += (sin(w * i) + 0.45 * sin(w * 2.003 * i) * e + 0.2 * sin(w * 3.9 * i) * e * e) * e * g; if i < 3000: o[(st + i + int(0.36 * SR)) % n] += sin(w * i) * e * g * 0.3
	if pulse > 0.0:
		for b in chords.size() * 4 * (2 if pulse > 0.5 else 1):
			var st := int(b * bt * (0.5 if pulse > 0.5 else 1.0) * SR); var ph := 0.0; var acc := 1.0 if b % 4 == 0 else 0.55
			for i in 7000: ph += (42.0 + 85.0 * exp(-i / 420.0)) / SR; o[(st + i) % n] += sin(TAU * ph) * exp(-i / 1900.0) * 0.55 * pulse * acc
	for i in n: o[i] = tanh(o[i] * 1.25)
	return o
func work(i: int) -> void: out[i] = (jobs[i][1] as Callable).call()
func run() -> void:
	for n in ["swing","swing_heavy","hit","hit_heavy","crit","parry","dodge","shoot","bolt","magic","fire","ice","zap","wood","stone","break_wood","break_stone","break_clay","coin","pickup","heal","hurt","death","levelup","ui","boom","step","roar","growl","bell","goblin","grass","flesh","bone","die","chest"]: jobs.append([n, sfx.bind(n), false])
	var mn := [0,2,3,5,7,8,10,12]; var mj := [0,2,4,7,9,12,14,16]
	jobs.append(["mus_grove", song.bind(65.4, [[0,7,16,19],[9,16,21,24],[5,12,21,24],[7,14,19,23],[0,7,16,19],[4,11,19,23],[5,12,21,24],[7,14,17,23]], mj, 58.0, 0.0, 0.4, 3), true]); jobs.append(["mus_city", song.bind(55.0, [[0,7,12,15],[8,15,20,24],[5,12,17,20],[7,14,19,22],[0,7,12,15],[3,10,15,19],[8,15,20,24],[7,14,19,23]], mn, 66.0, 0.35, 0.9, 7), true]); jobs.append(["mus_crypt", song.bind(49.0, [[0,7,12,13],[0,6,12,15],[1,8,13,17],[0,7,12,15],[-2,5,10,13],[0,6,12,18],[1,8,13,17],[0,7,12,14]], [0,1,3,6,7,8,12,13], 50.0, 0.15, 1.0, 11), true]); jobs.append(["mus_boss", song.bind(55.0, [[0,7,12,15],[0,7,12,15],[1,8,13,17],[1,8,13,17],[8,15,20,24],[8,15,20,24],[7,14,19,23],[7,13,19,22]], mn, 116.0, 1.0, 1.2, 13), true]); jobs.append(["mus_menu", song.bind(58.3, [[0,7,12,15],[8,15,20,24],[3,10,19,22],[10,17,22,26],[0,7,12,15],[5,12,17,20],[8,15,20,24],[7,14,19,23]], mn, 52.0, 0.0, 0.6, 17), true])
	out.resize(jobs.size()); var g := WorkerThreadPool.add_group_task(work, jobs.size(), 10, true); WorkerThreadPool.wait_for_group_task_completion(g)
	for i in jobs.size():
		var s: PackedFloat32Array = out[i]; var pk := 0.01; for v in s: pk = maxf(pk, absf(v))
		var b := PackedByteArray(); b.resize(s.size() * 2); var fade := 300 if not jobs[i][2] else 0
		for k in s.size():
			var v := s[k] / pk * 0.85
			if fade and k > s.size() - fade: v *= float(s.size() - k) / fade
			b.encode_s16(k * 2, int(v * 32000.0))
		var a := AudioStreamWAV.new(); a.format = AudioStreamWAV.FORMAT_16_BITS; a.mix_rate = SR; a.data = b
		if jobs[i][2]: a.loop_mode = AudioStreamWAV.LOOP_FORWARD; a.loop_end = s.size()
		ResourceSaver.save(a, "res://assets/audio/%s.res" % jobs[i][0], ResourceSaver.FLAG_COMPRESS)
	print("audio ", jobs.size()); quit()
