class_name Zone
extends Node3D
## Зона: предупреждение -> удар; либо длящаяся область урона. Формы: круг, сектор, кольцо (inner), полоса (len, wid)
var team := 1
var rad := 2.0
var delay := 1.0
var dur := 0.0
var tickt := 0.5
var info := {}
var t := 0.0
var ang := TAU
var inner := 0.0
var len := 0.0 # > 0 — полоса вперёд от точки
var wid := 1.0
var both := false # полоса в обе стороны
var spin := 0.0 # вращение, рад/с
var chase := 0.0 # ползёт за героем, м/с
var grow := 0.0 # рост радиуса, м/с
var hold_at := 0.0 # за сколько секунд до удара перестать следовать
var puff := Color(0,0,0,0) # клубы дыма, пока зона действует
var bind := 0.0 # обездвижить задетых
var hide_live := false # после удара не показывать разметку
var col := Color(1, 0.2, 0.1)
var on_fire := Callable()
var fired := false
var _tk := 0.0
var _pf := 0.0
var m: MeshInstance3D
var follow: Node3D = null
static func make(pos: Vector3, r: float, dl: float, inf: Dictionary, tm := 1, c := Color(1.0,0.18,0.08), cb := Callable(), a := TAU, yw := 0.0) -> Zone:
	var z := _new(pos, dl, inf, tm, c, cb, yw); z.rad = r; z.ang = a
	z.m = Fx.fxm(1, c, z, Vector3.ZERO, Vector3(r, 1, r)); z.m.set_instance_shader_parameter("ang", a + 0.02); return z
static func ring(pos: Vector3, r0: float, r1: float, dl: float, inf: Dictionary, c: Color, cb := Callable()) -> Zone:
	var z := _new(pos, dl, inf, 1, c, cb, 0.0); z.rad = r1; z.inner = r0; z.m = Fx.fx2(6, c, c, z, Vector3.ZERO, Vector3(r1, 1, r1)); z.m.set_instance_shader_parameter("par", Vector4(r0 / r1, 0, 0, 0)); return z
static func line(pos: Vector3, yw: float, L: float, w: float, dl: float, inf: Dictionary, c: Color, cb := Callable(), two := false) -> Zone:
	var z := _new(pos, dl, inf, 1, c, cb, yw); z.len = L; z.wid = w; z.both = two; z.rad = L; z.m = Fx.fx2(6, c, c, z, Vector3(0, 0, 0.0 if two else -L * 0.5), Vector3(w * 0.5, 1, L * (1.0 if two else 0.5))); z.m.set_instance_shader_parameter("par", Vector4(0, 1, L * (2.0 if two else 1.0), w)); return z
static func _new(pos: Vector3, dl: float, inf: Dictionary, tm: int, c: Color, cb: Callable, yw: float) -> Zone:
	var z := Zone.new(); z.delay = dl; z.info = inf; z.team = tm; z.col = c; z.on_fire = cb; G.w.add_child(z); z.position = Vector3(pos.x, G.w.h(pos.x, pos.z) + 0.1, pos.z); z.rotation.y = yw; return z
func _process(dt: float) -> void:
	t += dt; rotation.y += spin * dt * (1.0 if fired else 0.0)
	if follow and is_instance_valid(follow) and (fired or t < delay - hold_at): position.x = follow.position.x; position.z = follow.position.z
	if chase > 0.0 and G.pl and fired: var d := Vector3(G.pl.position.x - position.x, 0, G.pl.position.z - position.z); position += d.limit_length(chase * dt); position.y = G.w.h(position.x, position.z) + 0.1
	if not fired:
		m.set_instance_shader_parameter("prog", clampf(t / delay, 0.0, 1.0))
		if t >= delay:
			fired = true; strike()
			if on_fire.is_valid() and is_instance_valid(on_fire.get_object()): on_fire.call(position)
			elif not on_fire.is_null() and G.w: G.w.fx.boom(position, 2.6, Color(1.0,0.5,0.2)) # заклинатель погиб раньше взрыва
			if dur <= 0.0: queue_free()
			else: m.set_instance_shader_parameter("prog", 1.0); m.visible = not hide_live
	else:
		if grow > 0.0: rad += grow * dt; m.scale = Vector3(rad, 1, rad)
		if puff.a > 0.0:
			_pf -= dt
			if _pf <= 0.0: _pf = 0.22; var a := randf() * TAU; var q := position + Vector3(sin(a), 0.4, cos(a)) * rad * randf() * 0.85; G.w.fx.burst("smoke", q, Vector3.UP, puff, 1.7)
		_tk += dt
		if _tk >= tickt: _tk = 0.0; strike()
		if t > delay + dur: queue_free()
func inside(p: Vector3, r: float) -> bool:
	var d := Vector3(p.x - position.x, 0, p.z - position.z); var f := Vector3(-sin(rotation.y), 0, -cos(rotation.y))
	if len > 0.0: var al := d.dot(f); var sd := absf(d.dot(f.cross(Vector3.UP))); return sd < wid * 0.5 + r * 0.7 and al < len + r * 0.5 and al > (-len if both else 0.0) - r * 0.5
	if d.length() > rad + r or d.length() < inner - r * 0.4: return false
	return ang > 6.2 or d.length() <= 0.3 or absf(f.signed_angle_to(d, Vector3.UP)) <= ang * 0.5
func strike() -> void:
	for e in G.w.around(position, rad, 1 - team):
		if not inside(e.position, e.radius): continue
		var i := info.duplicate(); i.dir = Vector3(e.position.x - position.x, 0, e.position.z - position.z).normalized(); i.zone = true
		if team == 0: G.pl.deal(e, i)
		else:
			if fired and dur > 0.0 and t > delay + 0.1: i.zone_tick = true
			var hp0: float = e.hp; e.hurt(i); if bind > 0.0 and e.hp < hp0: e.bind_t = maxf(e.bind_t, bind)
	if (team == 0 or info.get("dmg", 0) > 25) and len <= 0.0: G.w.smash(position, rad, Vector3.UP * 3.0, 40.0)
