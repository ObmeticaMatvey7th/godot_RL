class_name Level
extends Node3D
## Генератор локации: поле проходимости, рельеф, трава, реквизит, свет, вода, события
const SIZE := 200.0
const HS := 100.0
const N := 200
const MR := 640
var biome := 0
var rng := RandomNumberGenerator.new()
var nodes: Array = [] # {pos(Vector2), r, type, theme, done}
var edges: Array = []
var fld := PackedFloat32Array()
var hgt := PackedFloat32Array()
var pth := PackedFloat32Array()
var ponds: Array = []
var water_y := -0.32
var nz := FastNoiseLite.new()
var obs := {} # хэш-сетка препятствий
var brk := {} # хэш-сетка разрушаемых
var astar := AStarGrid2D.new()
var enemies: Array[Actor] = []
var tokens := 0
var corpses: Array = []
var fx: Fx
var coins: Array = []
var inter: Array = [] # интерактив
var env: Environment
var we: WorldEnvironment
var sun: DirectionalLight3D
var mask := PackedByteArray()
var mask_img: Image
var mask_tex: ImageTexture
var mask_dirty := false
var mask_t := 0.0
var grass_mat: ShaderMaterial
var water_mat: ShaderMaterial
var refl_vp: SubViewport
var refl_cam: Camera3D
var amb: Array = []
var quest: Quest = null
var boss: Boss = null
var arena := -1
var combat_t := 0.0
var gob_pity := 0.0
var hs_t := 0.0
var rings: Array = []
var ri := 0
var flames: Array = []
var scale_f := 1.0
var boss_done := false
var gate: Node3D
var blur: MotionBlurEffect
var occupied: Array = []

func build(b: int) -> void:
	biome = b; rng.seed = randi(); G.w = self; nz.seed = rng.randi(); nz.frequency = 0.045; nz.fractal_octaves = 3
	scale_f = [1.0, 1.75, 2.75][b] * pow(2.1, G.run.cycle); fx = Fx.new(); add_child(fx)
	for i in 8: rings.append(Vector4(0,0,-10,0))
	_layout(); _fields(); _mask_init(); _environment(); _terrain(); _water(); _decorate(); _border(); _grass(); _nav(); _populate(); _ambient(); apply_gfx()
# ---------- планировка ----------
func _layout() -> void:
	var x := 0.0
	for i in 6:
		var z := 74.0 - i * 28.5; x = clampf(x + rng.randf_range(-20, 20), -34, 34) if i > 0 else rng.randf_range(-14, 14)
		nodes.append({"pos": Vector2(x, z), "r": [10.0, 12.5, 11.5, 13.0, 11.5, 17.0][i], "type": ["start","combat","combat","combat","elite","boss"][i], "theme": [0,0,1,2,1,2][i], "done": false, "main": true})
		if i > 0: edges.append([i - 1, i])
	var sides := ["trader" if rng.randf() < 0.5 else "mystic", "quest", ""]; sides[2] = ["quest", "treasure", "mystic" if sides[0] == "trader" else "trader"][rng.randi() % 3]
	if biome == 0 and G.run.cycle == 0 and sides[2] == "treasure": sides[2] = "mystic" if sides[0] == "trader" else "trader"
	sides.shuffle(); var at := [1, 2, 3, 4]; at.shuffle()
	for i in 3:
		var p: Vector2 = nodes[at[i]].pos; var sg := -signf(p.x) if absf(p.x) > 12 else (1.0 if rng.randf() < 0.5 else -1.0); nodes.append({"pos": Vector2(clampf(p.x + sg * rng.randf_range(32, 40), -80, 80), p.y + rng.randf_range(-6, 6)), "r": rng.randf_range(9.5, 11.0), "type": sides[i], "theme": rng.randi() % 3, "done": false, "main": false}); edges.append([at[i], nodes.size() - 1])
func _seg(p: Vector2, a: Vector2, b: Vector2) -> float: var ab := b - a; return p.distance_to(a + ab * clampf((p - a).dot(ab) / ab.length_squared(), 0, 1))
func _fields() -> void:
	fld.resize((N + 1) * (N + 1)); hgt.resize(fld.size()); pth.resize(fld.size())
	for n in nodes:
		if n.type in ["start", "boss", "trader", "mystic"]: continue
		var k := 1 if biome != 1 else 4
		for i in k:
			if biome == 0 and rng.randf() < 0.35: continue
			var a := rng.randf() * TAU; var d: float = n.r * rng.randf_range(0.35, 0.72); ponds.append([n.pos + Vector2(sin(a), cos(a)) * d, rng.randf_range(3.2, 4.8) if biome == 0 else rng.randf_range(1.6, 3.2), 0.85 if biome == 0 else 0.42])
	for iz in N + 1:
		for ix in N + 1:
			var p := Vector2(ix - HS, iz - HS); var wob := nz.get_noise_2d(p.x, p.y); var q := p + Vector2(nz.get_noise_2d(p.x * 0.7 + 300, p.y * 0.7), nz.get_noise_2d(p.x * 0.7, p.y * 0.7 + 300)) * 7.0
			var d := 1e9; var pd := 1e9
			for n in nodes: d = minf(d, p.distance_to(n.pos) - n.r)
			for e in edges: var s := _seg(q, nodes[e[0]].pos, nodes[e[1]].pos); d = minf(d, s - 4.2); pd = minf(pd, s)
			d += wob * 1.7; var i := iz * (N + 1) + ix; fld[i] = d; var h := wob * 0.42 + nz.get_noise_2d(p.x * 3.1, p.y * 3.1) * 0.08; var pw := 0.0
			match biome:
				0: h += smoothstep(0.0, 9.0, d) * (3.4 + nz.get_noise_2d(p.x * 0.5, p.y * 0.5 + 90) * 3.0) + 0.1; pw = 1.0 - smoothstep(1.3, 3.0, pd + wob * 1.2)
				1: h = h * 0.35 + 0.06 + smoothstep(3.0, 14.0, d) * 0.8; pw = 1.0 - smoothstep(-1.0, 1.6, d + wob * 1.5)
				2: h = h * 0.25 + 0.06 - smoothstep(1.4, 4.0, d) * 5.0; pw = 1.0 - smoothstep(-2.6, 0.2, d + wob * 3.0)
			for o in ponds: var pr: float = p.distance_to(o[0]) / o[1]; if pr < 1.4: h = lerpf(h, -o[2], 1.0 - smoothstep(0.35, 1.25, pr + wob * 0.2)); if biome == 0: pw = maxf(pw, 1.0 - smoothstep(0.9, 1.25, pr))
			hgt[i] = h; pth[i] = pw
static func _bil(a: PackedFloat32Array, x: float, z: float) -> float:
	var fx_ := clampf(x + HS, 0.0, N - 0.001); var fz := clampf(z + HS, 0.0, N - 0.001); var ix := int(fx_); var iz := int(fz); var u := fx_ - ix; var v := fz - iz; var i := iz * (N + 1) + ix
	return lerpf(lerpf(a[i], a[i + 1], u), lerpf(a[i + N + 1], a[i + N + 2], u), v)
func h(x: float, z: float) -> float: return _bil(hgt, x, z)
func field(x: float, z: float) -> float: return _bil(fld, x, z)
func at(x: float, z: float) -> Vector3: return Vector3(x, h(x, z), z)
func wet_at(p: Vector3) -> bool: return h(p.x, p.z) < water_y + 0.02
# ---------- столкновения ----------
func _cell(x: float, z: float) -> Vector2i: return Vector2i(floori(x / 3.0), floori(z / 3.0))
func add_obs(x: float, z: float, r: float, tall := true, ref: Variant = null) -> Array:
	var o := [x, z, r, tall, ref]
	for cx in range(floori((x - r) / 3.0), floori((x + r) / 3.0) + 1):
		for cz in range(floori((z - r) / 3.0), floori((z + r) / 3.0) + 1):
			var c := Vector2i(cx, cz)
			if not obs.has(c): obs[c] = []
			obs[c].append(o)
	return o
func slide(p: Vector3, r: float) -> Vector3:
	for it in 2:
		var c := _cell(p.x, p.z)
		for dx in [-1, 0, 1]:
			for dz in [-1, 0, 1]:
				for o in obs.get(c + Vector2i(dx, dz), []):
					var vx: float = p.x - o[0]; var vz: float = p.z - o[1]; var rr: float = r + o[2]; var l := vx * vx + vz * vz
					if l < rr * rr and l > 0.00001: l = sqrt(l); p.x = o[0] + vx / l * rr; p.z = o[1] + vz / l * rr
	for it in 3:
		var f := field(p.x, p.z) + r + 0.15
		if f <= 0.0: break
		var g := Vector2(field(p.x + 0.6, p.z) - field(p.x - 0.6, p.z), field(p.x, p.z + 0.6) - field(p.x, p.z - 0.6))
		if g.length() < 0.001: break
		g = g.normalized() * minf(f, 1.5); p.x -= g.x; p.z -= g.y
	if arena >= 0:
		var n: Dictionary = nodes[arena]; var v := Vector2(p.x, p.z) - (n.pos as Vector2); var m: float = n.r - r - 0.4
		if v.length() > m: v = (n.pos as Vector2) + v.normalized() * m; p.x = v.x; p.z = v.y
	return p
func blocked(p: Vector3) -> bool:
	if field(p.x, p.z) > 0.9: return true
	for o in obs.get(_cell(p.x, p.z), []):
		if o[3] and o[4] == null and Vector2(p.x - o[0], p.z - o[1]).length() < o[2] * 0.85: return true
	return false
