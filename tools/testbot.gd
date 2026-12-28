extends Node
## Автотест: godot --path . -- --test sub=archer biome=0 time=40 shots=3,10,20 mode=play|menu|boss|event|still  tag=x
var main: Node
var a := {"sub":"archer","biome":"0","time":"30","shots":"","mode":"play","tag":"t","god":"1","speed":"1"}
var t := 0.0
var shots: Array = []
var tgt := -1
var visited := {}
var stuck := 0.0
var lastp := Vector3.ZERO
var ft: Array = []
var seen := {}
var kills0 := 0
var skt := 0.0
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for s in OS.get_cmdline_user_args(): var q := s.split("=", true, 1); if q.size() == 2: a[q[0]] = q[1]
	for s in a.shots.split(",", false): shots.append(float(s))
	G.meta.unlocked = DB.SUBS.keys(); DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); G.meta.vol = 0.0; G.meta.music = 0.0
	if a.has("gfx"): for k in a.gfx.split(","): G.gfx[k] = false
	if a.has("q"): G.meta.quality = int(a.q)
	if a.mode == "input": _input_test(); return
	if a.mode == "film": main.fader.color.a = 0.0; load("res://tools/lineup.gd").film(main, Array(a.rows.split(";")), int(a.get("cols", "10")), float(a.get("turn", "1.9"))); return
	if a.mode == "lineup": main.fader.color.a = 0.0; load("res://tools/lineup.gd").make(main, Array(a.who.split(","))); return
	if a.mode == "menu":
		main.sel = a.sub; main.to_menu(); await get_tree().create_timer(1.8).timeout
		if a.has("scr"): main.call(a.scr)
	else:
		G.new_run(a.sub, ["meteor","haste","bind"] if a.sub == "staff" else ["wave","nova"]); G.run.biome = int(a.biome); G.run.level = 1 + 5 * int(a.biome); G.run.coins = 400; if a.has("sp"): G.run.actives = Array(a.sp.split(","))
		await main.load_level(); G.hud.auto = a.mode != "ui"; G.pl.bot = true
		if a.has("weapon"): G.hud.give(DB.weapon_item(a.weapon))
		if a.mode == "boss": var n: Dictionary = G.w.nodes[5]; G.pl.position = G.w.at(n.pos.x, n.pos.y + n.r * 0.5); G.cam.snap()
		if a.mode == "node": var n: Dictionary = G.w.nodes[int(a.node)]; G.pl.position = G.w.at(n.pos.x, n.pos.y + 4.5); G.cam.snap()
		if a.mode == "ev":
			for n in G.w.nodes: if n.type == a.ev: G.pl.position = G.w.at(n.pos.x, n.pos.y + 2.4); G.cam.snap()
		if a.mode == "ui": _ui()
		if a.has("maxed"): _maxed()
		if a.mode == "combo": _combo()
		if a.mode == "learn": _learn()
		if a.mode == "misc": _misc()
		if a.mode == "zonekill": _zone()
		if a.mode == "icekill": _ice()
		if a.mode == "gfxcheck": _gfx_check()
		if a.has("pond"): var o: Array = G.w.ponds[int(a.pond)]; G.pl.position = G.w.at(o[0].x, o[0].y + o[1] * 0.75); G.pl.aim = Vector3(0.6,0,0.8); G.cam.snap()
		if a.has("zoom"): G.cam.zt = float(a.zoom); G.cam.zoom = float(a.zoom)
	t = 0.0
func _process(dt: float) -> void:
	t += dt; if t > 2.0: ft.append(dt)
	while shots.size() > 0 and t >= shots[0]: shots.pop_front(); _shot()
	if G.pl and a.mode != "menu" and not main.busy and not a.mode in ["ui","input","gfxcheck","icekill","zonekill","combo","learn","misc"]: _bot(dt)
	if t > float(a.time): _end()
