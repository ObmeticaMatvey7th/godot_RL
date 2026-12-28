class_name Fx
extends Node3D
## Эффекты: пулы частиц, дуги ударов, волны, угрозы, вспышки, обломки, числа урона
const K := {
	"blood": [22, 0.7, Color(0.42,0.01,0.015), 0.06, 0.14, 2.2, 5.5, -13.0, 1, 1.0, 50.0], "spark": [18, 0.4, Color(1.0,0.75,0.35), 0.035, 0.09, 3.0, 8.0, -9.0, 1, 5.0, 70.0], "dust": [12, 0.9, Color(0.55,0.47,0.36,0.45), 0.5, 1.1, 0.5, 1.8, 0.4, 0, 1.0, 85.0],
	"wood": [14, 0.9, Color(0.42,0.27,0.14), 0.06, 0.16, 2.0, 5.0, -11.0, 2, 1.0, 60.0], "stone": [16, 0.8, Color(0.5,0.48,0.44), 0.05, 0.15, 1.6, 4.5, -11.0, 2, 1.0, 65.0], "leaf": [10, 1.1, Color(0.36,0.48,0.10), 0.06, 0.13, 1.0, 3.2, -3.5, 2, 1.0, 70.0],
	"ember": [16, 1.0, Color(1.0,0.45,0.1), 0.04, 0.1, 1.0, 3.5, 2.0, 1, 5.0, 80.0], "magic": [18, 0.6, Color(0.5,0.7,1.0), 0.05, 0.14, 1.5, 4.5, 0.0, 1, 4.0, 180.0], "heal": [16, 1.1, Color(1.0,0.8,0.3), 0.05, 0.1, 0.4, 1.4, 2.4, 1, 4.0, 40.0], "petal": [16, 1.2, Color(1.0,0.5,0.6), 0.06, 0.12, 1.5, 3.8, -2.0, 2, 1.6, 120.0], "smoke": [10, 1.3, Color(0.12,0.11,0.12,0.6), 0.6, 1.3, 0.4, 1.4, 0.9, 0, 1.0, 90.0], "splash": [14, 0.6, Color(0.7,0.85,0.9,0.7), 0.04, 0.09, 1.5, 3.6, -11.0, 1, 1.4, 35.0],
}
var pool := {}
var debris: Array = []
var lights: Array[OmniLight3D] = []
var li := 0
static var _arcs := {}
static var _quad: PlaneMesh
static var _bill: QuadMesh
static var _sph: SphereMesh
static var _cyl: CylinderMesh
func _ready() -> void:
	for i in 6:
		var l := OmniLight3D.new(); l.visible = false; l.omni_range = 7.0; l.omni_attenuation = 1.4; add_child(l); lights.append(l)
static func part_mat(shape: int, glow: float) -> ShaderMaterial: return G.cmat("part", {"shape": shape, "glow": glow})
func _mk(kind: String) -> GPUParticles3D:
	var d: Array = K[kind]; var p := GPUParticles3D.new(); p.one_shot = true; p.explosiveness = 0.95; p.amount = d[0]; p.lifetime = d[1]; p.emitting = false; p.visibility_aabb = AABB(Vector3.ONE * -6, Vector3.ONE * 12)
	var m := ParticleProcessMaterial.new(); m.direction = Vector3.UP; m.spread = d[10]; m.initial_velocity_min = d[5]; m.initial_velocity_max = d[6]; m.gravity = Vector3(0, d[7], 0); m.scale_min = d[3]; m.scale_max = d[4]; m.damping_min = 0.6; m.damping_max = 1.8; m.angle_min = 0; m.angle_max = 360; m.angular_velocity_min = -260; m.angular_velocity_max = 260
	m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE; m.emission_sphere_radius = 0.18
	var g := Gradient.new(); g.set_color(0, Color(1,1,1,1)); g.set_color(1, Color(1,1,1,0)); g.add_point(0.6, Color(1,1,1,0.85)); var gt := GradientTexture1D.new(); gt.gradient = g; m.color_ramp = gt
	p.process_material = m; var q := QuadMesh.new(); q.size = Vector2.ONE; q.material = part_mat(d[8], d[9]); p.draw_pass_1 = q; p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(p); return p