func see(a: Vector3, b: Vector3) -> bool:
	var d := b - a; d.y = 0; var n := int(d.length() / 0.9) + 1
	for i in range(1, n):
		var p := a + d * (float(i) / n)
		if field(p.x, p.z) > -0.3: return false
		for o in obs.get(_cell(p.x, p.z), []): if Vector2(p.x - o[0], p.z - o[1]).length() < o[2] + 0.3: return false
	return true
func _nav() -> void:
	astar.region = Rect2i(0, 0, N, N); astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES; astar.update()
	for iz in N:
		for ix in N:
			if fld[iz * (N + 1) + ix] > -0.6: astar.set_point_solid(Vector2i(ix, iz))
	for c in obs: for o in obs[c]: _nav_obs(o, true)
func _nav_obs(o: Array, solid: bool) -> void:
	var r: float = o[2] + 0.35
	for ix in range(int(ceil(o[0] - r + HS)), int(floor(o[0] + r + HS)) + 1): for iz in range(int(ceil(o[1] - r + HS)), int(floor(o[1] + r + HS)) + 1): if ix >= 0 and iz >= 0 and ix < N and iz < N and Vector2(ix - HS - o[0], iz - HS - o[1]).length() < r and fld[iz * (N + 1) + ix] <= -0.6: astar.set_point_solid(Vector2i(ix, iz), solid)
func steer(a: Vector3, b: Vector3) -> Vector3:
	var d := Vector3(b.x - a.x, 0, b.z - a.z)
	if d.length() < 1.2 or see(a, b): return d.normalized()
	var ia := Vector2i(clampi(roundi(a.x + HS), 0, N - 1), clampi(roundi(a.z + HS), 0, N - 1)); var ib := Vector2i(clampi(roundi(b.x + HS), 0, N - 1), clampi(roundi(b.z + HS), 0, N - 1))
	if astar.is_point_solid(ia):
		for q in [Vector2i(1,0),Vector2i(-1,0),Vector2i(0,1),Vector2i(0,-1),Vector2i(1,1),Vector2i(-1,-1),Vector2i(1,-1),Vector2i(-1,1)]: if astar.is_in_boundsv(ia + q) and not astar.is_point_solid(ia + q): ia += q; break
	var pa := astar.get_id_path(ia, ib, true)
	if pa.size() < 2: return d.normalized()
	var k := mini(3, pa.size() - 1); return Vector3(pa[k].x - HS - a.x, 0, pa[k].y - HS - a.z).normalized()
# ---------- запросы ----------
func around(p: Vector3, r: float, tm: int) -> Array:
	var out := []
	if tm == 1:
		for e in enemies: if e.alive and Vector2(e.position.x - p.x, e.position.z - p.z).length() < r + e.radius: out.append(e)
	elif G.pl:
		if G.pl.alive and Vector2(G.pl.position.x - p.x, G.pl.position.z - p.z).length() < r + G.pl.radius: out.append(G.pl)
		for m in G.pl.minions: if is_instance_valid(m) and m.alive and Vector2(m.position.x - p.x, m.position.z - p.z).length() < r + m.radius: out.append(m)
	return out
func nearest(p: Vector3, r: float, tm: int, ex := []) -> Actor:
	var b: Actor = null; var bd := r
	for e in around(p, r, tm):
		if e in ex or (e is Boss and not e.awake): continue
		var d := Vector2(e.position.x - p.x, e.position.z - p.z).length()
		if d < bd: bd = d; b = e
	return b
func _in_arc(p: Vector3, yaw: float, q: Vector3, r: float, ang: float, extra: float) -> bool:
	var d := Vector2(q.x - p.x, q.z - p.z); var l := d.length()
	if l > r + extra: return false
	if ang > 6.2 or l < extra + 0.35: return true
	return absf(angle_difference(yaw, atan2(-d.x, -d.y))) < ang * 0.5 + atan2(extra, l)
func hit_arc(p: Vector3, yaw: float, r: float, ang: float, info: Dictionary) -> int:
	var n := 0
	for e in enemies.duplicate():
		if e.alive and _in_arc(p, yaw, e.position, r, ang, e.radius): var i := info.duplicate(true); i.dir = (e.position - p) * Vector3(1,0,1); i.dir = (i.dir as Vector3).normalized(); G.pl.deal(e, i); n += 1
	var f := Vector3(-sin(yaw), 0, -cos(yaw)); smash_arc(p, yaw, r, ang, f * 4.0, info.dmg); cut_arc(p, yaw, r, ang); return n
func hit_line(a: Vector3, b: Vector3, wd: float, info: Dictionary) -> void:
	var a2 := Vector2(a.x, a.z); var b2 := Vector2(b.x, b.z)
	for e in enemies.duplicate(): if e.alive and _seg(Vector2(e.position.x, e.position.z), a2, b2) < wd + e.radius: var i := info.duplicate(true); i.dir = (b - a).normalized(); G.pl.deal(e, i)
	var n := int(a.distance_to(b) / 1.2) + 1
	for i in n: smash(a.lerp(b, float(i) / n), wd, (b - a).normalized() * 4.0, info.dmg)
func foe_arc(src: Foe, r: float, ang: float, info: Dictionary) -> void:
	for a in around(src.position, r, 0): if _in_arc(src.position, src.yaw, a.position, r, ang, a.radius): a.hurt(info)
	smash_arc(src.position, src.yaw, r, ang, src.dir() * 4.0, info.dmg)
# ---------- разрушаемое ----------
func add_brk(b: Breakable) -> void:
	var c := _cell(b.position.x, b.position.z)
	if not brk.has(c): brk[c] = []
	brk[c].append(b)
func smash_arc(p: Vector3, yaw: float, r: float, ang: float, force: Vector3, d: float) -> bool:
	var got := false; var c := _cell(p.x, p.z); var k := int(r / 3.0) + 1
	for dx in range(-k, k + 1):
		for dz in range(-k, k + 1):
			for b in (brk.get(c + Vector2i(dx, dz), []) as Array).duplicate(): if is_instance_valid(b) and _in_arc(p, yaw, b.position, r, ang, b.r): b.hit(d, force + (b.position - p).normalized() * 2.0); got = true
	return got
func smash(p: Vector3, r: float, force: Vector3, d: float) -> bool: return smash_arc(p, 0.0, r, TAU, force, d)
# ---------- карта мира: срез травы / кровь / гарь ----------
func _mask_init() -> void:
	mask.resize(MR * MR * 4); mask.fill(0); mask_img = Image.create_from_data(MR, MR, false, Image.FORMAT_RGBA8, mask); mask_tex = ImageTexture.create_from_image(mask_img)
func paint(p: Vector3, r: float, ch: int, amt := 1.0) -> void: _paint(p, r, ch, amt, 0.0, TAU)
func _paint(p: Vector3, r: float, ch: int, amt: float, yaw: float, ang: float) -> int:
	var k := MR / SIZE; var cx := (p.x + HS) * k; var cy := (p.z + HS) * k; var rr := r * k; var n := 0
	for y in range(maxi(0, int(cy - rr)), mini(MR - 1, int(cy + rr) + 1) + 1):
		for x in range(maxi(0, int(cx - rr)), mini(MR - 1, int(cx + rr) + 1) + 1):
			var dx := x + 0.5 - cx; var dy := y + 0.5 - cy; var d := sqrt(dx * dx + dy * dy) / rr
			if d > 1.0 or (ang < 6.2 and d > 0.12 and absf(angle_difference(yaw, atan2(-dx, -dy))) > ang * 0.5): continue
			var i := (y * MR + x) * 4 + ch; var v := mini(255, mask[i] + int(255.0 * amt * (1.0 - d * d if ch != 0 else 1.0)))
			if ch == 0 and mask[i] < 60: n += 1
			mask[i] = v
	mask_dirty = true; return n
func cut(p: Vector3, r: float) -> void: cut_arc(p, 0.0, r, TAU)
func cut_line(a: Vector3, b: Vector3, r: float) -> void: for i in 8: cut(a.lerp(b, i / 7.0), r)
func cut_arc(p: Vector3, yaw: float, r: float, ang: float) -> void:
	var n := _paint(p, r, 0, 1.0, yaw, ang)
	if n > 3 and grass_at(p.x, p.z) > 0.15:
		var f := Vector3(-sin(yaw), 0, -cos(yaw)) * r * (0.6 if ang < 6.2 else 0.0); var c: Color = [Color(0.40,0.52,0.12), Color(0.5,0.42,0.18), Color(0.3,0.36,0.24)][biome]
		for i in mini(3, 1 + n / 14): fx.burst("leaf", p + f + Vector3(randf_range(-0.8,0.8), 0.35, randf_range(-0.8,0.8)), Vector3.UP, c)
		Sfx.at("grass", p, -6.0)
func ripple(p: Vector3, s := 1.0) -> void:
	rings[ri] = Vector4(p.x, p.z, Time.get_ticks_msec() * 0.001, s * 0.5); ri = (ri + 1) % 8
