class_name Hud
extends CanvasLayer
## Боевой интерфейс и все игровые экраны (уровень, лавка, инвентарь, пауза, графика, смерть, победа)
var cv: Control
var nums: Array = []
var toasts: Array = []
var ban := {"t":0.0, "txt":"", "col":Color.WHITE}
var scr: Control = null
var pad := false
var post: ColorRect
var scr_kind := ""
var lag := 1.0
var blag := 1.0
var main: Node
var fade := 0.0
var fade_t := 0.0
var sel_ring := 0
var auto := false # автопилот тестов
class Cv extends Control:
	var h: Hud
	func _draw() -> void: h.paint(self)
func _ready() -> void:
	G.hud = self; process_mode = Node.PROCESS_MODE_ALWAYS; layer = 5; post = ColorRect.new(); UI.fill(post); var m := ShaderMaterial.new(); m.shader = load("res://shaders/screen.gdshader"); post.material = m; post.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(post); cv = Cv.new(); cv.h = self; UI.fill(cv); cv.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(cv)
	G.toast.connect(add_toast)
func _exit_tree() -> void:
	if G.toast.is_connected(add_toast): G.toast.disconnect(add_toast)
func blocking() -> bool: return scr != null
func add_num(p: Vector3, t: String, c: Color, s: float) -> void:
	if nums.size() > 60: nums.pop_front()
	nums.append({"p":p,"t":t,"c":c,"s":s,"a":0.0,"x":randf_range(-14,14)})
func add_toast(t: String, c: Color) -> void: toasts.append({"t":t,"c":c,"a":0.0}); if toasts.size() > 5: toasts.pop_front()
func banner(t: String, c: Color) -> void: ban = {"t":3.4, "txt":t, "col":c}
func _input(e: InputEvent) -> void:
	if e is InputEventJoypadButton or (e is InputEventJoypadMotion and absf(e.axis_value) > 0.4): pad = true
	elif e is InputEventMouseMotion or e is InputEventKey: pad = false
	if G.pl == null: return
	if e.is_action_pressed("pause"):
		if scr_kind in ["", "pause", "inv", "shop", "gfx"]:
			if scr: close()
			else: pause()
			get_viewport().set_input_as_handled()
	elif e.is_action_pressed("inv") and scr_kind in ["", "inv"]:
		if scr: close()
		else: inventory()
		get_viewport().set_input_as_handled()
	elif e.is_action_pressed("gfx") and scr_kind in ["", "gfx"]:
		if scr: close()
		else: gfx_menu()
func _process(dt: float) -> void:
	var rdt := dt / maxf(Engine.time_scale, 0.05) if not get_tree().paused else dt
	for n in nums: n.a += dt
	nums = nums.filter(func(n): return n.a < 0.85)
	for t in toasts: t.a += rdt
	toasts = toasts.filter(func(t): return t.a < 4.0); ban.t = maxf(0.0, ban.t - rdt); fade = move_toward(fade, fade_t, rdt * 2.2)
	var m := post.material as ShaderMaterial; m.set_shader_parameter("fade", fade); m.set_shader_parameter("hurt", G.pl.hurt_t if G.pl else 0.0); m.set_shader_parameter("low", clampf((G.pl.low() - 0.65) * 2.8, 0, 1) if G.pl else 0.0); m.set_shader_parameter("vig", [0.42,0.55,0.72][G.w.biome] if G.w else 0.4)
	if G.pl: lag = maxf(G.pl.hp / G.pl.max_hp, move_toward(lag, G.pl.hp / G.pl.max_hp, rdt * 0.35)); if G.run.pending > 0 and scr == null and G.pl.alive: level_up()
	if G.w and G.w.boss and is_instance_valid(G.w.boss): var b = G.w.boss; blag = maxf(b.hp / b.max_hp, move_toward(blag, b.hp / b.max_hp, rdt * 0.25))
	cv.queue_redraw()
static func txt(c: CanvasItem, p: Vector2, s: String, sz: int, col: Color, al := 0) -> void:
	var f := UI.font(); var w := f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x; p.x -= w * 0.5 * al; c.draw_string_outline(f, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, sz, maxi(2, sz / 8), Color(0,0,0,col.a * 0.55)); c.draw_string(f, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, sz, col)