func _ui() -> void:
	await get_tree().create_timer(1.0).timeout
	G.pl.bot = true; var h: Hud = G.hud; G.run.rings[0] = DB.base_item("ring", 40.0); G.run.rings[1] = DB.uniq_ring(); G.run.amulet = DB.base_item("amulet", 80.0)
	for i in 4: G.run.bag.append(DB.base_item(["ring","amulet"][i % 2], 60.0))
	G.run.bag.append(DB.talisman(G.run.sub)); G.pl.refresh()
	match a.scr:
		"inv": h.inventory()
		"level": G.run.pending = 1
		"pause": h.pause()
		"gfx": h.gfx_menu()
		"death": G.run.echo = 90; h.death()
		"victory": G.run.echo = 90; h.victory()
		_: 
			for c in G.w.get_children(): if c is Merchant and c.kind == a.scr: h.shop(c)
var fl := {"todo": [], "st": "next", "lv": -1, "log": []}
func _flow(dt: float) -> void:
	var P = G.pl; var w := G.w
	if fl.lv != G.run.biome or fl.get("w") != w:
		if fl.lv >= 0: fl.log.append("ENTER%d" % G.run.biome); a.time = str(minf(float(a.time), t + 4.0))
		fl.lv = G.run.biome; fl.w = w; fl.todo = range(6, w.nodes.size()) + [5]; fl.st = "next"; P.bot = true; G.hud.auto = true
	P.mods["dmg"] = 900.0; P.hp = P.max_hp
	if G.hud.scr_kind == "end":
		if not fl.has("vic"): fl.vic = 1; fl.log.append("VICTORY"); a.time = str(t + 12.0); _cycle()
		return
	match fl.st:
		"next":
			if fl.todo.size() == 0: return
			var i: int = fl.todo.pop_front(); var n: Dictionary = w.nodes[i]; P.position = w.at(n.pos.x, n.pos.y + 2.2); G.cam.snap(); fl.node = n; fl.t0 = t; fl.st = "at"
		"at":
			if t - fl.t0 < 0.4: return
			match fl.node.type:
				"quest": w.interact(); fl.kind = w.quest.kind if w.quest else "none"; fl.echo = G.run.echo; fl.st = "quest"
				"trader", "mystic":
					w.interact(); var c0: int = G.run.coins; G.run.coins = 9999
					for m in w.get_children(): if m is Merchant: for s in m.stock.duplicate(): G.hud._buy(m, s)
					fl.log.append("%s bag=%d ups=%d act=%s" % [fl.node.type, G.run.bag.size(), G.run.ups.size(), G.run.actives]); G.hud.close(); G.hud.inventory(); if G.run.bag.size() > 0: G.hud._equip(0)
					G.hud.close(); G.run.coins = c0; fl.st = "next"
				"boss": fl.st = "boss"
				_: w.interact(); fl.st = "next"
		"quest":
			if w.quest == null: fl.log.append("%s:%s %.0fs" % [fl.kind, "OK" if G.run.echo >= fl.echo + 15 else "FAIL", t - fl.t0]); fl.st = "next"
		"boss":
			P.mods["dmg"] = 250.0
			if w.boss_done and not fl.has("bd%d" % fl.lv): fl["bd%d" % fl.lv] = 1; fl.log.append("BOSS %.0fs" % (t - fl.t0))
			if w.boss_done and t - fl.t0 > 34.0 and not fl.has("dbg"): fl.dbg = 1
			if w.boss_done and fl.has("dbg") and fl.dbg == 1: fl.dbg = 2; print("СТОИТ pos=%s state=%s bind=%.1f frozen=%.1f stun=%.1f move=%s inter=%s scr=%s arena=%d" % [P.position, P.state, P.bind_t, P.frozen, P.stun, P.bot_in, w.inter.map(func(q): return [q.txt, snappedf(P.flat(q.pos).length(), 0.1)]), G.hud.scr_kind, w.arena])
			if w.boss_done and w.near_inter().get("txt", "").begins_with("Войти"): w.interact()
