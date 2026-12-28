class_name Rig
extends Node3D
## Сборный персонаж из запечённых частей + процедурная анимация (позы, клипы, шаг)
const BONES := {"hips":["",Vector3(0,0.95,0)],"chest":["hips",Vector3(0,0.10,0)],"head":["chest",Vector3(0,0.46,0)],"uaR":["chest",Vector3(0.215,0.385,0)],"uaL":["chest",Vector3(-0.215,0.385,0)],"faR":["uaR",Vector3(0,-0.28,0)],"faL":["uaL",Vector3(0,-0.28,0)],"hR":["faR",Vector3(0,-0.30,0)],"hL":["faL",Vector3(0,-0.30,0)],"thR":["hips",Vector3(0.10,-0.03,0)],"thL":["hips",Vector3(-0.10,-0.03,0)],"shR":["thR",Vector3(0,-0.43,0)],"shL":["thL",Vector3(0,-0.43,0)],"ftR":["shR",Vector3(0,-0.42,0)],"ftL":["shL",Vector3(0,-0.42,0)]}
const PART := {"hips":"hips","chest":"chest","head":"head","uaR":"uarm","uaL":"uarm","faR":"farm","faL":"farm","thR":"thigh","thL":"thigh","shR":"shin","shL":"shin","hR":"hand","hL":"hand","ftR":"foot","ftL":"foot"}
const CLOAK := {"archer":["2f4a22",1.0],"great":["5a1814",1.15],"battle":["1c4668",1.1],"dagger":["3a1620",0.8],"summon":["1c1822",1.15],"staff":["2a2258",1.05],"boss1":["33401c",1.25],"boss2":["7a100c",1.4],"trader":["6a3e18",0.8],"mystic":["2c1840",1.15],"soldier":["5a1512",0.85],"plague":["18161a",1.05],"skel":["2c2622",0.7],"crossbow":["32281e",0.9]}
const SKIRT := {"staff":["27386a",0.82,0.36],"summon":["241f2a",0.82,0.36],"pyro":["3a1614",0.8,0.34],"plague":["1e1c20",0.72,0.33],"wraith":["7a98a8",0.95,0.44],"mystic":["3a2050",0.84,0.38],"boss3":["bcb4a0",0.8,0.42],"boss2":["6a100c",0.72,0.38],"katana":["2c2832",0.66,0.36],"crossbow":["4a3a2c",0.55,0.31],"trader":["7a4a20",0.6,0.38],"battle":["1f4a6a",0.5,0.30],"archer":["3f5a2c",0.42,0.27],"thorn":["3a4a22",0.4,0.27],"soldier":["6a1a18",0.45,0.29],"boss1":["3a4a20",0.6,0.36],"peasant":["4a4630",0.4,0.26]}
var b := {}
var nb: Array[Node3D] = [] # суставы по порядку каналов 0..14
var cur := PackedVector3Array()
var vel := PackedVector3Array()
var tgt := PackedVector3Array()
var mis: Array[GeometryInstance3D] = []
var cloth: Array[MeshInstance3D] = []
var stance := "none"
var outfit := ""
var quad := false
var phase := 0.0
var speed := 0.0 # м/с, для шага
var local_dir := Vector2(0, 1) # направление шага относительно взгляда
var combat := false # боевая стойка: ниже, шире, оружие поднято
var look := Vector3.INF # куда смотреть (мир)
var clip := ""
var ct := 0.0
var cd := [0.1, 0.1, 0.1]
var hold := false
var pivot := Node3D.new()
var t := randf() * 9.0
var dead := false
var float_h := 0.0
var step_n := 0 # счётчик касаний стопой
var _flash := 0.0
var _sw := Vector3.ZERO
var weapR: Node3D
var weapL: Node3D
var grip := 0.0 # куда на древке ложится левая рука
var _tr: Array = [] # дорожки текущего клипа
var _fk := false
var _fkw := 0.0
var _wl := 0.0
var _cw := 0.0
var _lv := Vector2.ZERO
var _lean := Vector2.ZERO
var _vs := Vector2.ZERO # сглаженная скорость шага: ноги разгоняются и тормозят, а не телепортируются
var gv := 0.0
var gd := Vector2(0, 1)
var _yr := 0.0
var _py := 0.0
var _lk := Vector2.ZERO
var _gw := 0.0
var _pl: Array = [Vector3.INF, Vector3.INF] # стопы в мире
var _pf: Array = [0.0, 0.0] # разворот стоп в мире
var _st: Array = [-1.0, -1.0] # ход шага 0..1
var _sf: Array = [Vector3.ZERO, Vector3.ZERO]
var _sy: Array = [0.0, 0.0]
var _sd: Array = [0.3, 0.3]
var _ev: Array = [false, false]
var _fid := 4.0
var _acc := 0.0
var _lift := 0.0
var _aq: Array = [Quaternion.IDENTITY, Quaternion.IDENTITY] # сглаженная левая рука на древке
var _gon := false
var _gs := 0.0
var _seed := randf() * 100.0
static var _cloak: ArrayMesh
static var _skirt := {}
const BN := ["hips","chest","head","uaR","uaL","faR","faL","hR","hL","thR","thL","shR","shL","ftR","ftL"]
## Доля времени удара, на которую канал опережает (<0) или отстаёт: таз ведёт, кисть догоняет
const LAG := {0:-0.5, 15:-0.4, 1:-0.25, 2:0.1, 5:0.12, 6:0.12, 7:0.24, 8:0.24}
const GRIP := {"w_great":-0.17,"w_great2":-0.18,"w_katana":-0.13,"w_spear":-0.42,"w_pitch":-0.36,"w_hammer":-0.32,"w_execaxe":-0.26,"w_saw":-0.27,"w_bossspear":-0.42}
const A1 := 0.43 # бедро
const A2 := 0.42 # голень

