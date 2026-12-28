class_name Foe
extends Actor
## Враг: патруль, погоня с обходом препятствий, читаемый замах, удар, восстановление
var kind := ""
var D := {}
var state := "idle"
var stt := 0.0
var home := Vector3.ZERO
var wander := Vector3.ZERO
var wt := 0.0
var elite := false
var bony := false
var dmg := 10.0
var spd := 3.0
var cool := 0.0
var strafe := 1.0
var tok := false
var node_id := -1
var guard := 0.0
var steer := Vector3.ZERO
var steer_t := 0.0
var goblin := false
var gob_hits := 0
var life := 0.0
var quest := false
var lunge_v := Vector3.ZERO
var aggro := false
var gscale := 1.0
var hit_ok := false
var warn: MeshInstance3D
var br_s := -1 # обучение: обстановка, тактика, срок, награда
var br_a := 0
var br_t := 0.0
var br_r := 0.0
var _chain := 0
var _nm := "" # текущее движение атаки
const STN := {"brute":"brute","exec":"great","ghoul":"claw","thorn":"bow","pyro":"staff","soldier":"shield","wraith":"claw","spear":"great","peasant":"great","skel":"shield"}
## Варианты атак каждого врага
const MOVES := {"peasant":["thrust","tsuki","low","over"],"wolf":["claw"],"thorn":["bow","bowq"],"brute":["slam","over","stomp"],"soldier":["slash","slash2","over","block","rise"],"spear":["thrust","tsuki","low","spinslash"],"pyro":["cast","castsweep","castup"],"exec":["slam","over","mace1"],"skel":["slash","slash2","over","thrust","kick"],"ghoul":["claw","claw2","clawboth","pounce"],"plague":["throwR","cast2","channel"],"wraith":["cast","cast2","channel"]}
func setup(k: String, sc := 1.0, el := false) -> void:
	kind = k; elite = el; D = DB.FOES[k]; gscale = sc; bony = k in ["skel", "wraith"]
	max_hp = D.hp * sc * (2.4 if el else 1.0); hp = max_hp; dmg = D.dmg * (1.0 + (sc - 1.0) * 0.42) * (1.3 if el else 1.0); spd = D.spd * randf_range(0.93, 1.07); radius = D.r; poise_max = D.get("poise", 18.0) * (2.0 if el else 1.0); poise = poise_max
	rig = Rig.new(); add_child(rig); rig.setup(k, STN.get(k, "none"), D.get("ghost", false), 0.14)
	if D.w != "": rig.attach(D.w, D.get("hand", "r") == "l", DB.ECOL.get(D.get("eff", ""), Color(1.0,0.7,0.3)))
	if D.has("w2"): rig.attach(D.w2, true)
	if D.get("ghost", false): rig.float_h = 0.35; rig.setp("tint", Color(0.55,0.85,1.0)); rig.setp("emi", Color(0.6,0.95,1.0))
	var s: float = D.get("scale", 1.0) * (1.18 if el else 1.0); scale = Vector3.ONE * s; radius *= s
	if el: rig.setp("status", Color(1.0,0.6,0.15,0.55)); rig.setp("emi", Color(1.0,0.5,0.1,2.0))
	home = position; yaw = randf() * TAU; rig.rotation.y = yaw; strafe = 1.0 if randf() < 0.5 else -1.0; cool = randf_range(0.2, 1.0)
func setup_goblin() -> void:
	kind = "goblin"; goblin = true; max_hp = 260.0 * (1.0 + 0.5 * G.run.biome); hp = max_hp; radius = 0.4; spd = 6.4; D = {"name":"Гоблин-скопидом","xp":20}; poise_max = 9999; poise = 9999; life = 11.0; aggro = true
	rig = Rig.new(); add_child(rig); rig.setup("goblin", "none"); scale = Vector3.ONE * 0.72; var s := G.mi("w_sack", G.cmat("char"), rig.b.chest, Vector3(0.05,0.2,0.32), Vector3(0.3,0,0), Vector3.ONE * 1.25); rig.mis.append(s); state = "flee"; Sfx.at("goblin", position)