func _key(k: int, down: bool) -> void: var e := InputEventKey.new(); e.keycode = k; e.physical_keycode = k; e.pressed = down; Input.parse_input_event(e)
func _btn(b: int, down: bool, p := Vector2(1100, 300)) -> void: var e := InputEventMouseButton.new(); e.button_index = b; e.pressed = down; e.position = p; e.global_position = p; Input.parse_input_event(e)
func _w(s: float) -> void: await get_tree().create_timer(s, true, false, true).timeout
func _click(txt: String) -> bool:
	for b in main.get_parent().find_children("*", "Button", true, false):
		if b.is_visible_in_tree() and str(b.text).contains(txt) and not b.disabled:
			var p: Vector2 = b.get_global_rect().get_center(); var mm := InputEventMouseMotion.new(); mm.position = p; mm.global_position = p; Input.parse_input_event(mm); await _w(0.05); _btn(1, true, p); await _w(0.05); _btn(1, false, p); await _w(0.25); return true
	print("  нет кнопки: ", txt); return false
func _input_test() -> void:
	var ok := func(n: String, c: bool) -> void: print("INPUT ", "ok   " if c else "FAIL ", n)
	G.meta.unlocked = ["archer","great","staff"]; main.to_menu(); await _w(1.5); await _click("Новый поход"); await _click("Катана"); ok.call("закрытый класс не запускается", not await _click("В путь")); await _click("Двуручный меч"); var t0 := Time.get_ticks_msec(); await _click("В путь")
	for i in 200: if G.pl == null or main.busy: await _w(0.1)
	print("INPUT ок   загрузка уровня, мс: ", Time.get_ticks_msec() - t0); await _w(0.9)
	ok.call("уровень загружен", G.pl != null)
	if G.pl == null: get_tree().quit(); return
	for e in G.w.enemies: e.set_process(false)
	var p0 = G.pl.position; _key(KEY_W, true); await _w(0.6); _key(KEY_W, false); ok.call("W — вверх", G.pl.position.z < p0.z - 1.5)
	await _w(0.2); _btn(1, true); await _w(0.08); ok.call("ЛКМ — атака", G.pl.state == "attack"); _btn(1, false); await _w(1.0)
	_key(KEY_SPACE, true); await _w(0.08); ok.call("Пробел — уклонение", G.pl.state == "dodge"); _key(KEY_SPACE, false); await _w(1.0)
	_btn(2, true); await _w(0.1); ok.call("ПКМ — вихрь", G.pl.state == "skill"); _btn(2, false); await _w(2.2)
	G.pl.hp = 40.0; var f0 = G.pl.flask; _key(KEY_F, true); await _w(0.1); _key(KEY_F, false); await _w(1.2); ok.call("F — фляга", G.pl.flask == f0 - 1 and G.pl.hp > 60.0)
	_key(KEY_TAB, true); await _w(0.1); _key(KEY_TAB, false); await _w(0.2); ok.call("Tab — инвентарь и пауза", G.hud.scr_kind == "inv" and get_tree().paused); _key(KEY_TAB, true); await _w(0.1); _key(KEY_TAB, false); await _w(0.2); ok.call("Tab — закрыть", G.hud.scr == null and not get_tree().paused)
	_key(KEY_F1, true); await _w(0.1); _key(KEY_F1, false); await _w(0.3); var g0: bool = G.gfx.planar; await _click("Планарное"); ok.call("F1 — переключатель графики", G.gfx.planar != g0); await _click("Готово"); ok.call("Готово закрывает", G.hud.scr == null)
	G.run.pending = 1; await _w(0.4); ok.call("экран уровня", G.hud.scr_kind == "level"); await _click("Перебросить"); ok.call("реролл", G.run.rerolls == 0 and G.hud.scr_kind == "level")
	var card: Button = null
	for b in G.hud.scr.find_children("*", "Button", true, false): if b.text == "" and card == null: card = b
	var c := card.get_global_rect().get_center(); _btn(1, true, c); await _w(0.05); _btn(1, false, c); await _w(0.3); ok.call("выбор усиления", G.run.ups.size() == 1 and G.hud.scr == null)
	for n in G.w.nodes: if n.type in ["trader","mystic"]: G.pl.position = G.w.at(n.pos.x, n.pos.y + 2.2)
	await _w(0.3); _key(KEY_E, true); await _w(0.1); _key(KEY_E, false); await _w(0.4); ok.call("E — торговец", G.hud.scr_kind == "shop"); await _click("Уйти"); ok.call("Уйти", G.hud.scr == null)
	_key(KEY_ESCAPE, true); await _w(0.1); _key(KEY_ESCAPE, false); await _w(0.3); ok.call("Esc — пауза", G.hud.scr_kind == "pause"); G.run.echo = 100; await _click("Завершить поход"); await _w(1.6); ok.call("возврат в меню, эхо 50", G.pl == null and int(G.meta.echo) == 50 and G.meta.stain.amount == 50)
	await _click("Древо эха"); await _w(0.3); for b in main.root.find_children("*", "Button", true, false): if not b.disabled and b.text == "": c = b.get_global_rect().get_center(); break
	_btn(1, true, c); await _w(0.05); _btn(1, false, c); await _w(0.3); ok.call("покупка в древе", G.meta.up.size() == 1 and int(G.meta.echo) < 50)
	if FileAccess.file_exists(G.SAVE): print("INPUT пропуск: есть сохранение игрока"); get_tree().quit(); return
	G.testing = false; G.meta.echo = 777; G.save_meta(); G.meta.echo = 0; G.load_meta(); ok.call("сохранение и загрузка", int(G.meta.echo) == 777); G.testing = true; DirAccess.remove_absolute(G.SAVE); get_tree().quit()
