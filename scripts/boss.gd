class_name Boss
extends Foe
## Владыки локаций. Бой строится из комбинаций: цепочек приёмов, которые не повторяются у других владык.
## Приём — метод с фазой 0 (замах, предупреждение) и 1 (удар)
## Комбинация: n — имя, s — приёмы, d — удобная дистанция [от, до], p — с какой фазы
const COMBOS := [
	[
		{n="Жатва", s=["a_sweep","a_back","a_quake"], d=[0,6], p=1}, {n="Поступь леса", s=["a_stomp","a_sweep","a_leap"], d=[0,7], p=1}, {n="Клетка корней", s=["a_cage","a_throw"], d=[3,14], p=1},
		{n="Рогатый натиск", s=["a_charge","a_back","a_charge"], d=[5,16], p=1}, {n="Листопад", s=["a_storm","a_leap"], d=[4,16], p=1}, {n="Споры", s=["a_spore","a_back","a_stomp"], d=[2,12], p=1},
		{n="Падение исполина", s=["a_tree","a_tree","a_quake"], d=[4,16], p=1}, {n="Каменный град", s=["a_throw","a_throw","a_leap"], d=[6,16], p=1}, {n="Сердце чащи", s=["a_whirl","a_quake","a_stomp"], d=[0,10], p=2},
	],
	[
		{n="Копьё рассвета", s=["m_jab1","m_jab2","m_jab3","m_lunge"], d=[0,7], p=1}, {n="Полумесяц", s=["m_moon","m_moon2","m_vault"], d=[3,14], p=1}, {n="Частокол", s=["m_volley","m_dash"], d=[5,16], p=1},
		{n="Знамя войны", s=["m_banner","m_jab2","m_jab3"], d=[0,9], p=1}, {n="Конница мёртвых", s=["m_cav","m_cav","m_lunge"], d=[4,16], p=1}, {n="Змеиный бросок", s=["m_dash","m_dash","m_dash","m_moon"], d=[4,16], p=1},
		{n="Огненное колесо", s=["m_twirl","m_vault","m_jab1"], d=[0,10], p=1}, {n="Клеймо", s=["m_brand","m_lunge","m_brand"], d=[3,16], p=1}, {n="Падение короны", s=["m_meteor","m_volley","m_moon2"], d=[0,16], p=2},
	],
	[
		{n="Операция", s=["v_hook","v_yank","v_amput"], d=[3,12], p=1}, {n="Вскрытие", s=["v_saw","v_wave"], d=[0,7], p=1}, {n="Скальпели", s=["v_fan","v_fan","v_hook","v_yank"], d=[4,16], p=1},
		{n="Наркоз", s=["v_gas","v_amput"], d=[2,14], p=1}, {n="Наложение швов", s=["v_stitch","v_stitch","v_fan"], d=[3,16], p=1}, {n="Электрошок", s=["v_shock","v_wave"], d=[2,14], p=1},
		{n="Операционная лампа", s=["v_lamp","v_saw"], d=[3,16], p=1}, {n="Обход палаты", s=["v_revive","v_hands"], d=[3,16], p=1}, {n="Последняя процедура", s=["v_inject","v_whirl","v_amput","v_amput"], d=[0,16], p=2},
	],
]
## Приём: [движение, замах, удар, пауза после, скорость доворота]
const MV := {
	"a_sweep":["a_sweep",0.78,0.20,0.14,4.0], "a_back":["a_back",0.50,0.20,0.16,4.5], "a_quake":["a_quake",0.95,0.20,0.35,3.0], "a_stomp":["a_stomp",0.62,0.16,0.18,3.0], "a_cage":["a_call",0.75,0.20,0.25,5.0], "a_spore":["a_spore",0.80,0.35,0.25,5.0],
	"a_charge":["a_charge",0.75,0.72,0.22,6.0], "a_leap":["a_leap",0.50,0.62,0.35,8.0], "a_tree":["a_tree",0.62,0.25,0.25,5.0], "a_storm":["a_storm",0.70,1.70,0.20,2.0], "a_throw":["a_throw",0.80,0.18,0.18,6.0], "a_whirl":["a_whirl",0.75,1.90,0.35,2.0],
	"m_jab1":["m_jab1",0.42,0.12,0.06,9.0], "m_jab2":["m_jab2",0.26,0.12,0.06,9.0], "m_jab3":["m_jab3",0.30,0.12,0.10,9.0], "m_lunge":["m_lunge",0.70,0.22,0.38,6.0], "m_moon":["m_moon",0.62,0.16,0.12,6.0], "m_moon2":["m_moon2",0.44,0.16,0.14,6.0], "m_vault":["m_vault",0.40,0.62,0.30,9.0],
	"m_volley":["m_volley",0.75,0.22,0.35,5.0], "m_banner":["m_kneel",0.80,0.30,0.30,3.0], "m_cav":["m_cav",0.70,0.25,0.30,6.0], "m_dash":["m_dash",0.32,0.26,0.05,14.0], "m_twirl":["m_twirl",0.45,1.30,0.15,4.0], "m_brand":["m_brand",0.50,0.20,0.55,6.0], "m_meteor":["m_meteor",0.55,1.55,0.35,6.0],
	"v_saw":["v_saw",0.60,1.20,0.20,3.0], "v_fan":["v_fan",0.48,0.14,0.22,7.0], "v_hook":["v_hook",0.75,0.18,0.05,6.0], "v_yank":["v_yank",0.10,0.20,0.05,2.0], "v_amput":["v_amput",1.05,0.14,0.40,3.5], "v_gas":["v_lob",0.55,0.18,0.45,6.0], "v_stitch":["v_stitch",0.60,0.18,0.30,5.0],
	"v_shock":["v_shock",0.70,0.60,0.35,5.0], "v_lamp":["v_lamp",0.70,0.30,0.50,5.0], "v_revive":["v_revive",0.75,0.30,0.25,4.0], "v_hands":["v_hands",0.60,0.25,0.45,4.0], "v_inject":["v_inject",0.50,0.45,0.15,4.0], "v_whirl":["v_whirl",0.60,0.16,0.35,6.0], "v_wave":["v_wave",0.62,0.18,0.35,4.0],
}
const PAL := [[Color(0.95,0.80,0.22), Color(0.80,1.0,0.45)], [Color(1.0,0.36,0.07), Color(1.0,0.86,0.42)], [Color(0.25,0.95,0.72), Color(0.95,0.10,0.16)]]
var B := {}
var bi := 0
var phase := 1
var last := ""
var awake := false
var seq: Array = []
var combo_name := ""
var combo_t := 0.0
var used := {} # сколько раз показана комбинация
var stats := {} # комбинация -> [попаданий, показов]: чему научился в этом бою
var _act := ""
var _cur := -1
var _hp0 := 0.0
var _rt := 0.0
var _bt := 0.0
var _tg: Actor
var _td := Vector3.FORWARD
var _spd_t := 0.0
var _land := Vector3.ZERO
var trail: Trail
var C1 := Color.WHITE
var C2 := Color.WHITE
var TC := Color.WHITE
func setup_boss(i: int, sc: float) -> void:
	bi = i; B = DB.BOSSES[i]; kind = B.id; boss = true; D = {"name":B.name,"rng":3.0,"rec":0.7,"xp":160,"ai":"boss","clip":"slam"}; max_hp = B.hp * sc; hp = max_hp; dmg = B.dmg * (1.0 + (sc - 1.0) * 0.5); spd = B.spd; radius = B.r; poise_max = 160.0; poise = poise_max; gscale = sc
	C1 = PAL[i][0]; C2 = PAL[i][1]; TC = C1.lerp(Color(1.0,0.10,0.06), [0.6, 0.6, 0.86][i])
	rig = Rig.new(); add_child(rig); rig.setup(B.id, ["brute","great","great"][i]); rig.attach(B.w, false, B.col); rig.setp("emi", B.col); scale = Vector3.ONE * B.scale; home = position; rig.rotation.y = yaw
	var l := OmniLight3D.new(); l.light_color = B.col; l.light_energy = 1.6; l.omni_range = 6; l.position = Vector3(0,1.4,-0.4); add_child(l)