func _bar(c: CanvasItem, r: Rect2, v: float, col: Color, lg := -1.0) -> void:
	c.draw_rect(r.grow(2), Color(0.72,0.6,0.38,0.75)); c.draw_rect(r.grow(1), Color(0.02,0.02,0.02,0.95)); if lg > v: c.draw_rect(Rect2(r.position, Vector2(r.size.x * lg, r.size.y)), Color(0.85,0.7,0.35,0.8))
	var w := r.size.x * clampf(v, 0, 1); c.draw_rect(Rect2(r.position, Vector2(w, r.size.y)), col); c.draw_rect(Rect2(r.position, Vector2(w, r.size.y * 0.4)), Color(1,1,1,0.13)); c.draw_rect(Rect2(r.position + Vector2(0, r.size.y * 0.72), Vector2(w, r.size.y * 0.28)), Color(0,0,0,0.28))
func _slot(c: CanvasItem, p: Vector2, s: float, ic: String, col: Color, key: String, cd: float, mx: float, nm := "") -> void:
	UI.icon(c, ic, Rect2(p, Vector2(s, s)), col if cd <= 0 else col.darkened(0.5)); var o := p + Vector2(s, s) * 0.5
	if cd > 0.0:
		var pts := PackedVector2Array([o]); var f := clampf(cd / mx, 0, 1)
		for i in 25: pts.append(o + Vector2.from_angle(-PI / 2 - TAU * f * i / 24.0) * s * 0.5)
		if f > 0.02: c.draw_colored_polygon(pts, Color(0,0,0,0.6))
		txt(c, o + Vector2(0, 7), "%.0f" % ceil(cd), 21, Color.WHITE, 1)
	txt(c, p + Vector2(s * 0.5, s + 17), key, 15, UI.GOLD, 1); if nm != "": txt(c, p + Vector2(s * 0.5, -8), nm, 13, UI.DIM, 1)