func _grab() -> Image: await RenderingServer.frame_post_draw; var im := get_viewport().get_texture().get_image(); im.resize(400, 225, Image.INTERPOLATE_BILINEAR); return im
func _diff(x: Image, y: Image) -> float:
	var s := 0.0; var p := x.get_data(); var q := y.get_data()
	for i in range(0, p.size(), 3): s += absi(p[i] - q[i])
	return s / (p.size() / 3.0)
func _gfx_check() -> void:
	await _w(1.5); G.hud.visible = false; for e in G.w.enemies: e.set_process(false)
	if G.w.ponds.size() > 0: G.pl.position = G.w.at(G.w.ponds[0][0].x, G.w.ponds[0][0].y + G.w.ponds[0][1] * 0.8); G.cam.snap()
	await _w(1.2); Engine.time_scale = 0.0; await _w(0.6); var b1: Image = await _grab(); await _w(0.5); var b2: Image = await _grab(); print("GFX шум кадра %.2f" % _diff(b1, b2))
	for g in G.GFX:
		var base: Image = await _grab(); G.setg(g[0], false); if g[0] == "blur": Engine.time_scale = 1.0; G.cam.kick(Vector3(3,0,0)); await get_tree().process_frame; await get_tree().process_frame
		if g[0] != "blur": await _w(0.45)
		var im: Image = await _grab(); print("GFX %-26s разница %.2f" % [g[1], _diff(base, im)]); G.setg(g[0], true); Engine.time_scale = 0.0; await _w(0.6)
	get_tree().quit()