func hurt(info: Dictionary) -> float:
	if guard > 0.0 and state != "wind" and frozen <= 0.0 and stun <= 0.0 and info.has("dir") and not info.get("zone", false):
		if (info.dir as Vector3).dot(dir()) < -0.35 and randf() < 0.55:
			info = info.duplicate(); info.dmg *= 0.25; info.erase("e"); Sfx.at("parry", position, -8.0); G.w.fx.burst("spark", position + dir() * 0.4 + Vector3(0,1.1,0), -dir())
	var d := super.hurt(info)
	if d <= 0.0: return d
	br_r -= d / max_hp * 1.4
	aggro_on(); Sfx.at("bone" if bony else "flesh", position, -8.0)
	if goblin:
		gob_hits += 1; Sfx.at("goblin", position, -4.0); for i in 2 + randi() % 3: G.w.drop_coin(position, 1 + int(G.run.biome))
	poise -= info.get("poise", 8.0)
	if poise <= 0.0 and alive and not boss: poise = poise_max; stun = maxf(stun, 0.45); interrupt(); rig.play(("stagger" if randf() < 0.3 else hit_clip(info.get("dir", Vector3.ZERO))) if stun < 0.8 else "stun", 0.08, 0.16, 0.3)
	return d
func interrupt() -> void:
	if state in ["wind", "strike"]: state = "chase"; cool = 0.7
	_free_tok(); lunge_v = Vector3.ZERO; if warn: warn.queue_free(); warn = null
	if stun > 0.8: rig.play("stun", 0.1, stun, 0.2)
func aggro_on() -> void:
	if aggro: return
	aggro = true; state = "chase"; cool = randf_range(0.1, 0.7)
	if not boss and not goblin and randf() < 0.55: rig.play(["alert", "taunt", "point", "alert"].pick_random(), 0.16, 0.3, 0.25); cool += 0.35
	for e in G.w.around(position, 9.0, 1): if e is Foe and not e.aggro and e.node_id == node_id: e.aggro_on()
func _free_tok() -> void:
	if tok: tok = false; G.w.tokens -= 1
func die(info: Dictionary) -> void:
	if br_s >= 0 and not boss: Brain.learn(kind, br_s, br_a, br_r - 0.6, -1)
	_free_tok(); G.w.foe_dead(self, info); rig.set_process(true); rig.visible = true; rig.die((info.get("dir", Vector3.ZERO) as Vector3).dot(dir()) <= 0.05, float(info.get("kb", 0.0)) >= 7.0 or float(info.get("dmg", 0.0)) > max_hp * 0.7)
	if warn: warn.queue_free(); warn = null
	Sfx.at("die", position, -4.0); G.w.paint(position, 1.1, 1, 0.8); set_process(false)
	if st.has("fire"):
		for e in G.w.around(position, 2.6, 1): e.apply("fire", 100.0, 22.0)
	var body := rig; var keep := kind in ["skel", "peasant", "soldier", "spear", "ghoul", "thorn"]
	remove_child(body); G.w.add_child(body); body.global_transform = global_transform * Transform3D(Basis(Vector3.UP, yaw), Vector3.ZERO)
	body.setp("status", Color(0,0,0,0)); var ent := {"node": body, "pos": position, "kind": kind if keep else "skel"}; G.w.corpses.append(ent)
	var tw := body.create_tween(); tw.tween_interval(14.0 if G.run.sub == "summon" else 3.5); tw.tween_callback(func(): G.w.corpses.erase(ent); body.dissolve(1.5)); tw.tween_interval(1.6); tw.tween_callback(body.queue_free); queue_free()
func target() -> Actor:
	var p: Actor = G.pl if G.pl.alive else null; var bd := position.distance_to(p.position) if p else 1e9
	for m in G.pl.minions: if is_instance_valid(m) and m.alive and position.distance_to(m.position) < bd * 0.6: p = m; bd = position.distance_to(m.position)
	return p
func _move_to(to: Vector3, sp: float, dt: float) -> Vector3:
	steer_t -= dt
	if steer_t <= 0.0: steer_t = randf_range(0.22, 0.38); steer = G.w.steer(position, to)
	var v := steer
	for e in G.w.enemies: # расталкивание
		if e == self: continue
		var d := Vector3(position.x - e.position.x, 0, position.z - e.position.z); var l := d.length_squared(); var rr: float = radius + e.radius + 0.35
		if l < rr * rr and l > 0.0001: v += d / sqrt(l) * 0.7
	return v.limit_length(1.0) * sp * slow()