func hitstop(t: float) -> void: hs_t = maxf(hs_t, minf(t, 0.14))
# ---------- окружение ----------
func _environment() -> void:
	env = Environment.new(); we = WorldEnvironment.new(); we.environment = env; add_child(we); var sky := Sky.new(); var pm := PanoramaSkyMaterial.new(); pm.panorama = G.tex("hdri_%d" % biome); sky.sky_material = pm; sky.radiance_size = Sky.RADIANCE_SIZE_128; env.sky = sky; env.sky_rotation = Vector3(0, PI, 0)
	env.tonemap_mode = Environment.TONE_MAPPER_AGX; env.tonemap_exposure = [1.15, 1.2, 1.35][biome]; env.tonemap_white = 6.0
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY; env.ambient_light_sky_contribution = [0.75, 0.30, 0.45][biome]; env.ambient_light_energy = [0.75, 0.60, 1.0][biome]; env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.ssao_radius = 1.3; env.ssao_intensity = 2.6; env.ssao_power = 1.6; env.ssao_light_affect = 0.15
	env.glow_enabled = true; env.glow_intensity = 0.38; env.glow_bloom = 0.04; env.glow_hdr_threshold = 1.15; env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SOFTLIGHT if biome == 9 else Environment.GLOW_BLEND_MODE_SCREEN; env.set_glow_level(1, 0.6); env.set_glow_level(3, 0.8); env.set_glow_level(5, 0.5)
	env.volumetric_fog_density = [0.007, 0.016, 0.022][biome]; env.volumetric_fog_albedo = [Color(1.0,0.93,0.75), Color(0.78,0.72,0.68), Color(0.62,0.76,0.80)][biome]; env.volumetric_fog_emission = [Color(0.03,0.04,0.02), Color(0.016,0.012,0.010), Color(0.008,0.020,0.024)][biome]; env.volumetric_fog_emission_energy = 0.35; env.volumetric_fog_anisotropy = 0.55; env.volumetric_fog_length = 52.0; env.volumetric_fog_ambient_inject = 0.25; env.volumetric_fog_sky_affect = 0.3
	env.fog_mode = Environment.FOG_MODE_DEPTH; env.fog_enabled = true; env.fog_light_color = [Color(0.42,0.46,0.28), Color(0.24,0.18,0.16), Color(0.035,0.065,0.075)][biome]; env.fog_depth_begin = 24.0; env.fog_depth_end = 110.0; env.fog_density = 0.85; env.fog_sky_affect = 0.0
	env.adjustment_color_correction = _lut(biome); env.adjustment_saturation = [1.06, 0.82, 0.80][biome]; env.adjustment_contrast = [1.16, 1.12, 1.10][biome]
	sun = DirectionalLight3D.new(); var s: Vector3 = [Vector3(-0.55,0.62,-0.45), Vector3(0.75,0.42,-0.45), Vector3(-0.35,0.70,0.45)][biome]; add_child(sun); sun.look_at_from_position(s.normalized(), Vector3.ZERO); sun.light_color = [Color(1.0,0.89,0.70), Color(1.0,0.84,0.68), Color(0.68,0.82,1.0)][biome]; sun.light_energy = [2.5, 2.0, 1.05][biome]; sun.light_volumetric_fog_energy = [1.7, 1.6, 2.2][biome]
	sun.shadow_enabled = true; sun.directional_shadow_max_distance = 58.0; sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS; sun.shadow_blur = 1.4; sun.shadow_bias = 0.06; sun.shadow_normal_bias = 2.0
	blur = MotionBlurEffect.new(); var cp := Compositor.new(); cp.compositor_effects = [blur]; we.compositor = cp
	RenderingServer.global_shader_parameter_set("rim_col", [Vector3(0.42,0.36,0.20), Vector3(0.42,0.20,0.10), Vector3(0.16,0.34,0.46)][biome])
## Трёхмерная таблица цветокоррекции
static func _lut(b: int) -> ImageTexture3D:
	var n := 17; var ims: Array[Image] = []; var sh: Vector3 = [Vector3(-0.015,0.012,0.012), Vector3(0.020,-0.002,-0.012), Vector3(-0.012,0.010,0.030)][b]; var hi: Vector3 = [Vector3(1.02,1.01,0.94), Vector3(1.03,0.985,0.95), Vector3(0.95,1.01,1.03)][b]
	for z in n:
		var im := Image.create(n, n, false, Image.FORMAT_RGB8)
		for y in n:
			for x in n:
				var c := Vector3(x, y, z) / (n - 1.0); var l := c.dot(Vector3(0.3, 0.59, 0.11)); c = c * hi.lerp(Vector3.ONE, 1.0 - l) + sh * (1.0 - l) * 1.6; c = c.lerp(c * c * (Vector3.ONE * 3.0 - 2.0 * c), 0.35).clamp(Vector3.ZERO, Vector3.ONE); im.set_pixel(x, y, Color(c.x, c.y, c.z))
		ims.append(im)
	var t := ImageTexture3D.new(); t.create(Image.FORMAT_RGB8, n, n, n, false, ims); return t
func apply_gfx() -> void:
	var g := G.gfx; env.background_mode = Environment.BG_SKY if g.hdri else Environment.BG_COLOR; env.background_color = env.fog_light_color
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY if g.hdri else Environment.AMBIENT_SOURCE_COLOR; env.ambient_light_color = [Color(0.62,0.66,0.50), Color(0.50,0.46,0.50), Color(0.40,0.47,0.52)][biome]; env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY if g.hdri else Environment.REFLECTION_SOURCE_DISABLED
	env.ssao_enabled = g.ao; env.volumetric_fog_enabled = g.vol; env.adjustment_enabled = g.grade; blur.enabled = g.blur
	sun.light_angular_distance = [0.9, 0.7, 1.4][biome] if g.shadow else 0.0; RenderingServer.directional_soft_shadow_filter_set_quality([RenderingServer.SHADOW_QUALITY_SOFT_LOW, RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM, RenderingServer.SHADOW_QUALITY_SOFT_HIGH][int(G.meta.quality)] if g.shadow else RenderingServer.SHADOW_QUALITY_HARD)
	for a in amb: a.emitting = g.part; a.visible = g.part
	for f in flames: if is_instance_valid(f): f.visible = g.part
func _terrain() -> void:
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/terrain.gdshader"); var set_: Array = [["soil","sand","rock"], ["soil","cobble","rock"], ["soil","flag","rock"]][biome]
	for i in 3: for q in [["a","_a"],["n","_n"],["r","_r"]]: m.set_shader_parameter(["g_","p_","c_"][i] + q[0], G.tex(G.slot(set_[i]) + q[1]))
	m.set_shader_parameter("noise_tex", G.noise_tex); m.set_shader_parameter("world_mask", mask_tex); m.set_shader_parameter("world_size", SIZE); m.set_shader_parameter("scales", [Vector3(0.34,0.36,0.25), Vector3(0.50,0.42,0.25), Vector3(0.30,0.36,0.25)][biome])
	m.set_shader_parameter("tint_g", [Color(0.95,1.0,0.8), Color(0.90,0.84,0.78), Color(0.62,0.70,0.72)][biome]); m.set_shader_parameter("tint_p", [Color(0.92,0.84,0.72), Color(0.86,0.86,0.88), Color(0.82,0.92,0.95)][biome]); m.set_shader_parameter("tint_c", [Color(0.95,0.93,0.85), Color(0.7,0.6,0.55), Color(0.5,0.58,0.62)][biome]); m.set_shader_parameter("old_blood", [0.0, 1.0, 0.45][biome]); m.set_shader_parameter("base_wet", [0.0, 0.3, 0.75][biome])
	var W := N + 1; var nr := PackedVector3Array(); nr.resize(W * W); var cl := PackedColorArray(); cl.resize(W * W)
	for z in W:
		for x in W:
			var i := z * W + x; var l := hgt[i - 1] if x > 0 else hgt[i]; var r := hgt[i + 1] if x < N else hgt[i]; var u := hgt[i - W] if z > 0 else hgt[i]; var d := hgt[i + W] if z < N else hgt[i]; nr[i] = Vector3(l - r, 2.0, u - d).normalized()
			cl[i] = Color(pth[i], smoothstep(0.80, 0.62, nr[i].y) if biome != 1 else 0.0, 1.0 - smoothstep(water_y - 0.05, water_y + 0.32, hgt[i]), clampf(0.86 + (hgt[i] * 4.0 - l - r - u - d) * 0.9, 0.35, 1.0))
	var ck := 25
	for cz in range(0, N, ck):
		for cx in range(0, N, ck):
			var vs := PackedVector3Array(); var ns := PackedVector3Array(); var cs := PackedColorArray(); var ts := PackedFloat32Array(); var us := PackedVector2Array(); var id := PackedInt32Array()
			for z in ck + 1:
				for x in ck + 1: var i := (cz + z) * W + cx + x; vs.append(Vector3(cx + x - HS, hgt[i], cz + z - HS)); ns.append(nr[i]); cs.append(cl[i]); us.append(Vector2(cx + x, cz + z)); ts.append_array([1.0, 0.0, 0.0, 1.0])
			for z in ck:
				for x in ck: var i := z * (ck + 1) + x; id.append_array([i, i + 1, i + ck + 1, i + 1, i + ck + 2, i + ck + 1])
			var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = vs; a[Mesh.ARRAY_NORMAL] = ns; a[Mesh.ARRAY_COLOR] = cs; a[Mesh.ARRAY_TEX_UV] = us; a[Mesh.ARRAY_TANGENT] = ts; a[Mesh.ARRAY_INDEX] = id
			var am := ArrayMesh.new(); am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); var mi := MeshInstance3D.new(); mi.mesh = am; mi.material_override = m; mi.layers = 2; add_child(mi)
	var sb := StaticBody3D.new(); sb.collision_layer = 1; var hs := HeightMapShape3D.new(); hs.map_width = W; hs.map_depth = W; hs.map_data = hgt; var co := CollisionShape3D.new(); co.shape = hs; sb.add_child(co); add_child(sb)