func paint(c: Control) -> void:
	var V := c.size; var S = G.pl; var cam := G.cam
	if S == null or cam == null: _overlay(c, V); return
	for n in nums:
		if cam.is_position_behind(n.p): continue
		var p := cam.unproject_position(n.p) * (V / Vector2(get_viewport().get_visible_rect().size)); var k: float = n.a / 0.85; var pop := 1.0 + 0.7 * maxf(0.0, 1.0 - k * 6.0); txt(c, p + Vector2(n.x, -46.0 * (1.0 - pow(1.0 - k, 2.5))), n.t, int(23 * n.s * pop), Color(n.c.r, n.c.g, n.c.b, 1.0 - pow(k, 4)), 1)
	for i in 12: var ga := 0.045 * (12 - i) * 0.8; c.draw_rect(Rect2(0, V.y - 14 - i * 11, V.x, 11), Color(0,0,0,ga)); c.draw_rect(Rect2(0, i * 9, V.x, 9), Color(0,0,0,ga * 0.9))
	c.draw_rect(Rect2(0, V.y - 3, V.x, 3), Color(0,0,0,0.43))
	# полоски
	var bw := 330.0 * clampf(S.max_hp / 130.0, 0.75, 1.55); _bar(c, Rect2(96, 34, bw, 17), S.hp / S.max_hp, Color(0.66,0.09,0.08), lag); _bar(c, Rect2(96, 58, 300.0 * clampf(S.max_stam / 110.0, 0.7, 1.4), 9), maxf(S.stam, 0) / S.max_stam, Color(0.32,0.56,0.24)); _bar(c, Rect2(96, 74, 250, 5), G.run.xp / xp_need(), Color(0.82,0.66,0.30)); txt(c, Vector2(104, 49), "%d / %d" % [int(ceil(S.hp)), int(S.max_hp)], 14, Color(1,0.93,0.88,0.95))
	c.draw_circle(Vector2(54, 56), 31, Color(0.03,0.03,0.03,0.9)); c.draw_arc(Vector2(54, 56), 31, 0, TAU, 40, UI.GOLD, 2, true); txt(c, Vector2(54, 66), str(G.run.level), 30, UI.PALE, 1); txt(c, Vector2(96, 102), S.S.name, 16, UI.DIM)
	var ex := 96.0; for b in S.buffs: var info: Array = {"haste":["haste","lightning"],"skin":["skin","ice"],"pact":["pact","bleed"],"cry":["cry","fire"],"rage":["dmg","bleed"],"wind":["move","poison"]}.get(b, ["",""]); if info[0] != "": UI.icon(c, info[0], Rect2(ex, 112, 30, 30), DB.ECOL[info[1]]); txt(c, Vector2(ex + 15, 158), "%.0f" % S.buffs[b], 13, UI.PALE, 1); ex += 38
	if S.infuse_t > 0: UI.icon(c, "e_" + S._inf_key(), Rect2(ex, 112, 30, 30), DB.ECOL[S._inf_key()]); txt(c, Vector2(ex + 15, 158), "%.0f" % S.infuse_t, 13, UI.PALE, 1)
	# умения
	var y := V.y - 104; var x := 44.0; _slot(c, Vector2(x, y), 62, "flask", Color(0.85,0.2,0.12), "F · %d" % S.flask, 0.0, 1.0); x += 82; _slot(c, Vector2(x, y), 62, "weapon", S.W.col, "ЛКМ", 0.0, 1.0); x += 76; _slot(c, Vector2(x, y), 62, {"archer":"wave","great":"great","dual":"pact","katana":"dmg","battle":"battle","summon":"rot"}.get(S.sub, "star"), S.W.col, "ПКМ", S.cds.skill, S.S.skill_cd / (1.0 + S.stat("cdr") * 0.01)); x += 82
	for i in G.run.actives.size(): var k: String = G.run.actives[i]; var d: Array = DB.SPELLS[k] if DB.SPELLS.has(k) else DB.ACTIVES[k]; _slot(c, Vector2(x, y + 4), 54, k, DB.ECOL[d[3]], ["Q","R","C"][i], S.cds.get(k, 0.0), S.acd(i)); x += 70
	txt(c, Vector2(x + 16, y + 40), ("Пробел — парирование" if S.S.get("parry", false) else "Пробел — уклонение"), 15, UI.DIM)
	UI.icon(c, "coin", Rect2(V.x - 176, V.y - 66, 34, 34), Color("e0b040")); txt(c, Vector2(V.x - 134, V.y - 40), str(G.run.coins), 27, Color("f0d890")); txt(c, Vector2(V.x - 176, V.y - 82), "Эхо %d   ·   Реролы %d" % [G.run.echo, G.run.rerolls], 16, UI.DIM); txt(c, Vector2(V.x - 34 - UI.font().get_string_size("Tab — снаряжение   F1 — графика", HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x, V.y - 14), "Tab — снаряжение   F1 — графика", 14, UI.DIM)
	_compass(c, V)
	if G.w.quest: txt(c, Vector2(V.x * 0.5, 112), Quest.INFO[G.w.quest.kind][0], 23, Color("8fd8ff"), 1); txt(c, Vector2(V.x * 0.5, 140), G.w.quest.text(), 19, UI.PALE, 1)
	var b = G.w.boss
	if b and is_instance_valid(b) and b.awake and b.alive: var w := V.x * 0.5; var r := Rect2(V.x * 0.25, 134, w, 14); txt(c, Vector2(V.x * 0.25, 124), b.D.name, 23, UI.PALE); _bar(c, r, b.hp / b.max_hp, Color(0.60,0.07,0.06), blag); txt(c, Vector2(V.x * 0.75, V.y * 0.0 + 124), "«%s»" % b.combo_name, 18, Color(b.C1.lerp(Color.WHITE, 0.75), clampf(b.combo_t, 0, 1)), 2); c.draw_rect(Rect2(r.position + Vector2(0,19), Vector2(w * clampf(b.poise / b.poise_max, 0, 1), 3)), Color(0.9,0.8,0.5,0.8))
	for e in G.w.enemies: # полоски врагов
		if e == b or not e.alive or e.hp >= e.max_hp or cam.is_position_behind(e.position): continue
		var p := cam.unproject_position(e.position + Vector3(0, 2.25 * e.scale.y, 0)) * (V / Vector2(get_viewport().get_visible_rect().size)); if p.x < 0 or p.x > V.x or p.y < 0 or p.y > V.y: continue
		var w := 54.0 if not e.elite else 84.0; c.draw_rect(Rect2(p.x - w * 0.5 - 1, p.y - 1, w + 2, 6), Color(0,0,0,0.75)); c.draw_rect(Rect2(p.x - w * 0.5, p.y, w * e.hp / e.max_hp, 4), Color(0.75,0.12,0.1) if not e.elite else Color(0.95,0.55,0.15))
	var it := G.w.near_inter()
	if not it.is_empty() and scr == null: var s := "E   " + str(it.txt); var w := UI.font().get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 21).x + 60; c.draw_rect(Rect2(V.x * 0.5 - w * 0.5, V.y * 0.73, w, 40), Color(0.02,0.02,0.02,0.78)); c.draw_rect(Rect2(V.x * 0.5 - w * 0.5, V.y * 0.73, w, 1), UI.GOLD); c.draw_rect(Rect2(V.x * 0.5 - w * 0.5, V.y * 0.73 + 39, w, 1), UI.GOLD); txt(c, Vector2(V.x * 0.5, V.y * 0.73 + 28), s, 21, UI.PALE, 1)
	_overlay(c, V)