func hurt(info: Dictionary) -> float:
	if not awake: return 0.0
	var i := info.duplicate(); var p := poise; var d := super.hurt(i)
	if alive and p > 0 and poise <= 0.0: poise = poise_max; stun = 2.4; interrupt(); rig.play("stun", 0.15, 2.1, 0.25); G.w.fx.num(position + Vector3(0,2.6 * scale.y,0), "ОГЛУШЁН", Color(1.0,0.85,0.4), 1.4); Sfx.play("bell", -6.0)
	if alive and phase == 1 and hp < max_hp * 0.5: _phase2()
	return d
func interrupt() -> void: seq = []; rig.position.y = 0.0; invuln = minf(invuln, 0.2); super.interrupt(); if state in ["wind","strike","gap"]: state = "chase"
func _tint() -> void:
	super._tint()
	if phase == 2 and st.is_empty(): rig.setp("status", Color(B.col.r, B.col.g, B.col.b, 0.4))
func wake() -> void:
	awake = true; aggro = true; state = "rec"; stt = 0.0; _rt = 1.7; trail = Trail.make(rig.weapR, [0.75,0.6,0.55][bi], [1.35,1.95,1.62][bi], C1, C2); rig.play(["a_intro","m_intro","v_intro"][bi], 0.7, 0.45, 0.6); Sfx.play("roar"); G.w.fx.bloom(position, 7.0, C1, C2, 1.6)
	after(1.05, func(): G.cam.shake(0.8); G.w.fx.crack(position + dir() * 2.0, 5.0, C1, C2, 2.4); G.w.fx.boom(position + dir() * 2.0, 5.0, C1, "stone"); Sfx.play("boom"))
func _phase2() -> void:
	phase = 2; invuln = 2.0; seq = []; state = "rec"; stt = 0.0; _rt = 2.0; lunge_v = Vector3.ZERO; rig.position.y = 0.0; rig.play(["a_roar","m_roar","v_laugh"][bi], 0.7, 0.7, 0.5); Sfx.play("roar"); G.w.hitstop(0.12); spd *= 1.15; rig.setp("status", Color(B.col.r, B.col.g, B.col.b, 0.6)); G.toast.emit(["Корни жаждут крови","Багровое пламя вырывается наружу","Операция ещё не окончена"][bi], B.col)
	G.w.fx.pillar(position, 2.0, 9.0, C1, 1.6); G.w.fx.vortex(6.0, C1, C2, 1.6, G.w.fx, position + Vector3(0,0.2,0))
	after(1.0, func(): G.w.fx.crack(position, 8.0, C1, C2, 2.6); G.w.fx.bloom(position, 9.0, C1, C2, 1.4); G.cam.shake(1.0); if G.pl.flat(position).length() < 6.0: G.pl.kb += -G.pl.flat(position).normalized() * 16.0)
func after(s: float, f: Callable) -> void: get_tree().create_timer(s, false).timeout.connect(func(): if alive and G.w: f.call())
## Объект по номеру: отложенные вызовы не держат ссылку на то, что могло исчезнуть
static func obj(id: int) -> Node3D: return instance_from_id(id) as Node3D if is_instance_id_valid(id) else null
# ---------- выбор и ход комбинаций ----------
func _think(dt: float) -> Vector3:
	if not awake: return Vector3.ZERO
	var tg := target(); if tg == null: return Vector3.ZERO
	_tg = tg; var to := flat(tg.position); var dist := to.length(); _td = to.normalized(); combo_t = maxf(0.0, combo_t - dt); _spd_t = maxf(0.0, _spd_t - dt)
	match state:
		"chase":
			turn(_td, dt, 5.5)
			if cool <= 0.0: _choose(dist); return Vector3.ZERO
			return _move_to(tg.position, spd, dt) if dist > 4.5 else (_td.cross(Vector3.UP) * strafe * 0.42 - _td * (0.3 if dist < 2.8 else 0.0)) * spd * slow()
		"wind":
			var m: Array = MV[_act]; turn(_td, dt, m[4] if stt < _w * 0.78 else 0.35)
			if stt >= _w: state = "strike"; stt = 0.0; _bt = 0.0; hit_ok = false; lunge_v = Vector3.ZERO; call(_act, 1)
			return Vector3.ZERO
		"strike":
			_during(dt)
			if stt >= _sd: lunge_v = Vector3.ZERO; state = "gap"; stt = 0.0
			return lunge_v
		"gap":
			turn(_td, dt, 3.0)
			if stt >= MV[_act][3] * _tempo():
				if seq.size() > 0: _step()
				else:
					state = "rec"; stt = 0.0; _rt = (1.35 if phase == 1 else 0.95) * randf_range(0.9, 1.15); stats[_cur][0] += 1 if G.pl.hp < _hp0 - 1.0 else 0; Brain.boss_result(bi, _cur, G.pl.hp < _hp0 - 1.0); rig.play(["a_pant","m_pant","v_pant"][bi], 0.3, _rt, 0.35)
		"rec": if stt > _rt: state = "chase"; cool = randf_range(0.3, 0.9) * (1.0 if phase == 1 else 0.6); strafe = -strafe
	return Vector3.ZERO
func _tempo() -> float: return (1.0 if phase == 1 else 0.86) * (0.78 if _spd_t > 0.0 else 1.0)
## Комбинация по дистанции; чаще те, что в этом бою доставали героя, реже — недавно показанные
func _choose(dist: float) -> void:
	var L: Array = COMBOS[bi]; var best := -1e9; var pick := 0
	for i in L.size():
		var c: Dictionary = L[i]; if c.p > phase or c.n == last: continue
		var s: Array = stats.get(i, [0, 0]); var v := randf() * 1.3 - float(used.get(i, 0)) * 0.55 + (float(s[0]) + 1.0) / (float(s[1]) + 2.0) * 0.9 + Brain.boss_score(bi, i) * 0.8
		if dist < c.d[0]: v -= (c.d[0] - dist) * 0.35
		if dist > c.d[1]: v -= (dist - c.d[1]) * 0.35
		if c.p == 2 and not used.has(i): v += 3.0
		if v > best: best = v; pick = i
	start_combo(pick)
func start_combo(i: int) -> void:
	var c: Dictionary = COMBOS[bi][i]; _cur = i; used[i] = used.get(i, 0) + 1; if not stats.has(i): stats[i] = [0, 0]
	stats[i][1] += 1; _hp0 = G.pl.hp; last = c.n; combo_name = c.n; combo_t = 4.0; seq = (c.s as Array).duplicate(); _step()
func _step() -> void:
	_act = seq.pop_front(); var m: Array = MV[_act]; var k := _tempo(); state = "wind"; stt = 0.0; _w = m[1] * k; if Brain.on and int(Brain.dodge.n) >= 6 and m[1] >= 0.45 and randf() < 0.35: _w = clampf(float(Brain.dodge.m) + 0.5, _w, _w * 1.4) # подстраивает удар под привычку уклоняться
	_sd = m[2]; yaw = lerp_angle(yaw, yaw_of(_td), 0.35); rig.play(m[0], _w * 0.97, _sd, maxf(m[3] * k + 0.18, 0.25)); call(_act, 0)