func setup(o: String, st := "none", ghost := false, vary := 0.0) -> Rig:
	outfit = o; stance = st; add_child(pivot)
	if o == "wolf": _setup_wolf(); return self
	var mat: ShaderMaterial = G.cmat("char", {"ghost": 1.0} if ghost else {})
	for k in BONES:
		var n := Node3D.new(); n.position = BONES[k][1]; (pivot if BONES[k][0] == "" else b[BONES[k][0]] as Node3D).add_child(n); b[k] = n
		if PART.has(k) and not (ghost and (k.begins_with("th") or k.begins_with("sh") or k.begins_with("ft"))):
			var m := G.mi("ch_%s_%s" % [o, PART[k]], mat, n)
			if k.ends_with("L"): m.scale.x = -1.0
			mis.append(m)
	for k in BN: nb.append(b[k])
	cur.resize(Anim.N); vel.resize(Anim.N); tgt.resize(Anim.N); var s0 := Anim.stance(st)
	for i in Anim.N: cur[i] = s0[i]
	if CLOAK.has(o) and not ghost: _add_cloth(_cloak_mesh(), b.chest, Vector3(0, 0.42, 0.10), Color(CLOAK[o][0]), CLOAK[o][1], {"wind": 0.09})
	if SKIRT.has(o): _add_cloth(_skirt_mesh(SKIRT[o][2]), b.hips, Vector3(0, 0.07, 0), Color(SKIRT[o][0]), SKIRT[o][1], {"wind": 0.05, "ragged": 0.16})
	if vary > 0.0:
		var v := randf_range(1.0 - vary, 1.0 + vary); setp("tint", Color(v, v * randf_range(0.94, 1.06), v)); scale = Vector3.ONE * randf_range(0.95, 1.07)
	_fid = randf_range(2.0, 7.0); return self
## Ткань плаща и юбки (номер в Mats.L); остальным — плотная ткань
const CMAT := {"peasant":11,"skel":12,"wraith":12,"boss3":12,"boss1":19,"thorn":11,"plague":8,"crossbow":8}
func _add_cloth(m: Mesh, p: Node3D, pos: Vector3, col: Color, sy: float, par: Dictionary) -> void:
	par["mat"] = CMAT.get(outfit, 9)
	var c := MeshInstance3D.new(); c.mesh = m; c.material_override = G.cmat("cloth", par); c.position = pos; c.scale.y = sy; p.add_child(c); c.set_instance_shader_parameter("tint", col); c.set_meta("col", col); mis.append(c); cloth.append(c)
static func _cloak_mesh() -> ArrayMesh:
	if _cloak: return _cloak
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var W := 10; var H := 10
	for y in H + 1:
		for x in W + 1:
			var u := float(x) / W; var v := float(y) / H; var a := lerpf(-1.35, 1.35, u); var r := lerpf(0.215, 0.36, v)
			st.set_uv(Vector2(u, v)); st.set_normal(Vector3(sin(a), 0.1, cos(a)).normalized()); st.add_vertex(Vector3(sin(a) * r * 1.05, -v * 1.12 + 0.05 * cos(a * 1.4) * (1.0 - v), cos(a) * r * (0.55 + 0.35 * v) - 0.05 + 0.12 * v))
	_grid(st, W, H); st.generate_tangents(); _cloak = st.commit(); return _cloak
static func _skirt_mesh(r1: float) -> ArrayMesh:
	if _skirt.has(r1): return _skirt[r1]
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var W := 20; var H := 6
	for y in H + 1:
		for x in W + 1:
			var u := float(x) / W; var v := float(y) / H; var a := u * TAU; var r := lerpf(0.155, r1, pow(v, 0.8)) * (1.0 + 0.10 * v * sin(a * 7.0))
			st.set_uv(Vector2(u, v)); st.set_normal(Vector3(sin(a), 0.25, cos(a)).normalized()); st.add_vertex(Vector3(sin(a) * r, -v, cos(a) * r * 0.88))
	_grid(st, W, H); st.generate_tangents(); _skirt[r1] = st.commit(); return _skirt[r1]
static func _grid(st: SurfaceTool, W: int, H: int) -> void:
	for y in H:
		for x in W:
			var i := y * (W + 1) + x
			for q in [i, i + W + 1, i + 1, i + 1, i + W + 1, i + W + 2]: st.add_index(q)
func _setup_wolf() -> void:
	quad = true; wc["y"] = [Vector3.ZERO, Vector3.ZERO]; var mat := G.cmat("char")
	for q in [["body","",Vector3(0,0.72,0),"wolf_body"],["head","body",Vector3(0,0.12,-0.50),"wolf_head"],["tail","body",Vector3(0,0.06,0.44),"wolf_tail"],["lFR","body",Vector3(0.11,-0.05,-0.32),"wolf_leg"],["lFL","body",Vector3(-0.11,-0.05,-0.32),"wolf_leg"],["lBR","body",Vector3(0.10,-0.05,0.33),"wolf_leg"],["lBL","body",Vector3(-0.10,-0.05,0.33),"wolf_leg"],["sFR","lFR",Vector3(0,-0.30,0.03),"wolf_shin"],["sFL","lFL",Vector3(0,-0.30,0.03),"wolf_shin"],["sBR","lBR",Vector3(0,-0.30,0.03),"wolf_shin"],["sBL","lBL",Vector3(0,-0.30,0.03),"wolf_shin"]]:
		var n := Node3D.new(); n.position = q[2]; (pivot if q[1] == "" else b[q[1]] as Node3D).add_child(n); b[q[0]] = n; wc[q[0]] = [Vector3.ZERO, Vector3.ZERO]; mis.append(G.mi(q[3], mat, n))
