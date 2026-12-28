extends Node
## Автозагрузка G: ввод, сохранение, мета-прогресс, графика, кэш материалов и моделей
signal toast(text: String, col: Color)
const SAVE := "user://save.json"
const GFX := [["noise","Процедурный шум"],["normal","Карты нормалей"],["rough","Шероховатость"],["ao","Фоновое затенение"],["hdri","HDRI-небо"],["shadow","Мягкие тени"],["planar","Планарное отражение"],["sss","Подповерхностное рассеяние"],["part","Частицы"],["vol","Объёмный свет"],["blur","Размытие в движении"],["grade","Цветокоррекция"]]
var meta := {"echo":0, "count":{}, "up":{}, "unlocked":["archer","great","staff"], "stain":{}, "wins":0, "runs":0, "best":0, "gfx":{}, "quality":2, "vol":0.7, "music":0.6, "shake":1.0, "fullscreen":true}
var gfx := {}
var run := {}
var w: Level = null
var pl: Player = null
var hud: Hud = null
var cam: GameCam = null
var _mesh := {}
var _tex := {}
var _mat := {}
var noise_tex: NoiseTexture2D
var testing := false

func _enter_tree() -> void:
	noise_tex = NoiseTexture2D.new(); noise_tex.width = 512; noise_tex.height = 512; noise_tex.seamless = true; noise_tex.generate_mipmaps = true
	var n := FastNoiseLite.new(); n.frequency = 0.012; n.fractal_octaves = 5; n.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH; noise_tex.noise = n
	process_mode = Node.PROCESS_MODE_ALWAYS
	testing = "--test" in OS.get_cmdline_user_args()
	for g in GFX: gfx[g[0]] = true
	_input_map(); load_meta(); Brain.restore()
	for g in GFX: gfx[g[0]] = meta.gfx.get(g[0], true)
func _ready() -> void:
	if meta.fullscreen and not testing: get_window().mode = Window.MODE_FULLSCREEN
	RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_HIGH)
	RenderingServer.positional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM)
	RenderingServer.sub_surface_scattering_set_quality(RenderingServer.SUB_SURFACE_SCATTERING_QUALITY_MEDIUM)
	RenderingServer.environment_set_ssao_quality(RenderingServer.ENV_SSAO_QUALITY_MEDIUM, true, 0.5, 2, 50, 300)
	apply_gfx()
func _input_map() -> void:
	var keys := {"up":[KEY_W,KEY_UP],"down":[KEY_S,KEY_DOWN],"left":[KEY_A,KEY_LEFT],"right":[KEY_D,KEY_RIGHT],"dodge":[KEY_SPACE],"a1":[KEY_Q],"a2":[KEY_R],"a3":[KEY_C],"use":[KEY_E],"flask":[KEY_F],"inv":[KEY_TAB,KEY_I],"pause":[KEY_ESCAPE],"gfx":[KEY_F1]}
	var pad := {"dodge":JOY_BUTTON_B,"a1":JOY_BUTTON_X,"a2":JOY_BUTTON_Y,"a3":JOY_BUTTON_LEFT_SHOULDER,"use":JOY_BUTTON_A,"flask":JOY_BUTTON_DPAD_UP,"inv":JOY_BUTTON_BACK,"pause":JOY_BUTTON_START,"attack":JOY_BUTTON_RIGHT_SHOULDER}
	for k in keys:
		InputMap.add_action(k, 0.3)
		for c in keys[k]:
			var e := InputEventKey.new(); e.physical_keycode = c; InputMap.action_add_event(k, e)
	for q in [["attack", MOUSE_BUTTON_LEFT], ["skill", MOUSE_BUTTON_RIGHT]]:
		InputMap.add_action(q[0], 0.3); var e := InputEventMouseButton.new(); e.button_index = q[1]; InputMap.action_add_event(q[0], e)
	for k in pad:
		var e := InputEventJoypadButton.new(); e.button_index = pad[k]; InputMap.action_add_event(k, e)
	var tr := InputEventJoypadMotion.new(); tr.axis = JOY_AXIS_TRIGGER_RIGHT; tr.axis_value = 1.0; InputMap.action_add_event("skill", tr)
	for q in [["left",JOY_AXIS_LEFT_X,-1.0],["right",JOY_AXIS_LEFT_X,1.0],["up",JOY_AXIS_LEFT_Y,-1.0],["down",JOY_AXIS_LEFT_Y,1.0]]:
		var e := InputEventJoypadMotion.new(); e.axis = q[1]; e.axis_value = q[2]; InputMap.action_add_event(q[0], e)