func _water() -> void:
	water_mat = ShaderMaterial.new(); water_mat.shader = load("res://shaders/water.gdshader"); water_mat.set_shader_parameter("noise_tex", G.noise_tex)
	water_mat.set_shader_parameter("deep", [Color(0.02,0.09,0.10), Color(0.10,0.012,0.010), Color(0.006,0.022,0.028)][biome]); water_mat.set_shader_parameter("shallow", [Color(0.10,0.26,0.20), Color(0.24,0.03,0.02), Color(0.03,0.08,0.085)][biome]); water_mat.set_shader_parameter("murk", [1.1, 3.0, 1.6][biome]); water_mat.set_shader_parameter("ripple", [0.035, 0.012, 0.022][biome])
	refl_vp = SubViewport.new(); refl_vp.size = Vector2i(960, 540); refl_vp.render_target_update_mode = SubViewport.UPDATE_WHEN_PARENT_VISIBLE; refl_vp.mesh_lod_threshold = 5.0; refl_vp.positional_shadow_atlas_size = 0; add_child(refl_vp); refl_cam = Camera3D.new(); refl_cam.cull_mask = 1 | 16; refl_vp.add_child(refl_cam); refl_cam.current = true
	var e := Environment.new(); e.background_mode = Environment.BG_SKY; e.sky = env.sky; e.sky_rotation = env.sky_rotation; e.ambient_light_source = Environment.AMBIENT_SOURCE_SKY; e.ambient_light_energy = env.ambient_light_energy * 1.2; e.tonemap_mode = Environment.TONE_MAPPER_LINEAR; refl_cam.environment = e; water_mat.set_shader_parameter("planar_tex", refl_vp.get_texture())
	var pm := PlaneMesh.new()
	if biome == 2: pm.size = Vector2(SIZE, SIZE); _wplane(pm, Vector3(0, water_y, 0))
	else: for o in ponds: var p2 := PlaneMesh.new(); p2.size = Vector2.ONE * o[1] * 3.0; _wplane(p2, Vector3(o[0].x, water_y, o[0].y))
func _wplane(m: Mesh, p: Vector3) -> void: var w := MeshInstance3D.new(); w.mesh = m; w.material_override = water_mat; w.layers = 8; w.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; w.position = p; add_child(w)
# ---------- трава ----------
func grass_at(x: float, z: float) -> float:
	var f := field(x, z); var p := _bil(pth, x, z); var y := h(x, z); if y < water_y + 0.10: return 0.0
	match biome:
		0: return clampf(1.0 - p * 1.35, 0, 1) * (1.0 - smoothstep(4.0, 9.0, f))
		1: return clampf((1.0 - p) * 0.5, 0, 0.5) * (1.0 - smoothstep(2.0, 5.0, f)) + (0.12 if nz.get_noise_2d(x * 2.0, z * 2.0) > 0.28 else 0.0)
	return clampf((1.0 - p) * 0.55, 0, 0.55) * (1.0 - smoothstep(0.6, 1.6, f))
func _grass() -> void:
	grass_mat = ShaderMaterial.new(); grass_mat.shader = load("res://shaders/grass.gdshader"); grass_mat.set_shader_parameter("world_mask", mask_tex); grass_mat.set_shader_parameter("noise_tex", G.noise_tex); grass_mat.set_shader_parameter("world_size", SIZE)
	var cols: Array = [[Color(0.10,0.15,0.03), Color(0.27,0.40,0.07), Color(0.62,0.68,0.20), Color(0.78,0.60,0.20), 0.45], [Color(0.10,0.07,0.03), Color(0.30,0.24,0.09), Color(0.62,0.47,0.20), Color(0.60,0.36,0.14), 0.9], [Color(0.05,0.07,0.06), Color(0.15,0.20,0.16), Color(0.36,0.44,0.36), Color(0.40,0.38,0.26), 0.7]][biome]
	for i in 5: grass_mat.set_shader_parameter(["root_col","mid_col","tip_col","dry_col","dry"][i], cols[i])
	var ck := 12.5; var den: float = [9.0, 6.0, 5.0][biome] * [0.45, 0.75, 1.0][int(G.meta.quality)]
	for cz in 16:
		for cx in 16:
			var x0 := cx * ck - HS; var z0 := cz * ck - HS; if field(x0 + ck * 0.5, z0 + ck * 0.5) > 17.0: continue
			var buf := PackedFloat32Array(); var n := int(ck * ck * den)
			for i in n:
				var x := x0 + rng.randf() * ck; var z := z0 + rng.randf() * ck; var g := grass_at(x, z)
				if rng.randf() > g: continue
				var a := rng.randf() * TAU; var s = rng.randf_range(0.75, 1.25) * (0.7 + 0.45 * g) * [1.12, 0.85, 0.85][biome]; var c = cos(a) * s; var sn = sin(a) * s; buf.append_array([c, 0, sn, x, 0, s, 0, h(x, z) - 0.03, -sn, 0, c, z])
			if buf.size() == 0: continue
			var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = G.mesh("f_grass%d" % (rng.randi() % 3)); mm.instance_count = buf.size() / 12; mm.buffer = buf; var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.material_override = grass_mat; mi.layers = 4; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.visibility_range_end = 60.0; add_child(mi)
# ---------- реквизит ----------
func free_spot(x: float, z: float, r: float, path_gap := 2.2) -> bool:
	if field(x, z) > -r * 0.5 or _bil(pth, x, z) > 0.75 and biome == 0 and path_gap > 0: return false
	for e in edges: if path_gap > 0 and _seg(Vector2(x, z), nodes[e[0]].pos, nodes[e[1]].pos) < path_gap + r * 0.5: return false
	for o in occupied: if Vector2(x - o[0], z - o[1]).length() < r + o[2]: return false
	return h(x, z) > water_y + 0.08
func spot(n: Dictionary, a: float, b: float, r: float, gap := 2.2) -> Vector3:
	for i in 24:
		var an := rng.randf() * TAU; var d: float = n.r * lerpf(a, b, sqrt(rng.randf())); var x: float = n.pos.x + sin(an) * d; var z: float = n.pos.y + cos(an) * d
		if free_spot(x, z, r, gap): occupied.append([x, z, r]); return at(x, z)
	return Vector3.INF
func put(m: String, mat: Material, p: Vector3, yaw := 0.0, s := 1.0, obs_r := 0.0, tilt := Vector3.ZERO) -> MeshInstance3D:
	if mat.has_meta("raw") and mat.get_meta("raw")[0] == "rock": # кладка — стенам, тёсаный камень — статуям
		for q in [["p_wall","wall"],["p_gothwall","wall"],["p_arch","wall"],["p_statue","carved"],["p_fountain","carved"],["p_obelisk","carved"]]:
			if m.begins_with(q[0]): mat = G.surf(q[1], q[1], mat.get_meta("raw")[2])
	var mi := G.mi(m, mat, self, p, Vector3(tilt.x, yaw, tilt.z), Vector3.ONE * s); if obs_r > 0.0: add_obs(p.x, p.z, obs_r * s)
	return mi
func brk_at(kind: String, p: Vector3, yaw := 0.0, s := 1.0) -> Breakable:
	if p == Vector3.INF: return null
	var b := Breakable.new(); b.kind = kind; add_child(b); b.position = p; b.rotation.y = yaw; b.scale = Vector3.ONE * s; b.setup(); add_brk(b); return b
func flame(p: Vector3, s := 1.0, col := Color(1.0,0.42,0.1), e := 2.2, r := 7.0, shadow := false) -> void:
	var f := Fx.fxm(2, col, self, p, Vector3(0.75, 1.15, 1.0) * s); flames.append(f); if e <= 0.0: return
	var l := OmniLight3D.new(); l.light_color = col.lerp(Color(1,0.8,0.5), 0.35); l.light_energy = e; l.omni_range = r; l.position = p + Vector3(0, 0.5 * s, 0); l.shadow_enabled = shadow; l.distance_fade_enabled = true; l.distance_fade_begin = 32; l.distance_fade_length = 8; l.light_volumetric_fog_energy = 1.4; add_child(l); l.set_meta("e", e); lamps.append(l)
var lamps: Array = []
func tree(p: Vector3, gold := false, s := 1.0, solid := true) -> void:
	var v := rng.randi() % (2 if gold else 3); var y := rng.randf() * TAU; var tn := "p_%s%d" % ["goldtrunk" if gold else "trunk", v]; put(tn, G.surf("bark", "bark", {"top_amt":0.6,"scale_a":0.7}), p, y, s, 0.42 if solid else 0.0); put("f_%s%d" % ["goldleaves" if gold else "leaves", v], G.cmat("fol", {"wind":0.12}), p, y, s)
func bush(p: Vector3, v := -1, s := 1.0) -> void: put("f_bush%d" % (v if v >= 0 else rng.randi() % 2), G.cmat("fol", {"wind":0.08,"fade_near":false}), p, rng.randf() * TAU, s)
func corpse(p: Vector3) -> void:
	if p == Vector3.INF: return
	var r := Rig.new(); add_child(r); r.setup([["peasant"], ["soldier","spear","soldier"], ["skel","ghoul","skel"]][biome].pick_random(), "none", false, 0.2); r.position = p; r.rotation.y = rng.randf() * TAU; r.pose_dead(); r.setp("tint", Color(0.55,0.5,0.48)); paint(p, rng.randf_range(1.0, 1.9), 1, 0.9)
