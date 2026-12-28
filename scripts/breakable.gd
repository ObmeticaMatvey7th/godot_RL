class_name Breakable
extends Node3D
## Разрушаемый объект: ящики, бочки, урны, колонны, надгробия, саркофаги, прилавки, мечи на поле боя…
## [модели, материал, радиус, прочность, вид обломков, кол-во, препятствие]
const T := {
	"crate": [["p_crate0"], "wood", 0.55, 14, "wood", 9, true], "barrel": [["p_barrel0"], "wood", 0.45, 14, "wood", 8, true], "urn": [["p_urn0"], "clay", 0.32, 5, "clay", 7, true], "cart": [["p_cart0"], "wood", 1.1, 60, "wood", 16, true], "stall": [["p_stall0"], "wood", 1.35, 50, "wood", 16, true],
	"column": [["p_colbase0"], "rock", 0.62, 75, "stone", 9, true], "grave": [["p_grave"], "rock", 0.42, 26, "stone", 8, true], "sarc": [["p_sarc0"], "rock", 0.95, 70, "stone", 14, true], "coffin": [["p_coffin0"], "wood", 0.6, 22, "wood", 9, true], "bed": [["p_bed0"], "bed", 0.8, 34, "wood", 9, true], "optable": [["p_optable0"], "wood", 0.8, 40, "wood", 10, true],
	"gsword": [[], "metal", 0.28, 1, "", 0, false], "spikes": [["p_spikes0"], "wood", 1.1, 45, "wood", 12, true], "banner": [["p_pole0"], "wood", 0.25, 18, "wood", 6, true],
}
var kind := "crate"
var r := 0.5
var hp := 10.0
var parts: Array = []
var ob: Array = []
var dead := false
var mat: Material
var extra: Array = []
func setup() -> void:
	var d: Array = T[kind]; r = d[2] * scale.x; hp = d[3] * (1.0 + 0.5 * G.run.biome); var b := G.run.biome as int; var top := 0.7 if b == 0 else 0.0; var stain := [0.0, 0.7, 0.45][b] as float
	match d[1]:
		"wood": mat = G.surf("wood", "metal", {"scale_a":0.9,"stain_amt":stain,"tint_a":[Color(1,0.95,0.85),Color(0.8,0.7,0.62),Color(0.62,0.62,0.62)][b]})
		"rock": mat = G.surf("carved", "carved", {"top_amt":top,"stain_amt":stain * 0.6,"scale_a":0.6,"tint_a":[Color(1.05,1.0,0.92),Color(0.85,0.75,0.68),Color(0.72,0.8,0.85)][b]})
		"clay": mat = G.surf("clay", "clay", {"scale_a":0.9,"tint_a":[Color(0.85,0.5,0.32),Color(0.7,0.42,0.3),Color(0.5,0.52,0.5)][b]})
		"bed": mat = G.surf("cloth", "metal", {"scale_a":1.2,"stain_amt":0.9})
		"metal": mat = G.cmat("char")
	for m in d[0]: parts.append(G.mi(m if m != "p_grave" else "p_grave%d" % (randi() % 3), mat, self))
	match kind:
		"column":
			var y := 0.44; var n := 4 if randf() < 0.65 else 2
			for i in n: parts.append(G.mi("p_coldrum%d" % (0 if i < n - 1 or n == 4 else 1 + randi() % 2), mat, self, Vector3(randf_range(-0.03,0.03), y, randf_range(-0.03,0.03)), Vector3(0, randf() * TAU, 0))); y += 0.9
			if n == 4: parts.append(G.mi("p_colcap0", mat, self, Vector3(0, y, 0), Vector3(0, randf() * 0.1, 0)))
		"sarc": var lid := G.mi("p_sarclid0", mat, self, Vector3(randf_range(-0.25,0.25), 0.80, randf_range(-0.2,0.2)), Vector3(0, randf_range(-0.25,0.25), 0)); parts.append(lid)
		"stall": extra.append(G.w.cloth(Vector3.ZERO, 0, Vector2(3.0, 1.9), [Color("8a2a1c"),Color("2c5a5a"),Color("8a6a24")].pick_random(), {"stripes":4.0,"ragged":0.1,"wind":0.06})); extra[0].reparent(self, false); extra[0].position = Vector3(0,2.66,0.9); extra[0].rotation = Vector3(1.40, 0, 0)
		"banner": var c = G.w.cloth(Vector3.ZERO, 0, Vector2(1.0, 2.3), [Color("7a1812"),Color("5a1010"),Color("3a2a22")].pick_random(), {"ragged":0.3,"wind":0.22}); c.reparent(self, false); c.position = Vector3(0.05,3.25,0.04); extra.append(c)
		"gsword":
			var wn: String = ["w_sword","w_sword","w_great","w_katana","w_spear","w_axe"].pick_random(); var y := {"w_sword":0.62,"w_great":0.95,"w_katana":0.6,"w_spear":0.75,"w_axe":0.42}[wn] as float
			var s := G.mi(wn, mat, self, Vector3(0, y, 0), Vector3(PI + randf_range(-0.3,0.3), 0, randf_range(-0.3,0.3))); s.set_instance_shader_parameter("tint", Color(0.72,0.62,0.55)); s.set_instance_shader_parameter("emi", Color(0,0,0)); parts.append(s)
	if d[6]: ob = G.w.add_obs(position.x, position.z, r, true, self)
