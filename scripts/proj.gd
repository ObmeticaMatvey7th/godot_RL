class_name Proj
extends Node3D
## Снаряд: прямой, закрученный (кинжалы), самонаводящийся, возвращающийся
var team := 0
var vel := Vector3.ZERO
var life := 1.6
var rad := 0.35
var pierce := 0
var info := {}
var hit: Array = []
var col := Color.WHITE
var curve := 0.0 # боковое закручивание
var homing := 0.0
var target: Actor = null
var spin := 0.0
var on_end := Callable()
var on_hit := Callable()
var ret := false
var back := false
var t := 0.0
var par := 0.0 # множитель урона за каждого пробитого
var body: Node3D
var side := Vector3.ZERO
static func make(pos: Vector3, v: Vector3, inf: Dictionary, tm := 0, mesh_name := "", c := Color.WHITE, sc := 1.0) -> Proj:
	var p := Proj.new(); p.vel = v; p.info = inf; p.team = tm; p.col = c; G.w.add_child(p); p.position = pos; p.body = Node3D.new(); p.add_child(p.body); p.side = v.normalized().cross(Vector3.UP)
	if mesh_name != "":
		var m := G.mi(mesh_name, G.cmat("char"), p.body, Vector3.ZERO, Vector3.ZERO, Vector3.ONE * sc); m.set_instance_shader_parameter("emi", c)
		if mesh_name == "w_dagger": m.rotation.x = -PI / 2
	else: Fx.fxm(3, c, p.body, Vector3.ZERO, Vector3.ONE * 0.45 * sc)
	var tr := Fx.fxm(4, Color(c.r, c.g, c.b, 1.0), p.body, Vector3(0, 0, 0.7 * sc), Vector3(0.06 * sc, 1.5 * sc, 0.06 * sc)); tr.rotation.x = -PI / 2
	p._face(); return p
func _face() -> void:
	if vel.length_squared() > 0.01: body.look_at(global_position + vel, Vector3.UP if absf(vel.normalized().y) < 0.95 else Vector3.RIGHT)
func _process(dt: float) -> void:
	t += dt; life -= dt
	if curve != 0.0: position += side * curve * cos(t * 7.5) * dt * exp(-t * 1.1)
	if homing > 0.0:
		if target == null or not is_instance_valid(target) or not target.alive: target = G.w.nearest(position, 8.0, 1 - team, hit)
		if target:
			var d := (target.position + Vector3(0, 0.9, 0) - position).normalized(); vel = vel.slerp(d * vel.length(), clampf(homing * dt, 0, 1)) if vel.normalized().dot(d) > -0.98 else vel
	if back and G.pl:
		vel = (G.pl.position + Vector3(0,1,0) - position).normalized() * vel.length()
		if position.distance_to(G.pl.position) < 1.3: queue_free(); return
	position += vel * dt; _face()
	if spin != 0.0: body.rotate_object_local(Vector3.FORWARD, spin * t)
	for e in G.w.around(position, rad, 1 - team):
		if e in hit or absf(e.position.y + 0.9 - position.y) > 1.9 * maxf(e.scale.y, 1.0): continue
		hit.append(e); var i := info.duplicate(); i.dir = Vector3(vel.x, 0, vel.z).normalized(); i.dmg = info.dmg * (1.0 + par * (hit.size() - 1))
		if team == 0 and e is Actor: G.pl.deal(e, i) if not info.has("minion") else e.hurt(i)
		else:
			e.hurt(i)
		if on_hit.is_valid(): on_hit.call(e, position)
		if hit.size() > pierce and not back: end(); return
	if team == 0 and G.w.smash(position, rad, vel.normalized() * 5.0, info.dmg): if pierce <= 0: end(); return
	if G.w.blocked(position): end(); return
	if life <= 0.0: end()
func end() -> void:
	if ret and not back: back = true; hit.clear(); life = 2.0; pierce = 99; return
	if on_end.is_valid(): on_end.call(position)
	G.w.fx.burst("spark", position, Vector3.UP, col, 0.7); queue_free()