func cloth(p: Vector3, yaw: float, size: Vector2, col: Color, par := {}, tilt := 0.0) -> MeshInstance3D:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for y in 9: for x in 9: st.set_uv(Vector2(x / 8.0, y / 8.0)); st.set_normal(Vector3.BACK); st.add_vertex(Vector3((x / 8.0 - 0.5) * size.x, -y / 8.0 * size.y, 0.06 * sin(x * 1.7) * y / 8.0))
	Rig._grid(st, 8, 8); st.generate_tangents(); var q := {"wind":0.12}; q.merge(par, true); var m := MeshInstance3D.new(); m.mesh = st.commit(); m.material_override = G.cmat("cloth", q); m.position = p; m.rotation = Vector3(tilt, yaw, 0); add_child(m); m.set_instance_shader_parameter("tint", col); return m
func _decorate() -> void:
	for i in nodes.size(): var n: Dictionary = nodes[i]; if n.type in ["trader","mystic","quest","start"]: occupied.append([n.pos.x, n.pos.y, 3.4])
	for i in nodes.size():
		var n: Dictionary = nodes[i]
		match biome:
			0: _deco_grove(n)
			1: _deco_city(n)
			2: _deco_crypt(n)
	for e in edges: # вдоль дорог
		var a: Vector2 = nodes[e[0]].pos; var b: Vector2 = nodes[e[1]].pos
		for i in 5:
			var p := a.lerp(b, rng.randf_range(0.3, 0.7)) + Vector2(rng.randf_range(-5,5), rng.randf_range(-3,3))
			if not free_spot(p.x, p.y, 0.6, 1.4): continue
			occupied.append([p.x, p.y, 0.6]); var q := at(p.x, p.y)
			match biome:
				0: if rng.randf() < 0.5: put("f_sunflower%d" % (rng.randi() % 3), G.cmat("fol", {"fade_near":false}), q, rng.randf() * TAU) 
				1: [corpse.bind(q), brk_at.bind("gsword", q, rng.randf() * 6), brk_at.bind("barrel", q)].pick_random().call()
				2: brk_at("grave", q, rng.randf_range(-0.4, 0.4))
func _cluster(n: Dictionary, kinds: Array, cnt: int, a := 0.45, b := 0.9) -> void:
	for i in cnt:
		var c := spot(n, a, b, 1.1); if c == Vector3.INF: continue
		for k in rng.randi_range(2, 4): var an := rng.randf() * TAU; var q := c + Vector3(sin(an), 0, cos(an)) * (0.55 + 0.25 * k) * (1 if k else 0); q.y = h(q.x, q.z); if field(q.x, q.z) < -0.5 and q.y > water_y: brk_at(kinds[rng.randi() % kinds.size()], q, rng.randf() * TAU, rng.randf_range(0.9, 1.1))
func _deco_grove(n: Dictionary) -> void:
	var RK := G.surf("rock", "rock", {"top_amt":0.85}); var FO := G.cmat("fol", {"fade_near":false})
	if n.type == "boss":
		for i in 8: var a := TAU * i / 8 + 0.2; brk_at("column", at(n.pos.x + sin(a) * 13.0, n.pos.y + cos(a) * 13.0))
		for q in [[-9,-11],[9,-11]]: tree(at(n.pos.x + q[0], n.pos.y + q[1]), true, 1.25)
		return
	if n.theme == 1 or n.type == "start":
		for i in 4: var p := spot(n, 0.55, 0.92, 1.0); if p != Vector3.INF: brk_at("column", p, 0, 0.9)
		var p := spot(n, 0.6, 0.9, 1.4); if p != Vector3.INF: put("p_statue0", RK, p, atan2(-(n.pos.x - p.x), -(n.pos.y - p.z)), 1.1, 0.65)
		var q := spot(n, 0.7, 0.95, 1.8); if q != Vector3.INF: put("p_wall%d" % (rng.randi() % 2), RK, q, rng.randf() * TAU, 1.0, 0.7)
	else:
		for i in 3:
			var c := spot(n, 0.45, 0.85, 1.5); if c == Vector3.INF: continue
			for k in 9: var q := c + Vector3(rng.randf_range(-1.5,1.5), 0, rng.randf_range(-1.5,1.5)); q.y = h(q.x, q.z); if q.y > water_y: put("f_sunflower%d" % (k % 3), FO, q, rng.randf_range(-0.6, 0.6), rng.randf_range(0.8, 1.15))
	for i in 3: var p := spot(n, 0.5, 0.95, 1.1); if p != Vector3.INF: put("p_rock%d" % (rng.randi() % 4), RK, p, rng.randf() * TAU, rng.randf_range(0.6, 1.15), 0.72)
	for i in 14: var p := spot(n, 0.2, 1.0, 0.25, 1.0); if p != Vector3.INF: put("f_flower%d" % (rng.randi() % 3), FO, p, rng.randf() * TAU, rng.randf_range(0.8, 1.2))
	for i in 5: var p := spot(n, 0.6, 1.0, 0.6); if p != Vector3.INF: put("f_fern%d" % (rng.randi() % 2), FO, p, rng.randf() * TAU)
	if rng.randf() < 0.6: var p := spot(n, 0.55, 0.85, 1.3); if p != Vector3.INF: put("p_log0", G.surf("bark", "bark", {"top_amt":0.9}), p, rng.randf() * TAU, 1.0, 0.6)
	if n.main: var p := spot(n, 0.7, 0.95, 1.4); if p != Vector3.INF: tree(p, rng.randf() < 0.5, 0.95)
	_cluster(n, ["crate","barrel","urn"], 2)
func _deco_city(n: Dictionary) -> void:
	var WD := G.surf("wood", "metal"); var c0 := at(n.pos.x, n.pos.y)
	if n.type == "boss":
		for i in 8:
			var a := TAU * i / 8; var p := at(n.pos.x + sin(a) * 14.0, n.pos.y + cos(a) * 14.0)
			if i % 2: put("p_brazier0", G.surf("metal"), p, 0, 1.2, 0.3); flame(p + Vector3(0,1.05,0), 1.1, Color(1.0,0.42,0.1), 3.0, 9.0)
			else: brk_at("banner", p, a)
		for i in 12: corpse(spot(n, 0.3, 0.95, 0.6, 0.0))
		for i in 22: brk_at("gsword", spot(n, 0.2, 0.95, 0.3, 0.0), rng.randf() * TAU)
		return
	match n.theme:
		0: for i in 4: var p := spot(n, 0.55, 0.88, 1.7); if p != Vector3.INF: brk_at("stall", p, atan2(-(n.pos.x - p.x), -(n.pos.y - p.z)) )
		1:
			for i in 16: brk_at("gsword", spot(n, 0.2, 0.95, 0.35, 0.8), rng.randf() * TAU)
			for i in 3: var p := spot(n, 0.5, 0.9, 1.4); if p != Vector3.INF: brk_at("spikes", p, rng.randf() * TAU)
			for i in 2: brk_at("banner", spot(n, 0.6, 0.95, 0.5), rng.randf() * TAU)
		2:
			if n.type == "combat": put("p_fountain0", G.surf("rock", "rock", {"stain_amt":0.9}), c0, 0, 1.0, 1.85); occupied.append([n.pos.x, n.pos.y, 2.6]); var w := MeshInstance3D.new(); var cm := CylinderMesh.new(); cm.top_radius = 1.45; cm.bottom_radius = 1.45; cm.height = 0.02; w.mesh = cm; w.material_override = _blood_pool(); w.position = c0 + Vector3(0,0.55,0); add_child(w)
			var g := spot(n, 0.55, 0.9, 1.2); if g != Vector3.INF: put("p_gallows0", WD, g, rng.randf() * TAU, 1.0, 0.25)
	for i in 5: corpse(spot(n, 0.2, 0.95, 0.7, 0.6))
	var cp := spot(n, 0.5, 0.85, 1.7); if cp != Vector3.INF: brk_at("cart", cp, rng.randf() * TAU)
	for i in 2: var p := spot(n, 0.6, 0.95, 0.5); if p != Vector3.INF: put("p_brazier0", G.surf("metal"), p, 0, 1.0, 0.28); flame(p + Vector3(0,0.88,0), 1.0)
	for i in 2: var p := spot(n, 0.65, 1.0, 0.8); if p != Vector3.INF: flame(p, rng.randf_range(1.2, 1.9), Color(1.0,0.36,0.08), 2.4, 8.0); paint(p, 1.6, 2, 1.0); put("p_plank0", WD, p + Vector3(0,0.1,0), 1.0, 1.0); put("p_plank0", WD, p + Vector3(0,0.2,0), 2.3, 0.9)
	for i in 6: brk_at("gsword", spot(n, 0.3, 0.95, 0.35), rng.randf() * TAU)
	_cluster(n, ["crate","crate","barrel"], 3)
