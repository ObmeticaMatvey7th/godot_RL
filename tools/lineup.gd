extends Node
## Смотр персонажей: запускается testbot'ом в режиме lineup — сетка героев/врагов на нейтральном фоне
static func make(main: Node, names: Array) -> void:
	var st := Node3D.new(); main.add_child(st); var env := Environment.new(); env.background_mode = Environment.BG_COLOR; env.background_color = Color(0.16,0.17,0.19); env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY; var sky := Sky.new(); var pm := PanoramaSkyMaterial.new(); pm.panorama = G.tex("hdri_0"); sky.sky_material = pm; env.sky = sky; env.ambient_light_energy = 0.9; env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY; env.tonemap_mode = Environment.TONE_MAPPER_AGX; env.tonemap_exposure = 1.2; env.ssao_enabled = true
	var we := WorldEnvironment.new(); we.environment = env; st.add_child(we); var sun := DirectionalLight3D.new(); st.add_child(sun); sun.look_at_from_position(Vector3(0.6,1.1,1.0), Vector3.ZERO); sun.light_energy = 2.2; sun.shadow_enabled = true
	RenderingServer.global_shader_parameter_set("rim_col", Vector3(0.1,0.1,0.1)); var n := names.size(); var x := -(n - 1) * 0.62
	for q in names:
		var r := Rig.new(); st.add_child(r); var W: Dictionary = {}
		if q == "wolf": r.setup("wolf", "none")
		else:
			r.setup(q, DB.SUBS[q].idle if DB.SUBS.has(q) else "none")
			for k in DB.WEAPONS: if DB.WEAPONS[k].sub == q and DB.WEAPONS[k].price == 0: W = DB.WEAPONS[k]
			if not W.is_empty():
				r.attach(W.mesh, W.mesh == "w_bow", W.col, W.get("gem", ""))
				if W.has("mesh2"): r.attach(W.mesh2, true, W.col)
			elif {"soldier":"w_sword","spear":"w_spear","exec":"w_execaxe","peasant":"w_pitch","brute":"w_hammer","skel":"w_sword","boss1":"w_hammer","boss2":"w_bossspear","boss3":"w_saw","goblin":"w_sack"}.has(q): r.attach({"soldier":"w_sword","spear":"w_spear","exec":"w_execaxe","peasant":"w_pitch","brute":"w_hammer","skel":"w_sword","boss1":"w_hammer","boss2":"w_bossspear","boss3":"w_saw","goblin":"w_sack"}[q])
		r.position = Vector3(x, 0, 0); r.rotation.y = PI - 0.35; x += 1.24
	var c := Camera3D.new(); st.add_child(c); c.fov = 24; c.position = Vector3(0, 1.35, maxf(5.0, n * 1.24 * 1.42)); c.rotation.x = -0.05; c.current = true
## Киноплёнка: строки — движения, столбцы — моменты времени. rows: ["герой:клип:замах:удар:возврат", "герой:@скорость:x:y"]
static func film(main: Node, rows: Array, cols: int, turn: float) -> void:
	make(main, []); var st: Node3D = main.get_child(main.get_child_count() - 1); var cam: Camera3D = null
	for c in st.get_children(): if c is Camera3D: cam = c
	var W := 1.75; var H := 2.75
	for ri in rows.size():
		var q: PackedStringArray = (rows[ri] as String).split(":"); var who := q[0]; var mv := q[1]
		for ci in cols:
			var r := Rig.new(); st.add_child(r); r.position = Vector3((ci - (cols - 1) * 0.5) * W, -ri * H, 0); r.rotation.y = turn
			var stn: String = DB.SUBS[who].idle if DB.SUBS.has(who) else {"brute":"brute","ghoul":"claw","soldier":"shield","spear":"great","peasant":"great","exec":"great","boss1":"brute","boss2":"great","boss3":"great","skel":"shield"}.get(who, "none"); r.setup(who, stn); var wp: String = {"great":"w_great","katana":"w_katana","dual":"w_dual","battle":"w_sword","archer":"w_bow","dagger":"w_dagger","crossbow":"w_crossbow","staff":"w_staff","soldier":"w_sword","spear":"w_spear","peasant":"w_pitch","exec":"w_execaxe","brute":"w_hammer","skel":"w_sword","boss1":"w_hammer","boss2":"w_bossspear","boss3":"w_saw"}.get(who, "")
			if wp != "": r.attach(wp, wp == "w_bow")
			if who in ["dual", "dagger"]: r.attach(wp, true)
			if who in ["battle", "soldier"]: r.attach("w_shield" if who == "battle" else "w_shield2", true)
			r.set_process(false); r.combat = not mv.begins_with("-"); r.t = 1.0; r._seed = 3.0; r._fid = 99.0; mv = mv.trim_prefix("-")
			for i in 40: r._process(1.0 / 60.0)
			var tot := 1.0
			if mv.begins_with("@"):
				r.speed = mv.substr(1).to_float(); r.local_dir = Vector2(q[2].to_float(), q[3].to_float()) if q.size() > 3 else Vector2(0, 1)
				for i in 90: r._process(1.0 / 60.0)
				tot = 1.0 / float(r._gait()[1]) * (cols - 1.0) / cols; r.phase = 0.0
			else:
				var a := [q[2].to_float(), q[3].to_float(), q[4].to_float()]; tot = a[0] + a[1] + a[2] + (0.5 if mv.begins_with("die") else 0.0)
				if mv.begins_with("die"): r.dead = true
				r.play(mv, a[0], a[1], a[2])
			var n := int(tot * ci / (cols - 1.0) * 120.0)
			for i in n:
				if mv == "roll": r.roll_pose(clampf(r.ct / tot, 0, 1))
				r._process(1.0 / 120.0)
		var fl := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = Vector3(cols * W, 0.02, 1.6); fl.mesh = bm; fl.position = Vector3(0, -ri * H - 0.01, 0); var sm := StandardMaterial3D.new(); sm.albedo_color = Color(0.3, 0.3, 0.32); fl.material_override = sm; st.add_child(fl)
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.size = rows.size() * H + 0.2; cam.position = Vector3(0, -(rows.size() - 1) * H * 0.5 + 1.1 + 1.2, 12); cam.rotation.x = -0.10
