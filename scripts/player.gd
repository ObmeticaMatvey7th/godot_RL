class_name Player
extends Actor
var stam := 100.0
var max_stam := 100.0
var sub := ""
var S := {} # подкласс
var W := {} # оружие
var mods := {}
var state := "free" # free, attack, dodge, parry, skill, hit, dead
var sttime := 0.0
var combo := 0
var combo_t := 0.0
var buf := ""
var buf_t := 0.0
var aim := Vector3.FORWARD
var cds := {"skill":0.0}
var buffs := {} # ключ -> время
var dash_left := 0
var dash_dir := Vector3.ZERO
var stam_wait := 0.0
var flask := 3
var regen_t := 0.0
var minions: Array[Actor] = []
var infuse_t := 0.0
var whirl_t := 0.0
var _wtick := 0.0
var _step := 0.0
var _rec := 0.0
var bot := false
var bot_in := {}
var hurt_t := 0.0
var steps_n := 0
var dodged := false
var light: OmniLight3D

func setup() -> void:
	team = 0; sub = G.run.sub; S = DB.SUBS[sub]; rig = Rig.new(); add_child(rig); rig.setup(sub, S.idle); equip_visual(); refresh()
	hp = max_hp if G.run.hp < 0 else minf(G.run.hp, max_hp); stam = max_stam; poise = 30
	flask = 3 + int(stat("flask")) if G.run.flask < 0 else int(G.run.flask)
	light = OmniLight3D.new(); light.position = Vector3(0, 2.4, 0.6); light.omni_range = 7.5; light.omni_attenuation = 1.3; light.light_color = Color(1.0,0.82,0.58); light.light_energy = [0.25,0.7,1.5][G.run.biome]; light.light_volumetric_fog_energy = 0.15; add_child(light)
func equip_visual() -> void:
	W = DB.WEAPONS[G.run.weapon.id]; var left_main: bool = W.mesh == "w_bow"; rig.attach(W.mesh, left_main, W.col, W.get("gem", ""))
	if W.has("mesh2"): rig.attach(W.mesh2, true, W.col)
	rig.setp("emi", W.col)
func refresh() -> void:
	mods = {}; var add := func(m: Dictionary, n := 1.0) -> void: for k in m: mods[k] = mods.get(k, 0.0) + m[k] * n
	add.call(S.passive); add.call(W.m); add.call(G.run.talisman.get("mods", {})); add.call(G.run.amulet.get("mods", {}))
	for r in G.run.rings: add.call(r.get("mods", {}))
	for u in G.run.ups: add.call(DB.UPS[u][1], G.run.ups[u])
	for u in DB.META: add.call(DB.META[u][4], G.meta_rank(u))
	var old := max_hp; max_hp = S.hp + stat("hp") + (G.run.level - 1) * 3.0; max_stam = S.stam + stat("stam")
	if alive and max_hp > old and old > 0: hp += max_hp - old
	hp = minf(hp, max_hp)
func stat(k: String) -> float: return mods.get(k, 0.0)
func low() -> float: return clampf(1.0 - hp / max_hp, 0.0, 1.0)
func dmg_mult() -> float:
	var m := 1.0 + stat("dmg") * 0.01
	if stat("sp_move") > 0: m += (stat("move") + (30 if buffs.has("haste") else 0)) * 0.006
	if stat("sp_berserk") > 0: m += low() * 0.6
	if sub == "dual": m += low() * (1.0 + 0.35 * stat("u_rage")); if buffs.has("rage"): m += 0.3
	if buffs.has("cry"): m += 0.35
	if buffs.has("pact"): m += 0.4
	return m
func base() -> float: return (W.dmg + (minf(G.run.coins * 0.2, 60.0) * clampf(W.t / 0.9, 0.35, 1.0) if stat("sp_coin") > 0 else 0.0)) * (1.0 + (G.run.level - 1) * 0.035)
func effects(sc := 1.0) -> Dictionary:
	var e := {}
	for k in DB.EFFECTS: var v := stat("e_" + k) * sc; if v > 0.0: e[k] = v
	if infuse_t > 0.0: var k2: String = _inf_key(); e[k2] = e.get(k2, 0.0) + 60.0 + 25.0 * stat("u_infuse")
	return e
func _inf_key() -> String:
	for k in DB.EFFECTS: if stat("e_" + k) > 0.0: return k
	return "lightning"
func hitinfo(mult: float, kbk := 3.0, spell := false) -> Dictionary:
	var c := randf() * 100.0 < 5.0 + stat("crit"); var d := base() * mult * dmg_mult() * randf_range(0.92, 1.08) * (1.0 + stat("spell") * 0.01 if spell else 1.0)
	if c: d *= 1.6 + stat("critd") * 0.01
	return {"dmg": d, "kb": kbk, "crit": c, "e": effects(), "poise": 10.0 * mult * clampf(W.t / 0.5, 0.5, 2.0)}
## Единая точка нанесения урона врагу
func deal(e: Actor, i: Dictionary) -> void:
	if not e.alive: return
	var hp0 := e.hp; var d := e.hurt(i)
	if d <= 0.0: return
	G.run.dmg_done += d; var c := e.position + Vector3(0, 1.1 * e.scale.y, 0)
	G.w.fx.num(c + Vector3(0, 0.9, 0), d, Color(1.0,0.82,0.3) if i.get("crit", false) else Color(0.96,0.94,0.9), 1.35 if i.get("crit", false) else 0.95)
	G.w.fx.burst("blood" if not e.get("bony") else "stone", c, (i.get("dir", Vector3.UP) as Vector3) + Vector3(0, 0.5, 0)); G.w.fx.burst("spark", c, Vector3.UP, W.col, 0.8)
	if randf() < 0.6: G.w.paint(e.position + (i.get("dir", Vector3.ZERO) as Vector3) * randf_range(0.4, 1.3), randf_range(0.4, 0.9), 1, 0.6)
	var hv := clampf(minf(d, hp0) / 60.0, 0.15, 1.0); G.cam.shake(0.08 + 0.22 * hv * (1.6 if i.get("crit", false) else 1.0)); Sfx.at("crit" if i.get("crit", false) else ("hit_heavy" if d > 45 else "hit"), e.position)
	if not i.get("zone", false): G.w.hitstop(0.02 + 0.05 * hv)
	var heal := d * stat("steal") * 0.01 + (d * 0.06 if buffs.has("pact") else 0.0) + (d * 0.03 if e.st.has("dark") else 0.0); if heal > 0.0: heal_hp(minf(heal, 12.0), false)
	if stat("u_wind") > 0: buffs["wind"] = 2.5