func _maxed() -> void:
	for u in DB.UPS: if DB.UPS[u].size() < 5 or DB.UPS[u][4] == G.run.sub: G.run.ups[u] = DB.UPS[u][2]
	var ids := DB.WEAPONS.keys().filter(func(k): return DB.WEAPONS[k].sub == G.run.sub); var sp := DB.SPELLS.keys() + DB.ACTIVES.keys(); var k := int(a.maxed); var kinds := {}
	while is_inside_tree() and t < float(a.time) - 1.5:
		if G.pl == null or not G.pl.alive: return
		G.run.weapon = DB.weapon_item(ids[k % ids.size()]); G.pl.equip_visual(); G.run.talisman = DB.talisman(G.run.sub, k % 3)
		for i in 3: G.run.rings[i] = DB.uniq_ring(50.0)
		G.pl.refresh(); G.pl.stam = 100.0; G.pl._cast(sp[k % sp.size()]); seen["c:" + sp[k % sp.size()]] = 1
		var n := 0
		for b in G.w.get_children():
			if b is Breakable and not b.dead and n < 4 and (not kinds.has(b.kind) or randf() < 0.05): kinds[b.kind] = 1; b.hit(9999.0, Vector3(3,0,1)); n += 1
		for q in G.w.inter.duplicate(): if str(q.txt).begins_with("Открыть") and randf() < 0.1: q.cb.call(q)
		k += 1; await _w(0.7)
	print("KINDS ", kinds.keys()); print("CAST ", seen.keys().filter(func(q): return str(q).begins_with("c:")))
func _cycle() -> void: await _w(0.5); await _click("Новый цикл"); await _w(7.0); fl.log.append("CYCLE %d biome %d lvl %d foe_hp %d" % [G.run.cycle, G.run.biome, G.run.level, G.w.enemies[0].max_hp if G.w and G.w.enemies.size() > 0 else -1])
func _ice() -> void:
	var e: Foe = G.w.enemies[1]; var r = e.rig; e.frozen = 2.0; await _w(0.1); e.hurt({"dmg":99999.0,"dir":Vector3.RIGHT}); await _w(0.8); print("ICE тело: вспышка %.2f, анимация %s" % [r._flash, r.is_processing()])
func _zone() -> void:
	for i in 6:
		var e: Foe = G.w.spawn("pyro" if i % 2 else "plague", G.pl.position + Vector3(3, 0, 0)); e._begin(G.pl, e.flat(G.pl.position).normalized(), 3.0); await _w(0.1); e.hurt({"dmg":99999.0,"dir":Vector3.RIGHT}); await _w(0.5)
	await _w(2.0); var left := G.w.get_children().filter(func(c): return c is Zone and not c.fired).size(); print("ZONE убито колдунов 6, незавершённых зон ", left)
## Показ комбинаций владыки: first..last, снимки через каждые step секунд
func _combo() -> void:
	var n: Dictionary = G.w.nodes[5]; G.pl.position = G.w.at(n.pos.x, n.pos.y + 1.0); G.cam.snap(); var mh = G.pl.max_hp; G.pl.max_hp = 1e7; G.pl.hp = 1e7; await _w(2.6); var b: Boss = G.w.boss; if a.has("p2"): b.hp = b.max_hp * 0.45; b._phase2(); await _w(2.3)
	for i in range(int(a.get("from", "0")), int(a.get("to", "8")) + 1):
		while b.state in ["wind","strike","gap"] or b.stun > 0.0: await _w(0.05)
		b.state = "rec"; b.stt = 0.0; b._rt = 99.0; await _w(0.9); G.pl.hp = G.pl.max_hp; b.poise = b.poise_max; var h0 := G.run.dmg_done as float; var t1 := t; var mn := 0.0; b.start_combo(i); var k := 0; var nx := t + float(a.get("off", "0.8"))
		while b.state in ["wind","strike","gap"]:
			if t - t1 > 16.0: print("ЗАВИС %s %s sd=%.2f stt=%.2f жив=%s" % [b._act, b.state, b._sd, b.stt, G.pl.alive]); b.interrupt(); break
			if a.has("cap") and t >= nx: nx += float(a.cap); k += 1; _cap("%d_%d" % [i, k])
			mn += G.pl.max_hp - G.pl.hp; G.pl.hp = G.pl.max_hp; await get_tree().process_frame
		for q in 20: G.pl.hp = G.pl.max_hp; await _w(0.07)
		print("COMBO %d %s: %.1f с, урон герою %d из %d" % [i, Boss.COMBOS[b.bi][i].n, t - t1 - 1.4, mn, mh])
	await _w(0.5); get_tree().quit()