func burst(kind: String, pos: Vector3, dir := Vector3.UP, col := Color(0,0,0,0), size := 1.0) -> void:
	if not G.gfx.part: return
	if not pool.has(kind): pool[kind] = {"i":0, "a":[]}
	var o: Dictionary = pool[kind]; var p: GPUParticles3D
	if o.a.size() < 9: p = _mk(kind); o.a.append(p)
	else: p = o.a[o.i]; o.i = (o.i + 1) % o.a.size()
	p.position = pos; var m := p.process_material as ParticleProcessMaterial; m.direction = dir; m.color = col if col.a > 0.0 else K[kind][2]; m.scale_min = K[kind][3] * size; m.scale_max = K[kind][4] * size; p.restart()
static func quad() -> PlaneMesh:
	if not _quad: _quad = PlaneMesh.new(); _quad.size = Vector2(2, 2)
	return _quad
static func bill() -> QuadMesh:
	if not _bill: _bill = QuadMesh.new(); _bill.size = Vector2(1, 1); _bill.center_offset = Vector3(0, 0.5, 0)
	return _bill
static func sph() -> SphereMesh:
	if not _sph: _sph = SphereMesh.new(); _sph.radius = 0.5; _sph.height = 1.0; _sph.radial_segments = 20; _sph.rings = 10
	return _sph
static func cyl() -> CylinderMesh:
	if not _cyl: _cyl = CylinderMesh.new(); _cyl.top_radius = 1; _cyl.bottom_radius = 1; _cyl.height = 1; _cyl.cap_top = false; _cyl.cap_bottom = false; _cyl.radial_segments = 28
	return _cyl
static func fxm(mode: int, col: Color, parent: Node, pos := Vector3.ZERO, sc := Vector3.ONE) -> MeshInstance3D:
	var m := MeshInstance3D.new(); m.mesh = [quad(), quad(), bill(), sph(), cyl(), quad(), bill()][mode]; m.material_override = G.cmat("fx", {"mode": mode}); m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.position = pos; m.scale = sc; m.layers = 1 << 4; parent.add_child(m); m.set_instance_shader_parameter("col", col); m.set_instance_shader_parameter("seed", randf()); return m
static func arc_mesh(deg: int, inner: float) -> ArrayMesh:
	var key := deg * 100 + int(inner * 10)
	if _arcs.has(key): return _arcs[key]
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var n := maxi(10, deg / 8); var h := deg_to_rad(deg) * 0.5
	for i in n + 1:
		var u := float(i) / n; var a := lerpf(-h, h, u)
		for v in [0.0, 0.5, 1.0]: var r: float = lerpf(inner, 1.0, v); st.set_uv(Vector2(u, v)); st.add_vertex(Vector3(sin(a) * r, (1.0 - v) * 0.03, -cos(a) * r))
	for i in n:
		for q in 2: var o := i * 3 + q; for k in [o, o + 1, o + 3, o + 1, o + 4, o + 3]: st.add_index(k)
	_arcs[key] = st.commit(); return _arcs[key]
## Дуга клинка; flip — слева направо; tilt — наклон плоскости
func slash(pos: Vector3, yaw: float, rad: float, deg: int, col: Color, flip := false, tilt := 0.0, dur := 0.24, heavy := 0.0) -> void:
	var m := MeshInstance3D.new(); m.mesh = arc_mesh(deg, 0.42); m.material_override = G.cmat("slash"); m.layers = 1 << 4; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(m); m.position = pos
	m.basis = Basis(Vector3.UP, yaw) * Basis(Vector3.FORWARD, tilt) * Basis.from_scale(Vector3(-rad if not flip else rad, rad, rad)); m.set_instance_shader_parameter("col", col); m.set_instance_shader_parameter("heavy", heavy)
	var tw := m.create_tween(); tw.tween_method(func(v: float): m.set_instance_shader_parameter("prog", v), 0.12, 1.0, dur); tw.tween_callback(m.queue_free)