func heal_hp(v: float, show := true) -> void:
	if not alive: return
	hp = minf(max_hp, hp + v)
	if show: G.w.fx.num(position + Vector3(0,2.2,0), "+%d" % int(v), Color(0.55,0.95,0.45), 1.1); G.w.fx.burst("heal", position + Vector3(0,0.6,0))
func hurt(info: Dictionary) -> float:
	if not alive or invuln > 0.0 and not info.get("dot", false):
		if alive and state == "dodge" and not dodged and not info.get("zone_tick", false): dodged = true; G.count("dodges"); G.w.fx.num(position + Vector3(0,2.3,0), "Уклонение", Color(0.7,0.85,1.0), 0.8)
		return 0.0
	var src: Actor = info.get("src") if is_instance_valid(info.get("src")) else null
	if state == "parry" and sttime < 0.26 * (1.0 + stat("parry") * 0.01) and not info.get("dot", false): _parried(src, info); return 0.0
	var d: float = info.dmg * (1.0 - clampf(stat("armor") * 0.01, 0.0, 0.65)) * (0.55 if buffs.has("skin") else 1.0)
	if state == "parry": d *= 0.45
	if whirl_t > 0.0: d *= 0.7
	hp -= d; hurt_t = 1.0; if src is Foe: src.br_r += 0.5 + d / max_hp * 3.0
	rig.flash(0.8); rig.jolt(local_push(info.get("dir", Vector3.ZERO)), 0.9); G.w.dmg_taken(); regen_t = 0.0; G.w.fx.num(position + Vector3(0,2.1,0), d, Color(1.0,0.25,0.2), 1.1)
	if not info.get("dot", false):
		G.cam.shake(0.45); Sfx.play("hurt"); G.w.fx.burst("blood", position + Vector3(0,1.1,0), info.get("dir", Vector3.UP)); kb += (info.get("dir", Vector3.ZERO) as Vector3) * info.get("kb", 3.0)
		if d > max_hp * 0.13 and not (sub == "great" and state in ["attack", "skill"]) and state in ["free", "attack", "parry"]: state = "hit"; sttime = 0.0; _rec = 0.34; rig.play(hit_clip(info.get("dir", Vector3.ZERO)), 0.07, 0.12, 0.2)
		if stat("sp_thorns") > 0 and src and src.alive: src.hurt({"dmg": d * 0.6 + 6.0, "dir": Vector3.ZERO, "kb": 0.0}); G.w.fx.num(src.position + Vector3(0,2,0), d * 0.6 + 6.0, Color(0.7,0.9,0.3), 0.8)
	if hp <= 0.0:
		if stat("sp_revive") > 0 and G.run.revive: G.run.revive = false; hp = max_hp * 0.4; invuln = 2.0; G.w.fx.boom(position, 5.0, Color(1.0,0.85,0.4), "heal"); G.toast.emit("Кольцо последнего шанса рассыпалось светом", Color("f0c860")); Sfx.play("bell"); return d
		hp = 0.0; alive = false; state = "dead"; rig.die(local_push(info.get("dir", Vector3.ZERO)).z >= -0.1, d > max_hp * 0.4); Sfx.play("death"); G.w.player_dead()
	return d
func _parried(src: Actor, info: Dictionary) -> void:
	invuln = 0.55; G.count("parries"); Sfx.play("parry"); var c := position + dir() * 0.7 + Vector3(0,1.3,0); G.w.fx.burst("spark", c, dir() + Vector3.UP, Color(1.0,0.85,0.5), 1.8); G.w.fx.flash(c, Color(1.0,0.8,0.45), 8.0, 7.0, 0.25); G.w.fx.orb(c, 0.8, Color(1.0,0.85,0.55), 0.2); G.w.hitstop(0.11); G.cam.shake(0.35); stam = minf(max_stam, stam + 30.0); cds.skill = maxf(0.0, cds.skill - 1.5)
	G.w.fx.num(position + Vector3(0,2.4,0), "ПАРИРОВАНИЕ", Color(1.0,0.86,0.5), 1.1); state = "free"; rig.play("guardhit" if sub == "battle" else ["rise", "dualUp"].pick_random(), 0.05, 0.1, 0.25)
	if src and src.alive: src.poise = 0.0; src.stun = maxf(src.stun, 0.6 if src.boss else 1.5); if src.has_method("interrupt"): src.interrupt()
	if stat("u_counter") > 0 or sub == "dual": var r := 2.8; G.w.fx.slash(c - dir() * 0.7, yaw, r, 300, W.col, false, 0.1, 0.25, 0.8); G.w.hit_arc(position, yaw, r, TAU, hitinfo(1.1 + 0.8 * stat("u_counter"), 6.0)); buffs["rage"] = maxf(buffs.get("rage", 0.0), 2.5)
	if sub == "battle":
		var r := 3.2 + 0.6 * stat("u_nova"); G.w.fx.boom(position, r, DB.ECOL[_inf_key()] if infuse_t > 0 else W.col, "magic"); G.w.hit_arc(position, yaw, r, TAU, hitinfo(1.2 + 0.3 * stat("u_nova"), 7.0, true))
		if stat("u_bulwark") > 0: heal_hp(8.0 + 7.0 * stat("u_bulwark"))
	if info.get("proj", false): pass
func die(_i: Dictionary) -> void: pass
# ---------- управление ----------
func pressed(a: String) -> bool: return bot_in.get(a, false) if bot else (Input.is_action_pressed(a) and not G.hud.blocking())
func _unhandled_input(ev: InputEvent) -> void:
	if bot or not alive or G.hud.blocking(): return
	for a in ["attack", "skill", "dodge", "a1", "a2", "a3", "flask"]:
		if ev.is_action_pressed(a): press(a)
	if ev.is_action_pressed("use"): G.w.interact()