# ---------- сохранение ----------
func load_meta() -> void:
	if testing or not FileAccess.file_exists(SAVE): return
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(SAVE))
	if d is Dictionary: for k in d: meta[k] = d[k]
func save_meta() -> void:
	Brain.save()
	meta.gfx = gfx.duplicate()
	if testing: return
	var f := FileAccess.open(SAVE + ".tmp", FileAccess.WRITE)
	if f == null: return
	f.store_string(JSON.stringify(meta, "\t")); f.close(); DirAccess.rename_absolute(SAVE + ".tmp", SAVE)
func count(k: String, n := 1) -> void:
	meta.count[k] = int(meta.count.get(k, 0)) + n
	for s in DB.SUBS:
		var u: Array = DB.SUBS[s].unlock
		if u.size() > 0 and u[0] == k and not s in meta.unlocked and meta.count[k] >= u[1]:
			meta.unlocked.append(s); toast.emit("Открыт подкласс: " + DB.SUBS[s].name, Color("f0c860")); Sfx.play("bell"); save_meta()
func meta_rank(k: String) -> int: return int(meta.up.get(k, 0))
func new_run(sub: String, spells: Array) -> void:
	var wid: String = ""
	for k in DB.WEAPONS:
		if DB.WEAPONS[k].sub == sub and DB.WEAPONS[k].price == 0: wid = k; break
	run = {sub=sub, cls=DB.SUBS[sub].cls, biome=0, cycle=0, coins=25 * meta_rank("m_gold"), level=1, xp=0.0, kills=0, time=0.0, rerolls=1 + meta_rank("m_reroll"), ups={}, actives=spells.duplicate(), alvl={}, weapon=DB.weapon_item(wid), talisman=DB.starter_talisman(sub), amulet={}, rings=[{}, {}, {}], bag=[], echo=0, hp=-1.0, flask=-1, pending=0, revive=true, dmg_done=0.0}
	meta.runs = int(meta.runs) + 1; save_meta()
func end_run(win: bool) -> int:
	var e := int(run.echo * (1.0 + 0.1 * meta_rank("m_echo"))); var got := e
	if not win:
		got = int(e * 0.5); meta.stain = {"biome": run.biome, "amount": e - got} if e - got > 0 else {}
	meta.echo = int(meta.echo) + got; meta.best = maxi(int(meta.best), run.level); if win: meta.wins = int(meta.wins) + 1
	run.echo = 0; save_meta(); return got
# ---------- ресурсы ----------
func mesh(n: String) -> Mesh:
	if not _mesh.has(n): _mesh[n] = load("res://assets/meshes/%s.res" % n)
	return _mesh[n]
func tex(n: String) -> Texture2D:
	if not _tex.has(n): _tex[n] = load("res://assets/textures/%s.res" % n)
	return _tex[n]
## Фототекстуры Poly Haven по локациям: слот -> имя в assets/textures/pbr. PBR = false вернёт прежние процедурные
const PBR := true
const PBR_CHARS := true # false — прежние материалы персонажей и оружия
const THEME := [
	{"soil":"forest_floor","sand":"forrest_sand_01","rock":"mossy_rock","wall":"mossy_stone_wall","carved":"worn_mossy_plasterwall","bark":"bark_brown_02","wood":"dark_wooden_planks","metal":"rust_coarse_01"},
	{"soil":"burned_ground_01","cobble":"cobblestone_floor_08","rock":"mossy_rock","wall":"castle_brick_broken_06","carved":"worn_mossy_plasterwall","plaster":"damaged_plaster","tiles":"clay_roof_tiles_02","wood":"medieval_wood","beam":"dark_wooden_planks","bark":"bark_brown_02","metal":"rust_coarse_01"},
	{"soil":"mossy_rock","flag":"monastery_stone_floor","rock":"mossy_rock","wall":"mossy_stone_wall","carved":"worn_mossy_plasterwall","wood":"dark_wooden_planks","bark":"bark_brown_02","metal":"rust_coarse_01","cloth":"rough_linen"},
]
func slot(s: String) -> String:
	var t: Dictionary = THEME[int(run.get("biome", 0))] if PBR else {}
	if t.has(s): return "pbr/" + t[s]
	return {"beam":"wood","wall":"rock","carved":"rock","clay":"plaster","wax":"plaster"}.get(s, s)