func ring(pos: Vector3, rad: float, col: Color, dur := 0.45) -> void:
	var m := fxm(0, col, self, pos + Vector3(0, 0.12, 0), Vector3(rad, 1, rad)); var tw := m.create_tween(); tw.tween_method(func(v: float): m.set_instance_shader_parameter("prog", v), 0.02, 1.0, dur); tw.tween_callback(m.queue_free)
func orb(pos: Vector3, rad: float, col: Color, dur := 0.3) -> void:
	var m := fxm(3, col, self, pos, Vector3.ONE * 0.2); var tw := m.create_tween().set_parallel(true); tw.tween_property(m, "scale", Vector3.ONE * rad * 2.0, dur).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUART); tw.tween_method(func(v: float): m.set_instance_shader_parameter("prog", v), 0.0, 1.0, dur); tw.chain().tween_callback(m.queue_free)
func pillar(pos: Vector3, rad: float, h: float, col: Color, dur := 0.8) -> void:
	var m := fxm(4, col, self, pos + Vector3(0, h * 0.5, 0), Vector3(rad, h, rad)); var tw := m.create_tween(); tw.tween_method(func(v: float): m.set_instance_shader_parameter("prog", v), 0.0, 1.0, dur); tw.tween_callback(m.queue_free)
func rune(pos: Vector3, rad: float, col: Color, dur := 1.0) -> void:
	var m := fxm(5, col, self, pos + Vector3(0, 0.1, 0), Vector3(rad, 1, rad)); var tw := m.create_tween(); tw.tween_interval(dur * 0.6); tw.tween_method(func(v: float): m.set_instance_shader_parameter("prog", v), 0.0, 1.0, dur * 0.4); tw.tween_callback(m.queue_free)
func bolt(a: Vector3, bb: Vector3, col: Color, wd := 0.06) -> void:
	var im := ImmediateMesh.new(); var m := MeshInstance3D.new(); m.mesh = im; var mt := StandardMaterial3D.new(); mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mt.albedo_color = col * 4.0; mt.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; mt.cull_mode = BaseMaterial3D.CULL_DISABLED; m.material_override = mt; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(m)
	var n := maxi(4, int(a.distance_to(bb) * 1.6)); var sd := (bb - a).cross(G.cam.global_basis.z).normalized() if G.cam else Vector3.RIGHT; im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in n + 1:
		var f := float(i) / n; var p := a.lerp(bb, f) + (Vector3(randf_range(-1,1), randf_range(-1,1), randf_range(-1,1)) * 0.28 if i > 0 and i < n else Vector3.ZERO); im.surface_add_vertex(p - sd * wd); im.surface_add_vertex(p + sd * wd)
	im.surface_end(); var tw := m.create_tween(); tw.tween_property(mt, "albedo_color", Color(0,0,0), 0.22); tw.tween_callback(m.queue_free)
func flash(pos: Vector3, col: Color, e := 4.0, r := 7.0, dur := 0.3) -> void:
	var l := lights[li]; li = (li + 1) % lights.size(); l.position = pos; l.light_color = col; l.light_energy = e; l.omni_range = r; l.visible = true
	if l.has_meta("tw") and (l.get_meta("tw") as Tween).is_valid(): (l.get_meta("tw") as Tween).kill()
	var tw := l.create_tween(); l.set_meta("tw", tw); tw.tween_property(l, "light_energy", 0.0, dur); tw.tween_callback(func(): l.visible = false)
func boom(pos: Vector3, rad: float, col: Color, kind := "ember") -> void:
	orb(pos + Vector3(0, 0.6, 0), rad * 0.62, col, 0.34); ring(pos, rad, col, 0.5); burst(kind, pos + Vector3(0, 0.5, 0), Vector3.UP, col, 1.7); burst("dust", pos + Vector3(0, 0.2, 0)); flash(pos + Vector3(0, 1.2, 0), col, 6.0, rad * 2.6, 0.35)