func press(a: String) -> void: buf = a; buf_t = 0.28
func _aim() -> void:
	if bot: return
	var js := Vector2(Input.get_joy_axis(0, JOY_AXIS_RIGHT_X), Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y))
	if js.length() > 0.35: aim = (G.cam.right() * js.x - G.cam.fwd() * js.y).normalized(); return
	if G.hud.pad: 
		var n := G.w.nearest(position, 9.0, 1); if n: aim = flat(n.position).normalized()
		return
	var mp := get_viewport().get_mouse_position(); var o := G.cam.project_ray_origin(mp); var d := G.cam.project_ray_normal(mp); var y := position.y + 0.9
	if absf(d.y) > 0.01: var p := o + d * ((y - o.y) / d.y); var v := flat(p); if v.length() > 0.25: aim = v.normalized()
func _process(dt: float) -> void:
	if G.w == null or rig == null: return
	RenderingServer.global_shader_parameter_set("player_pos", position); hurt_t = maxf(0.0, hurt_t - dt * 2.2)
	if not alive: position.y = G.w.h(position.x, position.z); return
	_aim(); tick_status(dt); sttime += dt; since_dodge += dt; buf_t -= dt; combo_t -= dt; infuse_t = maxf(0, infuse_t - dt); stam_wait -= dt; regen_t += dt; G.run.time += dt
	for k in cds: cds[k] = maxf(0.0, cds[k] - dt)
	for k in buffs.keys():
		buffs[k] -= dt
		if buffs[k] <= 0.0: buffs.erase(k)
	if stam_wait <= 0.0: stam = minf(max_stam, stam + 38.0 * dt)
	var rg := stat("regen"); if rg > 0.0: hp = minf(max_hp, hp + rg * dt)
	minions = minions.filter(func(m): return is_instance_valid(m) and m.alive)
	var iv := Vector2.ZERO
	if bot: iv = bot_in.get("move", Vector2.ZERO)
	elif not G.hud.blocking(): iv = Input.get_vector("left", "right", "up", "down")
	var wish := (G.cam.right() * iv.x - G.cam.fwd() * iv.y); var spd: float = S.move * (1.0 + stat("move") * 0.01) * (1.3 if buffs.has("haste") else 1.0) * (1.0 + 0.15 * stat("u_wind") if buffs.has("wind") else 1.0) * (1.2 if buffs.has("rage") else 1.0) * slow()
	var v := Vector3.ZERO; if buf_t > 0.0: _try(buf, wish)
	match state:
		"free": v = wish * spd; var rng: bool = S.cls != "melee"; turn(aim if (rng and wish.length() < 0.1) or G.w.combat_t > 0.0 else (wish if wish.length() > 0.1 else dir()), dt, 13.0)
		"attack":
			v = wish * spd * (0.5 if S.cls != "melee" else 0.22) + _lunge; _lunge = _lunge.lerp(Vector3.ZERO, 1.0 - exp(-dt * 9.0)); turn(aim, dt, 16.0 if sttime < _hit_t else 3.0)
			if not _hit_done and sttime >= _hit_t: _hit_done = true; _strike()
			if sttime >= _rec: state = "free"
		"skill":
			v = wish * spd * (0.95 if whirl_t > 0 else 0.15) + _lunge; _lunge = _lunge.lerp(Vector3.ZERO, 1.0 - exp(-dt * 7.0))
			if whirl_t > 0.0: _whirl(dt)
			else:
				turn(aim, dt, 14.0 if sttime < _hit_t else 2.0)
				if not _hit_done and sttime >= _hit_t: _hit_done = true; _skill_fire()
				if sttime >= _rec: state = "free"
		"dodge":
			var f := clampf(sttime / _rec, 0.0, 1.0); v = dash_dir * _dspd * (1.0 - f * f * 0.75)
			if sub != "dagger" and not _back: rig.roll_pose(f)
			if sttime >= _rec: state = "free"; rig.pivot.rotation = Vector3.ZERO; rig.pivot.position = Vector3.ZERO
		"parry", "hit":
			v = wish * spd * 0.2; turn(aim, dt, 14.0)
			if sttime >= _rec: state = "free"
	if frozen > 0.0: v = Vector3.ZERO
	var p0 := position; step(v, dt); position.y = lerpf(p0.y, G.w.h(position.x, position.z), 1.0 - exp(-dt * 22.0))
	var mv := (position - p0) / maxf(dt, 0.0001); mv.y = 0; rig.speed = mv.length() if state != "dodge" else 0.0; var ld := mv.normalized().rotated(Vector3.UP, -yaw); rig.local_dir = Vector2(ld.x, -ld.z)
	rig.combat = G.w.combat_t > 0.0 or state != "free"; var fo: Actor = G.w.nearest(position, 9.0, 1) if rig.combat else null; rig.look = (fo.position + Vector3(0, 1.3 * fo.scale.y, 0)) if fo else position + aim * 6.0 + Vector3(0, 1.45, 0)
	if rig.speed > 1.0 and state != "dodge":
		if rig.step_n != _sn: _sn = rig.step_n; Sfx.at("step", position, -14.0); steps_n += 1; if G.w.wet_at(position): G.w.ripple(position, 1.0); G.w.fx.burst("splash", position + Vector3(0,0.1,0))
	_auto_minions(dt)
var _lunge := Vector3.ZERO
var _hit_t := 0.1
var _hit_done := true
var _dspd := 10.0
var since_dodge := 9.0
## Враги запоминают, на каком мгновении замаха герой уходит от удара
func _teach() -> void:
	since_dodge = 0.0
	for e in G.w.around(position, 6.0, 1): if e is Foe and e.state == "wind" and e.stt > 0.04: Brain.saw_dodge(e.stt); return
var _back := false
var _sn := 0
## Случайный вариант движения без повтора подряд
var _lastm := ""
func _pick(a: Array) -> String:
	var q := a.filter(func(x): return x != _lastm); _lastm = (q if q.size() > 0 else a).pick_random(); return _lastm
