extends Node
## Точка входа: главное меню, выбор героя, древо улучшений, загрузка локаций
var world: Node3D
var ui: CanvasLayer
var root: Control
var fader: ColorRect
var stage: Node3D
var hero: Rig
var hero_sub := ""
var sel := "archer"
var picks: Array = []
var busy := false
var spin := 0.0
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; ui = CanvasLayer.new(); ui.layer = 10; add_child(ui); var fl := CanvasLayer.new(); fl.layer = 50; add_child(fl); fader = ColorRect.new(); fader.color = Color.BLACK; fader.mouse_filter = Control.MOUSE_FILTER_IGNORE; UI.fill(fader); fl.add_child(fader); get_window().min_size = Vector2i(1024, 600)
	if G.testing: var t: Node = load("res://tools/testbot.gd").new(); t.main = self; add_child(t); return
	to_menu()
func _fade(to: float, d := 0.45) -> void: var tw := create_tween().set_ignore_time_scale(true); tw.tween_property(fader, "color:a", to, d); await tw.finished
func _clear() -> void:
	get_tree().paused = false; Engine.time_scale = 1.0
	if G.hud: G.hud.queue_free()
	if world: world.queue_free()
	if stage: stage.queue_free()
	G.hud = null; G.w = null; G.pl = null; G.cam = null; world = null; stage = null; hero = null; hero_sub = ""
	for c in ui.get_children(): c.queue_free()
	root = null
func to_menu() -> void:
	if busy: return
	busy = true; await _fade(1.0, 0.35); _clear(); await get_tree().process_frame; _stage(); Sfx.music(4); title(); busy = false; _fade(0.0, 0.9)
func _process(dt: float) -> void:
	if hero: spin += dt; hero.rotation.y = PI + 0.35 + sin(spin * 0.35) * 0.45
