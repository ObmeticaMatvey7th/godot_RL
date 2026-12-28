class_name Actor
extends Node3D
## Общая основа для героя, врагов и призванных: здоровье, эффекты, отбрасывание
var hp := 100.0
var max_hp := 100.0
var radius := 0.4
var team := 1 # 0 — герой и слуги, 1 — враги
var yaw := 0.0
var kb := Vector3.ZERO
var st := {} # эффекты: ключ -> {t, n, dps}
var rig: Rig
var alive := true
var boss := false
var invuln := 0.0
var frozen := 0.0
var stun := 0.0
var poise := 25.0
var poise_max := 25.0
var bind_t := 0.0
var weak_t := 0.0
var _tick := 0.0
func dir() -> Vector3: return Vector3(-sin(yaw), 0, -cos(yaw))
static func yaw_of(d: Vector3) -> float: return atan2(-d.x, -d.z)
## Реакция на удар: сторона зависит от того, откуда пришёлся удар
func local_push(d: Vector3) -> Vector3: return d.rotated(Vector3.UP, -yaw)
func hit_clip(d: Vector3) -> String:
	var q := local_push(d)
	if absf(q.x) > absf(q.z) * 1.2: return "hitL" if q.x > 0.0 else "hitR"
	if q.z < 0.0: return "hitB"
	return ["hitF", "hithead", "hitgut", "hitF"].pick_random()
func turn(d: Vector3, dt: float, sp := 12.0) -> void:
	if d.length_squared() > 0.0001: yaw = lerp_angle(yaw, yaw_of(d), 1.0 - exp(-dt * sp)); rig.rotation.y = yaw
func flat(p: Vector3) -> Vector3: return Vector3(p.x - position.x, 0, p.z - position.z)
func step(v: Vector3, dt: float) -> void:
	kb = kb.lerp(Vector3.ZERO, 1.0 - exp(-dt * 7.0)); position = G.w.slide(position + (v + kb) * dt, radius)
func slow() -> float:
	var s := 1.0
	if st.has("ice"): s *= 0.62 if not boss else 0.85
	return 0.0 if frozen > 0.0 or bind_t > 0.0 else s
## info: dmg, dir, kb, crit, e(эффекты), poise, src, unparry
func hurt(info: Dictionary) -> float:
	if not alive or invuln > 0.0: return 0.0
	var d: float = info.dmg
	if st.has("dark"): d *= 1.2
	hp -= d; rig.flash(1.0); rig.jolt(local_push(info.get("dir", Vector3.ZERO)), clampf(d / max_hp * 5.0, 0.35, 1.3))
	kb += (info.get("dir", Vector3.ZERO) as Vector3) * float(info.get("kb", 2.0)) * (0.12 if boss else 1.0) * clampf(0.45 / radius, 0.3, 1.0)
	if info.has("e"):
		for k in info.e: apply(k, info.e[k], d)
	if hp <= 0.0 and alive: hp = 0.0; alive = false; die(info)
	return d
func die(_info: Dictionary) -> void: pass
## chance в процентах; сверх 100% усиливает эффект
func apply(k: String, chance: float, base: float) -> void:
	if chance <= 0.0 or not alive or randf() * 100.0 > chance: return
	var pw := maxf(1.0, chance / 100.0) * (1.25 if G.pl and team == 1 and G.run.sub == "katana" else 1.0); var c := position + Vector3(0, 1.0, 0); var col: Color = DB.ECOL[k]; var s: Dictionary = st.get(k, {"t":0.0,"n":0,"dps":0.0}); s.n += 1
	match k:
		"fire": s.t = 3.2; s.dps = maxf(s.dps, base * 0.38 * pw)
		"poison": s.t = 6.0; s.n = mini(s.n, 8); s.dps = maxf(s.dps, base * 0.11 * pw)
		"rot": s.t = 5.0; s.dps = max_hp * (0.003 if boss else 0.018) * pw + base * 0.08
		"dark": s.t = 4.5
		"ice":
			s.t = 3.0
			if s.n >= 4: s.n = 0; frozen = 0.5 if boss else 1.6; G.w.fx.burst("magic", c, Vector3.UP, col, 1.6); G.w.fx.orb(c, 1.0, col); Sfx.at("ice", position); _proc(k, base)
		"bleed":
			s.t = 5.0; G.w.fx.burst("blood", c, Vector3.UP, Color(0,0,0,0), 0.7)
			if s.n >= 4: s.n = 0; _raw((base * 1.3 + max_hp * (0.012 if boss else 0.09)) * pw, col, 1.3); G.w.fx.burst("blood", c, Vector3.UP, Color(0,0,0,0), 1.9); G.w.paint(position, 1.5, 1, 0.9); Sfx.at("crit", position); _proc(k, base)
		"lightning":
			s.t = 0.3; var hit: Array = [self]; var from: Actor = self
			for i in 2 + int(pw):
				var nx = G.w.nearest(from.position, 5.5, team, hit)
				if nx == null: break
				G.w.fx.bolt(from.position + Vector3(0,1,0), nx.position + Vector3(0,1,0), col); nx._raw(base * 0.45 * pw, col, 0.85); hit.append(nx); from = nx
			G.w.fx.flash(c, col, 3.0, 6.0, 0.2); Sfx.at("zap", position); _proc(k, base)
	st[k] = s; _tint()
func _proc(k: String, base: float) -> void:
	if team != 1 or G.pl == null: return
	var n = G.pl.stat("u_bloom")
	if n > 0.0:
		G.w.fx.burst("petal", position + Vector3(0,1,0), Vector3.UP, Color(1.0,0.45,0.6), 1.6); G.w.fx.ring(position, 2.6, DB.ECOL[k], 0.4)
		for e in G.w.around(position, 2.6, 1): if e != self: e._raw(base * 0.5 * n, DB.ECOL[k], 0.9)
func _raw(d: float, col: Color, size := 0.8) -> void:
	if not alive or d <= 0.0: return
	hp -= d; G.w.fx.num(position + Vector3(0, 1.9, 0), d, col, size)
	if team == 1: G.run.dmg_done += d
	if hp <= 0.0: hp = 0.0; alive = false; die({"dmg": d, "dir": Vector3.ZERO})
func _tint() -> void:
	var c := Color(0,0,0,0)
	for k in st: c = DB.ECOL[k]; c.a = 0.55
	if frozen > 0.0: c = Color(0.55,0.85,1.0,1.6)
	rig.setp("status", c)
func tick_status(dt: float) -> void:
	invuln = maxf(0, invuln - dt); bind_t = maxf(0, bind_t - dt); weak_t = maxf(0, weak_t - dt); stun = maxf(0, stun - dt)
	if frozen > 0.0:
		frozen -= dt
		if frozen <= 0.0: _tint()
	if st.is_empty(): return
	_tick += dt; var ch := false
	for k in st.keys():
		st[k].t -= dt
		if st[k].t <= 0.0: st.erase(k); ch = true
	if _tick >= 0.5:
		_tick -= 0.5
		for k in ["fire", "poison", "rot"]:
			if st.has(k) and alive:
				_raw(st[k].dps * 0.5 * (st[k].n if k == "poison" else 1), DB.ECOL[k], 0.65)
				if k == "fire": G.w.fx.burst("ember", position + Vector3(0,1,0), Vector3.UP, Color(0,0,0,0), 0.8)
	if ch: _tint()