func _process(dt: float) -> void:
	if G.pl == null or not alive: return
	var far := position.distance_squared_to(G.pl.position)
	if far > 2100.0 and not boss: rig.set_process(false); rig.visible = false; return
	rig.visible = true; rig.set_process(frozen <= 0.0); tick_status(dt); rig.combat = aggro and not goblin; rig.look = (G.pl.position + Vector3(0, 1.4, 0)) if aggro and not goblin else Vector3.INF
	if not alive: return
	stt += dt; cool -= dt; poise = minf(poise_max, poise + dt * poise_max * 0.2); guard = 1.0 if D.get("guard", false) else 0.0; var v := Vector3.ZERO
	if frozen > 0.0 or stun > 0.0: pass
	else: v = _think(dt)
	var p0 := position; step(v, dt); position.y = lerpf(p0.y, G.w.h(position.x, position.z), 1.0 - exp(-dt * 18.0))
	var mv := (position - p0) / maxf(dt, 0.0001); mv.y = 0; rig.speed = lerpf(rig.speed, mv.length() / scale.y, 0.3); var ld := mv.normalized().rotated(Vector3.UP, -yaw); rig.local_dir = Vector2(ld.x, -ld.z) if mv.length() > 0.2 else rig.local_dir
## Раз в полторы секунды враг подводит итог прошлой тактики и выбирает новую
func _decide(tg: Actor, dist: float, rg: float) -> void:
	var s := Brain.sense(self, tg, dist, rg); if br_s >= 0: Brain.learn(kind, br_s, br_a, br_r - 0.03, s)
	var was := br_a; br_s = s; br_a = Brain.pick(kind, s)
	if was == br_a and _act_is("late") and randf() < 0.8: br_a = [0, 1, 2, 3, 6].pick_random() # не повторяет один и тот же подвох
	br_t = randf_range(1.1, 1.9); br_r = 0.0; _chain = 0
func _act_is(a: String) -> bool: return Brain.ACT[br_a] == a
## Перемещение по выбранной тактике; возвращает скорость или INF, если пора вести себя как обычно
func _tactic(tg: Actor, to: Vector3, td: Vector3, dist: float, rg: float, dt: float) -> Vector3:
	var open_: bool = tg == G.pl and (G.pl.state == "hit" or (G.pl.state in ["attack", "skill"] and G.pl._hit_done) or (G.pl.state == "dodge" and G.pl.sttime > 0.28))
	match Brain.ACT[br_a]:
		"press", "combo": cool -= dt * 0.7
		"flank":
			var bh := tg.position - tg.dir() * (rg * 0.75 + tg.radius); var ang := absf(tg.dir().angle_to(-td)); if ang > 1.75 or br_t < 0.25: cool -= dt * 2.5; return Vector3.INF
			if dist < rg + 3.5: var tn := td.cross(Vector3.UP) * strafe; if (tn.dot(flat(bh)) < 0.0): strafe = -strafe
			cool = maxf(cool, 0.12); return _move_to(bh + td.cross(Vector3.UP) * strafe * 1.6, spd * 1.05, dt)
		"wait":
			if open_ and dist < rg + 1.8: cool = 0.0; return Vector3.INF
			if br_t < 0.2: return Vector3.INF
			cool = maxf(cool, 0.12); if dist < rg + 0.7: return (td.cross(Vector3.UP) * strafe * 0.45 - td * 0.55) * spd * slow()
			if dist < rg + 2.4: return td.cross(Vector3.UP) * strafe * 0.5 * spd * slow()
		"retreat":
			if dist < rg + 3.2 and br_t > 0.3: cool = maxf(cool, 0.15); return _move_to(position - td * 4.0, spd * 0.9, dt)
		"bait":
			if _chain == 0 and dist < rg + 0.5 and cool <= 0.1: _chain = 1; cool = 0.62; rig.play(_next_move(), 0.34, 0.01, 0.26); lunge_v = Vector3.ZERO; Sfx.at("swing", position, -14.0)
			if _chain == 1:
				if open_: cool = 0.0; _chain = 2; return Vector3.INF
				if cool > 0.3: return Vector3.ZERO
				if cool > 0.02: return -td * spd * 0.6 * slow()
				_chain = 2
	return Vector3.INF