# ---------- сцена меню ----------
func _stage() -> void:
	stage = Node3D.new(); add_child(stage); var env := Environment.new(); env.background_mode = Environment.BG_SKY; var sky := Sky.new(); var pm := PanoramaSkyMaterial.new(); pm.panorama = G.tex("hdri_0"); sky.sky_material = pm; env.sky = sky; env.sky_rotation = Vector3(0, 2.4, 0); env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY; env.ambient_light_energy = 0.8; env.tonemap_mode = Environment.TONE_MAPPER_AGX; env.tonemap_exposure = 1.15; env.glow_enabled = true; env.glow_intensity = 0.7; env.glow_hdr_threshold = 1.1; env.ssao_enabled = true; env.volumetric_fog_enabled = true; env.volumetric_fog_density = 0.018; env.volumetric_fog_albedo = Color(1,0.9,0.65); env.volumetric_fog_anisotropy = 0.6; env.volumetric_fog_length = 60; env.adjustment_enabled = true; env.adjustment_color_correction = Level._lut(0); env.fog_enabled = true; env.fog_mode = Environment.FOG_MODE_DEPTH; env.fog_depth_begin = 14; env.fog_depth_end = 80; env.fog_light_color = Color(0.72,0.62,0.34); env.fog_sky_affect = 0.0
	var we := WorldEnvironment.new(); we.environment = env; stage.add_child(we); var sun := DirectionalLight3D.new(); sun.light_color = Color(1,0.82,0.5); sun.light_energy = 2.6; sun.shadow_enabled = true; sun.light_angular_distance = 0.8; sun.shadow_normal_bias = 3.0; sun.shadow_bias = 0.1; stage.add_child(sun); sun.look_at_from_position(Vector3(-0.75, 0.55, -0.65), Vector3.ZERO); var key := OmniLight3D.new(); key.position = Vector3(1.6, 2.6, 3.0); key.light_energy = 2.2; key.omni_range = 8; key.light_color = Color(0.9,0.92,1.0); stage.add_child(key)
	RenderingServer.global_shader_parameter_set("rim_col", Vector3(0.5,0.42,0.22)); RenderingServer.global_shader_parameter_set("player_pos", Vector3(0,-50,0)); var cam := Camera3D.new(); cam.fov = 38; cam.position = Vector3(0, 1.55, 6.4); cam.rotation.x = 0.03; stage.add_child(cam); cam.current = true
	var gm := ShaderMaterial.new(); gm.shader = load("res://shaders/grass.gdshader"); gm.set_shader_parameter("noise_tex", G.noise_tex); gm.set_shader_parameter("world_size", 200.0); var im := Image.create(4, 4, false, Image.FORMAT_RGBA8); gm.set_shader_parameter("world_mask", ImageTexture.create_from_image(im))
	for q in [["root_col",Color(0.10,0.15,0.03)],["mid_col",Color(0.27,0.40,0.07)],["tip_col",Color(0.62,0.68,0.20)],["dry_col",Color(0.78,0.60,0.20)],["dry",0.5]]: gm.set_shader_parameter(q[0], q[1])
	var r := RandomNumberGenerator.new(); r.seed = 4; var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = G.mesh("f_grass0"); var tf: Array = []
	for i in 9000: var p := Vector3(r.randf_range(-16,16), 0, r.randf_range(-24, 5.0)); if p.length() > 1.3: tf.append(Transform3D(Basis(Vector3.UP, r.randf() * TAU).scaled(Vector3.ONE * r.randf_range(0.7, 1.3)), p))
	mm.instance_count = tf.size()
	for i in tf.size(): mm.set_instance_transform(i, tf[i])
	var gi := MultiMeshInstance3D.new(); gi.multimesh = mm; gi.material_override = gm; stage.add_child(gi); var gr := MeshInstance3D.new(); var pl := PlaneMesh.new(); pl.size = Vector2(90, 90); gr.mesh = pl; var sm := StandardMaterial3D.new(); sm.albedo_color = Color(0.13,0.13,0.05); sm.roughness = 1; gr.material_override = sm; stage.add_child(gr)
	var bark := G.surf("bark", "bark", {"top_amt":0.6,"scale_a":0.7}); var rock := G.surf("wall", "wall", {"top_amt":0.5}); var fol := G.cmat("fol", {"wind":0.12})
	for q in [[0,Vector3(3.6,0,-9),2.3,true],[1,Vector3(-8.5,0,-15),2.0,true],[0,Vector3(-12,0,-9),1.4,false],[1,Vector3(11,0,-12),1.6,false],[2,Vector3(8,0,-20),1.9,false]]: var g: bool = q[3]; G.mi("p_%s%d" % ["goldtrunk" if g else "trunk", q[0]], bark, stage, q[1], Vector3(0,1.3 * q[0],0), Vector3.ONE * q[2]); G.mi("f_%s%d" % ["goldleaves" if g else "leaves", q[0]], fol, stage, q[1], Vector3(0,1.3 * q[0],0), Vector3.ONE * q[2])
	for q in [["p_arch0",Vector3(-4.6,0,-7),0.5,1.25],["p_wall0",Vector3(5.4,0,-3.5),-0.5,1.0],["p_colbase0",Vector3(-3.0,0,-2.0),0.0,1.0],["p_coldrum0",Vector3(-3.0,0.44,-2.0),0.4,1.0],["p_coldrum1",Vector3(-3.0,1.34,-2.0),1.4,1.0],["p_rock1",Vector3(3.6,0,-0.6),0.7,0.7]]: G.mi(q[0], rock if q[0] != "p_rock1" else G.surf("rock", "rock", {"top_amt":0.8}), stage, q[1], Vector3(0,q[2],0), Vector3.ONE * q[3])
	for i in 6: G.mi("w_sword", G.cmat("char"), stage, Vector3(r.randf_range(-5,5), 0.62, r.randf_range(-6,-1.5)), Vector3(PI + r.randf_range(-0.3,0.3), 0, r.randf_range(-0.3,0.3)))
	for i in 9: G.mi("f_sunflower%d" % (i % 3), G.cmat("fol", {"fade_near":false}), stage, Vector3(r.randf_range(-6,-2.6) if i % 2 else r.randf_range(2.4,6), 0, r.randf_range(-3,1.5)), Vector3(0,r.randf_range(-0.6,0.6),0), Vector3.ONE * r.randf_range(0.7,1.0))
	show_hero(sel)