func attach(mesh_name: String, left := false, col := Color(1, 0.8, 0.5), gem := "") -> Node3D:
	var h: Node3D = b["hL" if left else "hR"]; var old: Node3D = weapL if left else weapR
	if old and is_instance_valid(old):
		for q in old.get_children(): mis.erase(q)
		old.queue_free()
	if left: weapL = null
	else: weapR = null; grip = GRIP.get(mesh_name, 0.0)
	if mesh_name == "": return null
	var n := Node3D.new(); h.add_child(n)
	if mesh_name == "w_crossbow": n.rotation.x = -PI / 2; n.position = Vector3(0, 0.02, -0.02)
	elif mesh_name.begins_with("w_shield"): n.rotation.x = -PI / 2; n.position = Vector3(0, 0.02, -0.06)
	elif mesh_name == "w_lantern": pass
	else: n.rotation.x = -PI / 2
	for mn in [mesh_name, gem]:
		if mn == "": continue
		var m := G.mi(mn, G.cmat("char"), n); m.set_instance_shader_parameter("emi", col); mis.append(m)
	if left: weapL = n
	else: weapR = n
	return n
func setp(k: String, v: Variant) -> void:
	for m in mis:
		if not is_instance_valid(m): continue
		if k == "tint" and m.has_meta("col"): m.set_instance_shader_parameter("tint", (m.get_meta("col") as Color) * (v as Color))
		else: m.set_instance_shader_parameter(k, v)
func flash(a := 1.0) -> void: _flash = a
## Толчок от попадания: корпус и голова отыгрывают пружиной поверх любого движения. d — направление толчка в осях тела
func jolt(d: Vector3, a := 1.0) -> void:
	if quad or nb.is_empty() or dead: return
	vel[1] += Vector3(d.z * 520.0, randf_range(-160, 160), -d.x * 420.0) * a; vel[2] += Vector3(-d.z * 380.0, 0, d.x * 300.0) * a; vel[0] += Vector3(d.z * 160.0, 0, -d.x * 160.0) * a; vel[15] += Vector3(d.x * 0.6, -0.5, d.z * 0.8) * a
	for i in [3, 4]: vel[i] += Vector3(randf_range(-260, 260), 0, randf_range(-200, 200)) * a
# ---------- клипы ----------
func _tt(p: float) -> float: return p * cd[0] if p <= 1.0 else (cd[0] + (p - 1.0) * cd[1] if p <= 2.0 else cd[0] + cd[1] + (p - 2.0) * cd[2])
## Клип начинается с текущей позы и скорости каждого сустава, поэтому переходы без рывков
func play(c: String, wind := 0.12, strike := 0.08, rec := 0.2, h := false) -> void:
	clip = c; ct = 0.0; cd = [maxf(wind, 0.001), maxf(strike, 0.001), maxf(rec, 0.001)]; hold = h; _tr = []
	if quad or nb.is_empty(): return
	_fk = c in Anim.FK or c in BossAnim.FK or c.begins_with("die"); cur[18].y = wrapf(cur[18].y, -180.0, 180.0); var kl := minf(cd[1], 0.16)
	for tr in Anim.clip(c):
		var i: int = tr[0]; var ph: PackedFloat32Array = tr[1]; var vs: PackedVector3Array = tr[2]; var n := ph.size() + 1
		var ts := PackedFloat32Array([0.0]); var va := PackedVector3Array([cur[i]]); var lg: float = LAG.get(i, 0.0) * kl
		for q in ph.size():
			var x := _tt(ph[q]) + (lg if ph[q] > 1.0 and ph[q] <= 2.4 else 0.0); ts.append(maxf(x, ts[-1] + 0.008)); va.append(vs[q])
		var ms := PackedVector3Array(); ms.resize(n); ms[0] = vel[i].limit_length(500.0)
		for q in range(1, n - 1):
			var d0 := (va[q] - va[q - 1]) / (ts[q] - ts[q - 1]); var d1 := (va[q + 1] - va[q]) / (ts[q + 1] - ts[q]); var r := Vector3.ZERO
			for a in 3: if d0[a] * d1[a] > 0.0: r[a] = 2.0 * d0[a] * d1[a] / (d0[a] + d1[a])
			ms[q] = r
		_tr.append([i, ts, va, ms])
func stop() -> void: clip = ""; _tr = []; cur[18].y = wrapf(cur[18].y, -180.0, 180.0)
func _clip(dt: float) -> void:
	ct += dt; var tot: float = cd[0] + cd[1] + cd[2]; var x := ct
	if hold: x = minf(ct, cd[0] + cd[1])
	elif ct >= tot and not dead: clip = ""; _tr = []; cur[18].y = 0.0; vel[18] = Vector3.ZERO; return
	for tr in _tr:
		var i: int = tr[0]; var ts: PackedFloat32Array = tr[1]; var va: PackedVector3Array = tr[2]; var n := ts.size() - 1; var v: Vector3
		if x >= ts[n]:
			v = va[n]
			if not hold and not dead:
				var w := smoothstep(ts[n], maxf(tot, ts[n] + 0.01), x); var bs := tgt[i]
				if i == 18: bs.y = roundf(v.y / 360.0) * 360.0
				v = v.lerp(bs, w)
		else:
			var q := 0
			while x >= ts[q + 1]: q += 1
			var h := ts[q + 1] - ts[q]; var s := (x - ts[q]) / h; var s2 := s * s; var s3 := s2 * s; var ms: PackedVector3Array = tr[3]
			v = va[q] * (2 * s3 - 3 * s2 + 1) + ms[q] * (h * (s3 - 2 * s2 + s)) + va[q + 1] * (3 * s2 - 2 * s3) + ms[q + 1] * (h * (s3 - s2))
		if (i == 0 or i == 15) and _wl > 0.0 and not _fk: v = v.lerp(tgt[i], _wl * 0.55)
		tgt[i] = v