func _blood_pool() -> StandardMaterial3D: var m := StandardMaterial3D.new(); m.albedo_color = Color(0.16,0.004,0.004); m.roughness = 0.08; m.metallic_specular = 0.7; return m
func _deco_crypt(n: Dictionary) -> void:
	var RK := G.surf("rock", "rock", {"stain_amt":0.35,"wet":0.6}); var MT := G.surf("wood", "metal", {"stain_amt":0.8}); var IRN := G.surf("metal")
	if n.type == "boss":
		for i in 8: var a := TAU * i / 8 + 0.39; brk_at("column", at(n.pos.x + sin(a) * 13.0, n.pos.y + cos(a) * 13.0), 0, 1.1)
		for i in 6: brk_at("optable", spot(n, 0.45, 0.8, 1.4, 0.0), rng.randf() * TAU)
		for i in 8: _candles(spot(n, 0.6, 0.95, 0.4, 0.0), 0.9)
		for i in 5: corpse(spot(n, 0.3, 0.9, 0.7, 0.0))
		return
	var th: int = n.theme if n.type != "start" else 0
	match th:
		0: # кладбище
			var a0 := rng.randf() * TAU
			for gx in range(-4, 5):
				for gz in range(-3, 4): var v := Vector2(gx * 2.2, gz * 2.7).rotated(a0) + (n.pos as Vector2); if rng.randf() < 0.62 and (v - n.pos).length() < n.r * 0.88 and free_spot(v.x, v.y, 0.5): occupied.append([v.x, v.y, 0.5]); brk_at("grave", at(v.x, v.y), a0 * -1.0 + rng.randf_range(-0.12, 0.12))
			for i in 2: var p := spot(n, 0.7, 0.98, 1.0); if p != Vector3.INF: put("p_deadtree%d" % (rng.randi() % 2), G.surf("bark", "bark", {"tint_a":Color(0.5,0.52,0.55)}), p, rng.randf() * TAU, 1.0, 0.3)
			for i in 4: var p := spot(n, 0.8, 1.0, 1.0); if p != Vector3.INF: put("p_ironfence0", IRN, p, atan2(p.x - n.pos.x, p.z - n.pos.y), 1.0, 0.5)
		1: # лечебница
			var a0 := rng.randf() * TAU
			for r in [-1.0, 1.0]:
				for k in range(-3, 4):
					var v := Vector2(k * 2.6, r * 4.4).rotated(a0) + (n.pos as Vector2)
					if not free_spot(v.x, v.y, 1.0): continue
					occupied.append([v.x, v.y, 1.15]); brk_at("bed", at(v.x, v.y), -a0 + (0.0 if r > 0 else PI))
					if rng.randf() < 0.5: var q := at(v.x, v.y) + Vector3(cos(a0) * 1.25, 2.3, sin(a0) * 1.25); cloth(q, -a0 + PI / 2, Vector2(2.0, 2.05), Color(0.62,0.60,0.52) if rng.randf() < 0.7 else Color(0.45,0.16,0.13), {"wind":0.05,"ragged":0.12}); put("p_plank0", IRN, q, -a0 + PI / 2, 1.3)
			for i in 2: brk_at("optable", spot(n, 0.2, 0.7, 1.4), rng.randf() * TAU)
			for i in 4: brk_at("urn", spot(n, 0.5, 0.95, 0.4), 0, 0.9)
		2: # морг / склеп
			for i in 5: brk_at("sarc", spot(n, 0.4, 0.88, 1.5), snappedf(rng.randf() * TAU, PI / 4))
			for i in 3: brk_at("coffin", spot(n, 0.5, 0.95, 1.1), rng.randf() * TAU)
			for i in 3: var p := spot(n, 0.5, 0.95, 0.8); if p != Vector3.INF: put("p_cage0", IRN, p + Vector3(0, rng.randf_range(0.1, 0.7), 0), rng.randf() * TAU, 1.0, 0.45)
			for i in 3: var p := spot(n, 0.55, 0.95, 1.0); if p != Vector3.INF: brk_at("column", p)
	for i in 3: corpse(spot(n, 0.3, 0.95, 0.7))
	for i in 5: _candles(spot(n, 0.4, 0.98, 0.4), rng.randf_range(0.8, 1.2))
	for i in 3: var p := spot(n, 0.5, 1.0, 0.7); if p != Vector3.INF: put("p_bones0", G.cmat("char"), p, rng.randf() * TAU)
	_cluster(n, ["urn","crate","urn"], 1)
func _candles(p: Vector3, s := 1.0) -> void:
	if p == Vector3.INF: return
	put("p_candles0", G.surf("wax", "wax", {"tint_a":Color(1.0,0.92,0.75)}), p, rng.randf() * TAU, s); flame(p + Vector3(0, 0.33, 0) * s, 0.16, Color(1.0,0.62,0.25), 1.5, 5.5); flame(p + Vector3(-0.11, 0.25, 0.08) * s, 0.13, Color(1.0,0.62,0.25), 0.0)
func _border() -> void:
	var RK := G.surf("rock", "rock", {"top_amt":0.9 if biome == 0 else 0.25, "tint_a": [Color(1,1,1), Color(0.8,0.68,0.6), Color(0.62,0.72,0.78)][biome]}); var placed: Array = []; var stp: float = [2.3, 2.6, 1.9][biome]
	var ok := func(x: float, z: float, r: float) -> bool:
		for q in placed: if Vector2(x - q[0], z - q[1]).length() < r + q[2]: return false
		return true
	var zz := -96.0
	while zz < 96.0:
		var xx := -96.0
		while xx < 96.0:
			var x := xx + rng.randf_range(-0.9, 0.9); var z := zz + rng.randf_range(-0.9, 0.9); xx += stp; var f := field(x, z)
			if f < 0.35 or f > 17.0: continue
			var g := Vector2(field(x + 1, z) - field(x - 1, z), field(x, z + 1) - field(x, z - 1)).normalized(); var yw := atan2(g.x, g.y); var p := at(x, z)
			match biome:
				0:
					if f < 2.2:
						var r := rng.randf()
						if r < 0.24 and ok.call(x, z, 1.0): put("p_rock%d" % (rng.randi() % 4), RK, p - Vector3(0,0.2,0), rng.randf() * TAU, rng.randf_range(0.8, 1.5)); placed.append([x, z, 1.0])
						elif r < 0.60: bush(p, 2 if rng.randf() < 0.22 else -1, rng.randf_range(0.9, 1.5))
						elif r < 0.72: put("f_fern%d" % (rng.randi() % 2), G.cmat("fol", {"fade_near":false}), p, rng.randf() * TAU, 1.2)
					elif f < 14.0 and ok.call(x, z, 2.1) and rng.randf() < 0.75: tree(p - Vector3(0,0.2,0), rng.randf() < 0.28, rng.randf_range(0.95, 1.5), false); placed.append([x, z, 1.9])
					elif f < 5.5 and rng.randf() < 0.35: bush(p, -1, rng.randf_range(1.0, 1.7))
					elif f > 5.0 and ok.call(x, z, 3.0) and rng.randf() < 0.15: put("p_cliff%d" % (rng.randi() % 2), RK, p - Vector3(0,0.8,0), rng.randf() * TAU, rng.randf_range(0.8, 1.3)); placed.append([x, z, 3.0])
				1:
					if f > 3.3 and f < 5.6 and g.y < 0.25 and ok.call(x, z, 3.7) or f > 9.0 and f < 12.5 and ok.call(x, z, 3.9): _house(p, yw + rng.randf_range(-0.12, 0.12)); placed.append([x, z, 3.5])
					elif f < 1.4 and rng.randf() < 0.42 and ok.call(x, z, 1.5): put("p_wall%d" % (rng.randi() % 3), G.surf("rock", "rock", {"stain_amt":0.5,"tint_a":Color(0.85,0.74,0.66)}), p, yw + rng.randf_range(-0.2, 0.2), 1.0); placed.append([x, z, 1.5])
					elif f < 2.0 and rng.randf() < 0.14: put("p_rock%d" % (rng.randi() % 4), RK, p, rng.randf() * TAU, rng.randf_range(0.4, 0.8))
				2:
					if f < 1.7 and ok.call(x, z, 1.62): var gw := rng.randf() < 0.42; put("p_gothwall0" if gw else "p_wall%d" % (0 if rng.randf() < 0.5 else 2), RK, Vector3(x, 0.0, z), yw, 0.92 if gw else 1.15); placed.append([x, z, 1.6])
					elif f > 3.0 and f < 13.0 and ok.call(x, z, 3.6) and rng.randf() < 0.3: put(["p_cliff0","p_deadtree1","p_arch0","p_gothwall0"][rng.randi() % 4], RK, Vector3(x, -1.6, z), rng.randf() * TAU, rng.randf_range(0.9, 1.5)); placed.append([x, z, 2.6])
		zz += stp
func _house(p: Vector3, yw: float) -> void:
	var v := 0 if rng.randf() < 0.55 else 1; var m := G.surf("plaster", "beam", {"stain_amt":0.75,"scale_a":0.32,"tint_a":Color(0.95,0.84,0.72),"tint_b":Color(0.62,0.5,0.42)}); put("p_house%d" % v, m, p, yw)
	if v == 0: put("p_roof0", G.surf("tiles", "beam", {"scale_a":0.42,"tint_a":Color(0.66,0.60,0.58)}), p, yw)
	if rng.randf() < 0.45: var q := p + Vector3(0, 3.4 if v == 0 else 1.2, 0) + Basis(Vector3.UP, yw) * Vector3(rng.randf_range(-1.8,1.8), 0, -1.6); flame(q, rng.randf_range(1.4, 2.2), Color(1.0,0.36,0.08), 2.6, 9.0)
# ---------- население ----------
func spawn(k: String, p: Vector3, el := false, nid := -1) -> Foe:
	if G.pl and enemies.size() > 48: return null
	var e = Foe.new(); add_child(e); e.position = slide(p, 0.5); e.position.y = h(e.position.x, e.position.z); e.node_id = nid; e.setup(k, scale_f, el); enemies.append(e); return e