func hit(dmg: float, force: Vector3) -> void:
	if dead: return
	hp -= dmg
	if hp > 0.0:
		Sfx.at("wood" if T[kind][4] == "wood" else "stone", position, -6.0); G.w.fx.burst("wood" if T[kind][4] == "wood" else "stone", position + Vector3(0,0.7,0), -force.normalized() + Vector3.UP); var tw := create_tween(); tw.tween_property(self, "rotation:z", randf_range(-0.06,0.06), 0.04); tw.tween_property(self, "rotation:z", 0.0, 0.12); return
	destroy(force)
func destroy(force: Vector3) -> void:
	dead = true; var c = G.w._cell(position.x, position.z); (G.w.brk.get(c, []) as Array).erase(self)
	if ob.size() > 0:
		for k in G.w.obs: (G.w.obs[k] as Array).erase(ob)
		G.w._nav_obs(ob, false)
	var d: Array = T[kind]; force = force.limit_length(7.0); force.y = maxf(force.y, 0.0); var p := position
	if kind == "gsword": _snap(force); _loot(p); queue_free(); return
	var snd: String = {"wood":"break_wood","stone":"break_stone","clay":"break_clay"}[d[4]]; Sfx.at(snd, p); G.w.fx.burst({"wood":"wood","stone":"stone","clay":"stone"}[d[4]], p + Vector3(0,0.5,0), Vector3.UP, Color(0,0,0,0), 1.5); G.w.fx.burst("dust", p + Vector3(0,0.3,0), Vector3.UP, Color(0,0,0,0), 1.2)
	if kind == "column": _collapse(force); return
	G.w.fx.chunks(d[4], mat, p, d[5], force, {"cart":1.4,"stall":1.4,"sarc":1.3}.get(kind, 1.0)); G.cam.shake(0.1)
	if kind in ["grave", "sarc"]: G.count("graves"); if randf() < (0.10 if kind == "grave" else 0.3) and G.w.boss_done == false: var e = G.w.spawn("skel", p); if e: e.aggro_on(); G.w.fx.pillar(p, 0.8, 3.0, Color(0.4,0.8,1.0))
	_loot(p); queue_free()
func _loot(p: Vector3) -> void:
	if kind in ["crate", "barrel", "urn", "sarc", "coffin", "cart", "stall"]:
		if randf() < 0.55: for i in randi_range(1, 3 if kind != "sarc" else 6): G.w.drop_coin(p, 1 + G.run.biome)
		if randf() < (0.03 if kind != "sarc" else 0.12): G.w.drop_item(DB.base_item(["ring","amulet"].pick_random(), G.pl.stat("luck")), p)
		if randf() < 0.06: G.pl.heal_hp(G.pl.max_hp * 0.12)
	if kind == "crate" or kind == "barrel": # гоблин в ящике; шанс растёт, пока он не выпадет
		G.w.gob_pity += 0.035
		if randf() < G.w.gob_pity: G.w.gob_pity = -0.12; var g = Foe.new(); G.w.add_child(g); g.position = p; g.setup_goblin(); G.w.enemies.append(g); G.toast.emit("Гоблин! Бей его — посыплются монеты", Color("9ac04a")); G.w.fx.burst("smoke", p + Vector3(0,0.6,0), Vector3.UP, Color(0.5,0.55,0.3,0.6))
	elif kind == "gsword" and randf() < 0.18: G.w.drop_coin(p, 1 + G.run.biome)