## Физические обломки (Jolt)
func chunks(kind: String, mat: Material, pos: Vector3, n: int, force: Vector3, sc := 1.0) -> void:
	var nv: int = {"wood":3,"stone":3,"clay":2}[kind]
	for i in n:
		if debris.size() > 110:
			var old: Node = debris.pop_front(); if is_instance_valid(old): old.queue_free()
		var rb := RigidBody3D.new(); rb.collision_layer = 2; rb.collision_mask = 1; rb.mass = 0.6; var s := sc * randf_range(0.7, 1.35)
		var mm := MeshInstance3D.new(); mm.mesh = G.mesh("p_deb%s%d" % [kind, randi() % nv]); mm.material_override = mat; mm.scale = Vector3.ONE * s; rb.add_child(mm)
		var cs := CollisionShape3D.new(); var bs := BoxShape3D.new(); bs.size = ({"wood":Vector3(0.1,0.5,0.05),"stone":Vector3(0.24,0.2,0.24),"clay":Vector3(0.2,0.1,0.2)}[kind] as Vector3) * s; cs.shape = bs; rb.add_child(cs)
		add_child(rb); rb.position = pos + Vector3(randf_range(-0.35,0.35), randf_range(0.1,0.8), randf_range(-0.35,0.35)) * sc; rb.rotation = Vector3(randf()*6, randf()*6, randf()*6)
		rb.linear_velocity = force * randf_range(0.4, 1.2) + Vector3(randf_range(-2,2), randf_range(1.5,4.5), randf_range(-2,2)); rb.angular_velocity = Vector3(randf_range(-9,9), randf_range(-9,9), randf_range(-9,9)); debris.append(rb)
		var tw := rb.create_tween(); tw.tween_interval(randf_range(5.0, 9.0)); tw.tween_property(mm, "scale", Vector3.ONE * 0.01, 0.5); tw.tween_callback(func(): debris.erase(rb); rb.queue_free())
func num(pos: Vector3, v: Variant, col := Color.WHITE, size := 1.0) -> void:
	if G.hud: G.hud.add_num(pos + Vector3(randf_range(-0.3,0.3), 0, randf_range(-0.2,0.2)), str(v) if not v is float else str(int(round(v))), col, size)
# ---------- эффекты владык ----------
static func mat2(mode: int) -> ShaderMaterial: return G.cmat("fx2", {"mode": mode})
static func fx2(mode: int, col: Color, c2: Color, parent: Node, pos := Vector3.ZERO, sc := Vector3.ONE) -> MeshInstance3D:
	var m := MeshInstance3D.new(); m.mesh = bill() if mode == 1 else (cyl() if mode in [2, 4] else quad()); m.material_override = mat2(mode); m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.layers = 1 << 4; m.position = pos; m.scale = sc; parent.add_child(m); m.set_instance_shader_parameter("col", col); m.set_instance_shader_parameter("col2", c2); m.set_instance_shader_parameter("seed", randf() * 9.0); return m
static func sprm(m: Node, k: String) -> Callable: return func(v: float): m.set_instance_shader_parameter(k, v)
## Светящиеся трещины, расходящиеся от удара
func crack(pos: Vector3, rad: float, col: Color, c2: Color, dur := 1.6) -> void:
	var m := fx2(0, col, c2, self, pos + Vector3(0, 0.13, 0), Vector3(rad, 1, rad)); m.rotation.y = randf() * TAU; var tw := m.create_tween(); tw.tween_method(sprm(m, "prog"), 0.05, 1.1, 0.22); tw.tween_interval(dur * 0.35); tw.tween_method(sprm(m, "fade"), 1.0, 0.0, dur * 0.65); tw.tween_callback(m.queue_free)