func _try(a: String, wish: Vector3) -> void:
	var can := state == "free" or (state == "attack" and _hit_done and sttime > _hit_t + (_rec - _hit_t) * (0.72 if a == "attack" else 0.15)) or (state == "skill" and _hit_done and whirl_t <= 0.0 and sttime > _hit_t + 0.08)
	match a:
		"attack": if can and stam > 0.0: buf_t = 0.0; _attack()
		"skill": if can and cds.skill <= 0.0 and stam > 0.0: buf_t = 0.0; _skill()
		"dodge":
			if S.get("parry", false):
				if can and stam > 5.0: buf_t = 0.0; state = "parry"; _teach(); sttime = 0.0; _rec = 0.46; _use(16.0); rig.play("block" if sub == "battle" else "parry", 0.05, 0.12, 0.25); yaw = yaw_of(aim); Sfx.play("swing", -8.0)
			elif stam > 5.0 and (can or (state == "attack" and not _hit_done) or state == "hit" and sttime > 0.18 or (state == "dodge" and dash_left > 0 and sttime > 0.14)): buf_t = 0.0; _dodge(wish)
		"a1", "a2", "a3": if can: buf_t = 0.0; cast_active(["a1","a2","a3"].find(a))
		"flask": if can and flask > 0 and hp < max_hp: buf_t = 0.0; flask -= 1; heal_hp(max_hp * 0.42); state = "hit"; sttime = 0.0; _rec = 0.5; rig.play("drink", 0.15, 0.25, 0.15); Sfx.play("heal"); G.w.fx.flash(position + Vector3(0,1.5,0), Color(1.0,0.5,0.2), 3.0, 5.0, 0.6)
func _use(v: float) -> void: stam = maxf(-15.0, stam - v); stam_wait = 0.55
func _dodge(d: Vector3) -> void:
	if state != "dodge": dash_left = int(stat("dash"))
	else: dash_left -= 1
	_teach(); dodged = false; state = "dodge"; sttime = 0.0; var bk := d.length() < 0.1; dash_dir = -aim if bk else d.normalized(); var dg := sub == "dagger"; _rec = 0.26 if dg else (0.36 if bk else 0.5); _dspd = 17.0 if dg else (9.5 if bk else 11.0); _back = bk; invuln = _rec * (0.95 if dg else 0.8); _use(14.0 if dg else 22.0); rig.pivot.rotation = Vector3.ZERO; yaw = yaw_of(dash_dir if not bk else aim); rig.rotation.y = yaw
	rig.play(("backstep" if bk else "dash") if dg or bk else "roll", 0.07 if dg or bk else 0.13, _rec * 0.5, _rec * 0.35); Sfx.play("dodge"); G.w.fx.burst("dust", position + Vector3(0,0.2,0)); G.w.cut(position, 0.7)
	if stat("u_ghost") > 0: var n := 6 + 3 * int(stat("u_ghost")); for i in n: _dagger(TAU * i / n, 0.55, 0.0)
# ---------- обычные атаки ----------
func _attack() -> void:
	var sp := 1.0 + stat("aspd") * 0.01 + (0.3 if buffs.has("haste") else 0.0) + (0.25 if buffs.has("cry") else 0.0) + (0.35 if buffs.has("rage") else 0.0); var T: float = W.t / sp
	if combo_t <= 0.0: combo = 0
	state = "attack"; sttime = 0.0; _hit_done = false; _rec = T; combo_t = T + 0.55; var nm := "slash"; var wd := 0.36; _use(clampf(W.t * 15.0, 5.0, 14.0))
	match sub:
		"archer": nm = "bow" if combo == 0 or T > 0.55 else "bowq"; wd = 0.52
		"crossbow": nm = "xbow"; wd = 0.18
		"dagger": nm = ["throwR", "throwL", "throw"][combo % 3]; wd = 0.34
		"great": nm = _pick([["slash", "low", "mace1"], ["slash2", "spinslash", "gyaku"], ["slam", "over"]][combo % 3]); wd = 0.44; _lunge = aim * 3.2
		"dual": nm = _pick(["dualR", "dualL", "dualUp", "dualX", "dspin"]); wd = 0.32; _lunge = aim * 4.0; _dn = nm
		"katana": nm = _pick([["kesa", "slash"], ["gyaku", "slash2"], ["over", "tsuki"]][combo % 3]); wd = 0.34; _lunge = aim * 5.0
		"staff", "summon": nm = _pick(["cast", "cast2", "castsweep"]); wd = 0.4
		"battle": nm = (["mace1", "mace2", "over"][combo % 3] if W.style == "mace" else (_pick([["slash", "rise"], ["slash2", "low"], ["thrust", "spinslash"]][combo % 3]) if W.style == "sword" else ["mace1", "slash2", "over"][combo % 3])); wd = 0.44 if W.style == "mace" else 0.36; _lunge = aim * 3.6
	_hit_t = T * wd; rig.play(nm, _hit_t * 0.92, minf(0.09, T * 0.2), maxf(T - _hit_t, 0.1)); combo += 1
	if S.cls == "melee" or sub == "battle": Sfx.play("swing_heavy" if W.t > 0.7 else "swing", -3.0)
