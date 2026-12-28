class_name GameCam
extends Camera3D
## Изометрическая камера с тряской, отдачей и упреждением; колесо — ближе к земле и небу
var zoom := 0.0
var zt := 0.0
var tr := 0.0
var kickv := Vector3.ZERO
var tgt := Vector3.ZERO
var tt := 0.0
var free := false
func _ready() -> void: fov = 36.0; near = 0.3; far = 260.0; current = true
func right() -> Vector3: return Vector3.RIGHT
func fwd() -> Vector3: return Vector3.FORWARD
func shake(a: float) -> void: tr = minf(1.0, maxf(tr, a) + a * 0.25)
func kick(v: Vector3) -> void: kickv += v
func snap() -> void: if G.pl: tgt = G.pl.position
func _unhandled_input(e: InputEvent) -> void:
	if G.hud and G.hud.blocking(): return
	if e is InputEventMouseButton and e.pressed:
		if e.button_index == MOUSE_BUTTON_WHEEL_UP: zt = minf(1.0, zt + 0.12)
		elif e.button_index == MOUSE_BUTTON_WHEEL_DOWN: zt = maxf(-0.35, zt - 0.12)
func _process(dt: float) -> void:
	if free or G.pl == null: return
	tt += dt; zoom = lerpf(zoom, zt, 1.0 - exp(-dt * 7.0)); var look = G.pl.position + G.pl.aim * 1.3
	if G.w.arena >= 0 and G.w.boss and is_instance_valid(G.w.boss) and G.w.boss.alive: look = look.lerp(G.w.boss.position, 0.22)
	tgt = tgt.lerp(look, 1.0 - exp(-dt * 6.0)); tr = maxf(0.0, tr - dt * 2.4); kickv = kickv.lerp(Vector3.ZERO, 1.0 - exp(-dt * 11.0)); var pitch := deg_to_rad(lerpf(53.0, 17.0, maxf(zoom, 0.0))); var d := lerpf(15.5, 8.0, maxf(zoom, 0.0)) - minf(zoom, 0.0) * 18.0
	if G.w.arena >= 0: d *= 1.18
	var a := tr * tr * 0.42 * float(G.meta.shake); var o := Vector3(sin(tt * 47.0) + sin(tt * 31.0), sin(tt * 53.0) + sin(tt * 37.0), 0) * a
	position = tgt + Vector3(0, 0.9 + sin(pitch) * d, cos(pitch) * d) + kickv + Vector3(o.x, o.y * 0.5, o.y * 0.5); position.y = maxf(position.y, G.w.h(position.x, position.z) + 0.8); rotation = Vector3(-pitch + o.y * 0.012, o.x * 0.01, sin(tt * 41.0) * a * 0.03)