# ---------- кадр ----------
func _process(dt: float) -> void:
	if dt <= 0.0: return
	if _flash > 0.0: _flash = maxf(0.0, _flash - dt * 7.0); setp("flash", _flash)
	if G.cam and is_instance_valid(G.cam) and G.cam.global_position.distance_squared_to(global_position) > 900.0: # вдали — через кадр
		_acc += dt
		if (Engine.get_process_frames() + get_instance_id()) % 2 == 0: return
		dt = _acc
	_acc = 0.0; dt = minf(dt, 0.1); t += dt
	if quad: _wolf_anim(dt); return
	var gt := global_transform; _motion(dt, gt); _pose(dt)
	if clip != "": _clip(dt)
	_fkw = move_toward(_fkw, 1.0 if (_fk and clip != "" and (dead or ct < cd[0] + cd[1] + cd[2] - 0.13)) else 0.0, dt * (15.0 if _fk else 6.5))
	var om := 17.0 if clip == "" else (34.0 if ct < cd[0] else (80.0 if ct < cd[0] + cd[1] + 0.03 else 27.0))
	if clip == "" and speed > 0.5: om = 24.0
	for i in Anim.N: # критически затухающая пружина: без рывков и без зависимости от FPS
		var w := om * (0.85 if i == 2 or i == 7 or i == 8 else 1.0); var y := cur[i] - tgt[i]; var j := vel[i] + y * w; var e := exp(-w * dt); cur[i] = tgt[i] + (y + j * dt) * e; vel[i] = (vel[i] - j * (w * dt)) * e
	for i in 9: nb[i].rotation = cur[i] * (PI / 180.0)
	nb[0].position = Vector3(0, 0.95 + float_h + (sin(t * 1.9) * 0.07 if float_h > 0.0 else 0.0), 0) + cur[15]
	if clip != "roll" and clip != "spin": pivot.rotation.y = deg_to_rad(cur[18].y) # прерванное вращение плавно доворачивается к нулю
	_head(dt); _legs(dt, gt); _hands(dt)
	var sw := clampf(speed * 0.085, 0.0, 0.55); _sw = _sw.lerp(Vector3(clampf(_yr * 0.05, -0.3, 0.3) - local_dir.x * sw * 0.5, 0, sw * maxf(local_dir.y, -0.4)), 1.0 - exp(-dt * 5.0))
	for c in cloth: c.set_instance_shader_parameter("swing", _sw)
	if dead and ct > cd[0] + cd[1] + cd[2] + 0.6 and _flash <= 0.0: set_process(false)
## Инерция тела: наклон при разгоне и торможении, завал в поворот
func _motion(dt: float, gt: Transform3D) -> void:
	var yw := atan2(gt.basis.z.x, gt.basis.z.z); _yr = lerpf(_yr, clampf(angle_difference(_py, yw) / dt, -12.0, 12.0), 1.0 - exp(-dt * 10.0)); _py = yw
	var lv := local_dir * speed; _vs = _vs.lerp(lv, 1.0 - exp(-dt * 13.0)); gv = _vs.length(); if gv > 0.12: gd = _vs / gv
	var a := lv - _lv; _lv = _lv.lerp(lv, 1.0 - exp(-dt * 5.5)); _lean = _lean.lerp(Vector2(clampf(a.x * 2.4 + _yr * speed * 0.35, -13, 13), clampf(a.y * 3.0, -13, 13)), 1.0 - exp(-dt * 9.0))
	_wl = move_toward(_wl, 1.0 if gv > 0.35 and _fkw < 0.5 else 0.0, dt * 6.0); _cw = move_toward(_cw, 1.0 if combat or clip != "" else 0.0, dt * 3.0)
## Базовая поза: стойка + дыхание + перенос веса + походка
func _pose(dt: float) -> void:
	var s0 := Anim.stance(stance); var sn := Anim.stance("none"); var rx: float = Anim.RELAX.get(stance, 0.0) * (1.0 - _cw)
	for i in Anim.N: tgt[i] = s0[i].lerp(sn[i], rx) if i < 15 or i > 15 else s0[i]
	var br := sin(t * lerpf(1.5, 2.5, _cw)); var n1 := sin(t * 0.43 + _seed) + 0.5 * sin(t * 0.97 + _seed * 2.0); var n2 := sin(t * 0.61 + _seed * 3.0); var idle := 1.0 - _wl
	tgt[1] += Vector3(br * lerpf(1.3, 1.8, _cw) + n2 * 0.7 * idle, n1 * 1.6 * idle, -n1 * 1.6 * idle); tgt[3] += Vector3(-br * 1.1, 0, br * 0.9); tgt[4] += Vector3(-br * 1.1, 0, -br * 0.9); tgt[2] += Vector3(-br * 0.7, 0, n1 * 1.2 * idle)
	tgt[0] += Vector3(0, 0, n1 * 1.7 * idle); tgt[15] += Vector3(n1 * 0.017 * idle, lerpf(-0.012, -0.055, _cw) + br * 0.004, n2 * 0.008 * idle)
	if _cw > 0.5: tgt[15].y += sin(t * 5.0 + _seed) * 0.006 * idle # лёгкая пружина ног в бою
	tgt[0] += Vector3(-_lean.y * 0.45, 0, -_lean.x * 0.5); tgt[1] += Vector3(-_lean.y * 0.6, clampf(_yr * 2.2, -14, 14), -_lean.x * 0.45)
	if _wl > 0.0:
		var g := _gait(); var rr: float = g[0]; var sc := maxf(scale.y, 0.8); var d: float = g[2]
		phase = fposmod(phase + dt * g[1] / sc, 1.0); var w := _wl; var c1 := cos(TAU * phase); var s1 := sin(TAU * phase); var fw := gd.y; var sd := gd.x; var arm := 1.0 if stance == "none" else 0.45
		# таз: разворот к вынесенной ноге, крен к опоре, волна вверх-вниз
		tgt[0] += Vector3(-lerpf(2.0, 6.0, rr) * fw, c1 * lerpf(6.0, 9.0, rr) * absf(fw), s1 * lerpf(3.0, 4.0, rr) - sd * 4.0) * w
		tgt[15] += Vector3(s1 * lerpf(0.022, 0.014, rr), -lerpf(0.028, 0.075, rr) + cos(4.0 * PI * (phase - d * 0.5)) * lerpf(0.017, -0.036, rr), 0) * w
		# корпус и плечи — навстречу тазу
		tgt[1] += Vector3(-lerpf(2.0, 10.0, rr) * fw + cos(4.0 * PI * phase) * 1.2, -c1 * lerpf(10.0, 17.0, rr) * absf(fw), -s1 * lerpf(2.0, 3.0, rr) - sd * 5.0) * w
		var sw := -c1 * lerpf(19.0, 40.0, rr) * arm * w * (1.0 if fw >= -0.2 else -0.6); tgt[3] += Vector3(sw, 0, rr * 5.0 * w); tgt[4] += Vector3(-sw, 0, -rr * 5.0 * w)
		tgt[5].x += (lerpf(6.0, 62.0, rr) * (1.0 if stance == "none" else 0.25) + maxf(sw, 0.0) * 0.5) * w; tgt[6].x += (lerpf(6.0, 62.0, rr) * (1.0 if stance == "none" else 0.25) + maxf(-sw, 0.0) * 0.5) * w
	elif clip == "" and not combat and not dead:
		_fid -= dt
		if _fid <= 0.0: _fid = randf_range(5.0, 12.0); var l: Array = Anim.OWN_FIDGET.get(outfit, Anim.FIDGET.get(stance, ["look"])); var k := randf_range(0.85, 1.25); play(l.pick_random(), 0.75 * k, 1.5 * k, 0.8 * k)