# ---------- общие заготовки ----------
func fwd(d: float) -> Vector3: return position + dir() * d
func reach() -> float: return 2.75 * scale.y
## Выпад, который подбирает расстояние до цели
func close_in(stop: float, mx := 13.0) -> void: lunge_v = dir() * clampf((flat(_tg.position).length() - stop) / maxf(_sd, 0.05), 1.5, mx)
func ribbon(t_: float) -> void: if trail and is_instance_valid(trail): trail.on = t_
func arc(mult: float, r: float, a: float, kbk := 7.0, tilt := 0.0, flip := false) -> void:
	var c := position + Vector3(0, 1.0 * scale.y, 0); G.w.fx.slash(c, yaw, r, int(rad_to_deg(minf(a, 5.4))), C1, flip, tilt, 0.32, 1.0); Sfx.at("swing_heavy", position); G.cam.shake(0.22); G.w.foe_arc(self, r, a, _inf(mult, kbk)); G.w.smash(fwd(2.0), 2.2, dir() * 6.0, 60.0); G.w.cut_arc(position, yaw, r, a)
func circ(p: Vector3, r: float, dl: float, mult: float, cb := Callable(), k := 6.0) -> Zone: return Zone.make(p, r, dl, _inf(mult, k), 1, TC, cb)
func ln(p: Vector3, y: float, L: float, w: float, dl: float, mult: float, cb := Callable(), two := false) -> Zone: return Zone.line(p, y, L, w, dl, _inf(mult, 6.0), TC, cb, two)
func ok_at(p: Vector3) -> bool: return G.w.field(p.x, p.z) < 0.5
func thorns(q: Vector3, n := 3, s := 1.0) -> void:
	for i in n: var o := Vector3(randf_range(-0.6,0.6), -0.15, randf_range(-0.6,0.6)) * s; G.w.fx.rise("p_deadtree%d" % (randi() % 2), G.surf("bark"), q + o, Vector3(randf_range(-0.45,0.45), randf() * 6.0, randf_range(-0.45,0.45)), Vector3.ONE * randf_range(0.28, 0.46) * s, 2.4 * s)
	G.w.fx.burst("stone", q); G.w.fx.burst("leaf", q + Vector3(0,0.5,0), Vector3.UP, C1, 1.5); Sfx.at("boom", q, -9.0)
# ========== АЛЬДРЕК ==========
func a_sweep(p: int) -> void:
	if p == 0: ribbon(_w + 0.45); return
	close_in(reach() * 0.7); arc(1.0, reach(), 3.4)
	for i in 5: G.w.fx.burst("leaf", position + dir().rotated(Vector3.UP, lerpf(-1.4, 1.4, i / 4.0)) * reach() * 0.8 + Vector3(0,1.0,0), dir(), Color(1.0,0.72,0.18), 1.8)
func a_back(p: int) -> void:
	if p == 0: ribbon(_w + 0.45); return
	close_in(reach() * 0.7); arc(0.9, reach(), 3.2, 7.0, 0.1, true)
	for i in 7: # терновая дуга перед стражем
		var q := position + dir().rotated(Vector3.UP, lerpf(1.1, -1.1, i / 6.0)) * (reach() + 1.6); if ok_at(q): var z := circ(q, 1.0, 0.18 + i * 0.05, 0.6, func(w: Vector3): thorns(w, 2, 0.8)); z.m.set_instance_shader_parameter("col", Color(TC, 0.7))
func a_quake(p: int) -> void:
	if p == 0: ribbon(_w + 0.4); _land = fwd(2.4 * scale.y); ln(position, yaw, 15.0, 2.6, _w + 0.05, 1.25, Callable()); return
	var d := dir(); var o := position; G.w.fx.crack(fwd(3.4), 4.4, C1, C2, 2.2); G.w.fx.boom(fwd(3.4), 3.8, C1, "stone"); G.cam.shake(0.9); Sfx.play("boom"); G.w.cut_line(o, o + d * 15.0, 1.5)
	for i in 9: after(i * 0.05, func(): var q := o + d * (3.0 + i * 1.45); if ok_at(q): thorns(q, 3, 1.05); G.w.fx.crack(q, 1.9, C1, C2, 1.5); G.cam.shake(0.22))
	if phase == 2: for s in [-0.5, 0.5]: var y2: float = yaw + s; ln(o, y2, 12.0, 1.8, 0.5, 0.9, func(_q: Vector3): var d2 := Vector3(-sin(y2), 0, -cos(y2)); for i in 7: thorns(o + d2 * (2.5 + i * 1.5), 2, 0.9))
func a_stomp(p: int) -> void:
	if p == 0: Zone.ring(position, 3.0, 6.4, _w + 0.10, _inf(1.0, 6.0), TC, func(q: Vector3): for i in 14: thorns(q + Vector3(sin(i * 0.449), 0, cos(i * 0.449)) * 4.7, 1, 1.15)); return
	G.w.fx.ring(position, 6.6, C1, 0.5); G.w.fx.crack(position, 6.4, C1, C2, 1.8); G.w.fx.burst("dust", position, Vector3.UP, Color(0,0,0,0), 2.4); G.cam.shake(0.7); Sfx.at("boom", position)
func a_cage(p: int) -> void: # кольцо корней: сначала безопасен центр, потом — снаружи
	if p == 0: G.w.fx.vortex(3.6, C1, C2, _w + 0.5, G.w.fx, _tg.position + Vector3(0,0.2,0)); _land = _tg.position; Zone.ring(_land, 1.7, 3.9, _w + 0.15, _inf(0.9, 3.0), TC, func(q: Vector3): for i in 12: thorns(q + Vector3(sin(i * 0.5236), 0, cos(i * 0.5236)) * 2.8, 1, 1.25)); return
	circ(_land, 2.3, 1.05, 1.25, func(q: Vector3): G.w.fx.bloom(q, 4.0, C1, C2, 0.8); G.w.fx.pillar(q, 1.6, 7.0, C1, 0.7); thorns(q, 5, 1.3); G.cam.shake(0.5))
func a_spore(p: int) -> void:
	if p == 0: G.w.fx.vortex(2.4, C2, C1, _w, self, Vector3(0,1.0,0)); return
	var n := 6 if phase == 1 else 9; Sfx.at("magic", position)
	for i in n:
		var pr := Proj.make(position + Vector3(0, 1.6, 0) + dir() * 1.2, dir().rotated(Vector3.UP, lerpf(-1.3, 1.3, i / (n - 1.0))) * randf_range(3.6, 5.2), _inf(0.35, 3.0), 1, "", Color(0.7,0.95,0.25), 1.5); pr.life = 3.6 + i * 0.12; pr.homing = 1.5; pr.rad = 0.55; pr.info.proj = true
		pr.on_end = func(q: Vector3): var g := Vector3(q.x, G.w.h(q.x, q.z), q.z); G.w.fx.boom(g, 2.0, Color(0.7,0.95,0.25), "magic"); for o in G.w.around(g, 1.9, 0): o.hurt({"dmg": dmg * 0.25, "dir": Vector3.UP, "kb": 1.0, "zone": true}); o.apply("poison", 100.0, dmg * 0.5)
func a_charge(p: int) -> void:
	if p == 0: ln(position, yaw_of(_td), 15.0, 2.8, _w, 0.0); G.w.fx.vortex(2.6, C1, C2, _w, self, Vector3(0,0.15,0)); return
	lunge_v = dir() * 20.0; Sfx.at("roar", position, -6.0); G.cam.shake(0.35)
func a_leap(p: int) -> void:
	if p == 0: return
	_land = _tg.position + _tg.dir() * minf(_tg.rig.speed * 0.25, 1.6); var v := flat(_land); lunge_v = v.limit_length(15.0) / _sd; _land = position + lunge_v * _sd; ribbon(_sd + 0.3); circ(_land, 3.6, _sd - 0.02, 1.35, _leap_land, 10.0); Sfx.at("swing_heavy", position)