func show_hero(s: String) -> void:
	if stage == null or hero_sub == s: return
	hero_sub = s
	if hero: hero.queue_free()
	hero = Rig.new(); stage.add_child(hero); hero.setup(s, DB.SUBS[s].idle); var W: Dictionary = {}
	for k in DB.WEAPONS: if DB.WEAPONS[k].sub == s and DB.WEAPONS[k].price == 0: W = DB.WEAPONS[k]; break
	hero.attach(W.mesh, W.mesh == "w_bow", W.col, W.get("gem", ""))
	if W.has("mesh2"): hero.attach(W.mesh2, true, W.col)
	hero.setp("emi", W.col); hero.play(["slash","wave","cast"][["melee","range","mage"].find(DB.SUBS[s].cls)], 0.35, 0.2, 0.5)
# ---------- экраны ----------
func _screen() -> Control:
	if root: root.queue_free()
	root = Control.new(); root.mouse_filter = Control.MOUSE_FILTER_IGNORE; UI.fill(root); root.theme = UI.theme(); ui.add_child(root); return root
func _grad(c: Control, right := false) -> void:
	var t := TextureRect.new(); var g := GradientTexture2D.new(); var gr := Gradient.new(); gr.set_color(0, Color(0.01,0.01,0.008,0.88)); gr.set_color(1, Color(0,0,0,0)); g.gradient = gr; g.fill_from = Vector2(1 if right else 0, 0); g.fill_to = Vector2(0 if right else 1, 0); t.texture = g; t.mouse_filter = Control.MOUSE_FILTER_IGNORE; c.add_child(t); t.anchor_left = 0.45 if right else 0.0; t.anchor_right = 1.0 if right else 0.55; t.anchor_bottom = 1.0; t.offset_left = 0; t.offset_right = 0; t.offset_bottom = 0
func title() -> void:
	var c := _screen(); _grad(c); var v = UI.vb(12); c.add_child(v); v.set_anchors_and_offsets_preset(Control.PRESET_CENTER_LEFT); v.offset_left = 96; v.grow_vertical = Control.GROW_DIRECTION_BOTH; v.add_child(UI.label("ЭХО", 104, UI.GOLD)); v.add_child(UI.label("УВЯДШЕГО СВЕТА", 44, UI.PALE)); var sp := Control.new(); sp.custom_minimum_size.y = 26; v.add_child(sp)
	for q in [["Новый поход", select], ["Древо эха", tree], ["Графика и звук", options], ["Выход", func(): G.save_meta(); get_tree().quit()]]: var b = UI.button(q[0], q[1], 25, 360); b.alignment = HORIZONTAL_ALIGNMENT_LEFT; v.add_child(b)
	v.add_child(UI.label("Эхо: %d    Походов: %d    Побед: %d    Лучший уровень: %d" % [int(G.meta.echo), int(G.meta.runs), int(G.meta.wins), int(G.meta.best)], 17, UI.DIM)); (v.get_child(3) as Button).grab_focus.call_deferred()
