class_name Minion
extends Actor
## Призванные: скелет-воин, призрачный волк и поднятые мертвецы. Эффекты оружия героя передаются с силой 30%
var kind := "skeleton"
var look := "skel"
var cool := 0.0
var wt := 0.0
var wind := -1.0
var tg: Actor = null
var life := 1e9
var slot := randf() * TAU
var steer := Vector3.ZERO
var stt := 0.0
func setup() -> void:
	team = 0; rig = Rig.new(); add_child(rig); rig.setup(look, "none" if look != "wolf" else "none", false, 0.1); var p = 1.0 + G.pl.stat("summon") * 0.01 + 0.25 * G.pl.stat("u_pact")
	max_hp = ({"skeleton":90.0,"wolf":70.0,"raised":60.0}[kind] + G.run.level * 9.0) * p; hp = max_hp
	if look != "wolf" and DB.FOES.has(look) and DB.FOES[look].w != "": rig.attach(DB.FOES[look].w, DB.FOES[look].get("hand", "r") == "l", G.pl.W.col)
	if kind == "raised": life = 22.0
	var c: Color = G.pl.W.col; rig.setp("tint", Color(0.75,0.95,0.85)); rig.setp("emi", c); rig.setp("status", Color(c.r, c.g, c.b, 0.42)); radius = 0.38
func _tint() -> void: var c: Color = G.pl.W.col; rig.setp("status", Color(c.r, c.g, c.b, 0.42))
func expire() -> void: if alive: hp = 0; alive = false; die({})
func die(_i: Dictionary) -> void: rig.die(); G.w.fx.burst("magic", position + Vector3(0,0.8,0), Vector3.UP, G.pl.W.col); rig.dissolve(0.8); set_process(false); get_tree().create_timer(1.0, false).timeout.connect(queue_free)
func _process(dt: float) -> void:
	if not alive or G.pl == null: return
	tick_status(dt); cool -= dt; stt -= dt; life -= dt; if life <= 0.0: expire(); return
	var pd := flat(G.pl.position); var v := Vector3.ZERO; var sp := (6.6 if look == "wolf" else 5.2) * slow()
	if pd.length() > 22.0: position = G.w.slide(G.pl.position + Vector3(randf_range(-2,2), 0, randf_range(-2,2)), radius)
	if tg == null or not is_instance_valid(tg) or not tg.alive or stt <= 0.0: tg = G.w.nearest(position, 11.0, 1) if pd.length() < 13.0 else null
	var goal = G.pl.position + Vector3(sin(slot), 0, cos(slot)) * 2.4
	if tg:
		var to := flat(tg.position); var r := radius + tg.radius + 0.9
		if wind >= 0.0:
			wind -= dt; turn(to, dt)
			if wind < 0.0:
				if to.length() < r + 0.8:
					var i := {"dmg": G.pl.W.dmg * {"skeleton":0.75,"wolf":0.6,"raised":0.6}[kind] * (1.0 + G.pl.stat("summon") * 0.01 + 0.25 * G.pl.stat("u_pact")) * (1.0 + (G.run.level - 1) * 0.035) * G.pl.dmg_mult(), "dir": to.normalized(), "kb": 2.0, "e": G.pl.effects(0.3), "poise": 6.0, "minion": true}
					var d := tg.hurt(i); G.run.dmg_done += d; G.w.fx.num(tg.position + Vector3(0,1.9,0), d, Color(0.65,0.95,0.75), 0.75); G.w.fx.burst("spark", tg.position + Vector3(0,1,0), Vector3.UP, G.pl.W.col, 0.6); Sfx.at("hit", position, -12.0)
				cool = 0.7
			goal = position
		elif to.length() < r:
			turn(to, dt); goal = position
			if cool <= 0.0: wind = 0.24; rig.play(["slash", "slash2", "over"].pick_random() if look != "wolf" else "claw", 0.24, 0.1, 0.3); if look != "wolf": G.w.fx.slash(position + Vector3(0,1,0), yaw, 1.6, 130, G.pl.W.col, false, 0.1, 0.22)
		else: goal = tg.position
	if flat(goal).length() > 0.7:
		if stt <= 0.0: stt = 0.35; steer = G.w.steer(position, goal)
		v = steer; for m in G.pl.minions: if m != self and is_instance_valid(m): var d := -flat(m.position); if d.length() < 0.9 and d.length() > 0.01: v += d.normalized() * 0.6
		v = v.limit_length(1.0) * sp; turn(v, dt)
	var p0 := position; step(v, dt); position.y = G.w.h(position.x, position.z); var mv := (position - p0) / maxf(dt, 0.0001); mv.y = 0; rig.speed = lerpf(rig.speed, mv.length(), 0.3); rig.local_dir = Vector2(0, 1); rig.combat = true; rig.look = tg.position + Vector3(0,1.2,0) if tg else Vector3.INF