var _dn := ""
func area() -> float: return 1.0 + stat("area") * 0.01
func _muzzle() -> Vector3: return position + Vector3(0, 1.25, 0) + aim * 0.7
func _strike() -> void:
	var c := position + Vector3(0, 1.05, 0); var yw := yaw_of(aim); var a := area(); var n := combo % 3
	match sub:
		"archer":
			var k := 1 + int(stat("u_multi")); Sfx.play("shoot"); G.cam.kick(-aim * 0.12)
			for i in k: var d := aim.rotated(Vector3.UP, (i - (k - 1) * 0.5) * 0.09); var p := Proj.make(_muzzle(), d * 30.0, hitinfo(1.0 if i == 0 else 0.6, 3.0), 0, "w_arrow", W.col, 1.25); p.pierce = int(stat("pierce")); p.rad = 0.4 * a
		"crossbow":
			Sfx.play("bolt"); G.cam.kick(-aim * 0.3); G.cam.shake(0.14); kb -= aim * 3.0; _xbolt(aim, 1.0); G.w.fx.burst("spark", _muzzle(), aim, W.col, 1.0)
		"dagger":
			Sfx.play("swing"); var k := 5 + 2 * int(stat("u_fan"))
			for i in k: _dagger(yw + lerpf(-0.42, 0.42, i / float(k - 1)), 1.0, (1.0 if i % 2 else -1.0) * randf_range(3.5, 7.0))
		"great":
			var r := (2.9 if n != 0 else 3.3) * a; G.w.hitstop(0.02); G.cam.shake(0.2)
			if n == 0:
				G.w.fx.slash(c, yw, r, 130, W.col, false, 1.25, 0.32, 1.0); G.w.hit_arc(position, yw, r, 1.5, hitinfo(1.5, 8.0)); var ip := position + aim * 2.0; G.w.fx.ring(ip, 2.6 * a, W.col); G.w.fx.burst("dust", ip, Vector3.UP, Color(0,0,0,0), 1.3); G.w.fx.burst("stone", ip); G.cam.shake(0.55); Sfx.play("boom", -4.0)
				if stat("u_quake") > 0: for i in 5: var zp := position + aim * (2.6 + i * 1.7); get_tree().create_timer(i * 0.07, false).timeout.connect(func(): _quake(zp))
			else: G.w.fx.slash(c, yw, r, 200, W.col, n == 2, randf_range(-0.15, 0.2), 0.34, 1.0); G.w.hit_arc(position, yw, r, 3.3, hitinfo(1.0, 6.0))
		"dual":
			_dual_hit(yw, c)
			if randf() < 0.2 * stat("u_flurry"): get_tree().create_timer(0.09, false).timeout.connect(func(): if alive: _dual_hit(yaw_of(aim), position + Vector3(0,1.05,0)))
		"katana":
			var r := 2.8 * a; var ek := _kcol(); G.w.fx.slash(c, yw, r, 170 if n != 0 else 140, ek, n == 2, [1.1, 0.25, -0.3][n], 0.3, 0.5); G.w.fx.slash(c, yw, r * 0.8, 150, Color(1,1,1,0.6), n == 2, [1.1, 0.25, -0.3][n], 0.2, 0.2); G.w.hit_arc(position, yw, r, 2.7, hitinfo(1.0 if n != 0 else 1.45, 3.0))
			if n == 0 and stat("u_moon") > 0: _wave(yw, 0.9 + 0.35 * stat("u_moon"), ek)
		"staff":
			Sfx.play("magic", -4.0); var k := 1 + int(stat("u_orb"))
			for i in k: var p := Proj.make(_muzzle(), aim.rotated(Vector3.UP, (i - (k - 1) * 0.5) * 0.28) * 17.0, hitinfo(1.0 if i == 0 else 0.65, 2.0), 0, "", W.col, 1.0); p.homing = 3.5; p.rad = 0.55 * a
		"summon": Sfx.play("magic", -5.0); var p := Proj.make(_muzzle(), aim * 19.0, hitinfo(1.0, 2.0), 0, "", W.col, 0.8); p.homing = 2.0; p.pierce = 1; p.rad = 0.5 * a
		"battle":
			var hv: bool = W.style == "mace"; var r := (3.0 if hv else (2.6 if W.style == "sword" else 2.8)) * a; var col: Color = DB.ECOL[_inf_key()] if infuse_t > 0.0 else W.col
			G.w.fx.slash(c, yw, r, 120 if hv else 170, col, n == 2, 1.2 if hv or n == 0 else 0.15, 0.3, 0.9 if infuse_t > 0 or hv else 0.3); G.w.hit_arc(position, yw, r, 1.7 if hv else 2.8, hitinfo(1.0 if n != 0 else 1.25, 7.0 if hv else 3.0))
			if hv or (infuse_t > 0.0 and n == 0): var ip := position + aim * 1.8; var rr := (2.2 + 0.5 * stat("u_nova")) * a; G.w.fx.boom(ip, rr, col, "magic"); G.w.hit_arc(ip, yw, rr, TAU, hitinfo(0.5 + 0.2 * stat("u_nova"), 5.0, true)); G.cam.shake(0.4); Sfx.play("boom", -6.0)
			if W.style == "axe" and n == 0: _wave(yw, 0.8, col)
func _kcol() -> Color:
	var b := ""; var m := 0.0
	for k in DB.EFFECTS: if stat("e_" + k) > m: m = stat("e_" + k); b = k
	return DB.ECOL.get(b, W.col)
func _dual_hit(yw: float, c: Vector3) -> void:
	var r := 2.4 * area(); var hot: Color = W.col.lerp(Color(1.0,0.12,0.08), low()); var x := _dn == "dualX"
	G.w.fx.slash(c, yw, r, 150, hot, _dn != "dualR", randf_range(-0.7, 0.7), 0.2, low()); if x: G.w.fx.slash(c, yw, r, 150, hot, false, randf_range(0.4, 0.9), 0.2, low())
	G.w.hit_arc(position, yw, r, 2.4, hitinfo(1.5 if x else 1.0, 2.5))
func _quake(p: Vector3) -> void:
	if G.w.blocked(p): return
	G.w.fx.burst("stone", p, Vector3.UP, Color(0,0,0,0), 1.5); G.w.fx.burst("dust", p); G.w.fx.ring(p, 1.8, W.col, 0.35); G.w.hit_arc(p, 0, 1.7 * area(), TAU, hitinfo(0.55 + 0.25 * stat("u_quake"), 5.0)); Sfx.at("boom", p, -10.0)
func _wave(yw: float, mult: float, col: Color) -> void:
	var d := Vector3(-sin(yw), 0, -cos(yw)); var p := Proj.make(position + Vector3(0,1.0,0) + d, d * 17.0, hitinfo(mult, 3.0), 0, "", col, 0.01); p.pierce = 99; p.life = 0.75; p.rad = 1.5 * area()
	var m := MeshInstance3D.new(); m.mesh = Fx.arc_mesh(150, 0.42); m.material_override = G.cmat("slash"); m.scale = Vector3.ONE * 1.7 * area(); m.position.z = 1.2; p.body.add_child(m); m.set_instance_shader_parameter("col", col); m.set_instance_shader_parameter("prog", 0.54); m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
func _xbolt(d: Vector3, mult: float) -> void:
	var p := Proj.make(_muzzle(), d * 38.0, hitinfo(mult, 6.0), 0, "w_arrow", W.col, 1.7); p.pierce = int(stat("pierce")); p.par = 0.10; p.rad = 0.45 * area(); p.life = 0.9
	var bn := stat("u_boom"); if bn > 0: p.on_end = func(q: Vector3): var r := (1.8 + 0.4 * bn) * area(); G.w.fx.boom(q - Vector3(0,0.8,0), r, Color(1.0,0.5,0.15)); G.w.hit_arc(q, 0, r, TAU, hitinfo(0.5 + 0.2 * bn, 6.0)); Sfx.at("boom", q, -6.0)