func _leap_land(q: Vector3) -> void:
	G.w.fx.crack(q, 5.6, C1, C2, 2.2); G.w.fx.boom(q, 4.4, C1, "stone"); G.w.fx.bloom(q, 5.0, C1, C2); G.cam.shake(0.95); Sfx.play("boom"); G.w.cut(q, 4.0)
	for k in 1 + phase: var r0 := 3.9 + k * 2.3; Zone.ring(q, r0, r0 + 1.7, 0.42 + k * 0.40, _inf(0.7, 4.0), TC, func(w: Vector3): var n := 12 + k * 5; for i in n: var a := TAU * i / n; var s := w + Vector3(sin(a), 0, cos(a)) * (r0 + 0.8); if ok_at(s): thorns(s, 1, 0.95))
func a_tree(p: int) -> void: # золотое древо вырастает и падает вдоль полосы
	if p == 0:
		var y := yaw_of(_td) + (0.0 if seq.size() % 2 == 1 else randf_range(0.9, 1.4) * strafe); var d := Vector3(-sin(y), 0, -cos(y)); var b0 := _tg.position - d * 7.0 if seq.size() % 2 == 0 else position + d * 2.2; b0.y = G.w.h(b0.x, b0.z); var hold := Node3D.new(); G.w.add_child(hold); hold.position = b0; hold.rotation.y = y; G.mi("p_goldtrunk0", G.surf("bark"), hold, Vector3.ZERO, Vector3.ZERO, Vector3.ONE * 0.95); G.mi("f_goldleaves0", G.cmat("fol", {"wind":0.12}), hold, Vector3.ZERO, Vector3.ZERO, Vector3.ONE * 0.95); hold.scale = Vector3.ONE * 0.05
		var tm := _w + 0.75; var tw := hold.create_tween(); tw.tween_property(hold, "scale", Vector3.ONE, tm * 0.55).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); tw.tween_property(hold, "rotation:x", -1.48, tm * 0.45).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN); tw.tween_interval(1.0); tw.tween_property(hold, "position:y", b0.y - 2.0, 0.8); tw.tween_callback(hold.queue_free); G.w.fx.bloom(b0, 3.0, C1, C2, 1.2)
		ln(b0, y, 9.5, 3.4, tm, 1.3, func(_q: Vector3): G.w.fx.crack(b0 + d * 6.0, 5.0, C1, C2); G.cam.shake(0.8); Sfx.play("break_wood"); Sfx.play("boom", -3.0); for i in 6: var s := b0 + d * (1.5 + i * 1.5); G.w.fx.burst("leaf", s + Vector3(0,0.8,0), Vector3.UP, Color(1.0,0.7,0.16), 2.0); G.w.fx.burst("dust", s, Vector3.UP, Color(0,0,0,0), 1.8))
		return
	Sfx.at("magic", position, -4.0)
func a_storm(p: int) -> void: # двойная спираль листьев-лезвий
	if p == 0: G.w.fx.vortex(4.4, C1, C2, _w + _sd, self, Vector3(0,0.3,0)); return
	var a0 := yaw; var arms := 2 if phase == 1 else 3
	for i in 26: after(i * 0.062, func(): Sfx.at("swing", position, -14.0); for k in arms: var a := a0 + i * 0.36 + TAU * k / arms; var d := Vector3(sin(a), 0, cos(a)); var pr := Proj.make(position + Vector3(0,1.1,0) + d * 1.4, d * 8.5, _inf(0.42, 2.0), 1, "w_dagger", Color(1.0,0.75,0.2), 1.9); pr.curve = 2.5; pr.spin = 0.5; pr.life = 2.0; pr.info.proj = true; if i % 3 == 0: G.w.fx.burst("leaf", position + d * 2.0 + Vector3(0,1,0), d, Color(1.0,0.7,0.16), 1.4))
func a_throw(p: int) -> void:
	if p == 0: var m := G.mi("p_rock%d" % (randi() % 4), G.surf("rock", "rock", {"top_amt":0.8}), G.w, fwd(1.4) - Vector3(0,1.2,0), Vector3(randf()*6,0,0), Vector3.ONE * 0.75); var tw := m.create_tween(); tw.tween_property(m, "position", position + Vector3(0, 3.6 * scale.y * 0.62, 0), _w * 0.8).set_ease(Tween.EASE_OUT); tw.tween_interval(_w * 0.2); tw.tween_callback(m.queue_free); G.w.fx.crack(fwd(1.4), 1.8, C1, C2); return
	var q := _tg.position + _tg.dir() * _tg.rig.speed * 0.35; q.y = G.w.h(q.x, q.z); circ(q, 2.5, 0.72, 1.15, Callable(), 8.0)
	G.w.fx.lob("p_rock1", G.surf("rock", "rock", {"top_amt":0.8}), position + Vector3(0, 3.4, 0) + dir(), q, 3.2, 0.72, 0.85, func(w: Vector3): G.w.fx.chunks("stone", G.surf("rock"), w, 9, Vector3.UP * 3.0, 1.3); G.w.fx.boom(w, 3.0, C1, "stone"); G.w.fx.crack(w, 3.2, C1, C2); G.cam.shake(0.6); Sfx.play("boom", -2.0); for i in 5 + phase * 2: var a := randf() * TAU; var pr := Proj.make(w + Vector3(0,0.8,0), Vector3(sin(a), 0, cos(a)) * 11.0, _inf(0.2, 3.0), 1, "p_debstone0", C1, 1.2); pr.life = 0.7; pr.info.proj = true)
func a_whirl(p: int) -> void: # втягивающий вихрь с молотом
	if p == 0: ribbon(_w + _sd); G.w.fx.vortex(7.5, C1, C2, _w + _sd, self, Vector3(0,0.2,0)); circ(position, 4.4, _w, 0.0); return
	Sfx.at("roar", position, -8.0)
func _during(dt: float) -> void: # то, что длится весь удар
	_bt += dt
	match _act:
		"a_charge":
			if not hit_ok and flat(_tg.position).length() < radius * 1.5 + _tg.radius + 0.7: hit_ok = true; _tg.hurt(_inf(1.25, 12.0)); G.cam.shake(0.6)
			G.w.smash(position, 1.8, lunge_v * 0.5, 99.0)
			if _bt > 0.09: _bt = 0.0; var q := position; G.w.fx.burst("dust", q, Vector3.UP, Color(0,0,0,0), 1.5); G.w.cut(q, 1.5); circ(q, 1.35, 0.95, 0.65, func(w: Vector3): G.w.fx.bloom(w, 2.0, C1, C2, 0.7); G.w.fx.burst("petal", w + Vector3(0,0.4,0), Vector3.UP, Color(1.0,0.8,0.35), 1.6))
		"a_whirl":
			var d := G.pl.flat(position); if d.length() < 11.0 and d.length() > 1.5: G.pl.kb += d.normalized() * 15.0 * dt * 4.0 * clampf(1.2 - d.length() / 12.0, 0.2, 1.0)
			lunge_v = _td * spd * 0.75
			if _bt > 0.30: _bt = 0.0; G.w.fx.slash(position + Vector3(0,1.5,0), randf() * TAU, 4.6, 300, C1, false, randf_range(-0.1,0.1), 0.3, 1.0); Sfx.at("swing_heavy", position); G.w.foe_arc(self, 4.4, TAU, _inf(0.6, 9.0)); G.w.cut(position, 4.0); G.w.fx.burst("leaf", position + Vector3(0,1.4,0), Vector3.UP, C1, 2.0)
		"m_dash":
			if not hit_ok and flat(_tg.position).length() < radius + _tg.radius + 0.8: hit_ok = true; _tg.hurt(_inf(0.8, 6.0))
			if _bt > 0.05: _bt = 0.0; G.w.fx.burst("ember", position + Vector3(0,0.6,0), Vector3.UP, C1, 1.4); G.w.paint(position, 0.9, 2, 0.6)
		"m_twirl":
			if _bt > 0.12: _bt = 0.0; var n := int(stt / 0.12); var a := yaw + n * 0.55; for k in 2: var d := Vector3(sin(a + PI * k), 0, cos(a + PI * k)); var pr := Proj.make(position + Vector3(0,1.3,0) + d * 1.3, d * 10.5, _inf(0.45, 3.0), 1, "", C1, 0.85); pr.life = 1.7; pr.info.proj = true
			G.w.foe_arc(self, 2.2 * scale.y, 1.2, _inf(0.10, 3.0)) if _bt == 0.0 and randf() < 0.4 else null
		"v_saw":
			lunge_v = _td * 5.0 if flat(_tg.position).length() > 2.0 else Vector3.ZERO; turn(_td, dt, 2.2)
			if _bt > 0.17: _bt = 0.0; var q := fwd(1.9 * scale.y * 0.8); G.w.foe_arc(self, reach() * 0.95, 1.5, _inf(0.42, 2.0)); G.w.fx.burst("spark", q + Vector3(0,0.2,0), -dir() + Vector3.UP, Color(1.0,0.8,0.4), 1.9); G.w.fx.burst("blood", q + Vector3(0,0.5,0), Vector3.UP); G.w.paint(q, 0.9, 1, 0.8); Sfx.at("parry", position, -9.0); G.cam.shake(0.12); G.w.smash(q, 1.6, dir() * 5.0, 60.0)