## [доля бега, шагов-циклов в секунду, доля опоры, вынос вперёд, вынос назад, высота]
func _gait() -> Array:
	var v := maxf(gv, 0.4); var rr := smoothstep(1.9, 3.8, v); var f := lerpf(0.60 + 0.27 * v, 1.45 + 0.09 * v, rr); var d := lerpf(0.62, 0.34, rr); var rg := v * d / f; var sd := absf(gd.x)
	return [rr, f * (1.0 + 0.25 * sd), d, minf(rg * 0.44, 0.40) * (1.0 - 0.25 * sd), minf(rg * 0.56, lerpf(0.42, 0.62, rr)) * (1.0 - 0.25 * sd), lerpf(0.085, 0.27, rr) * clampf(v / 1.1, 0.5, 1.0)]
## Голова держит взгляд, пока корпус крутится (как вестибулярный рефлекс)
func _head(dt: float) -> void:
	var want := Vector2.ZERO
	if look != Vector3.INF and not dead:
		var p := to_local(look) - Vector3(0, 1.55, 0); if p.z < 0.6: want = Vector2(clampf(rad_to_deg(atan2(-p.x, -p.z)), -72, 72), clampf(rad_to_deg(atan2(p.y, Vector2(p.x, p.z).length())), -35, 30))
	_lk = _lk.lerp(want, 1.0 - exp(-dt * 7.0))
	var ty := cur[0].y + cur[1].y; var tx := cur[0].x + cur[1].x; var own := cur[2]
	nb[2].rotation = Vector3(clampf(own.x + _lk.y - tx * 0.62, -48, 42), clampf(own.y * (0.35 if clip != "" else 1.0) + _lk.x - ty * 0.88, -74, 74), own.z - (cur[0].z + cur[1].z) * 0.7) * (PI / 180.0)
	if _fkw > 0.0: nb[2].quaternion = nb[2].quaternion.slerp(Quaternion.from_euler(own * (PI / 180.0)), _fkw)