func _populate() -> void:
	var st: Vector2 = nodes[0].pos; _grace(at(st.x + 2.6, st.y - 1.0)); var fl: Array = DB.BIOME_FOES[biome]
	for i in nodes.size():
		var n: Dictionary = nodes[i]; var c := at(n.pos.x, n.pos.y)
		match n.type:
			"combat", "elite", "treasure":
				var cnt := (4 + biome + rng.randi() % 3) if n.type != "treasure" else 3
				for k in cnt: var p := _rand_in(n, 0.75); spawn(fl[rng.randi() % (5 if k > 0 or n.type == "treasure" else 6)] if i > 1 or k < 3 else fl[rng.randi() % 4], p, false, i)
				if n.type == "elite": spawn(fl[rng.randi() % 4], _rand_in(n, 0.4), true, i); spawn(fl[5], _rand_in(n, 0.4), false, i)
				if n.type == "treasure" or (n.main and rng.randf() < 0.4): _chest(spot(n, 0.3, 0.8, 0.9), n.type == "treasure")
			"boss":
				boss = Boss.new(); add_child(boss); boss.position = at(n.pos.x, n.pos.y - 5.0); boss.yaw = PI; boss.setup_boss(biome, pow(2.1, G.run.cycle)); enemies.append(boss)
				var pr: Vector2 = nodes[i - 1].pos; var d := (pr - (n.pos as Vector2)).normalized(); var g: Vector2 = n.pos + d * (n.r + 0.5); gate = Fx.fxm(6, Color(0.85,0.78,0.55,0.9), self, at(g.x, g.y) - Vector3(0,0.3,0), Vector3(9.5, 5.0, 1)); gate.rotation.y = atan2(d.x, d.y)
			"trader", "mystic": Merchant.make(n.type, c, self)
			"quest": Quest.altar(c, i, self)
	if G.meta.stain.get("amount", 0) > 0 and int(G.meta.stain.get("biome", -1)) == biome:
		var n: Dictionary = nodes[1 + rng.randi() % 3]; var p := _rand_in(n, 0.5); var m := Fx.fxm(2, Color(1.0,0.75,0.25), self, p, Vector3(0.8, 1.3, 1)); var l := OmniLight3D.new(); l.light_color = Color(1,0.7,0.3); l.light_energy = 2; l.omni_range = 5; l.position.y = 0.6; m.add_child(l)
		add_inter(p, 1.8, "Вернуть утраченное эхо (%d)" % int(G.meta.stain.amount), func(it): G.meta.echo = int(G.meta.echo) + int(G.meta.stain.amount); G.toast.emit("Эхо возвращено: +%d" % int(G.meta.stain.amount), Color("f0c860")); G.meta.stain = {}; G.save_meta(); Sfx.play("heal"); m.queue_free(); inter.erase(it))
func _rand_in(n: Dictionary, k: float) -> Vector3:
	for i in 12: var a := rng.randf() * TAU; var d: float = n.r * k * sqrt(rng.randf()); var p := at(n.pos.x + sin(a) * d, n.pos.y + cos(a) * d); if field(p.x, p.z) < -0.8 and not blocked(p): return p
	return at(n.pos.x, n.pos.y)
func add_inter(p: Vector3, r: float, txt: String, cb: Callable) -> Dictionary: var it := {"pos":p,"r":r,"txt":txt,"cb":cb}; inter.append(it); return it
func near_inter() -> Dictionary:
	var b := {}; var bd := 1e9
	for it in inter: var d := Vector2(it.pos.x - G.pl.position.x, it.pos.z - G.pl.position.z).length(); if d < it.r and d < bd: bd = d; b = it
	return b
func interact() -> void:
	var it := near_inter()
	if not it.is_empty():
		var s: String = it.txt; if G.pl.state == "free": G.pl.rig.play("kneel" if s.begins_with("Отдохнуть") else ("pickup" if s.begins_with("Подобрать") or s.begins_with("Открыть") else "greet"), 0.18, 0.3, 0.3)
		it.cb.call(it)
func _grace(p: Vector3) -> void:
	var c := Color(1.0,0.78,0.32); Fx.fxm(5, Color(c.r,c.g,c.b,0.7), self, p + Vector3(0,0.08,0), Vector3(1.6,1,1.6)); var sw := G.mi("w_sword2", G.cmat("char"), self, p + Vector3(0,0.75,0), Vector3(PI,0,0.08), Vector3.ONE * 1.1); sw.set_instance_shader_parameter("emi", c); Fx.fxm(4, Color(c.r,c.g,c.b,0.5), self, p + Vector3(0,2.0,0), Vector3(0.5,4.0,0.5)); flames.append(Fx.fxm(2, c, self, p, Vector3(0.6,0.9,1)))
	var l := OmniLight3D.new(); l.light_color = c; l.light_energy = 2.5; l.omni_range = 8; l.position = p + Vector3(0,1.2,0); add_child(l); var gp := _emitter(Color(1.0,0.8,0.35), 24, 2.4, Vector3(0.7,0.1,0.7), Vector3(0,0.7,0), 0.05); gp.position = p; add_obs(p.x, p.z, 0.3)
	add_inter(p, 2.4, "Отдохнуть у благодати", func(it): G.pl.heal_hp(G.pl.max_hp); G.pl.flask = maxi(G.pl.flask, 3 + int(G.pl.stat("flask"))); G.pl.stam = G.pl.max_stam; Sfx.play("bell"); fx.pillar(p, 2.0, 7.0, c, 1.4); it.txt = "Благодать иссякла"; it.cb = func(_i): pass)
func _emitter(c: Color, n: int, life: float, ext: Vector3, vel: Vector3, sz: float, shape := 1, glow := 4.0) -> GPUParticles3D:
	var p := GPUParticles3D.new(); p.amount = n; p.lifetime = life; var m := ParticleProcessMaterial.new(); m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX; m.emission_box_extents = ext; m.direction = vel.normalized(); m.spread = 25; m.initial_velocity_min = vel.length() * 0.5; m.initial_velocity_max = vel.length() * 1.3; m.gravity = Vector3.ZERO; m.scale_min = sz * 0.5; m.scale_max = sz * 1.4; m.color = c; m.angular_velocity_min = -120; m.angular_velocity_max = 120; m.angle_max = 360; m.turbulence_enabled = true; m.turbulence_noise_strength = 0.6; m.turbulence_noise_scale = 3.0
	var g := Gradient.new(); g.set_color(0, Color(1,1,1,0)); g.set_color(1, Color(1,1,1,0)); g.add_point(0.2, Color.WHITE); g.add_point(0.75, Color.WHITE); var gt := GradientTexture1D.new(); gt.gradient = g; m.color_ramp = gt; p.process_material = m; var q := QuadMesh.new(); q.material = Fx.part_mat(shape, glow); p.draw_pass_1 = q; p.visibility_aabb = AABB(-ext - Vector3.ONE * 4, ext * 2 + Vector3.ONE * 8); p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(p); amb.append(p); return p
func _ambient() -> void:
	var E := Vector3(17, 5, 17)
	match biome:
		0: follow = [_emitter(Color(1.0,0.86,0.45), 150, 7.0, E, Vector3(0.3,0.12,0.15), 0.045), _emitter(Color(0.95,0.66,0.14), 46, 8.0, E, Vector3(0.7,-0.6,0.4), 0.11, 2, 1.0)]
		1: follow = [_emitter(Color(1.0,0.42,0.1), 110, 5.0, E, Vector3(0.6,0.8,0.3), 0.045), _emitter(Color(0.32,0.28,0.26), 160, 8.0, E, Vector3(0.6,-0.45,0.3), 0.065, 2, 1.0)]
		2: follow = [_emitter(Color(0.45,0.75,0.9), 90, 8.0, E, Vector3(0.1,0.1,0.1), 0.04, 1, 1.6), _emitter(Color(0.35,0.5,0.56,0.16), 26, 9.0, Vector3(17,0.4,17), Vector3(0.25,0.03,0.1), 4.2, 0, 1.0)]
var follow: Array = []
func _chest(p: Vector3, good := false) -> void:
	if p == Vector3.INF: return
	var y := atan2(p.x - G.w.nodes[0].pos.x, -1.0) * 0.0 + PI; var WM := G.surf("wood", "metal", {"scale_a":1.0}); put("p_chest0", WM, p, y, 1.1, 0.55); var lid := put("p_chestlid0", WM, p + Basis(Vector3.UP, y) * Vector3(0,0.53,0.35), y, 1.1); var l := OmniLight3D.new(); l.light_color = Color(1,0.75,0.35); l.light_energy = 0.8; l.omni_range = 3; l.position = p + Vector3(0,0.9,0); add_child(l)
	add_inter(p, 2.0, "Открыть сундук", func(it): inter.erase(it); Sfx.play("chest"); lid.create_tween().tween_property(lid, "rotation:x", 1.9, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); l.light_energy = 3.0; fx.burst("heal", p + Vector3(0,0.8,0)); drop_item(DB.uniq_ring(G.pl.stat("luck")) if good or randf() < 0.3 else DB.base_item(["ring","amulet"].pick_random(), 30.0 + G.pl.stat("luck")), p); for i in 8 + 4 * biome: drop_coin(p, 2 + biome))