func _dagger(yw: float, mult: float, cv: float) -> void:
	var d := Vector3(-sin(yw), 0, -cos(yw)); var p := Proj.make(position + Vector3(0,1.15,0) + d * 0.5, d * 21.0, hitinfo(mult, 1.5), 0, "w_dagger", W.col, 1.25); p.curve = cv; p.homing = 5.0; p.spin = 0.35; p.life = 0.62; p.pierce = int(stat("pierce")); p.rad = 0.4 * area(); p.ret = stat("u_return") > 0
# ---------- умение подкласса (ПКМ) ----------
func _skill() -> void:
	state = "skill"; sttime = 0.0; _hit_done = false; cds.skill = S.skill_cd / (1.0 + stat("cdr") * 0.01); _use(18.0); var nm := "castup"; _hit_t = 0.28; _rec = 0.6
	match sub:
		"archer": nm = "bowup"; _hit_t = 0.38; _rec = 0.62
		"crossbow": nm = "xbow"; _hit_t = 0.2; _rec = 0.5
		"dagger": nm = "dspin"; _hit_t = 0.16; _rec = 0.5
		"summon": nm = "summon"; _hit_t = 0.34; _rec = 0.75
		"great": nm = "spin"; _hit_t = 0.2; whirl_t = 1.5 + 0.6 * stat("u_whirl"); _wtick = 0.0; Sfx.play("swing_heavy")
		"dual": nm = "rage"; _hit_t = 0.3; _rec = 0.55
		"katana": nm = "iai"; _hit_t = 0.26; _rec = 0.62; Sfx.play("dodge", -6.0)
	rig.play(nm, _hit_t, 0.1, maxf(_rec - _hit_t - 0.1, 0.1), nm == "spin")
func _whirl(dt: float) -> void:
	whirl_t -= dt; _wtick -= dt; rig.pivot.rotation.y += dt * 17.0; var r := (3.2 + 0.35 * stat("u_whirl")) * area()
	if _wtick <= 0.0:
		_wtick = 0.24; G.w.fx.slash(position + Vector3(0, randf_range(0.7, 1.3), 0), randf() * TAU, r, 300, W.col, false, randf_range(-0.12, 0.12), 0.3, 1.0); G.w.hit_arc(position, 0, r, TAU, hitinfo(0.62, 3.5)); G.cam.shake(0.22); Sfx.play("swing_heavy", -5.0); G.w.fx.burst("dust", position + Vector3(0,0.2,0)); G.w.cut(position, r)
	if whirl_t <= 0.0: whirl_t = 0.0; state = "free"; rig.stop(); rig.pivot.rotation = Vector3.ZERO; G.w.fx.ring(position, r * 1.3, W.col); G.w.hit_arc(position, 0, r * 1.15, TAU, hitinfo(1.0, 10.0)); G.cam.shake(0.6); Sfx.play("boom", -5.0)
func _skill_fire() -> void:
	var a := area(); var yw := yaw_of(aim)
	match sub:
		"archer":
			Sfx.play("shoot"); for i in 6: var p := Proj.make(position + Vector3(0,1.6,0), Vector3(randf_range(-3,3), 34, randf_range(-3,3)), {"dmg":0.0}, 0, "w_arrow", W.col, 1.2); p.life = 0.45; p.hit = G.w.enemies.duplicate()
			var tg := G.w.around(position, 15.0, 1); tg.shuffle(); var n := int((14 + tg.size() * 2) * (1.0 + 0.4 * stat("u_rain")))
			for i in mini(n, 60): get_tree().create_timer(0.45 + i * 0.045, false).timeout.connect(func(): _rain_arrow(tg[i % tg.size()] if tg.size() > 0 else null))
		"crossbow": var n := 5 + 2 * int(stat("u_volley")); Sfx.play("bolt"); G.cam.shake(0.45); G.cam.kick(-aim * 0.5); kb -= aim * 8.0; for i in n: _xbolt(aim.rotated(Vector3.UP, lerpf(-0.32, 0.32, i / float(n - 1))), 0.9)
		"dagger": var n := 14 + 4 * int(stat("u_fan")); Sfx.play("swing"); for i in n: _dagger(yw + TAU * i / n, 1.15, (1.0 if i % 2 else -1.0) * 6.0)
		"dual": buffs["rage"] = 6.0; hp = maxf(hp * 0.82, 1.0); G.w.fx.boom(position, 3.4, Color(1.0,0.12,0.08), "blood"); G.w.hit_arc(position, 0, 3.4 * a, TAU, hitinfo(1.4, 9.0)); G.cam.shake(0.6); Sfx.play("roar", -6.0)
		"katana":
			var L := (6.0 + 1.6 * stat("u_iai")) * a; var p0 := position; invuln = 0.35; var p := position
			for i in 24: var q := G.w.slide(p + aim * L / 24.0, radius); if flat(q).length() < flat(p).length(): break; p = q
			position = p; position.y = G.w.h(p.x, p.z); var ek := _kcol(); var i0 := hitinfo(2.1 + 0.8 * stat("u_iai"), 2.0); G.w.hit_line(p0, p + aim * 1.2, 1.5, i0); G.w.fx.bolt(p0 + Vector3(0,1.1,0), p + Vector3(0,1.1,0), ek, 0.12); G.w.fx.slash((p0 + p) * 0.5 + Vector3(0,1.1,0), yw + PI / 2, p0.distance_to(p) * 0.6 + 1.0, 80, ek, false, 0.0, 0.4, 1.0); G.w.fx.burst("petal", p0 + Vector3(0,1,0), aim); G.cam.shake(0.4); Sfx.play("crit"); G.w.hitstop(0.08); G.w.cut_line(p0, p, 1.1)
		"staff":
			Sfx.play("magic"); for i in 7: var p := Proj.make(_muzzle() + Vector3(randf_range(-0.5,0.5), randf_range(0,0.8), 0), (aim.rotated(Vector3.UP, lerpf(-0.8, 0.8, i / 6.0)) + Vector3(0, randf_range(0.0,0.2), 0)) * 14.0, hitinfo(0.75, 2.0, true), 0, "", W.col, 0.8); p.homing = 6.0; p.rad = 0.55 * a; p.life = 2.0
		"battle":
			infuse_t = 7.0 + 2.0 * stat("u_infuse"); var col: Color = DB.ECOL[_inf_key()]; rig.setp("emi", Color(col.r, col.g, col.b, 2.0)); G.w.fx.pillar(position, 1.2, 4.0, col); G.w.fx.boom(position, 3.0 * a, col, "magic"); G.w.hit_arc(position, 0, 3.0 * a, TAU, hitinfo(0.8, 6.0, true)); Sfx.play("magic"); get_tree().create_timer(infuse_t, false).timeout.connect(func(): if is_instance_valid(self) and alive and infuse_t <= 0.1: rig.setp("emi", W.col))
		"summon":
			var n := 2 + int(stat("u_corpse")); var cs := G.w.corpses.filter(func(c): return is_instance_valid(c.node) and flat(c.pos).length() < 14.0); cs.reverse(); G.w.fx.rune(position, 3.0, W.col); Sfx.play("roar", -10.0)
			var raised := minions.filter(func(m): return m.kind == "raised"); while raised.size() > 4 + n: raised[0].expire(); raised.remove_at(0)
			for i in n:
				var ps := position + aim * 2.0 + Vector3(randf_range(-1.5,1.5), 0, randf_range(-1.5,1.5)); var ot := "skel"
				if i < cs.size(): ps = cs[i].pos; ot = cs[i].kind; cs[i].node.queue_free(); G.w.corpses.erase(cs[i])
				elif i >= 1: break
				summon("raised", ps, ot)
