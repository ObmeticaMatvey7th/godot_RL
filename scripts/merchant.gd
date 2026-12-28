class_name Merchant
extends Node3D
## Два торговца: trader — снаряжение и лечение, mystic — усиления, умения и реролы
var kind := "trader"
var stock: Array = []
var rig: Rig
static func make(k: String, p: Vector3, w: Level) -> void:
	var m := Merchant.new(); m.kind = k; w.add_child(m); m.position = p; m._setup(w)
func _setup(w: Level) -> void:
	rig = Rig.new(); add_child(rig); rig.setup(kind, "none"); rig.rotation.y = PI; rig.scale = Vector3.ONE * 1.12; w.add_obs(position.x, position.z, 0.8); var c := Color(1.0,0.72,0.35) if kind == "trader" else Color(0.65,0.4,1.0)
	var l := OmniLight3D.new(); l.light_color = c; l.light_energy = 3.0; l.omni_range = 9; l.position = Vector3(0.7,2.2,1.0); l.shadow_enabled = true; add_child(l)
	if kind == "trader":
		rig.mis.append(G.mi("w_pack", G.cmat("char"), rig.b.chest, Vector3(0,0.05,0.36), Vector3.ZERO, Vector3.ONE * 1.15)); rig.attach("w_lantern", false, Color(1.0,0.75,0.35)); var q := position + Vector3(-1.7,0,0.6); q.y = w.h(q.x, q.z)
		for i in 3: w.put("p_%s0" % ["crate","barrel","crate"][i], G.surf("wood","metal",{"scale_a":0.9}), q + Vector3(-0.2 * i, 0, 0.9 * i - 0.6), i * 0.5, 0.85, 0.4)
	else:
		rig.attach("w_staff2", false, c); rig.float_h = 0.18; Fx.fxm(5, c, self, Vector3(0,0.09,0), Vector3(2.2,1,2.2)); for i in 5: var o := Fx.fxm(3, DB.ECOL[DB.EFFECTS[i]], self, Vector3(sin(i*1.257)*1.5, 1.6, cos(i*1.257)*1.5), Vector3.ONE * 0.28); orbs.append(o)
	restock(); w.add_inter(position, 3.0, "Торговец снаряжением" if kind == "trader" else "Мистик усилений", func(_i): rig.play(["wave", "greet", "offer"].pick_random(), 0.35, 0.9, 0.5); G.hud.shop(self))
var orbs: Array = []
var t := 0.0
func _process(dt: float) -> void:
	if G.pl: rig.look = G.pl.position + Vector3(0,1.5,0) if G.pl.position.distance_to(position) < 8.0 else Vector3.INF
	t += dt; for i in orbs.size(): orbs[i].position = Vector3(sin(t * 0.6 + i * 1.257) * 1.5, 1.6 + sin(t * 1.3 + i) * 0.25, cos(t * 0.6 + i * 1.257) * 1.5)
func price(p: int) -> int: return int(p * (1.0 + 0.35 * G.run.biome + 0.5 * G.run.cycle) * randf_range(0.9, 1.1))
func restock() -> void:
	stock = []; var luck: float = 10.0
	if kind == "trader":
		stock.append({"t":"heal","name":"Полное исцеление","desc":"Восстанавливает здоровье и все глотки фляги","price":price(35),"col":Color("d05a4a")})
		var ws := DB.WEAPONS.keys().filter(func(k): return DB.WEAPONS[k].sub == G.run.sub and k != G.run.weapon.id and DB.WEAPONS[k].price > 0)
		for k in ws: var it := DB.weapon_item(k); stock.append({"t":"item","item":it,"price":price(it.price)})
		for i in 2: var it := DB.base_item("ring", luck); stock.append({"t":"item","item":it,"price":price(it.price)})
		var am := DB.base_item("amulet", luck); stock.append({"t":"item","item":am,"price":price(am.price)})
		if randf() < 0.14: var it := DB.talisman(G.run.sub); stock.append({"t":"item","item":it,"price":price(it.price)})
		if randf() < 0.12: var it := DB.uniq_ring(); stock.append({"t":"item","item":it,"price":price(it.price + 60)})
	else:
		for u in G.hud.roll_ups(3): stock.append({"t":"up","up":u,"name":DB.UPS[u][0],"desc":"Пассивное усиление\n" + DB.UPS[u][3] + "\n" + DB.mod_text(DB.UPS[u][1]),"price":price(70),"col":Color("b080e8")})
		if G.run.sub == "staff": for k in G.run.actives: stock.append({"t":"active","k":k,"name":DB.SPELLS[k][0] + " +","desc":"Улучшить заклинание: +30% силы и длительности","price":price(80),"col":DB.ECOL[DB.SPELLS[k][3]]})
		else: var ks: Array = DB.ACTIVES.keys(); ks.shuffle(); for k in ks.slice(0, 2): stock.append({"t":"active","k":k,"name":DB.ACTIVES[k][0] + (" +" if k in G.run.actives else ""),"desc":"Активное умение\n" + DB.ACTIVES[k][2] + ("\nУже изучено: усилить на 30%" if k in G.run.actives else ""),"price":price(90),"col":DB.ECOL[DB.ACTIVES[k][3]]})
		stock.append({"t":"reroll","name":"Нить судьбы","desc":"+1 рерол при повышении уровня","price":price(30),"col":Color("6fd0c0")}); stock.append({"t":"reroll","name":"Нить судьбы","desc":"+1 рерол при повышении уровня","price":price(40),"col":Color("6fd0c0")})