# ---------- добыча ----------
func drop_coin(p: Vector3, v: int) -> void:
	if coins.size() > 90: gain_coins(v); return
	var m := G.mi("w_coin", G.cmat("char"), self, p + Vector3(0,0.9,0), Vector3(1.5, randf()*6, 0), Vector3.ONE * 1.3); coins.append({"n":m,"v":Vector3(randf_range(-3,3), randf_range(3,6), randf_range(-3,3)),"val":v,"t":0.0})
func gain_coins(v: int) -> void: G.run.coins += maxi(1, int(round(v * (1.0 + G.pl.stat("coin") * 0.01))))
func drop_item(it: Dictionary, p: Vector3) -> void:
	var a := randf() * TAU; var q := slide(p + Vector3(sin(a), 0, cos(a)) * 1.4, 0.3); q.y = h(q.x, q.z); var c: Color = DB.RCOL[it.rar]; var n := Node3D.new(); add_child(n); n.position = q; Fx.fxm(4, Color(c.r,c.g,c.b,0.9), n, Vector3(0,1.6,0), Vector3(0.12,3.2,0.12)); Fx.fxm(3, c, n, Vector3(0,0.45,0), Vector3.ONE * 0.36); Fx.fxm(5, Color(c.r,c.g,c.b,0.6), n, Vector3(0,0.06,0), Vector3(0.6,1,0.6)); Sfx.at("pickup", q)
	add_inter(q, 1.7, "Подобрать: " + it.name, func(i): inter.erase(i); n.queue_free(); G.hud.give(it))
func foe_dead(e: Foe, _info: Dictionary) -> void:
	enemies.erase(e); G.run.kills += 1; G.count("kills_" + G.run.cls); if G.pl.low() > 0.6: G.count("lowhp_kills")
	var x: float = e.D.xp * (1.0 + 0.3 * biome) * (2.5 if e.elite else 1.0) * (0.45 if e.quest else 1.0); G.hud.add_xp(x); G.run.echo += maxi(1, int(e.D.xp * 0.12 * (1 + biome) * (1 + G.run.cycle) * (2 if e.elite else 1)))
	if quest: quest.on_kill()
	if G.pl.stat("sp_boom") > 0 and not e.boss: fx.boom(e.position, 2.6, Color(0.9,0.2,0.5), "blood"); for o in around(e.position, 2.6, 1): o._raw(e.max_hp * 0.22, Color(0.95,0.4,0.6), 0.9)
	if e.boss: _boss_dead(e); return
	var L = G.pl.stat("luck"); for i in (1 + randi() % 3 + (6 if e.goblin else 0) + (5 if e.elite else 0)): drop_coin(e.position, 1 + biome)
	if e.goblin: drop_item(DB.base_item("ring", 60.0 + L), e.position); G.toast.emit("Гоблин повержен!", Color("f0c860"))
	elif e.elite: drop_item(DB.base_item(["ring","amulet"].pick_random(), 60.0 + L), e.position)
	elif randf() < 0.085 * (1.0 + L * 0.01) * (0.4 if e.quest else 1.0): drop_item(DB.base_item("ring" if randf() < 0.68 else "amulet", L), e.position)
func _boss_dead(e: Foe) -> void:
	boss_done = true; arena = -1; 
	for o in enemies: o.set_process(true)
	G.count("boss_%d" % biome); if G.run.cls == "mage": G.count("boss_mage")
	G.run.echo += 60 * (biome + 1) * (G.run.cycle + 1); hs_t = 0.14; Engine.time_scale = 0.25; get_tree().create_timer(0.9, true, false, true).timeout.connect(func(): Engine.time_scale = 1.0); G.hud.banner("ВЕЛИКИЙ ВРАГ ПОВЕРЖЕН", Color("f0c860")); Sfx.play("bell"); Sfx.music(biome); fx.pillar(e.position, 3.0, 14.0, Color(1.0,0.82,0.4), 3.0)
	for i in 30: drop_coin(e.position, 3 + 2 * biome)
	drop_item(DB.talisman(G.run.sub), e.position); drop_item(DB.uniq_ring(40.0 + G.pl.stat("luck")), e.position); G.run.rerolls += 1
	for o in enemies.duplicate(): if o is Foe and o.position.distance_to(e.position) < 22.0: o._raw(9999.0, Color.WHITE)
	var n: Dictionary = nodes[5]; var p := at(n.pos.x, n.pos.y - n.r * 0.55); put("p_arch0", G.surf("rock"), p); var g := Fx.fxm(6, Color(1.0,0.82,0.45), self, p + Vector3(0,0.1,0), Vector3(3.2,4.4,1)); g.rotation.y = 0; var l := OmniLight3D.new(); l.light_color = Color(1,0.8,0.45); l.light_energy = 4; l.omni_range = 10; l.position = p + Vector3(0,2,1); add_child(l); add_obs(p.x - 1.75, p.z, 0.5); add_obs(p.x + 1.75, p.z, 0.5)
	add_inter(p, 2.4, "Войти: " + (DB.BIOMES[biome + 1] if biome < 2 else "Конец пути"), func(it): inter.erase(it); G.hud.leave_level())
func _arena_lock() -> void: 
	for o in enemies:
		if o != boss and Vector2(o.position.x, o.position.z).distance_to(nodes[5].pos) > nodes[5].r: o.set_process(false)
func player_dead() -> void: G.hud.death()
func dmg_taken() -> void: if quest: quest.on_hurt()
# ---------- кадр ----------
func _process(dt: float) -> void:
	if hs_t > 0.0:
		hs_t -= dt / maxf(Engine.time_scale, 0.05); if Engine.time_scale > 0.3 or Engine.time_scale == 0.06: Engine.time_scale = 0.06 if hs_t > 0.0 else 1.0
	if G.pl == null: return
	mask_t -= dt
	if mask_dirty and mask_t <= 0.0: mask_dirty = false; mask_t = 0.05; mask_img.set_data(MR, MR, false, Image.FORMAT_RGBA8, mask); mask_tex.update(mask_img)
	var pp = G.pl.position; var ps: Array = [Vector4(pp.x, 0, pp.z, 0.95)]; combat_t = maxf(0.0, combat_t - dt); var fight := false
	for e in enemies:
		if e.position.distance_squared_to(pp) < 420.0: 
			if ps.size() < 16: ps.append(Vector4(e.position.x, 0, e.position.z, 0.6 + e.radius))
			if e is Foe and e.aggro: combat_t = 1.5; fight = true
	while ps.size() < 16: ps.append(Vector4.ZERO)
	grass_mat.set_shader_parameter("pushers", ps); var tm := Time.get_ticks_msec() * 0.001; var rr := []
	for r in rings: rr.append(r)
	water_mat.set_shader_parameter("rings", rr)
	for a in follow: a.position = pp + Vector3(0, 3.5 if a.amount > 30 else 0.4, 0)
	for l in lamps: if is_instance_valid(l): l.light_energy = l.get_meta("e") * (0.85 + 0.2 * sin(tm * 9.0 + l.position.x * 3.0) * sin(tm * 5.3 + l.position.z))
	_coins(dt, pp); _reflect(); Sfx.combat = fight
	if quest: quest.tick(dt)
	if arena < 0 and boss and is_instance_valid(boss) and not boss_done:
		var n: Dictionary = nodes[5]
		if Vector2(pp.x, pp.z).distance_to(n.pos) < n.r - 2.0: arena = 5; _arena_lock(); boss.wake(); Sfx.music(3); G.hud.banner(boss.D.name, Color("e8dcc0")); if quest: quest.fail("Испытание прервано")
	if gate: gate.visible = not boss_done
func _coins(dt: float, pp: Vector3) -> void:
	for c in coins.duplicate():
		c.t += dt; var m: MeshInstance3D = c.n; var d := pp + Vector3(0,0.9,0) - m.position; var l := d.length()
		if c.t > 0.55 and l < 4.2: m.position += d.normalized() * minf(l, (6.0 + 22.0 * (1.0 - l / 4.2)) * dt)
		else:
			c.v.y -= 16.0 * dt; m.position += c.v * dt; var gy := h(m.position.x, m.position.z) + 0.13
			if m.position.y < gy: m.position.y = gy; c.v = Vector3(c.v.x * 0.5, -c.v.y * 0.35 if absf(c.v.y) > 1.5 else 0.0, c.v.z * 0.5)
			if field(m.position.x, m.position.z) > -0.4: var q := slide(m.position, 0.3); m.position.x = q.x; m.position.z = q.z
		m.rotation.y += dt * 4.0
		if l < 0.7 and c.t > 0.4: gain_coins(c.val); Sfx.play("coin", -9.0); m.queue_free(); coins.erase(c)
func _reflect() -> void:
	var on: bool = G.gfx.planar; if on and biome != 2: on = false; for o in ponds: if Vector2(G.pl.position.x, G.pl.position.z).distance_to(o[0]) < 26.0: on = true; break
	refl_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS if on else SubViewport.UPDATE_DISABLED; if not on or G.cam == null: return
	var vs := get_viewport().get_visible_rect().size; var sz := Vector2i(vs * 0.5); if refl_vp.size != sz: refl_vp.size = sz
	var t := G.cam.global_transform; var f := -t.basis.z; f.y = -f.y; var pos := t.origin; pos.y = 2.0 * water_y - pos.y; var rt := t.basis.x; rt.y = -rt.y; refl_cam.global_transform = Transform3D(Basis(rt, rt.cross(f), -f), pos); refl_cam.fov = G.cam.fov; refl_cam.far = 90.0