func _think(dt: float) -> Vector3:
	if goblin: return _flee(dt)
	var tg := target(); if tg == null: aggro = false; state = "idle"
	if not aggro:
		if tg and position.distance_to(tg.position) < 11.5 and G.w.see(position, tg.position): aggro_on(); Sfx.at("growl", position, -8.0)
		wt -= dt
		if wt <= 0.0: wt = randf_range(2.0, 5.0); wander = home + Vector3(randf_range(-3,3), 0, randf_range(-3,3)) if randf() < 0.6 else position
		if flat(wander).length() > 0.6: var v := flat(wander).normalized(); turn(v, dt, 5.0); return v * spd * 0.3 * slow()
		return Vector3.ZERO
	var to := flat(tg.position); var dist := to.length() - tg.radius; var td := to.normalized(); var rg: float = D.rng * maxf(1.0, scale.y * 0.95)
	match state:
		"chase":
			br_t -= dt; if br_t <= 0.0 or br_s < 0: _decide(tg, dist, rg)
			turn(td, dt, 9.0); if Brain.on: var tv := _tactic(tg, to, td, dist, rg, dt); if tv != Vector3.INF: return tv
			var rngd: bool = D.ai in ["ranged", "caster"]
			if dist < rg and cool <= 0.0 and G.w.see(position, tg.position) and (rngd or G.w.tokens < 3 + int(G.run.biome)): _begin(tg, td, dist); return Vector3.ZERO
			if rngd: 
				if dist < 5.0: return _move_to(position - td * 4.0, spd * 0.85, dt)
				if dist < rg * 0.9: return td.cross(Vector3.UP) * strafe * spd * 0.4 * slow()
				return _move_to(tg.position, spd, dt)
			if dist < rg * 0.8 or (cool > 0.25 and dist < rg + 1.3): return (td.cross(Vector3.UP) * strafe * 0.45 - td * (0.35 if dist < rg * 0.7 else 0.0)) * spd * slow()
			return _move_to(tg.position, spd, dt)
		"wind":
			turn(td, dt, 5.0 if stt < _w * 0.7 else (7.0 if stt < _w * 0.9 and Brain.on and _act_is("late") else 0.6))
			if stt >= _w: state = "strike"; stt = 0.0; hit_ok = false; _strike(tg, td)
			return Vector3.ZERO
		"strike":
			if D.ai == "lunge":
				if not hit_ok and tg.alive and flat(tg.position).length() < radius + tg.radius + 0.75: hit_ok = true; tg.hurt(_inf(1.0, 4.0))
			if D.ai == "melee" and not hit_ok: # клинок опасен всё время удара, а не один кадр
				var r: float = (D.rng + 0.55) * scale.y
				if _hunts(): turn(td, dt, 3.9); lunge_v = dir() * lunge_v.length()
				for q in G.w.around(position, r, 0): if G.w._in_arc(position, yaw, q.position, r, _ar, q.radius) and q.hurt(_inf(1.0, 4.0)) > 0.0: hit_ok = true
			if stt >= _sd: state = "rec"; stt = 0.0; lunge_v = Vector3.ZERO
			return lunge_v
		"rec":
			if stt >= D.rec * (0.75 if elite else 1.0): state = "chase"; cool = randf_range(0.25, 1.1) * (0.6 if elite else 1.0); _free_tok(); strafe = -strafe if randf() < 0.4 else strafe; br_t = 0.0
			if state == "chase" and _chain == 0 and _act_is("combo") and D.ai in ["melee","brute"] and br_s >= 0 and dist < rg + 0.8: _chain = 1; cool = 0.0; br_t = 0.6
	return Vector3.ZERO
var _w := 0.5
var _sd := 0.2
var _ar := 2.3
func _inf(m: float, k: float) -> Dictionary: return {"dmg": dmg * m * (0.6 if weak_t > 0.0 else 1.0) * (0.85 if st.has("rot") else 1.0), "dir": dir(), "kb": k, "src": self}
func _begin(tg: Actor, td: Vector3, _dist: float) -> void:
	state = "wind"; stt = 0.0; _w = D.wind * randf_range(0.92, 1.2) * (0.85 if elite else 1.0); _sd = 0.16; if _act_is("late") and Brain.on: _w = Brain.late_wind(_w)
	if _chain == 1 and _act_is("combo"): _w *= 0.62; _chain = 2
	if D.ai in ["melee", "lunge", "brute"]: tok = true; G.w.tokens += 1
	yaw = lerp_angle(yaw, yaw_of(td), 0.5); _nm = _next_move(); rig.play(_nm, _w * 0.96, 0.32 if _nm == "pounce" else 0.11, D.rec * 0.8); G.w.fx.num(position + Vector3(0, 2.3 * scale.y, 0), "!", Color(1.0,0.35,0.2), 1.0)
	match D.ai:
		"brute": var p := position + td * 1.9 * scale.y; Zone.make(p, 2.5 * scale.y, _w + 0.05, _inf(1.0, 9.0), 1, Color(1.0,0.2,0.08), func(q: Vector3): G.w.fx.ring(q, 3.2, Color(0.9,0.7,0.5)); G.w.fx.burst("dust", q, Vector3.UP, Color(0,0,0,0), 1.6); G.w.fx.burst("stone", q); G.cam.shake(0.45); Sfx.at("boom", q); G.w.cut(q, 2.2)).follow = null; _sd = 0.3
		"caster": var c: Color = DB.ECOL[D.eff]; var p := tg.position + (tg.rig.speed * 0.35) * tg.dir(); var z := Zone.make(p, 2.3, _w + 0.35, _inf(1.0, 3.0), 1, c, func(q: Vector3): G.w.fx.boom(q, 2.6, c, "ember" if D.eff == "fire" else "magic"); Sfx.at("fire", q); if D.eff == "fire": G.w.paint(q, 1.8, 2, 0.8)); z.dur = 0.0 if D.eff == "fire" else 2.6; z.tickt = 0.65
		"melee": _sd = 0.225 if _hunts() else (0.18 if D.rng > 2.4 else 0.16)