func _overlay(c: Control, V: Vector2) -> void:
	for i in toasts.size(): var t: Dictionary = toasts[i]; txt(c, Vector2(V.x * 0.5, V.y * 0.205 + i * 28), t.t, 20, Color(t.c.r, t.c.g, t.c.b, clampf(minf(t.a * 5.0, 4.0 - t.a), 0, 1)), 1)
	if ban.t > 0.0:
		var a := clampf(minf(3.4 - ban.t, ban.t) * 1.8, 0, 1); var y := V.y * 0.40
		for i in 24: var k := absf(i - 11.5) / 12.0; c.draw_rect(Rect2(0, y - 60 + i * 4, V.x, 4), Color(0,0,0,0.62 * a * (1.0 - k * k)))
		txt(c, Vector2(V.x * 0.5, y + 4), ban.txt, 54, Color(ban.col.r, ban.col.g, ban.col.b, a), 1)
func _compass(c: Control, V: Vector2) -> void:
	var w := 520.0; var x0 := V.x * 0.5; c.draw_rect(Rect2(x0 - w * 0.5, 40, w, 1), Color(0.85,0.75,0.5,0.6)); var pp = G.pl.position; var ca := 0.0
	for i in 16: var a := wrapf(i * TAU / 16 - ca, -PI, PI); if absf(a) < 1.75: c.draw_rect(Rect2(x0 + a / 1.75 * w * 0.5, 35 if i % 4 == 0 else 38, 1, 11 if i % 4 == 0 else 5), Color(0.85,0.75,0.5,0.7)); if i % 4 == 0: txt(c, Vector2(x0 + a / 1.75 * w * 0.5, 31), ["С","В","Ю","З"][i / 4], 14, UI.DIM, 1)
	for n in G.w.nodes:
		if n.type in ["start", "combat", "elite"]: continue
		var d := Vector2(n.pos.x - pp.x, n.pos.y - pp.z); var a := clampf(atan2(d.x, -d.y), -1.75, 1.75); if d.length() < 6: continue
		UI.icon(c, {"boss":"rot","trader":"coin","mystic":"star","quest":"crit","treasure":"ring"}[n.type], Rect2(x0 + a / 1.75 * w * 0.5 - 11, 47, 22, 22), {"boss":Color(0.95,0.25,0.2),"trader":Color(1.0,0.75,0.3),"mystic":Color(0.7,0.45,1.0),"quest":Color(0.45,0.85,1.0),"treasure":Color(0.95,0.85,0.4)}[n.type]); txt(c, Vector2(x0 + a / 1.75 * w * 0.5, 84), "%d" % int(d.length()), 11, UI.DIM, 1)
	txt(c, Vector2(V.x - 34 - UI.font().get_string_size(DB.BIOMES[G.w.biome], HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x, 50), DB.BIOMES[G.w.biome], 22, UI.PALE); var tm := int(G.run.time); var s := "%02d:%02d%s" % [tm / 60, tm % 60, "   Цикл %d" % (G.run.cycle + 1) if G.run.cycle > 0 else ""]; txt(c, Vector2(V.x - 34 - UI.font().get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x, 74), s, 16, UI.DIM)
# ---------- экраны ----------
func open(k: String, dim := 0.62) -> VBoxContainer:
	if scr: scr.queue_free()
	Engine.time_scale = 1.0; scr_kind = k; scr = Control.new(); UI.fill(scr); scr.theme = UI.theme(); add_child(scr); var bg := ColorRect.new(); bg.color = Color(0.01,0.01,0.012,dim); UI.fill(bg); scr.add_child(bg); var cc := CenterContainer.new(); UI.fill(cc); scr.add_child(cc); var v := UI.vb(16); v.alignment = BoxContainer.ALIGNMENT_CENTER; cc.add_child(v); get_tree().paused = true; return v
func close() -> void:
	if scr: scr.queue_free()
	scr = null; scr_kind = ""; get_tree().paused = false
func _focus(n: Node) -> void:
	if pad: for b in n.find_children("*", "Button", true, false): if not b.disabled: b.grab_focus(); return
func xp_need() -> float: return 42.0 * pow(1.23, G.run.level - 1)
func add_xp(v: float) -> void:
	G.run.xp += v * (1.0 + G.pl.stat("xp") * 0.01)
	while G.run.xp >= xp_need(): G.run.xp -= xp_need(); G.run.level += 1; G.run.pending += 1; G.pl.refresh(); G.pl.heal_hp(G.pl.max_hp * 0.15, false); G.w.fx.pillar(G.pl.position, 1.4, 6.0, Color(1.0,0.82,0.4), 1.0); Sfx.play("levelup")
func roll_ups(n: int, ex := []) -> Array:
	var pool := []
	for u in DB.UPS:
		var d: Array = DB.UPS[u]; if G.run.ups.get(u, 0) >= d[2] or u in ex or (d.size() > 4 and d[4] != G.run.sub) or (u == "u_wind" and false): continue
		for i in (4 if d.size() > 4 else (1 if (u as String).begins_with("e_") else 2)): pool.append(u)
	var out := []; pool.shuffle()
	for u in pool: if not u in out: out.append(u); if out.size() >= n: break
	return out
func take_up(u: String) -> void: G.run.ups[u] = G.run.ups.get(u, 0) + 1; G.pl.refresh()
var _offer: Array = []
func level_up(ex := []) -> void:
	_offer = roll_ups(3, ex); if _offer.is_empty(): _offer = roll_ups(3)
	if auto or _offer.is_empty(): if not _offer.is_empty(): take_up(_offer[0])
	if auto or _offer.is_empty(): G.run.pending -= 1; return
	var v := open("level"); v.add_child(UI.label("НОВЫЙ УРОВЕНЬ", 44, UI.GOLD, HORIZONTAL_ALIGNMENT_CENTER)); v.add_child(UI.label("Выберите усиление", 20, UI.DIM, HORIZONTAL_ALIGNMENT_CENTER)); var h := UI.hb(20); h.alignment = BoxContainer.ALIGNMENT_CENTER; v.add_child(h)
	for u in _offer:
		var d: Array = DB.UPS[u]; var uq := d.size() > 4; var col: Color = Color("f0b040") if uq else (DB.ECOL[(u as String).trim_prefix("e_")] if (u as String).begins_with("e_") else Color("a8b8c8")); var rk: int = G.run.ups.get(u, 0)
		h.add_child(UI.card(u, col, d[0], d[3] + "\n\n" + DB.mod_text(d[1]), ("%s · " % DB.SUBS[G.run.sub].name if uq else "") + "ранг %d / %d" % [rk + 1, d[2]], func(): take_up(u); G.run.pending -= 1; close()))
	var rr := UI.button("Перебросить (%d)" % G.run.rerolls, func(): if G.run.rerolls > 0: G.run.rerolls -= 1; level_up(_offer), 20, 260); rr.disabled = G.run.rerolls <= 0; rr.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; v.add_child(rr); _focus(scr)
# ---------- снаряжение ----------
func give(it: Dictionary) -> void:
	Sfx.play("pickup"); var c: Color = DB.RCOL[it.rar]
	match it.kind:
		"weapon": if G.run.weapon.id != it.id: G.run.bag.append(G.run.weapon); G.run.weapon = it; G.pl.equip_visual()
		"talisman":
			if G.run.talisman.rar == 0: G.run.talisman = it
			else: G.run.bag.append(it); G.toast.emit("В сумке: %s  (Tab)" % it.name, c); return
		"amulet":
			if G.run.amulet.is_empty(): G.run.amulet = it
			else: G.run.bag.append(it); G.toast.emit("В сумке: %s  (Tab)" % it.name, c); return
		"ring":
			var i: int = G.run.rings.find({})
			if i >= 0: G.run.rings[i] = it
			else: G.run.bag.append(it); G.toast.emit("В сумке: %s  (Tab)" % it.name, c); return
	G.toast.emit("Надето: " + it.name, c); G.pl.refresh()
func _desc(it: Dictionary) -> String: var m := DB.mod_text(it.mods); return (it.get("desc", "") + ("\n" if it.get("desc", "") != "" and m != "" else "") + m)
func _row(it: Dictionary, slot: String, acts: Array) -> PanelContainer:
	var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", UI.box(Color(0.07,0.065,0.06,0.9), Color(DB.RCOL[it.rar], 0.5) if not it.is_empty() else Color(0.3,0.28,0.24,0.5), 1, 9)); p.custom_minimum_size.x = 440; var h := UI.hb(12); p.add_child(h); var ic := UI.Icon.new(); ic.custom_minimum_size = Vector2(50,50); ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER; h.add_child(ic); var v := UI.vb(1); v.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(v)
	if it.is_empty(): ic.kind = slot; ic.col = Color("4a463e"); v.add_child(UI.label("Пусто", 17, UI.DIM)); return p
	ic.kind = it.kind; ic.col = DB.RCOL[it.rar] if it.kind != "weapon" else DB.WEAPONS[it.id].col; v.add_child(UI.label(it.name + ("  ★" if it.get("uniq", false) else ""), 18, DB.RCOL[it.rar])); var d := UI.label(_desc(it), 14, UI.PALE); d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; d.custom_minimum_size.x = 230; v.add_child(d)
	for a in acts: var b := UI.button(a[0], a[1], 15); b.size_flags_vertical = Control.SIZE_SHRINK_CENTER; h.add_child(b)
	return p
func inventory() -> void:
	var v := open("inv"); v.add_child(UI.label("СНАРЯЖЕНИЕ", 34, UI.GOLD, HORIZONTAL_ALIGNMENT_CENTER)); var h := UI.hb(26); v.add_child(h); var L := UI.vb(7); h.add_child(L); L.add_child(UI.label("Надето", 20, UI.DIM)); L.add_child(_row(G.run.weapon, "weapon", [])); L.add_child(_row(G.run.talisman, "talisman", [])); L.add_child(_row(G.run.amulet, "amulet", []))
	for i in 3: L.add_child(_row(G.run.rings[i], "ring", [["●" if sel_ring == i else "○", func(): sel_ring = i; inventory()]] if not (G.run.rings[i] as Dictionary).is_empty() else []))
	L.add_child(UI.label("● — кольцо, которое заменит новое", 14, UI.DIM)); var M := UI.vb(7); h.add_child(M); M.add_child(UI.label("Сумка (%d)" % G.run.bag.size(), 20, UI.DIM)); var sc := ScrollContainer.new(); sc.custom_minimum_size = Vector2(462, 560); sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; M.add_child(sc); var B := UI.vb(7); sc.add_child(B)
	for i in G.run.bag.size(): var it: Dictionary = G.run.bag[i]; B.add_child(_row(it, it.kind, [["Надеть", func(): _equip(i); inventory()], ["+%d" % _sell(it), func(): G.run.coins += _sell(it); G.run.bag.remove_at(i); Sfx.play("coin"); inventory()]]))
	var R := UI.vb(3); h.add_child(R); R.add_child(UI.label("Характеристики", 20, UI.DIM)); var P = G.pl; R.add_child(UI.label("Урон удара  %d" % int(P.base() * P.dmg_mult()), 17)); R.add_child(UI.label("Здоровье  %d" % int(P.max_hp), 17))
	for k in DB.STAT: if k != "hp" and absf(P.stat(k)) > 0.01: R.add_child(UI.label("%s  +%s%s" % [DB.STAT[k][0], str(snappedf(P.stat(k), 0.1)).trim_suffix(".0"), DB.STAT[k][1]], 16, DB.ECOL.get((k as String).trim_prefix("e_"), UI.PALE) if (k as String).begins_with("e_") else UI.PALE))
	for u in DB.UNIQ: for k in u[1]: if (k as String).begins_with("sp_") and P.stat(k) > 0: var l := UI.label("★ " + u[2], 15, Color("f0c860")); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.custom_minimum_size.x = 250; R.add_child(l)
	var pt := UI.label(P.S.ptext, 15, UI.GOLD); pt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; pt.custom_minimum_size.x = 250; R.add_child(pt); var cb := UI.button("Продолжить", close, 20, 240); cb.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; v.add_child(cb); _focus(scr)
func _sell(it: Dictionary) -> int: return maxi(3, int(it.price * 0.25))
func _equip(i: int) -> void:
	var it: Dictionary = G.run.bag[i]; G.run.bag.remove_at(i); var old := {}
	match it.kind:
		"weapon": old = G.run.weapon; G.run.weapon = it; G.pl.equip_visual()
		"talisman": old = G.run.talisman; G.run.talisman = it
		"amulet": old = G.run.amulet; G.run.amulet = it
		"ring": var e: int = G.run.rings.find({}); var k := e if e >= 0 else sel_ring; old = G.run.rings[k]; G.run.rings[k] = it
	if not old.is_empty(): G.run.bag.insert(mini(i, G.run.bag.size()), old)
	G.pl.refresh(); Sfx.play("pickup")
# ---------- лавка ----------
func shop(m: Merchant) -> void:
	var v := open("shop", 0.5); v.add_child(UI.label("ТОРГОВЕЦ СНАРЯЖЕНИЕМ" if m.kind == "trader" else "МИСТИК УСИЛЕНИЙ", 34, UI.GOLD, HORIZONTAL_ALIGNMENT_CENTER)); v.add_child(UI.label(["«Сталь, самоцветы, глоток жизни — всё имеет цену»","«Я плету то, чего нельзя коснуться»"][0 if m.kind == "trader" else 1], 17, UI.DIM, HORIZONTAL_ALIGNMENT_CENTER)); v.add_child(UI.label("Монеты: %d" % G.run.coins, 24, Color("f0d890"), HORIZONTAL_ALIGNMENT_CENTER)); var g := GridContainer.new(); g.columns = 4; g.add_theme_constant_override("h_separation", 14); g.add_theme_constant_override("v_separation", 14); v.add_child(g)
	for s in m.stock:
		var nm: String = s.item.name if s.t == "item" else s.name; var ds: String = _desc(s.item) if s.t == "item" else s.desc; var col: Color = DB.RCOL[s.item.rar] if s.t == "item" else s.col; var ic: String = s.item.kind if s.t == "item" else {"heal":"heal","up":s.get("up",""),"active":s.get("k",""),"reroll":"reroll"}[s.t]
		var b := UI.card(ic, col, nm, ds, ("%d монет" % s.price) if not s.get("sold", false) else "Продано", func(): _buy(m, s), Vector2(262, 282)); b.disabled = s.get("sold", false) or G.run.coins < s.price; b.modulate.a = 0.55 if b.disabled else 1.0; g.add_child(b)
	var cb := UI.button("Уйти", close, 20, 240); cb.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; v.add_child(cb); _focus(scr)
func _buy(m: Merchant, s: Dictionary) -> void:
	if G.run.coins < s.price or s.get("sold", false): return
	if s.t == "active" and G.run.sub != "staff" and not s.k in G.run.actives and G.run.actives.size() >= 2: _replace_active(m, s); return
	G.run.coins -= s.price; s.sold = true; Sfx.play("coin")
	match s.t:
		"heal": G.pl.heal_hp(G.pl.max_hp); G.pl.flask = maxi(G.pl.flask, 3 + int(G.pl.stat("flask")))
		"item": give(s.item)
		"up": take_up(s.up); G.toast.emit("Получено: " + DB.UPS[s.up][0], s.col)
		"reroll": G.run.rerolls += 1
		"active":
			if s.k in G.run.actives: G.run.alvl[s.k] = G.run.alvl.get(s.k, 0) + 1
			else: G.run.actives.append(s.k)
	shop(m)
func _replace_active(m: Merchant, s: Dictionary) -> void:
	var v := open("shop"); v.add_child(UI.label("Заменить умение?", 30, UI.GOLD, HORIZONTAL_ALIGNMENT_CENTER)); var h := UI.hb(); v.add_child(h)
	for i in 2: var k: String = G.run.actives[i]; h.add_child(UI.card(k, DB.ECOL[DB.ACTIVES[k][3]], DB.ACTIVES[k][0], DB.ACTIVES[k][2], "Заменить", func(): G.run.actives[i] = s.k; G.run.coins -= s.price; s.sold = true; Sfx.play("coin"); shop(m)))
	v.add_child(UI.button("Назад", func(): shop(m)))
# ---------- пауза и графика ----------
func pause() -> void:
	var v := open("pause"); v.add_child(UI.label("ПАУЗА", 44, UI.GOLD, HORIZONTAL_ALIGNMENT_CENTER))
	for q in [["Продолжить", close], ["Снаряжение", inventory], ["Графика и звук", gfx_menu], ["Завершить поход", func(): G.end_run(false); close(); main.to_menu()], ["Выйти из игры", func(): G.save_meta(); get_tree().quit()]]: v.add_child(UI.button(q[0], q[1], 22, 330))
	v.add_child(UI.label("WASD — движение   Мышь — прицел   ЛКМ — атака   ПКМ — умение\nПробел — уклонение/парирование   Q R C — способности   F — фляга\nE — взаимодействие   Tab — снаряжение   Колесо — камера", 16, UI.DIM, HORIZONTAL_ALIGNMENT_CENTER)); _focus(scr)
func gfx_menu() -> void: gfx_panel(open("gfx", 0.30), close); _focus(scr)
static func gfx_panel(v: VBoxContainer, back: Callable) -> void:
	var pn := PanelContainer.new(); v.add_child(pn); var w := UI.vb(12); pn.add_child(w); w.add_child(UI.label("ГРАФИКА И ЗВУК", 30, UI.GOLD, HORIZONTAL_ALIGNMENT_CENTER)); w.add_child(UI.label("Каждую технологию можно включить и выключить на лету", 16, UI.DIM, HORIZONTAL_ALIGNMENT_CENTER)); var g := GridContainer.new(); g.columns = 3; w.add_child(g)
	for q in G.GFX:
		var b := Button.new(); b.toggle_mode = true; b.button_pressed = G.gfx[q[0]]; b.custom_minimum_size = Vector2(300, 46); b.add_theme_font_size_override("font_size", 17)
		var up := func():
			b.text = ("◆  " if b.button_pressed else "◇  ") + q[1]
			b.modulate = Color.WHITE if b.button_pressed else Color(0.6,0.6,0.6)
		up.call(); b.toggled.connect(func(on): G.setg(q[0], on); up.call(); Sfx.play("ui")); g.add_child(b)
	var h := UI.hb(); w.add_child(h); h.add_child(UI.label("Качество", 18)); var ob := OptionButton.new(); for t in ["Низкое","Среднее","Высокое"]: ob.add_item(t)
	ob.selected = int(G.meta.quality); ob.item_selected.connect(func(i): G.meta.quality = i; G.apply_gfx(); G.save_meta()); h.add_child(ob); var fs := CheckButton.new(); fs.text = "Полный экран"; fs.button_pressed = G.meta.fullscreen; fs.toggled.connect(func(on): G.meta.fullscreen = on; G.get_window().mode = Window.MODE_FULLSCREEN if on else Window.MODE_WINDOWED; G.save_meta()); h.add_child(fs)
	for q in [["Звуки","vol"],["Музыка","music"],["Тряска","shake"]]: h.add_child(UI.label(q[0], 18)); var s := HSlider.new(); s.min_value = 0; s.max_value = 1; s.step = 0.05; s.value = G.meta[q[1]]; s.custom_minimum_size = Vector2(110, 30); s.size_flags_vertical = Control.SIZE_SHRINK_CENTER; s.value_changed.connect(func(x): G.meta[q[1]] = x); s.drag_ended.connect(func(_c): G.save_meta()); h.add_child(s)
	var hb2 := UI.hb(); w.add_child(hb2); var lc := CheckButton.new(); lc.text = "Самообучение врагов"; lc.button_pressed = Brain.on; lc.toggled.connect(func(on): Brain.on = on; Brain.dirty = true; Brain.save()); hb2.add_child(lc); var li := UI.label("Принято решений: %d · замечено уклонений: %d" % [Brain.total(), int(Brain.dodge.n)], 16, UI.DIM); li.size_flags_vertical = Control.SIZE_SHRINK_CENTER; hb2.add_child(li); hb2.add_child(UI.button("Забыть всё", func(): Brain.reset(); li.text = "Враги всё забыли", 16))
	var cb := UI.button("Готово", back, 20, 220); cb.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; w.add_child(cb)
# ---------- конец ----------
func death() -> void:
	Engine.time_scale = 0.4; banner("ВЫ ПОГИБЛИ", Color("b01c18")); await get_tree().create_timer(3.0, true, false, true).timeout
	Engine.time_scale = 1.0; if G.pl == null: return
	var lost := int(G.run.echo * (1.0 + 0.1 * G.meta_rank("m_echo"))); var got := G.end_run(false); _summary("ВЫ ПОГИБЛИ", Color("c0302a"), got, "Половина эха (%d) осталась там, где вы пали: %s" % [lost - got, DB.BIOMES[G.run.biome]] if lost > got else "")
func victory() -> void:
	var v := _summary("ПУТЬ ЗАВЕРШЁН", Color("f0c860"), G.end_run(true), "Три владыки повержены. Мир выдыхает."); var b := UI.button("Новый цикл (враги сильнее, снаряжение с вами)", func(): close(); G.run.cycle += 1; G.run.biome = 0; G.run.revive = true; main.load_level(), 21, 460); v.add_child(b); v.move_child(b, v.get_child_count() - 2)
func _summary(t: String, c: Color, got: int, note: String) -> VBoxContainer:
	var v := open("end", 0.8); v.add_child(UI.label(t, 62, c, HORIZONTAL_ALIGNMENT_CENTER)); var tm := int(G.run.time); v.add_child(UI.label("%s   ·   уровень %d   ·   повержено %d   ·   %02d:%02d\nНанесено урона: %d" % [DB.SUBS[G.run.sub].name, G.run.level, G.run.kills, tm / 60, tm % 60, int(G.run.dmg_done)], 21, UI.PALE, HORIZONTAL_ALIGNMENT_CENTER)); v.add_child(UI.label("Эхо получено: +%d" % got, 26, UI.GOLD, HORIZONTAL_ALIGNMENT_CENTER)); if note != "": v.add_child(UI.label(note, 17, UI.DIM, HORIZONTAL_ALIGNMENT_CENTER))
	var b := UI.button("Вернуться к древу", func(): close(); main.to_menu(), 22, 460); v.add_child(b); _focus(scr); return v
func leave_level() -> void:
	G.run.hp = G.pl.hp; G.run.flask = maxi(G.pl.flask, 3 + int(G.pl.stat("flask")))
	if G.run.biome >= 2: G.run.hp = -1.0; victory(); return
	G.run.biome += 1; G.run.revive = true; main.load_level()