# ========== МЕССАР ==========
func _jab(p: int, mult: float, L: float, n: int) -> void:
	if p == 0: ribbon(_w + 0.25); return
	close_in(L * 0.55, 15.0); var c := position + Vector3(0, 1.05 * scale.y, 0); G.w.fx.beam(c, c + dir() * L, 0.32, C1, C2, 0.26); Sfx.at("swing", position); G.cam.shake(0.14); for a in G.w.around(position, L, 0): if absf(dir().signed_angle_to(flat(a.position), Vector3.UP)) < 0.30 or flat(a.position).length() < 1.6: a.hurt(_inf(mult, 4.0))
	for i in n: var pr := Proj.make(c + dir() * L * 0.7, dir().rotated(Vector3.UP, (i - (n - 1) * 0.5) * 0.26) * 16.0, _inf(0.35, 2.0), 1, "", C1, 0.6); pr.life = 0.9; pr.info.proj = true
func m_jab1(p: int) -> void: _jab(p, 0.42, 5.6, 1)
func m_jab2(p: int) -> void: _jab(p, 0.42, 5.8, 2)
func m_jab3(p: int) -> void: _jab(p, 0.55, 6.2, 3)
func m_lunge(p: int) -> void:
	if p == 0: ribbon(_w + 0.5); ln(position, yaw_of(_td), 11.0, 1.9, _w + 0.03, 1.4); G.w.fx.vortex(1.4, C1, C2, _w, rig.weapR, Vector3(0,1.6,0)); return
	var o := position; var d := dir(); lunge_v = d * 26.0; var c := o + Vector3(0, 1.0 * scale.y, 0); G.w.fx.beam(c, c + d * 11.0, 0.45, C1, C2, 0.5); G.w.fx.firewall(o + d * 1.0, o + d * 11.0, 1.7, C1, C2, 1.6, 0.18); Sfx.play("fire"); Sfx.at("swing_heavy", o); G.cam.shake(0.6); G.w.smash(o + d * 5.0, 3.0, d * 8.0, 90.0)
	var z := Zone.line(o, yaw, 11.0, 1.2, 0.25, _inf(0.28, 0.0), Color(C1, 0.25)); z.dur = 1.3; z.tickt = 0.4; z.hide_live = true; for i in 8: G.w.paint(o + d * (1.0 + i * 1.3), 0.9, 2, 0.8)
func _moon(p: int, sg: float) -> void: # огненный полумесяц летит через арену
	if p == 0: ribbon(_w + 0.4); return
	arc(0.8, reach(), 2.6, 6.0, 0.35 * sg, sg < 0.0); var k := 1 if phase == 1 else 3; Sfx.play("fire", -3.0)
	for i in k:
		var d := dir().rotated(Vector3.UP, (i - (k - 1) * 0.5) * 0.55); var pr := Proj.make(position + Vector3(0,1.0,0) + d * 1.6, d * 14.0, _inf(0.95, 7.0), 1, "", C1, 0.01); pr.rad = 1.9; pr.pierce = 9; pr.life = 1.35; pr.info.proj = true; var m := MeshInstance3D.new(); m.mesh = Fx.arc_mesh(150, 0.42); m.material_override = G.cmat("slash"); m.scale = Vector3.ONE * 2.7; m.position.z = 1.9; m.rotation.z = 0.35 * sg; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; pr.body.add_child(m); m.set_instance_shader_parameter("col", C1); m.set_instance_shader_parameter("prog", 0.54); m.set_instance_shader_parameter("heavy", 1.0); for q in 3: Fx.fxm(2, C1, pr.body, Vector3((q - 1) * 1.1, -0.9, 0.2), Vector3(1.0,1.5,1.0))
func m_moon(p: int) -> void: _moon(p, 1.0)
func m_moon2(p: int) -> void: _moon(p, -1.0)
func m_vault(p: int) -> void: # прыжок с опорой на копьё — через голову героя
	if p == 0: return
	var over := _tg.position + _td * 3.2; if not ok_at(over): over = _tg.position - _td * 2.5
	var v := flat(over).limit_length(15.0); lunge_v = v / _sd; _land = position + v; ribbon(_sd + 0.2); G.w.fx.burst("ember", position, Vector3.UP, C1, 2.0)
	Zone.ring(_land, 1.9, 5.4, _sd + 0.12, _inf(1.0, 8.0), TC, func(q: Vector3): G.w.fx.ring(q, 5.8, C1, 0.45); G.w.fx.boom(q, 4.6, C1); G.cam.shake(0.6); Sfx.play("fire"); for i in 10: var a := TAU * i / 10; G.w.fx.pillar(q + Vector3(sin(a), 0, cos(a)) * 3.8, 0.7, 3.4, C1, 0.6))
func m_volley(p: int) -> void: # частокол: копья падают рядами и детонируют
	if p == 0: ribbon(_w); return
	var d := _td; var sd := d.cross(Vector3.UP); var o := _tg.position - d * 3.0; var n := 0; Sfx.play("fire", -4.0); G.w.fx.pillar(position, 0.8, 12.0, C1, 0.7)
	for row in 3 + phase - 1:
		for cx in range(-2, 3):
			if (cx + row) % 2 != 0 and phase == 1: continue
			var q := o + d * row * 2.6 + sd * (cx * 2.3 + randf_range(-0.4,0.4)); if not ok_at(q): continue
			q.y = G.w.h(q.x, q.z); var dl := 0.65 + n * 0.07; n += 1; var m := G.mi("w_bossspear", G.cmat("char"), G.w, q + Vector3(0, 17.0, 0), Vector3(PI + randf_range(-0.12,0.12), 0, randf_range(-0.12,0.12)), Vector3.ONE * 1.35); m.set_instance_shader_parameter("emi", C1); var tw := m.create_tween(); tw.tween_interval(dl - 0.18); tw.tween_property(m, "position:y", q.y + 1.9, 0.18).set_ease(Tween.EASE_IN); tw.tween_interval(1.0); tw.tween_callback(m.queue_free)
			circ(q, 1.15, dl, 0.8, func(w: Vector3): G.w.fx.crack(w, 1.6, C1, C2, 1.2); G.w.fx.burst("ember", w + Vector3(0,0.4,0), Vector3.UP, C1, 1.4); Sfx.at("parry", w, -10.0); circ(w, 1.9, 1.0, 0.7, func(x: Vector3): G.w.fx.boom(x, 2.4, C1); G.w.paint(x, 1.6, 2, 0.8); Sfx.at("fire", x, -6.0)))
