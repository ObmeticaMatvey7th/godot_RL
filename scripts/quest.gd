class_name Quest
extends Node3D
## Случайные испытания: удержать точку, истребить врагов на время, дойти до цели без урона
const INFO := {"hold": ["Удержать рубеж", "Стойте в круге, пока печать не заполнится"], "kill": ["Жатва", "Истребите врагов, пока не вышло время"], "nohit": ["Нетронутый", "Дойдите до света, не получив урона"]}
var kind := "hold"
var c := Vector3.ZERO
var prog := 0.0
var need := 22.0
var left := 45.0
var goal := Vector3.ZERO
var over := false
var sp := 0.0
var ring_: MeshInstance3D
var beam: MeshInstance3D
var nid := 0
var wave := 0
static func altar(p: Vector3, i: int, w: Level) -> void:
	var k: String = ["hold", "kill", "nohit"].pick_random(); if w.has_meta("q0"): var ks := ["hold","kill","nohit"]; ks.erase(w.get_meta("q0")); k = ks.pick_random()
	w.set_meta("q0", k); w.put("p_obelisk0", G.surf("rock", "rock", {"top_amt":0.5 if w.biome == 0 else 0.0}), p, 0, 0.9, 0.6); var col := Color(0.4,0.85,1.0); var r := Fx.fxm(5, col, w, p + Vector3(0,0.1,0), Vector3(2.4,1,2.4)); var bm := Fx.fxm(4, Color(col.r,col.g,col.b,0.6), w, p + Vector3(0,4,0), Vector3(0.5,8,0.5)); var l := OmniLight3D.new(); l.light_color = col; l.light_energy = 2.0; l.omni_range = 7; l.position = p + Vector3(0,3,0); w.add_child(l)
	w.add_inter(p, 3.0, "Испытание: " + INFO[k][0], func(it):
		if w.quest: return
		w.inter.erase(it); r.queue_free(); bm.queue_free(); var q := Quest.new(); q.kind = k; q.c = p; q.nid = i; w.add_child(q); w.quest = q; q.begin())
func begin() -> void:
	G.hud.banner(INFO[kind][0], Color("8fd8ff")); Sfx.play("bell"); var w = G.w; var col := Color(0.4,0.85,1.0)
	match kind:
		"hold": need = 18.0 + 3.0 * w.biome; ring_ = Fx.fxm(1, Color(0.3,0.8,1.0), self, c + Vector3(0,0.14,0), Vector3(5.2,1,5.2)); sp = 0.5
		"kill": need = 10 + 2 * w.biome; left = 42.0; sp = 0.2
		"nohit":
			var best: Dictionary = {}; var bd := -1.0
			for n in w.nodes: var d: float = Vector2(c.x, c.z).distance_to(n.pos); if n.type in ["combat","elite","treasure","start"] and d > bd and d < 75.0: bd = d; best = n
			goal = w.at(best.pos.x, best.pos.y); need = bd; beam = Fx.fxm(4, Color(1.0,0.85,0.4), self, goal + Vector3(0,6,0), Vector3(1.6,12,1.6)); Fx.fxm(5, Color(1.0,0.85,0.4), self, goal + Vector3(0,0.1,0), Vector3(2.2,1,2.2)); sp = 2.5
func text() -> String:
	match kind:
		"hold": return "Удержание: %d%%" % int(prog / need * 100.0)
		"kill": return "Повержено: %d / %d    осталось %d с" % [int(prog), int(need), int(ceil(left))]
	return "До света: %d м — без единой раны" % int(G.pl.flat(goal).length())
func tick(dt: float) -> void:
	if over: return
	var w = G.w; var pp = G.pl.position; sp -= dt; var fl: Array = DB.BIOME_FOES[w.biome]
	match kind:
		"hold":
			var inside := Vector2(pp.x - c.x, pp.z - c.z).length() < 5.2; prog = clampf(prog + (dt if inside else -dt * 0.6), 0, need); ring_.set_instance_shader_parameter("prog", prog / need)
			if sp <= 0.0: sp = 4.2; _spawn(2, fl, 8.0)
			if prog >= need: win()
		"kill":
			left -= dt
			if sp <= 0.0: sp = 2.4; _spawn(2, fl, 8.0)
			if prog >= need: win()
			elif left <= 0.0: fail("Время вышло")
		"nohit":
			if sp <= 0.0 and wave < 5: sp = 4.0; wave += 1; var p = pp + G.w.steer(pp, goal) * 9.0; Zone.make(pp + G.pl.dir() * 2.5, 2.2, 1.1, {"dmg":14.0 * w.scale_f}, 1); _sp_at(fl[randi() % 4], p)
			if G.pl.flat(goal).length() < 2.6: win()
func _spawn(n: int, fl: Array, d: float) -> void:
	if G.w.enemies.filter(func(e): return e is Foe and e.quest).size() > 7: return
	for i in n: var a := randf() * TAU; _sp_at(fl[randi() % (5 if randf() < 0.6 else 4)], G.pl.position + Vector3(sin(a), 0, cos(a)) * d)
func _sp_at(k: String, p: Vector3) -> void:
	var e = G.w.spawn(k, p)
	if e: e.quest = true; e.aggro_on(); G.w.fx.pillar(e.position, 0.8, 4.0, Color(0.4,0.8,1.0)); G.w.fx.burst("smoke", e.position + Vector3(0,0.8,0))
func on_kill() -> void: if kind == "kill" and not over: prog += 1.0
func on_hurt() -> void: if kind == "nohit" and not over: fail("Вы получили урон")
func win() -> void:
	over = true; G.count("quests"); G.hud.banner("ИСПЫТАНИЕ ПРОЙДЕНО", Color("f0c860")); Sfx.play("bell"); var p = G.pl.position; G.w.fx.boom(p, 6.0, Color(1.0,0.85,0.45), "heal"); G.run.echo += 15 * (1 + G.run.biome); for i in 14: G.w.drop_coin(p, 2 + G.run.biome)
	if randf() < 0.45: G.w.drop_item(DB.talisman(G.run.sub), p)
	else: G.w.drop_item(DB.uniq_ring(15.0 + G.pl.stat("luck")), p)
	for e in G.w.enemies.duplicate(): if e is Foe and e.quest: e._raw(9999.0, Color(0.6,0.9,1.0), 0.8)
	_done()
func fail(why: String) -> void:
	if over: return
	over = true; G.toast.emit("Испытание провалено: " + why, Color("d05a4a")); Sfx.play("death", -10.0); _done()
func _done() -> void: G.w.quest = null; queue_free()