func options() -> void: var c := _screen(); var cc := CenterContainer.new(); UI.fill(cc); c.add_child(cc); var v = UI.vb(); cc.add_child(v); Hud.gfx_panel(v, title)
func select() -> void:
	var c := _screen(); _grad(c); _grad(c, true); var L = UI.vb(8); c.add_child(L); L.set_anchors_and_offsets_preset(Control.PRESET_CENTER_LEFT); L.offset_left = 60; L.grow_vertical = Control.GROW_DIRECTION_BOTH; L.add_child(UI.label("ВЫБОР ГЕРОЯ", 36, UI.GOLD))
	for cl in DB.CLASSES:
		L.add_child(UI.label(DB.CLASSES[cl], 19, UI.DIM))
		for s in DB.SUBS:
			if DB.SUBS[s].cls != cl: continue
			var ok: bool = s in G.meta.unlocked; var b = UI.button(("" if ok else "✕  ") + DB.SUBS[s].name, func(): sel = s; show_hero(s); select(), 21, 340); b.alignment = HORIZONTAL_ALIGNMENT_LEFT; if not ok: b.modulate = Color(0.62,0.6,0.58)
			if s == sel: b.add_theme_stylebox_override("normal", UI.box(Color(0.22,0.17,0.09,0.95), UI.GOLD))
			L.add_child(b)
	var D: Dictionary = DB.SUBS[sel]; var ok: bool = sel in G.meta.unlocked; var R = UI.vb(10); c.add_child(R); R.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT); R.offset_right = -60; R.grow_horizontal = Control.GROW_DIRECTION_BEGIN; R.grow_vertical = Control.GROW_DIRECTION_BOTH; R.add_child(UI.label(D.name, 42, UI.GOLD))
	var add := func(t: String, z: int, col: Color) -> void: var l = UI.label(t, z, col); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.custom_minimum_size.x = 440; R.add_child(l)
	add.call(D.desc, 19, UI.PALE); add.call("Здоровье %d   ·   Выносливость %d   ·   Бег %.1f" % [D.hp, D.stam, D.move], 17, UI.DIM); add.call("ЛКМ — %s\nПКМ — %s\nПробел — %s" % [D.attack, D.skill, "парирование" if D.get("parry", false) else "уклонение"], 19, UI.PALE); add.call("Пассивно: " + D.ptext, 18, Color("d8c090")); var tl := DB.starter_talisman(sel); add.call("Талисман: %s — %s" % [tl.name, DB.mod_text(tl.mods)], 17, UI.DIM)
	if ok: R.add_child(UI.button("Выбрать заклинания" if sel == "staff" else "В путь", func(): if sel == "staff": spells() else: start(sel, []), 26, 440))
	else: var u: Array = D.unlock; add.call("Закрыто\n%s   (%d / %d)" % [u[2], mini(int(G.meta.count.get(u[0], 0)), u[1]), u[1]], 21, Color("d0644a"))
	R.add_child(UI.button("Назад", title, 19, 440))
func spells() -> void:
	picks = picks.filter(func(k): return DB.SPELLS.has(k)); var c := _screen(); var bg := ColorRect.new(); bg.color = Color(0.01,0.01,0.01,0.72); UI.fill(bg); c.add_child(bg); var cc := CenterContainer.new(); UI.fill(cc); c.add_child(cc); var v = UI.vb(12); cc.add_child(v); v.add_child(UI.label("ТРИ ЗАКЛИНАНИЯ НА ПОХОД", 36, UI.GOLD, HORIZONTAL_ALIGNMENT_CENTER)); v.add_child(UI.label("Одно с уроном и два усиления или проклятия", 18, UI.DIM, HORIZONTAL_ALIGNMENT_CENTER))
	var nd := picks.filter(func(k): return DB.SPELLS[k][4] == "dmg").size(); var nb := picks.size() - nd
	for grp in [["dmg"], ["buff","debuff"]]:
		var h = UI.hb(12); h.alignment = BoxContainer.ALIGNMENT_CENTER; v.add_child(h)
		for k in DB.SPELLS:
			var d: Array = DB.SPELLS[k]; if not d[4] in grp: continue
			var on: bool = k in picks; var b = UI.card(k, DB.ECOL[d[3]], d[0], d[2] + "\nПерезарядка %.0f с" % d[1], "", func(): _pick(k), Vector2(206, 252)); if on: b.add_theme_stylebox_override("normal", UI.box(Color(0.24,0.18,0.09,0.95), UI.GOLD, 3))
			h.add_child(b)
	var h2 = UI.hb(); h2.alignment = BoxContainer.ALIGNMENT_CENTER; v.add_child(h2); h2.add_child(UI.button("Назад", select, 20, 200)); var go = UI.button("В путь", func(): var o := picks.duplicate(); o.sort_custom(func(a, _b): return DB.SPELLS[a][4] == "dmg"); start("staff", o), 24, 300); go.disabled = not (nd == 1 and nb == 2); h2.add_child(go)