func _rb(m: MeshInstance3D, shape: Shape3D, v: Vector3, av: Vector3, off := Vector3.ZERO, life := 9.0) -> RigidBody3D:
	var rb := RigidBody3D.new(); rb.collision_layer = 4; rb.collision_mask = 1 | 4; rb.mass = 4.0; var gt := m.global_transform; G.w.add_child(rb); rb.global_transform = Transform3D(gt.basis.orthonormalized(), gt * off); m.reparent(rb, true); var cs := CollisionShape3D.new(); cs.shape = shape; rb.add_child(cs); rb.linear_velocity = v; rb.angular_velocity = av; var tw := rb.create_tween(); tw.tween_interval(life); tw.tween_property(m, "scale", Vector3.ONE * 0.01, 0.6); tw.tween_callback(rb.queue_free); return rb
## Колонна складывается по направлению удара и давит врагов
func _collapse(force: Vector3) -> void:
	var dr := Vector3(force.x, 0, force.z).normalized() if Vector2(force.x, force.z).length() > 0.2 else Vector3.FORWARD; var i := 0; var ax := Vector3.UP.cross(dr)
	for m in parts:
		if m == parts[0]: continue
		var s := CylinderShape3D.new(); s.radius = 0.40 * scale.x; s.height = 0.8 * scale.x; _rb(m, s, dr * (1.2 + i * 1.6) + Vector3(randf_range(-0.4,0.4), 0.6, randf_range(-0.4,0.4)), ax * (0.8 + i * 0.7), Vector3(0, 0.45, 0), 14.0); i += 1
	G.cam.shake(0.5); G.w.fx.chunks("stone", mat, position + Vector3(0,1.5,0), 9, force * 0.6, 1.1); var p := position
	for k in 3: get_tree().create_timer(0.42 + 0.12 * k, false).timeout.connect(func(): if G.w: var q := p + dr * (1.2 + 1.4 * k); G.w.fx.burst("dust", q + Vector3(0,0.3,0), Vector3.UP, Color(0,0,0,0), 1.8); Sfx.at("boom", q, -4.0); G.cam.shake(0.3); for e in G.w.around(q, 1.5, 1): e.hurt({"dmg":70.0 * G.w.scale_f, "dir":dr, "kb":6.0, "poise":60.0, "zone":true}); G.w.fx.num(e.position + Vector3(0,2.2,0), 70.0 * G.w.scale_f, Color(0.9,0.85,0.7), 1.2))
	G.w.add_obs(position.x, position.z, 0.5 * scale.x, false); set_process(false)
func _snap(force: Vector3) -> void:
	Sfx.at("parry", position, -9.0); G.w.fx.burst("spark", position + Vector3(0,0.4,0), Vector3.UP, Color(1.0,0.85,0.6), 0.9)
	var top := G.mi("w_dagger", mat, G.w, position + Vector3(0,0.5,0), Vector3(randf()*3, randf()*6, 0), Vector3(1.0,1.5,1.4)); var m: MeshInstance3D = parts[0]
	for q in [m, top]: q.set_instance_shader_parameter("tint", Color(0.72,0.62,0.55)); var bs := BoxShape3D.new(); bs.size = Vector3(0.08, 0.5, 0.12); _rb(q, bs, force * randf_range(0.5,1.0) + Vector3(randf_range(-1.5,1.5), randf_range(3,5), randf_range(-1.5,1.5)), Vector3(randf_range(-12,12), randf_range(-12,12), randf_range(-12,12)), Vector3(0,0.2,0), 6.0)