## Стопы: в движении — фаза опоры и переноса, на месте — стоят в мире и переступают
func _legs(dt: float, gt: Transform3D) -> void:
	if _fkw >= 0.999: for i in 6: nb[9 + i].rotation = cur[9 + i] * (PI / 180.0)
	if _fkw >= 0.999: _pl = [Vector3.INF, Vector3.INF]; _ground(gt); return
	var inv := gt.affine_inverse(); var yw := atan2(gt.basis.z.x, gt.basis.z.z); var g: Array = _gait() if _wl > 0.0 else []; var gy := gt.origin.y; var grd := G.w != null and is_instance_valid(G.w) and float_h <= 0.0
	var hb := Basis.from_euler(nb[0].rotation); var hp := nb[0].position; var mvd := Vector3(gd.x, 0, -gd.y)
	for i in 2:
		var sg := 1.0 if i == 0 else -1.0; var off: Vector3 = cur[16 + i]; var toe := -sg * (9.0 + 5.0 * _cw); var want := Vector3(off.x, 0, off.z); var ww := gt * want; var p: Vector3; var pit := 0.0; var fy := toe
		# --- на месте ---
		if _pl[i] == Vector3.INF or (_pl[i] as Vector3).distance_squared_to(ww) > 1.7 * scale.y: _pl[i] = ww; _pf[i] = yw; _st[i] = -1.0
		if _st[i] < 0.0 and _wl < 0.6:
			var er := Vector2(_pl[i].x - ww.x, _pl[i].z - ww.z).length() / scale.y; var ye := absf(angle_difference(_pf[i], yw)); var th := 0.055 if clip != "" else 0.13
			if (er > th or ye > 0.55) and (_st[1 - i] < 0.0 or _st[1 - i] > 0.6 or er > 0.34): _st[i] = 0.0; _sf[i] = _pl[i]; _sy[i] = _pf[i]; _sd[i] = clampf(0.34 - er * 0.42 - absf(_yr) * 0.02, 0.10 if clip != "" else 0.15, 0.34)
		var lift := off.y
		if _st[i] >= 0.0:
			_st[i] += dt / _sd[i]; var s := minf(_st[i], 1.0); var e := s * s * (3.0 - 2.0 * s); _pl[i] = (_sf[i] as Vector3).lerp(ww, e); _pf[i] = lerp_angle(_sy[i], yw, e); lift += sin(PI * pow(s, 0.85)) * clampf(0.05 + (_sf[i] as Vector3).distance_to(ww) * 0.16, 0.05, 0.13); pit = -24.0 * sin(PI * minf(s * 1.5, 1.0)) + 10.0 * sin(PI * clampf(s * 2.0 - 1.0, 0.0, 1.0))
			if s >= 1.0: _st[i] = -1.0
		if off.y > 0.03: _pl[i] = ww; _pf[i] = yw; _st[i] = -1.0; lift = off.y
		p = inv * (_pl[i] as Vector3); p.y = lift; fy += rad_to_deg(angle_difference(yw, _pf[i]))
		if off.y > 0.2: pit = clampf((off.y - 0.2) * 130.0, 0.0, 70.0)
		# --- походка ---
		if _wl > 0.0:
			var ph := fposmod(phase + (0.0 if i == 0 else 0.5), 1.0); var d: float = g[2]; var rr: float = g[0]; var al: float; var y := 0.0; var pp: float; var fs := clampf(gd.y * 3.0 + 0.8, -1.0, 1.0)
			if ph < d:
				var s := ph / d; al = lerpf(g[3], -g[4], s); var hs := smoothstep(0.62, 1.0, s); y = hs * lerpf(0.075, 0.10, rr); pp = lerpf(17.0, 5.0, rr) * (1.0 - smoothstep(0.0, 0.18, s)) - hs * lerpf(38.0, 52.0, rr)
			else:
				var s := (ph - d) / (1.0 - d); var e := s * s * (3.0 - 2.0 * s); al = lerpf(-g[4], g[3], lerpf(s, e, 0.55)); y = lerpf(lerpf(0.075, 0.10, rr) * (1.0 - s), 0.0, s) + g[5] * sin(PI * pow(s, 0.78)); pp = lerpf(-lerpf(38.0, 58.0, rr), lerpf(17.0, 5.0, rr), smoothstep(0.1, 0.92, s))
			var q := Vector3(sg * lerpf(0.085, 0.055, rr) + absf(gd.x) * sg * 0.05, y, 0) + mvd * al
			p = p.lerp(q, _wl); pit = lerpf(pit, pp * fs, _wl); fy = lerpf(fy, -sg * 5.0 - gd.x * 14.0, _wl)
			if ph < 0.12 and not _ev[i]:
				_ev[i] = true; if _wl > 0.5: step_n += 1
			elif ph > 0.5: _ev[i] = false
			if _wl > 0.5: _pl[i] = gt * Vector3(p.x, 0, p.z); _pf[i] = yw; _st[i] = -1.0
		if grd: var wp := gt * Vector3(p.x, 0, p.z); p.y += clampf((G.w.h(wp.x, wp.z) - gy) / scale.y, -0.18, 0.18)
		# --- двухзвенная обратная кинематика ---
		var fb := Basis(Vector3.UP, deg_to_rad(fy)); var ft := fb * Basis(Vector3.RIGHT, deg_to_rad(pit)); var an := p + Vector3(0, 0.078, 0) + (ft * Vector3(0, 0, 0.10) - fb * Vector3(0, 0, 0.10)) * (-1.0 if pit < 0.0 else 0.0)
		an.y = maxf(an.y, 0.078); var j := hp + hb * Vector3(sg * 0.10, -0.03, 0); var v := an - j; var l := clampf(v.length(), 0.30, 0.846); var dn := v.normalized(); var pole := (Basis(Vector3.UP, deg_to_rad(fy * 0.7)) * Vector3(sg * 0.14, 0.12, -1.0) + hb * Vector3(0, 0, -0.4)).normalized(); var pp2 := (pole - dn * pole.dot(dn)).normalized()
		var ca := clampf((A1 * A1 + l * l - A2 * A2) / (2.0 * A1 * l), -1.0, 1.0); var td := dn * ca + pp2 * sqrt(1.0 - ca * ca); var kn := j + td * A1; var sdv := (j + dn * l - kn).normalized()
		var xa := (-td).cross(-pp2).normalized(); var tb := Basis(xa, -td, xa.cross(-td)); var sb := Basis(xa, -sdv, xa.cross(-sdv)); var q0 := Quaternion((hb.inverse() * tb).orthonormalized()); var q1 := Quaternion((tb.inverse() * sb).orthonormalized()); var q2 := Quaternion((sb.inverse() * ft).orthonormalized())
		if _fkw > 0.001:
			q0 = q0.slerp(Quaternion.from_euler(cur[9 + i] * (PI / 180.0)), _fkw); q1 = q1.slerp(Quaternion.from_euler(cur[11 + i] * (PI / 180.0)), _fkw); q2 = q2.slerp(Quaternion.from_euler(cur[13 + i] * (PI / 180.0)), _fkw)
		nb[9 + i].quaternion = q0; nb[11 + i].quaternion = q1; nb[13 + i].quaternion = q2
	if _fkw > 0.001 or _lift > 0.0: _ground(gt)
## Не даёт стопам провалиться под землю в прыжках, кувырках и падениях
func _ground(gt: Transform3D) -> void:
	pivot.position.y -= _lift; var iv := gt.affine_inverse(); var lo := 0.0
	for i in 2: lo = minf(lo, (iv * nb[13 + i].global_position).y - 0.07)
	_lift = -lo * _fkw; pivot.position.y += _lift