func _cap(s: String) -> void: await RenderingServer.frame_post_draw; var im := get_viewport().get_texture().get_image(); im.resize(960, 540); im.save_png("user://shot_%s_%s.png" % [a.tag, s])
## Проверка обучения: герой с одной и той же привычкой (уклоняется через habit секунд после замаха). Сравниваем долю попаданий в начале и в конце
func _learn() -> void:
	var hab := float(a.get("habit", "0.28")); Brain.on = a.get("brain", "1") == "1"; for e in G.w.enemies: e.position.y -= 50.0; e.set_process(false)
	var L: Array = []; var tal := {}; var wa := 0; var hb := hab; var n: Dictionary = G.w.nodes[0]; G.pl.max_hp = 1e7; G.pl.hp = 1e7; var k: String = a.get("foe", "soldier"); G.w.inter.clear(); var e: Foe = null; var seen_w := false; var hp0 := 0.0; var done := false
	while t < float(a.time) - 1.0:
		G.w.hs_t = 0.0; Engine.time_scale = float(a.get("fast", "3"))
		if e == null or not is_instance_valid(e) or not e.alive or e.hp < e.max_hp * 0.5: 
			if e and is_instance_valid(e): e._free_tok(); G.w.enemies.erase(e); e.queue_free()
			e = G.w.spawn(k, G.w.at(n.pos.x + 3.0, n.pos.y)); e.aggro = true; e.state = "chase"; seen_w = false
		G.pl.stam = 100.0; G.pl.hp = 1e7 if not seen_w else G.pl.hp; G.pl.aim = G.pl.flat(e.position).normalized()
		if e.state == "wind" and not seen_w: seen_w = true; done = false; hp0 = G.pl.hp; wa = e.br_a; hb = hab + (randf_range(-1, 1) * float(a.get("vary", "0")))
		if seen_w and e.state == "wind" and e.stt >= hb and not done and G.pl.state == "free": done = true; G.pl.bot_in = {"move": Vector2(G.pl.aim.z, -G.pl.aim.x)}; G.pl.press("dodge")
		if a.has("trace") and Brain.ACT[wa] == "late" and seen_w and L.size() < 60 and (e.stt < 0.02 or (e.state == "strike")): print("TR %s stt=%.2f w=%.2f dist=%.1f ang=%.0f lunge=%.1f pl=%s/%.2f inv=%.2f" % [e.state, e.stt, e._w, e.flat(G.pl.position).length(), rad_to_deg(e.dir().signed_angle_to(e.flat(G.pl.position), Vector3.UP)), e.lunge_v.length(), G.pl.state, G.pl.sttime, G.pl.invuln])
		if seen_w and not e.state in ["wind","strike"]: seen_w = false; L.append(1 if G.pl.hp < hp0 - 0.5 else 0); var tk: String = Brain.ACT[wa]; var tv: Array = tal.get(tk, [0, 0]); tal[tk] = [tv[0] + L[-1], tv[1] + 1]; G.pl.bot_in = {}
		if Vector2(G.pl.position.x, G.pl.position.z).distance_to(n.pos) > 7.0: G.pl.position = G.w.at(n.pos.x, n.pos.y)
		await get_tree().process_frame
	var h := L.size() / 3; var f := 0.0; var g := 0.0
	for i in h: f += L[i]; g += L[L.size() - 1 - i]
	print("LEARN %s обучение=%s привычка=%.2f: атак %d, попаданий сначала %d%%, в конце %d%%, решений %d, уклонение в среднем через %.2f с, любимая тактика: %s | %s" % [k, Brain.on, hab, L.size(), int(100 * f / maxi(h, 1)), int(100 * g / maxi(h, 1)), Brain.total(), float(Brain.dodge.m), Brain.favorite(k), tal]); Engine.time_scale = 1.0; get_tree().quit()