func m_banner(p: int) -> void: # огненный крест медленно вращается вокруг знамени
	if p == 0: G.w.fx.vortex(2.4, C1, C2, _w, G.w.fx, fwd(1.2) + Vector3(0,0.2,0)); return
	var q := fwd(1.2); q.y = G.w.h(q.x, q.z); G.cam.shake(0.6); Sfx.play("fire"); G.w.fx.crack(q, 4.0, C1, C2, 3.0); G.w.fx.pillar(q, 1.0, 9.0, C1, 1.2); var pole := G.mi("p_pole0", G.surf("wood", "metal"), G.w, q, Vector3(0, yaw, 0), Vector3.ONE * 1.25); var fl: MeshInstance3D = G.w.cloth(Vector3.ZERO, 0, Vector2(1.3, 2.6), Color("8a1410"), {"ragged":0.25,"wind":0.24}); fl.reparent(pole, false); fl.position = Vector3(0.05,3.25,0.04); var T := 4.2 + phase * 0.8; var pt := pole.create_tween(); pt.tween_interval(T); pt.tween_property(pole, "scale", Vector3.ONE * 0.01, 0.25); pt.tween_callback(pole.queue_free)
	for i in phase + 1:
		var z := Zone.line(q, yaw + PI * i / (phase + 1.0), 8.5, 1.1, 0.75, _inf(0.42, 3.0), TC, Callable(), true); z.dur = T - 0.75; z.tickt = 0.3; z.spin = 0.62 * strafe; z.hide_live = true; var id := z.get_instance_id(); after(0.7, func(): var z2 := obj(id); if z2: var w := G.w.fx.firewall(Vector3(0,0,-8.5), Vector3(0,0,8.5), 1.9, C1, C2, T - 0.8, 0.3, z2); w.position = Vector3.ZERO)
func m_cav(p: int) -> void: # призрачная конница проносится сквозь арену, в строю есть брешь
	if p == 0: G.w.fx.pillar(position, 1.0, 5.0, C1, _w); return
	var d := _td; var sd := d.cross(Vector3.UP); var o := _tg.position - d * 13.0; var gap := randi_range(-2, 2); Sfx.play("roar", -6.0)
	for i in range(-3, 4):
		if i == gap: continue
		var s := o + sd * i * 2.1; ln(s, yaw_of(d), 26.0, 1.5, 0.85, 0.0)
		after(0.85, func():
			var pr := Proj.make(Vector3(s.x, _tg.position.y + 0.05, s.z), d * 21.0, _inf(0.95, 9.0), 1, "", C1, 0.01); pr.rad = 0.85; pr.pierce = 9; pr.life = 1.3; pr.info.proj = true; var r := Rig.new(); pr.body.add_child(r); r.setup("spear", "great", true); r.attach("w_spear", false, C1); r.setp("tint", Color(1.0,0.45,0.15)); r.setp("emi", Color(C1.r, C1.g, C1.b, 2.5)); r.speed = 6.5; r.combat = true; r.play("m_dash", 0.1, 1.4, 0.2); Fx.fxm(2, C1, pr.body, Vector3(0, 0, 0.5), Vector3(1.6, 2.2, 1.0)))
	after(0.95, func(): G.cam.shake(0.7); Sfx.play("boom", -4.0))
func m_dash(p: int) -> void: # зигзаг, за спиной остаётся стена пламени
	if p == 0: ribbon(_w + _sd + 0.2); return
	var side := 1.0 if seq.size() % 2 == 0 else -1.0; var v := _td.rotated(Vector3.UP, 0.62 * side if seq.size() > 0 and seq[0] == "m_dash" else 0.0); yaw = yaw_of(v); rig.rotation.y = yaw; var L := clampf(flat(_tg.position).length() + 1.5, 5.0, 8.5); lunge_v = v * L / _sd; var o := position; Sfx.at("fire", o, -4.0)
	after(_sd, func(): var e := position; if o.distance_to(e) > 1.0: G.w.fx.firewall(o, e, 1.8, C1, C2, 2.4, 0.12); var z := Zone.line(o, yaw_of(e - o), o.distance_to(e), 1.1, 0.12, _inf(0.32, 2.0), Color(C1, 0.3)); z.dur = 2.1; z.tickt = 0.4; z.hide_live = true)
func m_twirl(p: int) -> void:
	if p == 0: ribbon(_w + _sd + 0.2); G.w.fx.vortex(2.9, C1, C2, _w + _sd, self, Vector3(0, 0.3, 0)); return
	Sfx.at("fire", position)
func m_brand(p: int) -> void: # клеймо висит на герое и взрывается
	if p == 0: G.w.fx.beam(position + Vector3(0,2.4,0), _tg.position + Vector3(0,1.0,0), 0.12, C1, C2, _w); return
	for i in 1 + phase: after(i * 0.55, func(): if _tg and is_instance_valid(_tg): var z := circ(_tg.position, 2.4, 1.15, 1.0, func(q: Vector3): G.w.fx.boom(q, 3.2, C1); G.w.fx.bloom(q, 3.4, C1, C2, 0.7); G.w.fx.pillar(q, 1.3, 7.0, C1, 0.5); G.cam.shake(0.45); Sfx.play("fire", -2.0)); z.follow = _tg; z.hold_at = 0.42; G.w.fx.rune(_tg.position, 2.0, C1, 1.0))
	Sfx.at("magic", position)
func m_meteor(p: int) -> void: # взмывает в небо и падает кометой
	if p == 0: G.w.fx.vortex(3.4, C1, C2, _w, self, Vector3(0,0.2,0)); return
	invuln = _sd - 0.05; var tw := create_tween(); tw.tween_property(rig, "position:y", 12.0, 0.45).set_ease(Tween.EASE_OUT); G.w.fx.boom(position, 4.0, C1); G.w.fx.pillar(position, 1.4, 14.0, C1, 0.8); Sfx.play("fire")
	after(0.5, func(): _land = _tg.position + _tg.dir() * _tg.rig.speed * 0.3; position = Vector3(_land.x, position.y, _land.z); position = G.w.slide(position, radius); _land = position; circ(_land, 4.2, _sd - 0.52, 1.7, _meteor_land, 14.0))
	after(_sd - 0.24, func(): var t2 := create_tween(); t2.tween_property(rig, "position:y", 0.0, 0.22).set_ease(Tween.EASE_IN); G.w.fx.beam(position + Vector3(0,14,0), position, 0.9, C1, C2, 0.4))
func _meteor_land(q: Vector3) -> void:
	rig.position.y = 0.0; G.w.fx.boom(q, 6.0, C1); G.w.fx.crack(q, 7.0, C1, C2, 3.0); G.w.paint(q, 5.0, 2, 1.0); G.cam.shake(1.0); Sfx.play("boom"); Sfx.play("fire")
	for k in 3: var r0 := 4.4 + k * 2.1; Zone.ring(q, r0, r0 + 1.35, 0.5 + k * 0.42, _inf(0.7, 5.0), TC, func(w: Vector3): G.w.fx.ring(w, r0 + 1.6, C1, 0.4); var n := 14 + k * 4; for i in n: var a := TAU * i / n; Fx_flame(w + Vector3(sin(a), 0, cos(a)) * (r0 + 0.7)))