## Левая рука держит древко двуручного оружия
func _hands(dt: float) -> void:
	_gw = move_toward(_gw, 1.0 if grip != 0.0 and weapR and not dead and not clip in ["drink","kick","claw","claw2","clawboth","scratch","stretch","point","pickup","cast2","taunt","rage","wave","offer"] and not clip in BossAnim.NOGRIP else 0.0, dt * 6.0)
	if _gw <= 0.01 or not is_instance_valid(weapR): _gon = false; _gs = 0.0; return
	var ci := nb[1].global_transform.affine_inverse(); var g := ci * (weapR.global_transform * Vector3(0, grip, 0)); var sh := Vector3(-0.215, 0.385, 0); var v := g - sh; var l := v.length()
	_gs = move_toward(_gs, _gw * (1.0 - smoothstep(0.62, 0.95, l)), dt * 7.0); var w := _gs; if w <= 0.01: return
	l = clampf(l, 0.10, 0.572); var dn := v.normalized(); var pole := Vector3(-1.0, -0.42, 0.30); var pp := (pole - dn * pole.dot(dn)).normalized(); var ca := clampf((0.0784 + l * l - 0.09) / (0.56 * l), -1.0, 1.0); var ud := dn * ca + pp * sqrt(1.0 - ca * ca); var el := sh + ud * 0.28; var fd := (sh + dn * l - el).normalized()
	var xa := pp.cross(dn).normalized(); var ub := Basis(-xa, -ud, (-xa).cross(-ud)); var fb := Basis(-xa, -fd, (-xa).cross(-fd))
	var k := 1.0 - exp(-dt * 26.0); _aq[0] = (_aq[0] as Quaternion).slerp(Quaternion(ub.orthonormalized()), k) if _gon else Quaternion(ub.orthonormalized()); _aq[1] = (_aq[1] as Quaternion).slerp(Quaternion((ub.inverse() * fb).orthonormalized()), k) if _gon else Quaternion((ub.inverse() * fb).orthonormalized()); _gon = true
	nb[4].quaternion = nb[4].quaternion.slerp(_aq[0], w); nb[6].quaternion = nb[6].quaternion.slerp(_aq[1], w)
## Кувырок через плечо: центр вращения — центр группировки. f — доля уклонения 0..1
func roll_pose(f: float) -> void:
	var r := smoothstep(0.14, 0.84, f); var w := smoothstep(0.04, 0.30, f) * (1.0 - smoothstep(0.70, 0.96, f)); var c := Vector3(0, 1.02, -0.04); _lift = 0.0; var q := Basis(Vector3.RIGHT, -TAU * r) * Basis(Vector3.FORWARD, sin(PI * r) * 0.22); pivot.basis = q; pivot.position = c - q * c - Vector3(0, 0.60 * w, 0)
# ---------- волк ----------
func _wolf_anim(dt: float) -> void:
	var v := speed; var gl := smoothstep(3.2, 5.2, v); var run := clampf(v / 5.0, 0.0, 1.3); var gt := global_transform; _motion(dt, gt); phase = fposmod(phase + dt * lerpf(0.7 + v * 0.42, 1.5 + v * 0.12, gl), 1.0); var tg := {}; var k := clampf(v / 1.0, 0.0, 1.0); var ph := phase * TAU; var br := sin(t * 2.2)
	for q in wc: tg[q] = Vector3.ZERO
	# галоп: сгибание спины; рысь: диагональные пары
	tg["body"] = Vector3(sin(ph + 0.6) * 9.0 * gl * k - _lean.y * 0.5, clampf(_yr * 2.0, -12, 12), -_lean.x * 0.7 + sin(ph) * 1.6 * (1.0 - gl) * k); tg["y"] = Vector3(0, sin(ph * (1.0 if gl > 0.5 else 2.0)) * lerpf(0.018, 0.065, gl) * k + br * 0.005 - (0.05 if combat and v < 1.0 else 0.0), 0)
	tg["head"] = Vector3(-6 - sin(ph + 0.2) * 9.0 * gl * k + br * 1.5 + (-14.0 if combat else sin(t * 0.8 + _seed) * 12.0 * (1.0 - k)), sin(t * 0.6 + _seed) * 22.0 * (1.0 - k) * (0.0 if combat else 1.0) - clampf(_yr * 3.0, -20, 20), 0); tg["tail"] = Vector3(-14 + 30 * run + sin(ph) * 8.0 * k, sin(t * (6.0 if not combat else 2.0)) * (10.0 if not combat else 5.0) - _yr * 4.0, 0)
	var offs := {"lFR":[0.0,0.0],"lFL":[0.5,0.13],"lBR":[0.5,0.52],"lBL":[0.0,0.62]}
	for q in offs:
		var p := fposmod(phase + lerpf(offs[q][0], offs[q][1], gl), 1.0); var d := lerpf(0.58, 0.36, gl); var amp := lerpf(24.0, 46.0, minf(run, 1.0)) * k; var bk: bool = (q as String).begins_with("lB"); var sw := (p - d) / (1.0 - d); var a := lerpf(amp, -amp, p / d) if p < d else lerpf(-amp, amp, sw * sw * (3.0 - 2.0 * sw)); var fl := 0.0 if p < d else sin(PI * sw)
		tg[q] = Vector3(a + (7.0 if bk else 0.0) + (10.0 if combat and v < 1.0 else 0.0), 0, 0); tg["s" + (q as String).substr(1)] = Vector3(-fl * (62.0 if bk else 72.0) * maxf(run, 0.4) * k - (9.0 if bk else 2.0) - (18.0 if combat and v < 1.0 else 0.0), 0, 0)
	var om := 20.0
	if clip != "":
		ct += dt; var a: float = cd[0]; var c: float = cd[1]; var r: float = cd[2]
		if clip in ["hit","hitF","hitB","hitL","hitR","stun","hithead","hitgut","stagger"]:
			var w := 1.0 - clampf(ct / (a + c + r), 0.0, 1.0); tg["body"] += Vector3(8, 14, 10) * w; tg["head"] += Vector3(20, -30, 12) * w; tg["y"] += Vector3(0, -0.10 * w, 0)
		elif ct < a: # присел, хвост и холка вверх
			var w := smoothstep(0.0, a * 0.7, ct); om = 16.0; tg["body"] = Vector3(-11, 0, 0) * w; tg["head"] = Vector3(-20, 0, 0) * w; tg["y"] = Vector3(0, -0.17 * w, 0.06 * w)
			for q in ["FR","FL"]: tg["l" + q] = Vector3(26, 0, 0) * w; tg["s" + q] = Vector3(-52, 0, 0) * w
			for q in ["BR","BL"]: tg["l" + q] = Vector3(46, 0, 0) * w; tg["s" + q] = Vector3(-84, 0, 0) * w
		elif ct < a + c + r * 0.35: # бросок
			var w := clampf((ct - a) / maxf(c + r * 0.35, 0.01), 0.0, 1.0); om = 38.0; tg["body"] = Vector3(lerpf(20, -14, w), 0, 0); tg["head"] = Vector3(lerpf(26, -26, smoothstep(0.35, 0.7, w)), sin(w * 20.0) * 16.0 * w, 0); tg["y"] = Vector3(0, sin(PI * w) * 0.26, -0.08); tg["tail"] = Vector3(34, 0, 0)
			for q in ["FR","FL"]: tg["l" + q] = Vector3(lerpf(84, 14, w), 0, 0); tg["s" + q] = Vector3(lerpf(-14, -20, w), 0, 0)
			for q in ["BR","BL"]: tg["l" + q] = Vector3(lerpf(-58, 20, w), 0, 0); tg["s" + q] = Vector3(lerpf(-6, -50, w), 0, 0)
		if ct > a + c + r: clip = ""
	for q in wc:
		var y: Vector3 = wc[q][0] - tg[q]; var j: Vector3 = wc[q][1] + y * om; var e := exp(-om * dt); wc[q][0] = tg[q] + (y + j * dt) * e; wc[q][1] = (wc[q][1] - j * (om * dt)) * e
		if q != "y": (b[q] as Node3D).rotation = wc[q][0] * (PI / 180.0)
	(b.body as Node3D).position = Vector3(0, 0.70, 0) + wc["y"][0]