func _rain_arrow(tgv: Variant) -> void:
	var tg: Actor = tgv if is_instance_valid(tgv) else null
	var p := (tg.position if tg and is_instance_valid(tg) and tg.alive else position + aim * 6.0) + Vector3(randf_range(-1.3,1.3), 0, randf_range(-1.3,1.3)); var a := Proj.make(p + Vector3(randf_range(-1,1), 11, 1.5), Vector3(0,-34,-4), {"dmg":0.0}, 0, "w_arrow", W.col, 1.3); a.hit = G.w.enemies.duplicate(); a.life = 0.32
	get_tree().create_timer(0.31, false).timeout.connect(func(): if alive: G.w.hit_arc(p, 0, 1.25 * area(), TAU, hitinfo(0.55, 1.5)); G.w.fx.burst("dust", p, Vector3.UP, Color(0,0,0,0), 0.5); Sfx.at("hit", p, -12.0))
# ---------- призыв ----------
var _sumt := 0.0
func _auto_minions(dt: float) -> void:
	if sub != "summon": return
	_sumt -= dt; if _sumt > 0.0: return
	_sumt = 1.2
	for k in ["skeleton", "wolf"]:
		if minions.filter(func(m): return m.kind == k).size() < 1 + int(stat("u_horde")): summon(k, position + Vector3(randf_range(-2,2), 0, randf_range(-2,2)), "skel" if k == "skeleton" else "wolf"); _sumt = 3.0; return
func summon(k: String, pos: Vector3, look: String) -> void:
	var m := Minion.new(); m.kind = k; m.look = look; G.w.add_child(m); m.position = G.w.slide(pos, 0.5); m.setup(); minions.append(m); G.w.fx.pillar(m.position, 0.8, 3.0, W.col); G.w.fx.burst("magic", m.position + Vector3(0,0.6,0), Vector3.UP, W.col)
# ---------- активные умения и заклинания ----------
func acd(i: int) -> float:
	var k: String = G.run.actives[i]; return (DB.SPELLS[k][1] if DB.SPELLS.has(k) else DB.ACTIVES[k][1]) / (1.0 + stat("cdr") * 0.01)
func cast_active(i: int) -> void:
	if i >= G.run.actives.size(): return
	var k: String = G.run.actives[i]; if cds.get(k, 0.0) > 0.0: return
	cds[k] = acd(i); _use(8.0); var sup := k in ["totem","cry","haste","skin","pact","nova","weak","bind","plague"]; state = "hit"; sttime = 0.0; _rec = 0.36; rig.play(["castup", "channel"].pick_random() if sup else ["cast", "cast2"].pick_random(), 0.16, 0.1, 0.24); get_tree().create_timer(0.16, false).timeout.connect(func(): if alive: _cast(k))
	if sub == "staff" and randf() < 0.2 * stat("u_echo"): get_tree().create_timer(0.6, false).timeout.connect(func(): if alive: _cast(k); G.w.fx.num(position + Vector3(0,2.4,0), "Эхо!", Color(0.6,0.75,1.0), 0.9))