func surf(a: String, b := "wood", p := {}) -> ShaderMaterial:
	var raw := [a, b, p]; a = slot(a); b = slot(b)
	var key := a + b + str(p)
	if _mat.has(key): return _mat[key]
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/surface.gdshader")
	for q in [["a", a], ["b", b]]:
		m.set_shader_parameter(q[0] + "_alb", tex(q[1] + "_a")); m.set_shader_parameter(q[0] + "_nrm", tex(q[1] + "_n")); m.set_shader_parameter(q[0] + "_orm", tex(q[1] + "_r"))
	m.set_shader_parameter("noise_tex", noise_tex)
	for k in p: m.set_shader_parameter(k, p[k])
	m.set_meta("raw", raw)
	_mat[key] = m; return m
func cmat(kind := "char", p := {}) -> ShaderMaterial:
	var key := kind + str(p)
	if _mat.has(key): return _mat[key]
	var m := ShaderMaterial.new(); m.shader = load({"char":"res://shaders/character.gdshader","cloth":"res://shaders/cloth.gdshader","fol":"res://shaders/foliage.gdshader","slash":"res://shaders/slash.gdshader","fx":"res://shaders/fxmesh.gdshader","part":"res://shaders/particle.gdshader","fx2":"res://shaders/fx2.gdshader"}[kind])
	m.set_shader_parameter("noise_tex", noise_tex)
	if kind == "char" or kind == "cloth": m.set_shader_parameter("cloth_n", tex("cloth_n")); m.set_shader_parameter("cloth_a", tex("cloth_a"))
	if PBR_CHARS and (kind == "char" or kind == "cloth"):
		var ta: Texture2DArray = load("res://assets/textures/pbr/mats_a.res"); var mean: PackedColorArray = ta.get_meta("mean"); m.set_shader_parameter("pbr", true); m.set_shader_parameter("mat_a", ta); m.set_shader_parameter("mat_n", load("res://assets/textures/pbr/mats_n.res"))
		if kind == "char":
			var mm: Array = [Vector4.ONE]; var mp: Array = []
			for q in mean: mm.append(Vector4(q.r, q.g, q.b, q.a))
			for q in Mats.L: mp.append(Vector4(q[1], q[2], q[3], 0))
			m.set_shader_parameter("mat_r", load("res://assets/textures/pbr/mats_r.res")); m.set_shader_parameter("mmean", mm); m.set_shader_parameter("mpar", mp)
		else:
			var l := int(p.get("mat", 9)); m.set_shader_parameter("layer", float(l - 1)); m.set_shader_parameter("lmean", mean[l - 1])
	if kind == "char": m.set_shader_parameter("metal_n", tex("metal_n")); m.set_shader_parameter("metal_a", tex("metal_r")); m.set_shader_parameter("metal_r", tex("metal_r"))
	for k in p: m.set_shader_parameter(k, p[k])
	_mat[key] = m; return m
func mi(mesh_name: String, mat: Material, parent: Node, pos := Vector3.ZERO, rot := Vector3.ZERO, sc := Vector3.ONE) -> MeshInstance3D:
	var m := MeshInstance3D.new(); m.mesh = mesh(mesh_name); m.material_override = mat; m.position = pos; m.rotation = rot; m.scale = sc; parent.add_child(m); return m
# ---------- графика ----------
func apply_gfx() -> void:
	var f := func(k: String) -> float: return 1.0 if gfx[k] else 0.0
	RenderingServer.global_shader_parameter_set("gfx_a", Vector4(f.call("normal"), f.call("rough"), f.call("ao"), f.call("sss")))
	RenderingServer.global_shader_parameter_set("gfx_b", Vector4(f.call("noise"), 0, 0, 0))
	RenderingServer.global_shader_parameter_set("planar_on", f.call("planar"))
	var vp := get_viewport(); var q := int(meta.quality)
	vp.scaling_3d_scale = [0.62, 0.8, 1.0][q]; vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR2 if q < 2 else Viewport.SCALING_3D_MODE_BILINEAR
	vp.use_taa = q == 2; vp.mesh_lod_threshold = [3.0, 2.0, 1.2][q]
	RenderingServer.directional_shadow_atlas_set_size([2048, 4096, 4096][q], true)
	if w and is_instance_valid(w): w.apply_gfx()
func setg(k: String, v: bool) -> void:
	gfx[k] = v; apply_gfx(); save_meta()
