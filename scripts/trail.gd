class_name Trail
extends MeshInstance3D
## Светящаяся лента за клинком: запоминает путь основания и острия оружия
var w: Node3D
var y0 := 0.4
var y1 := 1.5
var on := 0.0
var pts: Array = []
var im := ImmediateMesh.new()
static func make(weap: Node3D, a: float, b_: float, c: Color, c2: Color) -> Trail:
	var tr := Trail.new(); tr.w = weap; tr.y0 = a; tr.y1 = b_; tr.mesh = tr.im; tr.material_override = Fx.mat2(7); tr.layers = 1 << 4; tr.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; tr.extra_cull_margin = 20.0; G.w.add_child(tr); tr.set_instance_shader_parameter("col", c); tr.set_instance_shader_parameter("col2", c2); return tr
func _process(dt: float) -> void:
	if not is_instance_valid(w): queue_free(); return
	on = maxf(0.0, on - dt); var g := w.global_transform
	if on > 0.0: pts.append([g * Vector3(0, y0, 0), g * Vector3(0, y1, 0), 0.0])
	for p in pts: p[2] += dt
	while pts.size() > 0 and pts[0][2] > 0.22: pts.pop_front()
	im.clear_surfaces(); if pts.size() < 3: return
	im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP); var n := pts.size()
	for i in n - 1: # сглаживание Катмулла — Рома между кадрами
		var a: Array = pts[maxi(i - 1, 0)]; var b1: Array = pts[i]; var c: Array = pts[i + 1]; var d: Array = pts[mini(i + 2, n - 1)]
		for k in 3:
			var f := k / 3.0; var u := clampf((i + f) / (n - 1.0), 0.0, 1.0) * clampf(1.0 - b1[2] * 3.0, 0.0, 1.0)
			im.surface_set_uv(Vector2(u, 0)); im.surface_add_vertex((b1[0] as Vector3).cubic_interpolate(c[0], a[0], d[0], f)); im.surface_set_uv(Vector2(u, 1)); im.surface_add_vertex((b1[1] as Vector3).cubic_interpolate(c[1], a[1], d[1], f))
	im.surface_end()