func _hunts() -> bool: return Brain.on and (_act_is("late") or _act_is("wait"))
## Сколько враг проскакивает вперёд в ударе: выученные тактики наказывают кувырок назад
func _reach_v() -> float: return 16.0 if _act_is("late") or _act_is("wait") else (10.0 if _act_is("combo") else 6.0)
func _next_move() -> String: var a: Array = MOVES.get(kind, ["slash"]).filter(func(x): return x != _nm); return a.pick_random() if a.size() > 0 else MOVES[kind][0]
func _strike(tg: Actor, td: Vector3) -> void:
	var c := position + Vector3(0, 1.05 * scale.y, 0); var r: float = (D.rng + 0.55) * scale.y
	match D.ai:
		"melee":
			lunge_v = dir() * (clampf((flat(tg.position).length() - D.rng * 0.75 - tg.radius) / 0.16, 4.5, _reach_v()) if Brain.on else 4.5); Sfx.at("swing", position, -5.0); var th: bool = _nm in ["thrust","tsuki","kick","block"]; G.w.fx.slash(c, yaw, r, 60 if th else (300 if _nm == "spinslash" else 140), Color(1.0,0.75,0.6,0.8), _nm in ["slash2"], 1.3 if th or _nm == "over" else (-0.7 if _nm == "rise" else 0.1), 0.2); _ar = 0.9 if th else (TAU if _nm == "spinslash" else 2.3); G.w.smash_arc(position, yaw, r, _ar, dir() * 4.0, dmg)
		"lunge": _sd = 0.32; lunge_v = dir() * (D.rng + 1.5) / 0.32; Sfx.at("growl", position)
		"ranged":
			var c2: Color = Color(0.6,0.85,0.2) if D.proj == "thorn" else Color(0.55,0.9,1.0); var p := Proj.make(c + dir() * 0.6, td * (15.0 if D.proj == "thorn" else 9.5), _inf(1.0, 3.0), 1, "w_arrow" if D.proj == "thorn" else "", c2, 1.3 if D.proj == "thorn" else 1.0); p.life = 2.4; p.rad = 0.35; p.info.proj = true
			if D.proj == "soul": p.homing = 1.1
			Sfx.at("shoot" if D.proj == "thorn" else "magic", position, -5.0)
		"brute": Sfx.at("swing_heavy", position)
		"caster": Sfx.at("magic", position, -8.0)
func _flee(dt: float) -> Vector3:
	life -= dt
	if life <= 0.0: G.w.fx.burst("smoke", position + Vector3(0,0.6,0)); G.toast.emit("Гоблин улизнул…", Color("b8b0a0")); G.w.enemies.erase(self); queue_free(); return Vector3.ZERO
	wt -= dt; var away := -flat(G.pl.position)
	if wt <= 0.0 or flat(wander).length() < 1.0:
		wt = randf_range(0.7, 1.4); var best := -1e9
		for i in 9: var a := randf() * TAU; var q := position + Vector3(sin(a), 0, cos(a)) * randf_range(5, 9); if G.w.field(q.x, q.z) < -0.8: var sc := q.distance_to(G.pl.position) + randf() * 3.0; if sc > best: best = sc; wander = q
	var v := _move_to(wander, spd * (1.0 if away.length() < 8.0 else 0.55), dt); turn(v, dt, 12.0); return v