func Fx_flame(q: Vector3) -> void: var m := Fx.fxm(2, C1, G.w.fx, q, Vector3(1.3, 0.2, 1.0)); var tw := m.create_tween(); tw.tween_property(m, "scale:y", 2.2, 0.12); tw.tween_property(m, "scale:y", 0.01, 0.4); tw.tween_callback(m.queue_free)
# ========== ВАЛЬТЕР ==========
func _spatter(q: Vector3, r: float) -> void: G.w.fx.burst("blood", q + Vector3(0,0.6,0), Vector3.UP, Color(0,0,0,0), 2.0); G.w.paint(q, r, 1, 1.0)
func v_saw(p: int) -> void:
	if p == 0: ribbon(_w + _sd); Sfx.at("parry", position, -4.0); return
	Sfx.at("growl", position)
func v_fan(p: int) -> void: # скальпели зависают в воздухе и срываются в цель
	if p == 0: return
	var n := 7 + phase * 2; Sfx.at("swing", position)
	for i in n:
		var d := dir().rotated(Vector3.UP, lerpf(-1.1, 1.1, i / (n - 1.0))); var pr := Proj.make(position + Vector3(0, 1.5, 0) + d * 0.8, d * 13.0, _inf(0.45, 2.0), 1, "w_dagger", C1, 1.7); pr.life = 3.0; pr.info.proj = true
		var id := pr.get_instance_id(); after(0.28 + i * 0.015, func(): var q := obj(id) as Proj; if q: q.vel *= 0.02)
		after(0.75 + i * 0.07, func(): var pr2 := obj(id) as Proj; if pr2: var a := (_tg.position + Vector3(0,0.9,0) - pr2.position).normalized(); G.w.fx.beam(pr2.position, pr2.position + a * 9.0, 0.03, C1, C2, 0.3); pr2.vel = a * 25.0; Sfx.at("swing", pr2.position, -10.0))
func v_hook(p: int) -> void:
	if p == 0: ln(position, yaw_of(_td), 13.0, 1.3, _w + 0.02, 0.45); return
	var c := position + Vector3(0,1.5,0); _land = c + dir() * 13.0; hit_ok = false; Sfx.at("shoot", position)
	if absf(dir().signed_angle_to(flat(_tg.position), Vector3.UP)) < 0.16 and flat(_tg.position).length() < 13.0 and _tg.invuln <= 0.0: hit_ok = true; _land = _tg.position + Vector3(0,1.0,0); Sfx.play("parry")
	_links(c, _land, 0.45)
func _links(a: Vector3, b: Vector3, dur: float) -> void:
	var n := int(a.distance_to(b) / 0.32); var hold := Node3D.new(); G.w.add_child(hold)
	for i in n: var m := G.mi("w_coin", G.cmat("char"), hold, a.lerp(b, float(i) / n), Vector3(PI / 2 * (i % 2), yaw, PI / 2), Vector3(1.0, 1.0, 1.7)); m.set_instance_shader_parameter("tint", Color(0.45,0.5,0.52))
	G.mi("w_axe", G.cmat("char"), hold, b, Vector3(-PI / 2, yaw, 0), Vector3.ONE * 0.9); var tw := hold.create_tween(); tw.tween_interval(dur); tw.tween_callback(hold.queue_free)
func v_yank(p: int) -> void:
	if p == 0: return
	if hit_ok_prev(): var d := _tg.flat(position); _tg.kb += d.normalized() * maxf(d.length() - 2.6, 0.0) * 7.4; _links(position + Vector3(0,1.5,0), _tg.position + Vector3(0,1,0), 0.18); G.w.fx.burst("blood", _tg.position + Vector3(0,1,0)); G.cam.shake(0.4)
func hit_ok_prev() -> bool: return _land.distance_to(_tg.position + Vector3(0,1.0,0)) < 1.6
func v_amput(p: int) -> void: # долгий занос, мгновенный удар
	if p == 0: ribbon(_w + 0.35); ln(position, yaw_of(_td), 7.6, 2.2, _w + 0.05, 1.75, _amp); G.w.fx.flash(position + Vector3(0,3.5,0), C2, 3.0, 6.0, _w); return
	close_in(3.0, 9.0); G.w.fx.slash(position + Vector3(0,1.2 * scale.y,0), yaw, reach() * 1.15, 130, C2, false, 1.45, 0.3, 1.0); Sfx.play("swing_heavy")
func _amp(q: Vector3) -> void:
	var d := dir(); G.w.fx.crack(q + d * 4.0, 4.2, C2, C1, 2.0); G.cam.shake(0.9); Sfx.play("boom"); Sfx.play("crit", -4.0); for i in 5: _spatter(q + d * (1.4 + i * 1.5), 1.1)
	G.w.smash(q + d * 3.5, 3.0, d * 6.0, 90.0)
func v_gas(p: int) -> void:
	if p == 0: return
	for i in 2 + phase:
		var q := _tg.position + (Vector3.ZERO if i == 0 else Vector3(randf_range(-4.5,4.5), 0, randf_range(-4.5,4.5))); if not ok_at(q): continue
		q.y = G.w.h(q.x, q.z); var z := Zone.make(q, 2.0, 0.85 + i * 0.12, _inf(0.24, 0.0), 1, Color(0.3,0.95,0.6)); z.dur = 5.5; z.tickt = 0.55; z.grow = 0.22; z.puff = Color(0.16,0.42,0.30,0.55); G.w.fx.lob("p_urn0", G.surf("clay", "clay", {"tint_a":Color(0.4,0.8,0.7)}), position + Vector3(0,2.0,0), q, 2.4, 0.8 + i * 0.12, 0.7, func(w: Vector3): G.w.fx.chunks("clay", G.surf("clay", "clay"), w, 5, Vector3.UP * 2.0, 0.7); G.w.fx.burst("splash", w, Vector3.UP, C1, 1.6); Sfx.at("break_clay", w))
	Sfx.at("swing", position)
func v_stitch(p: int) -> void: # нити натягиваются через арену и лопаются
	if p == 0: return
	var a0 := randf() * PI; var n := 3 + phase; var c := _tg.position; Sfx.at("magic", position, -3.0)
	for i in n:
		var y := a0 + PI * i / n; var o := c + Vector3(randf_range(-1.2,1.2), 0, randf_range(-1.2,1.2)); var d := Vector3(-sin(y), 0, -cos(y)); var dl := 0.85 + i * 0.10; var up := Vector3(0, 0.55, 0)
		G.w.fx.beam(o - d * 11.0 + up, o + d * 11.0 + up, 0.035, C2, Color(1,0.8,0.8), dl); ln(o, y, 11.0, 0.85, dl, 0.75, func(_q: Vector3): G.w.fx.beam(o - d * 11.0 + up, o + d * 11.0 + up, 0.28, C2, Color(1,0.85,0.85), 0.35); for k in 5: G.w.fx.burst("blood", o + d * randf_range(-6,6) + up); Sfx.at("swing", o, -4.0), true)
func v_shock(p: int) -> void: # электроды и пентаграмма разрядов
	if p == 0: return
	var c := _tg.position; var a0 := randf() * TAU; var pt: Array = []; var R := 4.6
	for i in 5:
		var q := c + Vector3(sin(a0 + TAU * i / 5), 0, cos(a0 + TAU * i / 5)) * R; q.y = G.w.h(q.x, q.z); pt.append(q); var m := G.mi("w_spear", G.cmat("char"), G.w, q + Vector3(0, 9.0, 0), Vector3(PI, 0, 0), Vector3(1.4,1.1,1.4)); m.set_instance_shader_parameter("emi", C1); var tw := m.create_tween(); tw.tween_interval(i * 0.06); tw.tween_property(m, "position:y", q.y + 1.05, 0.16).set_ease(Tween.EASE_IN); tw.tween_interval(2.4); tw.tween_callback(m.queue_free); G.w.fx.flash(q + Vector3(0,1,0), C1, 2.0, 4.0, 1.0)
	for w in phase:
		for i in 5:
			var a: Vector3 = pt[i]; var b1: Vector3 = pt[(i + (2 if w == 0 else 1)) % 5]; var d := b1 - a
			ln(a, yaw_of(d), d.length(), 0.9, 0.95 + w * 0.85, 0.7, func(_q: Vector3): for k in 2: G.w.fx.bolt(a + Vector3(0,1.6,0), b1 + Vector3(0,1.6,0), C1, 0.10); G.w.fx.beam(a + Vector3(0,0.6,0), b1 + Vector3(0,0.6,0), 0.16, C1, Color(0.9,1,1), 0.3); G.w.fx.burst("magic", (a + b1) * 0.5 + Vector3(0,0.8,0), Vector3.UP, C1, 1.4))
		after(0.95 + w * 0.85, func(): Sfx.play("zap"); G.cam.shake(0.5); G.w.fx.flash(c + Vector3(0,2.5,0), C1, 9.0, 11.0, 0.3))