## Сохранение опыта и численная проверка плавности: наибольший рывок сустава между кадрами
func _misc() -> void:
	if not FileAccess.file_exists(Brain.FILE):
		Brain.learn("soldier", 7, 5, 1.0, 3); Brain.saw_dodge(0.3); Brain.boss_result(1, 2, true); var v0 := Brain.table("soldier")[7 * 7 + 5]; G.testing = false; Brain.save(); Brain.q = {}; Brain.n = {}; Brain.boss = {}; Brain.restore(); G.testing = true
		print("MISC опыт сохранён и загружен: ", absf(Brain.table("soldier")[7 * 7 + 5] - v0) < 0.001 and Brain.boss.has("1:2")); DirAccess.remove_absolute(Brain.FILE)
	var r := Rig.new(); G.w.add_child(r); r.position = G.pl.position; r.setup("great", "great"); r.attach("w_great"); r.set_process(false); var mx := 0.0; var wh := ""; var names := Anim.C.keys(); var pr: Array = []; var jerk := 0.0; var off := {}; var last := Vector3.ZERO
	for i in 15: pr.append(r.nb[i].quaternion)
	for c in names:
		if c in ["bow","bowq","bowup","xbow","dualR","dualL","dualUp","dualX","dspin","throw","throwR","throwL","spin"]: continue
		r.play(c, 0.4, 0.12, 0.4); r.speed = [0.0, 1.4, 5.5].pick_random()
		for f in 130:
			r._process(1.0 / 120.0)
			for i in 15:
				var q := r.nb[i].quaternion; var d := rad_to_deg((pr[i] as Quaternion).angle_to(q)); pr[i] = q
				if d > 25.0: jerk += 1.0; off[c + "/" + Rig.BN[i]] = "%.0f t%.2f wl%.2f fk%.2f st%.1f v%.1f" % [d, r.ct, r._wl, r._fkw, r._st[(i + 1) % 2], r.speed]
				if d > mx: mx = d; wh = "%s/%s t=%.2f" % [c, Rig.BN[i], r.ct]
	print("MISC движений %d + у владык %d; самый резкий поворот сустава за кадр (120 к/с): %.1f° (%s), скачков больше 25°: %d" % [names.size(), BossAnim.C.size(), mx, wh, int(jerk)])
	print("OFF ", off.keys())
	# скольжение опорной стопы при беге
	r.stop(); r.speed = 5.5; r.local_dir = Vector2(0, 1); r.rotation.y = 0.0; for i in 120: r.position.z -= 5.5 / 120.0; r._process(1.0 / 120.0)
	var slip := 0.0; var n := 0; var p0 := [r.nb[13].global_position, r.nb[14].global_position]
	for i in 240:
		r.position.z -= 5.5 / 120.0; r._process(1.0 / 120.0)
		for k in 2:
			var p := r.nb[13 + k].global_position; if fposmod(r.phase + 0.5 * k, 1.0) < float(r._gait()[2]) * 0.6: slip += Vector2(p.x - p0[k].x, p.z - p0[k].z).length(); n += 1
			p0[k] = r.nb[13 + k].global_position
	print("MISC скольжение опорной стопы на беге: %.2f м/с при скорости 5.5" % (slip / maxi(n, 1) * 120.0)); get_tree().quit()
func _shot() -> void:
	await RenderingServer.frame_post_draw; var im := get_viewport().get_texture().get_image(); var p := "user://shot_%s_%d.png" % [a.tag, int(t * 10)]; im.resize(1280, 1280 * im.get_height() / im.get_width()); im.save_png(p); if a.has("refl"): G.w.refl_vp.get_texture().get_image().save_png("user://shot_%s_refl.png" % a.tag)