## Стена огня между точками
func firewall(a: Vector3, b: Vector3, h: float, col: Color, c2: Color, dur := 2.0, grow := 0.25, parent: Node = null) -> MeshInstance3D:
	var d := b - a; d.y = 0; var L := d.length(); var m := fx2(1, col, c2, parent if parent else self, (a + b) * 0.5 + Vector3(0, 0.05, 0), Vector3(L, h, 1)); m.rotation.y = atan2(-d.z, d.x); m.set_instance_shader_parameter("par", Vector4(L, 0, 0, 0)); var tw := m.create_tween(); tw.tween_method(sprm(m, "prog"), 0.0, 1.0, grow); tw.tween_interval(maxf(dur - grow - 0.4, 0.01)); tw.tween_method(sprm(m, "fade"), 1.0, 0.0, 0.4); tw.tween_callback(m.queue_free); return m
## Луч от точки к точке
func beam(a: Vector3, b: Vector3, rad: float, col: Color, c2: Color, dur := 0.35) -> void:
	var L := a.distance_to(b); if L < 0.05: return
	var m := fx2(2, col, c2, self, (a + b) * 0.5, Vector3.ONE); var y := (b - a) / L; var x := y.cross(Vector3.FORWARD if absf(y.z) < 0.9 else Vector3.RIGHT).normalized(); m.basis = Basis(x * rad, y * L, x.cross(y) * rad); m.set_instance_shader_parameter("par", Vector4(L, 0, 0, 0)); var tw := m.create_tween(); tw.tween_method(sprm(m, "fade"), 1.0, 0.0, dur).set_ease(Tween.EASE_IN); tw.tween_callback(m.queue_free)
func vortex(rad: float, col: Color, c2: Color, dur: float, parent: Node, pos := Vector3.ZERO) -> void:
	var m := fx2(3, col, c2, parent, pos, Vector3(rad, 1, rad)); var tw := m.create_tween(); tw.tween_method(sprm(m, "fade"), 0.0, 1.0, 0.25); tw.tween_interval(maxf(dur - 0.6, 0.01)); tw.tween_method(sprm(m, "fade"), 1.0, 0.0, 0.35); tw.tween_callback(m.queue_free)
## Цветок света раскрывается и гаснет
func bloom(pos: Vector3, rad: float, col: Color, c2: Color, dur := 0.9) -> void:
	var m := fx2(5, col, c2, self, pos + Vector3(0, 0.15, 0), Vector3(rad, 1, rad)); var tw := m.create_tween(); tw.tween_method(sprm(m, "prog"), 0.0, 1.0, dur * 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); tw.tween_method(sprm(m, "fade"), 1.0, 0.0, dur * 0.6); tw.tween_callback(m.queue_free)
## Предмет вырастает из земли, стоит и уходит обратно
func rise(mesh: String, mat: Material, q: Vector3, rot: Vector3, sc: Vector3, depth: float, up := 0.09, stay := 0.7, down := 0.45) -> MeshInstance3D:
	var m := G.mi(mesh, mat, G.w, q - Vector3(0, depth, 0), rot, sc); var tw := m.create_tween(); tw.tween_property(m, "position:y", q.y, up).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); tw.tween_interval(stay); tw.tween_property(m, "position:y", q.y - depth, down).set_ease(Tween.EASE_IN); tw.tween_callback(m.queue_free); return m
## Предмет летит по дуге
func lob(mesh: String, mat: Material, a: Vector3, b: Vector3, h: float, dur: float, sc: float, done := Callable()) -> void:
	var m := G.mi(mesh, mat, G.w, a, Vector3.ZERO, Vector3.ONE * sc); var ax := Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)).normalized(); var tw := m.create_tween(); tw.tween_method(func(f: float): m.position = a.lerp(b, f) + Vector3(0, 4.0 * h * f * (1.0 - f), 0); m.basis = Basis(ax, f * 9.0).scaled(Vector3.ONE * sc), 0.0, 1.0, dur)
	tw.tween_callback(func(): if done.is_valid() and is_instance_valid(done.get_object()): done.call(b)); tw.tween_callback(m.queue_free)