func v_lamp(p: int) -> void: # луч операционной лампы ползёт за героем
	if p == 0: return
	for i in phase:
		var q := _tg.position + Vector3(randf_range(-3,3), 0, randf_range(-3,3)) * (1.0 + i); var z := Zone.make(q, 1.55, 0.7, _inf(0.26, 0.0), 1, Color(0.85,1.0,0.95)); z.dur = 4.6; z.tickt = 0.26; z.chase = 3.5 - i * 0.8; var cone := Fx.fx2(4, Color(0.75,1.0,0.95), Color.WHITE, z, Vector3(0,6,0), Vector3(1.5, 12, 1.5)); cone.set_instance_shader_parameter("fade", 1.6); var sl := SpotLight3D.new(); sl.position = Vector3(0,11,0); sl.rotation.x = -PI / 2; sl.spot_range = 14; sl.spot_angle = 9; sl.light_energy = 14; sl.light_color = Color(0.8,1.0,0.95); z.add_child(sl)
	Sfx.at("bell", position, -6.0)
func v_revive(p: int) -> void:
	if p == 0: G.w.fx.vortex(4.0, C1, C2, _w + 0.4, self, Vector3(0,0.2,0)); return
	var live := G.w.enemies.filter(func(e): return not e.boss and e.alive).size(); Sfx.play("roar", -6.0)
	for i in clampi(1 + phase, 0, 4 - live):
		var q := position + _td.rotated(Vector3.UP, (i - 0.5 * phase) * 0.9) * 3.4; if G.w.corpses.size() > 0: var c: Dictionary = G.w.corpses.pop_back(); q = c.pos; if is_instance_valid(c.node): c.node.queue_free()
		G.w.fx.pillar(q, 0.9, 5.0, C1, 1.0); G.w.fx.bloom(q, 2.4, C1, C2); _spatter(q, 1.4); after(0.35, func(): var e := G.w.spawn("ghoul", q); if e: e.max_hp *= 0.6; e.hp = e.max_hp; e.aggro_on(); e.rig.play("getup", 0.3, 0.5, 0.3); e.rig.setp("status", Color(C1.r, C1.g, C1.b, 0.4)))
func v_hands(p: int) -> void: # мёртвые руки тянутся из-под плит и держат
	if p == 0: return
	var d := _td; var o := fwd(2.0); G.w.fx.crack(o, 3.0, C1, C2); G.cam.shake(0.4); Sfx.at("boom", o, -4.0)
	for i in 7:
		var q := o + d * i * 1.75 + d.cross(Vector3.UP) * sin(i * 1.3) * 0.7; if not ok_at(q): continue
		var z := circ(q, 1.35, 0.35 + i * 0.13, 0.5, func(w: Vector3): _spatter(w, 0.9); for k in 5: var a := TAU * k / 5 + randf(); var arm := G.w.fx.rise("ch_ghoul_farm", G.cmat("char"), w + Vector3(sin(a), 0.0, cos(a)) * 0.7 + Vector3(0,0.42,0), Vector3(PI + randf_range(-0.4,0.4), randf() * 6.0, randf_range(-0.4,0.4)), Vector3.ONE * 1.6, 1.0, 0.12, 1.1, 0.4); G.mi("ch_ghoul_hand", G.cmat("char"), arm, Vector3(0,-0.30,0)); Sfx.at("flesh", w, -4.0)); z.bind = 0.75
	if phase == 2: after(0.6, func(): circ(_tg.position, 2.2, 0.8, 0.8, func(w: Vector3): _spatter(w, 2.0); G.w.fx.bloom(w, 3.0, C1, C2)))
func v_inject(p: int) -> void:
	if p == 0: return
	_spd_t = 9.0; hp = minf(max_hp, hp + max_hp * 0.05); G.w.fx.num(position + Vector3(0,2.6 * scale.y,0), "+%d" % int(max_hp * 0.05), C1, 1.3); G.w.fx.pillar(position, 1.8, 8.0, C1, 1.2); G.w.fx.bloom(position, 5.0, C1, C2); G.w.fx.boom(position, 5.0, C1, "magic"); Sfx.play("heal"); circ(position, 4.0, 0.12, 0.4, Callable(), 14.0); rig.setp("status", Color(C1.r, C1.g, C1.b, 0.75))
func v_whirl(p: int) -> void: # пилы раскручиваются по спирали и возвращаются
	if p == 0: ribbon(_w); return
	Sfx.at("swing_heavy", position); var o := position
	for i in 1 + phase:
		var n := Node3D.new(); G.w.add_child(n); n.position = o; var m := G.mi("w_saw", G.cmat("char"), n, Vector3(0,0.9,0), Vector3(0, 0, PI / 2), Vector3.ONE * 1.2); m.set_instance_shader_parameter("emi", C1); G.w.fx.vortex(1.7, C1, C2, 3.4, n, Vector3(0,0.9,0)); var a0 := yaw + TAU * i / (1 + phase); var sg := strafe
		var tw := n.create_tween(); tw.tween_method(func(f: float): var a := a0 + sg * f * 9.5; var r := 1.6 + sin(f * PI) * 7.0; var q := o + Vector3(-sin(a), 0, -cos(a)) * r; n.position = Vector3(q.x, G.w.h(q.x, q.z), q.z); n.rotation.y = f * 60.0, 0.0, 1.0, 3.3); tw.tween_callback(n.queue_free)
		var z := Zone.make(o, 1.35, 0.25, _inf(0.5, 5.0), 1, Color(TC, 0.6)); z.follow = n; z.dur = 3.0; z.tickt = 0.28
func v_wave(p: int) -> void: # три клина кровавых шипов
	var n := 3 if phase == 1 else 5
	if p == 0: for i in n: Zone.make(position, 8.0, _w + 0.08, _inf(1.05, 7.0), 1, TC, Callable(), 0.42, yaw_of(_td) + (i - (n - 1) * 0.5) * 0.85); return
	var o := position; var y0 := yaw; G.cam.shake(0.7); Sfx.play("boom", -2.0); arc(0.6, reach(), 2.4, 5.0, -0.9)
	for i in n: for k in 5: after(k * 0.05, func(): var y := y0 + (i - (n - 1) * 0.5) * 0.85; var q := o + Vector3(-sin(y), 0, -cos(y)) * (1.8 + k * 1.35); if ok_at(q): _spatter(q, 1.0); G.w.fx.crack(q, 1.5, C2, C1, 1.0); for w in 2: G.w.fx.rise("p_debstone%d" % (randi() % 3), G.surf("carved", "carved", {"tint_a":Color(0.6,0.05,0.06),"scale_a":1.2}), q + Vector3(randf_range(-0.5,0.5), 0.2, randf_range(-0.5,0.5)), Vector3(randf_range(-0.4,0.4), randf() * 6.0, randf_range(-0.4,0.4)), Vector3(2.0, 5.5 + k * 0.5, 2.0) * randf_range(0.8, 1.2), 1.8, 0.08, 0.5, 0.4))