func _end() -> void:
	ft.sort(); var n := maxi(1, ft.size()); var avg := 0.0; for f in ft: avg += f
	var r := "RESULT %s sub=%s biome=%s fps=%.0f p1=%.0f" % [a.tag, a.sub, a.biome, n / maxf(avg, 0.001), 1.0 / maxf(ft[int(n * 0.99)] if ft.size() else 1.0, 0.0001)]
	if G.pl: r += " kills=%d lvl=%d hp=%d coins=%d dmg=%d boss=%s stuck=%.1f vis=%s seen=%s foes=%d bag=%d nodes=%d" % [G.run.kills, G.run.level, G.pl.hp, G.run.coins, G.run.dmg_done, G.w.boss_done, stuck, visited.keys(), seen.keys(), G.w.enemies.size(), G.run.bag.size(), get_tree().get_node_count()]
	if a.mode == "flow": r += " LOG=" + str(fl.log)
	print(r); set_process(false); get_tree().quit()
func _bot(dt: float) -> void:
	var P = G.pl; var w = G.w; P.bot_in = {"move": Vector2.ZERO}
	if a.god == "1": P.hp = maxf(P.hp, P.max_hp * 0.5)
	if G.hud.scr_kind == "end" and a.mode == "flow": if fl.st != "wait": _flow(dt)
	if not P.alive or a.mode == "still": return
	if a.mode == "flow": _flow(dt)
	var e = w.nearest(P.position, 11.0, 1); var mv := Vector3.ZERO; skt -= dt; seen[P.state] = 1
	if e and (e as Foe).aggro or e and P.flat(e.position).length() < 7.0:
		var d = P.flat(e.position); var l = d.length(); P.aim = d.normalized(); var want := 7.0 if P.S.cls != "melee" and P.sub != "battle" else 1.7
		if l > want: mv = w.steer(P.position, e.position)
		elif l < want * 0.55 and want > 3: mv = -d.normalized()
		if l < want + 1.0: P.press("attack")
		if a.mode == "flow" and w.quest and w.quest.kind != "kill": mv = Vector3.ZERO if w.quest.kind == "hold" and P.flat(w.quest.c).length() < 3.0 else w.steer(P.position, w.quest.c if w.quest.kind == "hold" else w.quest.goal)
		if skt <= 0.0: skt = 0.7; P.press(["skill","a1","a2","a3","dodge"].pick_random())
		if e is Foe and e.state == "wind" and randf() < dt * 4.0: P.press("dodge")
	else:
		if tgt < 0 or Vector2(P.position.x, P.position.z).distance_to(w.nodes[tgt].pos) < 3.6:
			if tgt >= 0: visited[tgt] = w.nodes[tgt].type
			var o := range(w.nodes.size()).filter(func(i): return not visited.has(i) and i != 0 and i != 5); tgt = o[0] if o.size() > 0 else 5
			var bd := 1e9; for i in o: var d2 := Vector2(P.position.x, P.position.z).distance_to(w.nodes[i].pos); if d2 < bd: bd = d2; tgt = i
		if a.mode == "flow": P.bot_in.move = _fdir(); return
		mv = w.steer(P.position, w.at(w.nodes[tgt].pos.x, w.nodes[tgt].pos.y)); P.aim = mv if mv.length() > 0.1 else P.aim
		var it = w.near_inter()
		if not it.is_empty() and not seen.has("i:" + it.txt): seen["i:" + it.txt] = 1; w.interact(); if G.hud.scr: G.hud.close()
	if P.position.distance_to(lastp) < dt * 0.5 and mv.length() > 0.1 and P.state == "free": stuck += dt
	lastp = P.position; P.bot_in.move = Vector2(mv.x, mv.z)
func _fdir() -> Vector2:
	var P = G.pl; var w := G.w; var g = P.position
	if w.quest: g = w.quest.goal if w.quest.kind == "nohit" else w.quest.c
	elif w.boss_done:
		for i in w.inter: if str(i.txt).begins_with("Войти"): g = i.pos + Vector3(0,0,1.2)
	elif fl.st == "boss": g = w.at(w.nodes[5].pos.x, w.nodes[5].pos.y)
	if P.flat(g).length() < 1.2: return Vector2.ZERO
	var m := w.steer(P.position, g); return Vector2(m.x, m.z)