func _cast(k: String) -> void:
	var lv = 1.0 + 0.3 * G.run.alvl.get(k, 0); var ek: String = (DB.SPELLS[k] if DB.SPELLS.has(k) else DB.ACTIVES[k])[3]; var col: Color = DB.ECOL[ek]; var a := area(); var c := position + Vector3(0,1.1,0); var foc := _focus()
	var inf := func(m: float, ch := 100.0, kk := 4.0) -> Dictionary: var h := hitinfo(m * lv, kk, true); h.e[ek] = h.e.get(ek, 0.0) + ch; return h
	Sfx.play({"fire":"fire","ice":"ice","lightning":"zap"}.get(ek, "magic")); G.w.fx.flash(c, col, 4.0, 8.0, 0.4)
	match k:
		"wave": for i in 9: var p := Proj.make(_muzzle(), aim.rotated(Vector3.UP, lerpf(-0.5, 0.5, i / 8.0)) * 15.0, inf.call(1.1), 0, "", col, 1.1); p.pierce = 4; p.life = 0.55; p.rad = 0.8 * a
		"nova": G.w.fx.boom(position, 5.0 * a, col, "magic"); G.cam.shake(0.4); G.w.paint(position, 4.0, 2, 0.35); for e in G.w.around(position, 5.0 * a, 1): deal(e, inf.call(1.2)); e.frozen = maxf(e.frozen, (0.6 if e.boss else 1.8) * lv); e._tint()
		"chain", "bolt":
			if k == "bolt": var b := position + aim * 14.0; G.w.fx.bolt(_muzzle(), b + Vector3(0,1,0), col, 0.16); G.w.fx.bolt(_muzzle(), b + Vector3(0,1,0), col, 0.1); G.w.hit_line(position, b, 1.5 * a, inf.call(2.6)); G.cam.shake(0.35)
			else:
				var hit := []; var from := _muzzle(); var t := G.w.nearest(foc, 9.0, 1)
				for i in 6 + int(G.run.alvl.get(k, 0)):
					if t == null: break
					G.w.fx.bolt(from, t.position + Vector3(0,1,0), col, 0.1); from = t.position + Vector3(0,1,0); hit.append(t); deal(t, inf.call(1.7, 0.0)); t = G.w.nearest(from, 6.5, 1, hit)
		"cry": buffs["cry"] = 7.0 * lv; G.w.fx.boom(position, 4.0, col, "ember"); Sfx.play("roar", -6.0); for e in G.w.around(position, 5.0, 1): e.stun = maxf(e.stun, 0.6)
		"totem":
			var m := G.mi("w_lantern", G.cmat("char"), G.w, position + Vector3(0,1.1,0)); m.set_instance_shader_parameter("emi", Color(1.0,0.75,0.3)); m.scale = Vector3.ONE * 2.2; var l := OmniLight3D.new(); l.light_color = Color(1.0,0.75,0.35); l.light_energy = 2.5; l.omni_range = 7; m.add_child(l); var ps := position
			for i in 16: get_tree().create_timer(0.5 * i, false).timeout.connect(func(): if is_instance_valid(m): G.w.fx.ring(ps, 4.0, Color(1.0,0.8,0.35,0.6), 0.6); if alive and flat(ps).length() < 4.2: heal_hp(max_hp * 0.022 * lv, false); G.w.fx.burst("heal", position + Vector3(0,0.6,0)))
			get_tree().create_timer(8.2, false).timeout.connect(m.queue_free)
		"step":
			var p0 := position; var p := position; invuln = 0.4
			for i in 20: p = G.w.slide(p + aim * 0.36, radius)
			G.w.fx.burst("smoke", p0 + Vector3(0,1,0), Vector3.UP, col); position = p; G.w.hit_line(p0, p, 1.6 * a, inf.call(1.8)); G.w.fx.bolt(p0 + Vector3(0,1,0), p + Vector3(0,1,0), col, 0.14); G.w.fx.orb(p + Vector3(0,1,0), 1.4, col)
		"meteor":
			var z := Zone.make(foc, 3.4 * a, 0.75, inf.call(4.2, 100.0, 9.0), 0, col, func(q: Vector3): G.w.fx.boom(q, 4.2 * a, col); G.w.paint(q, 3.0, 2, 1.0); G.cam.shake(0.8); Sfx.play("boom")); var m := G.mi("p_rock0", G.surf("rock"), G.w, foc + Vector3(-5,15,3), Vector3.ZERO, Vector3.ONE * 0.9); m.set_instance_shader_parameter("emi", Color(1,0.4,0.1,6.0)); var tl := Fx.fxm(2, col, m, Vector3(0,0,0), Vector3(3,5,3)); tl.rotation.x = 0.4; var tw := m.create_tween(); tw.tween_property(m, "position", z.position, 0.75).set_ease(Tween.EASE_IN); tw.tween_callback(m.queue_free)
		"void":
			var o := Fx.fxm(3, col, G.w, foc + Vector3(0,1.4,0), Vector3.ONE * 1.6); var tw := o.create_tween(); tw.tween_interval(2.4); tw.tween_property(o, "scale", Vector3.ONE * 0.05, 0.2); tw.tween_callback(func(): G.w.fx.boom(foc, 4.0 * a, col, "magic"); G.w.hit_arc(foc, 0, 4.0 * a, TAU, inf.call(1.8)); o.queue_free())
			for i in 12: get_tree().create_timer(0.2 * i, false).timeout.connect(func(): G.w.fx.rune(foc, 3.6 * a, col, 0.4); for e in G.w.around(foc, 5.0 * a, 1): var d = foc - e.position; d.y = 0; e.kb += d.normalized() * (0.8 if e.boss else 4.5); if d.length() < 3.6 * a: var h: Dictionary = inf.call(0.32, 20.0, 0.0); h.zone = true; deal(e, h))
		"haste": buffs["haste"] = 8.0 * lv; G.w.fx.pillar(position, 1.1, 4.0, col); G.w.fx.burst("magic", c, Vector3.UP, col, 1.5)
		"skin": buffs["skin"] = 7.0 * lv; G.w.fx.pillar(position, 1.1, 3.0, col); G.w.fx.orb(c, 1.4, col, 0.6)
		"pact": buffs["pact"] = 7.0 * lv; G.w.fx.pillar(position, 1.1, 4.0, col); G.w.fx.burst("blood", c, Vector3.UP, Color(0,0,0,0), 1.6)
		"weak": G.w.fx.rune(foc, 4.5 * a, col, 1.4); for e in G.w.around(foc, 4.5 * a, 1): e.weak_t = 8.0 * lv; deal(e, inf.call(0.5))
		"bind": G.w.fx.rune(foc, 4.2 * a, col, 1.4); for e in G.w.around(foc, 4.2 * a, 1): e.bind_t = (0.8 if e.boss else 3.0) * lv; deal(e, inf.call(0.7)); G.w.fx.pillar(e.position, 0.7, 2.4, col)
		"plague": var z := Zone.make(foc, 4.0 * a, 0.3, inf.call(0.32, 45.0, 0.0), 0, col); z.info.e["poison"] = 45.0; z.dur = 5.0; z.info.zone = true
func _focus() -> Vector3:
	if bot or G.hud.pad: var n := G.w.nearest(position, 12.0, 1); return n.position if n else position + aim * 5.0
	var mp := get_viewport().get_mouse_position(); var o := G.cam.project_ray_origin(mp); var d := G.cam.project_ray_normal(mp); var p := o + d * ((position.y - o.y) / minf(d.y, -0.05)); var v := flat(p); if v.length() > 13.0: v = v.normalized() * 13.0
	var r := position + v; r.y = G.w.h(r.x, r.z); return r