func _pick(k: String) -> void:
	if k in picks: picks.erase(k)
	else:
		var dm: bool = DB.SPELLS[k][4] == "dmg"; var same := picks.filter(func(q): return (DB.SPELLS[q][4] == "dmg") == dm)
		if same.size() >= (1 if dm else 2): picks.erase(same[0])
		picks.append(k)
	spells()
func tree() -> void:
	var c := _screen(); var bg := ColorRect.new(); bg.color = Color(0.01,0.01,0.01,0.6); UI.fill(bg); c.add_child(bg); var cc := CenterContainer.new(); UI.fill(cc); c.add_child(cc); var v = UI.vb(14); cc.add_child(v); v.add_child(UI.label("ДРЕВО ЭХА", 42, UI.GOLD, HORIZONTAL_ALIGNMENT_CENTER)); v.add_child(UI.label("Эхо: %d" % int(G.meta.echo), 24, Color("f0d890"), HORIZONTAL_ALIGNMENT_CENTER)); var g := GridContainer.new(); g.columns = 4; g.add_theme_constant_override("h_separation", 14); g.add_theme_constant_override("v_separation", 14); v.add_child(g)
	for k in DB.META:
		var d: Array = DB.META[k]; var r := G.meta_rank(k); var mx: int = d[3].size(); var full := r >= mx; var cost: int = 0 if full else d[3][r]; var b = UI.card({"m_reroll":"reroll","m_luck":"star","m_echo":"dark","m_stam":"move","m_flask":"flask"}.get(k, k), Color("d8a850"), d[0], "%s за ранг\nРанг %d / %d" % [d[2], r, mx], "Предел" if full else "%d эха" % cost, func(): G.meta.echo = int(G.meta.echo) - cost; G.meta.up[k] = r + 1; G.save_meta(); tree(), Vector2(250, 230)); b.disabled = full or int(G.meta.echo) < cost; g.add_child(b)
	var bk = UI.button("Назад", title, 20, 220); bk.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; v.add_child(bk)
# ---------- игра ----------
func start(s: String, sp: Array) -> void: 
	if busy: return
	G.new_run(s, sp); load_level()
func load_level() -> void:
	if busy: return
	busy = true; await _fade(1.0, 0.4); _clear(); var b: int = G.run.biome; var c := _screen(); var cc := CenterContainer.new(); UI.fill(cc); c.add_child(cc); var v = UI.vb(8); cc.add_child(v); v.add_child(UI.label(DB.BIOMES[b].to_upper(), 58, UI.GOLD, HORIZONTAL_ALIGNMENT_CENTER)); v.add_child(UI.label(DB.BIOME_SUB[b], 23, UI.PALE, HORIZONTAL_ALIGNMENT_CENTER)); ui.layer = 60
	for i in 3: await get_tree().process_frame
	world = Node3D.new(); world.process_mode = Node.PROCESS_MODE_PAUSABLE; add_child(world); var h = Hud.new(); h.main = self; var w = Level.new(); G.w = w; G.hud = h; add_child(h); world.add_child(w); var p = Player.new(); w.add_child(p); G.pl = p
	p.setup(); w.build(b); p.position = w.at(w.nodes[0].pos.x, w.nodes[0].pos.y); var cam := GameCam.new(); w.add_child(cam); G.cam = cam; cam.snap(); Sfx.music(b)
	for i in 12: await get_tree().process_frame
	ui.layer = 10; root.queue_free(); root = null; busy = false; await _fade(0.0, 0.7)
	if is_instance_valid(h): h.banner(DB.BIOMES[b], UI.PALE)