var wc := {} # состояние суставов волка: [поза, скорость]
# ---------- смерть ----------
func die(back := true, heavy := false) -> void:
	dead = true; hold = false; look = Vector3.INF
	if quad:
		set_process(false); var s := 1.0 if randf() < 0.5 else -1.0; var tw := create_tween().set_parallel(true); tw.tween_property(pivot, "rotation:z", 1.5 * s, 0.42).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN); tw.tween_property(pivot, "position:y", 0.13, 0.42).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN); tw.tween_property(b.body, "position:y", 0.0, 0.42)
		for q in [["lFR",36],["lFL",14],["lBR",-30],["lBL",-8],["sFR",-50],["sFL",-24],["sBR",-40],["sBL",-18],["head",-28],["tail",-20]]: tw.tween_property(b[q[0]], "rotation", Vector3(q[1], randf_range(-10, 10), 0) * (PI / 180.0), 0.5).set_trans(Tween.TRANS_SINE)
		tw.chain().tween_method(func(v: float): _flash = v; setp("flash", v), 0.3, 0.0, 0.1); return
	var l: Array = Anim.DEATHS["back" if back else "front"]; var c: String = "diefly" if heavy and back else l.pick_random(); var k := randf_range(0.9, 1.15); _pl = [Vector3.INF, Vector3.INF]; play(c, 0.30 * k, 0.62 * k, 0.45); _fk = true
	if G.w and is_inside_tree(): get_tree().create_timer(randf_range(0.22, 0.5), false).timeout.connect(_drop)
## Оружие выпадает из рук и падает по физике
func _drop() -> void:
	if not is_inside_tree() or G.w == null: return
	for n in [weapR, weapL]:
		if n == null or not is_instance_valid(n) or n.get_child_count() == 0: continue
		var bb: AABB = (n.get_child(0) as MeshInstance3D).get_aabb(); var rb := RigidBody3D.new(); rb.collision_layer = 2; rb.collision_mask = 1; rb.mass = 2.0; var gx: Transform3D = n.global_transform; var sc := gx.basis.get_scale(); G.w.add_child(rb); rb.global_transform = Transform3D(gx.basis.orthonormalized(), gx * bb.get_center()); n.reparent(rb, true)
		var cs := CollisionShape3D.new(); var bx := BoxShape3D.new(); bx.size = (bb.size * sc).clamp(Vector3.ONE * 0.05, Vector3.ONE * 6.0); cs.shape = bx; rb.add_child(cs); rb.linear_velocity = Vector3(randf_range(-1.2, 1.2), 1.4, randf_range(-1.2, 1.2)); rb.angular_velocity = Vector3(randf_range(-4, 4), randf_range(-4, 4), randf_range(-4, 4)); tree_exiting.connect(rb.queue_free)
	weapR = null; weapL = null; grip = 0.0
func pose_dead() -> void:
	dead = true; var c: String = ["dieback","diefront","dieknees","dieside","diecrumple","diespin"].pick_random()
	for tr in Anim.clip(c): cur[tr[0]] = tr[2][-1] + (Vector3(randf_range(-6, 6), randf_range(-10, 10), randf_range(-8, 8)) if tr[0] in [2, 3, 4, 9, 10] else Vector3.ZERO)
	for i in 15: nb[i].rotation = cur[i] * (PI / 180.0)
	nb[0].position = Vector3(0, 0.95, 0) + cur[15]; set_process(false)
func dissolve(d := 1.4) -> void: create_tween().tween_method(func(v: float): setp("dissolve", v), 0.2, 1.05, d)
