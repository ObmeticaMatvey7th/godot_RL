class_name UI
extends RefCounted
## Общий стиль интерфейса: шрифт, тема, панели, иконки
const GOLD := Color("d8b878")
const PALE := Color("f6efe0")
const DIM := Color("c4bba8")
static var _f: SystemFont
static var _th: Theme
static func font() -> Font:
	if not _f: _f = SystemFont.new(); _f.font_names = PackedStringArray(["Palatino Linotype","Book Antiqua","Constantia","Georgia","serif"]); _f.antialiasing = TextServer.FONT_ANTIALIASING_GRAY; _f.font_weight = 500
	return _f
static func box(bg: Color, bd := Color(0,0,0,0), w := 1, pad := 12) -> StyleBoxFlat:
	var s := StyleBoxFlat.new(); s.bg_color = bg; s.border_color = bd; s.set_border_width_all(w if bd.a > 0 else 0); s.set_content_margin_all(pad); s.anti_aliasing = true; return s
static func theme() -> Theme:
	if _th: return _th
	_th = Theme.new(); _th.default_font = font(); _th.default_font_size = 20
	_th.set_stylebox("normal", "Button", box(Color(0.06,0.055,0.05,0.82), Color(0.5,0.42,0.28,0.45))); _th.set_stylebox("hover", "Button", box(Color(0.20,0.16,0.09,0.92), Color(0.95,0.78,0.45,0.95))); _th.set_stylebox("pressed", "Button", box(Color(0.30,0.23,0.11,0.95), Color(1,0.85,0.5))); _th.set_stylebox("disabled", "Button", box(Color(0.05,0.05,0.05,0.7), Color(0.3,0.28,0.24,0.4)))
	var fc := box(Color(0,0,0,0), Color(1,0.85,0.5,0.9), 2); _th.set_stylebox("focus", "Button", fc); _th.set_color("font_color", "Button", PALE); _th.set_color("font_hover_color", "Button", Color(1,0.92,0.72)); _th.set_color("font_disabled_color", "Button", Color("6a655c")); _th.set_color("font_color", "Label", PALE)
	_th.set_stylebox("panel", "PanelContainer", box(Color(0.035,0.033,0.032,0.93), Color(0.62,0.5,0.3,0.6), 1, 22)); _th.set_constant("separation", "VBoxContainer", 10); _th.set_constant("separation", "HBoxContainer", 14); return _th
static func label(t: String, sz := 20, c := PALE, al := HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := Label.new(); l.text = t; l.add_theme_font_size_override("font_size", sz); l.add_theme_color_override("font_color", c); l.horizontal_alignment = al; l.add_theme_color_override("font_shadow_color", Color(0,0,0,0.8)); l.add_theme_constant_override("shadow_offset_y", 2); return l
static func button(t: String, cb: Callable, sz := 20, minw := 0) -> Button:
	var b := Button.new(); b.text = t; b.add_theme_font_size_override("font_size", sz); b.custom_minimum_size.x = minw; b.pressed.connect(func(): Sfx.play("ui"); cb.call()); return b
static func vb(sep := 10) -> VBoxContainer: var v := VBoxContainer.new(); v.add_theme_constant_override("separation", sep); return v
static func hb(sep := 14) -> HBoxContainer: var v := HBoxContainer.new(); v.add_theme_constant_override("separation", sep); return v
static func fill(c: Control) -> Control: c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); return c
## Карточка-кнопка с иконкой
static func card(icon: String, col: Color, title: String, text: String, foot: String, cb: Callable, size := Vector2(270, 330)) -> Button:
	var b := Button.new(); b.custom_minimum_size = size; b.pressed.connect(func(): Sfx.play("ui"); cb.call()); var v := vb(8); fill(v); v.offset_left = 16; v.offset_right = -16; v.offset_top = 16; v.offset_bottom = -14; v.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(v)
	var ic := Icon.new(); ic.kind = icon; ic.col = col; ic.custom_minimum_size = Vector2(76, 76); ic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; v.add_child(ic)
	var t := label(title, 22, col.lerp(Color.WHITE, 0.35), HORIZONTAL_ALIGNMENT_CENTER); t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; v.add_child(t); var d := label(text, 17, PALE, HORIZONTAL_ALIGNMENT_CENTER); d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; d.size_flags_vertical = Control.SIZE_EXPAND_FILL; v.add_child(d)
	if foot != "": v.add_child(label(foot, 19, GOLD, HORIZONTAL_ALIGNMENT_CENTER))
	return b
class Icon extends Control:
	var kind := "":
		set(v): kind = v; queue_redraw()
	var col := Color.WHITE:
		set(v): col = v; queue_redraw()
	func _init() -> void: mouse_filter = Control.MOUSE_FILTER_IGNORE
	func _draw() -> void: UI.icon(self, kind, Rect2(Vector2.ZERO, size), col)
static func icon(ci: CanvasItem, k: String, r: Rect2, c: Color) -> void:
	var o := r.get_center(); var s := minf(r.size.x, r.size.y) * 0.5
	var P := func(a: Array) -> PackedVector2Array:
		var v := PackedVector2Array()
		for q in a: v.append(o + Vector2(q[0], q[1]) * s)
		return v
	ci.draw_circle(o, s, Color(0.03,0.03,0.035,0.92)); ci.draw_circle(o, s * 0.9, Color(c.r*0.22,c.g*0.22,c.b*0.22,0.9)); ci.draw_arc(o, s * 0.95, 0, TAU, 40, Color(c.r,c.g,c.b,0.85), maxf(1.5, s * 0.05), true); var L := maxf(2.0, s * 0.10); var w := c.lerp(Color.WHITE, 0.45)
	match k:
		"fire", "e_fire", "wave", "meteor": ci.draw_colored_polygon(P.call([[0,-0.68],[0.34,-0.15],[0.42,0.25],[0.2,0.6],[-0.2,0.6],[-0.42,0.22],[-0.22,-0.05],[-0.12,-0.25]]), c); ci.draw_colored_polygon(P.call([[0.02,-0.1],[0.2,0.25],[0.08,0.52],[-0.12,0.52],[-0.2,0.25]]), w)
		"ice", "e_ice", "nova", "bind", "skin": for i in 6: var a := i * PI / 3; var d := Vector2(cos(a), sin(a)) * s; ci.draw_line(o, o + d * 0.64, w, L * 0.7, true); ci.draw_line(o + d * 0.4, o + d * 0.4 + d.rotated(0.8) * 0.2, c, L * 0.6, true); ci.draw_line(o + d * 0.4, o + d * 0.4 + d.rotated(-0.8) * 0.2, c, L * 0.6, true)
		"lightning", "e_lightning", "chain", "bolt", "haste": ci.draw_colored_polygon(P.call([[0.12,-0.68],[-0.36,0.08],[-0.04,0.08],[-0.14,0.68],[0.38,-0.14],[0.06,-0.14]]), w)
		"bleed", "e_bleed", "pact", "steal", "heal", "hp", "m_hp": ci.draw_colored_polygon(P.call([[0,-0.62],[0.3,-0.08],[0.38,0.22],[0.26,0.5],[0,0.6],[-0.26,0.5],[-0.38,0.22],[-0.3,-0.08]]), c); ci.draw_circle(o + Vector2(-0.12,0.22) * s, s * 0.09, w)
		"poison", "e_poison", "totem", "plague": ci.draw_circle(o + Vector2(0,0.12) * s, s * 0.4, c); ci.draw_circle(o + Vector2(0.3,-0.34) * s, s * 0.17, c); ci.draw_circle(o + Vector2(-0.26,-0.44) * s, s * 0.11, w); ci.draw_circle(o + Vector2(-0.12,0.02) * s, s * 0.11, w)
		"dark", "e_dark", "void", "weak", "step": ci.draw_circle(o, s * 0.56, c); ci.draw_circle(o + Vector2(0.2,-0.12) * s, s * 0.46, Color(0.02,0.01,0.03)); ci.draw_circle(o + Vector2(-0.38,0.2) * s, s * 0.07, w)
		"rot", "e_rot": ci.draw_circle(o + Vector2(0,-0.12) * s, s * 0.42, c); ci.draw_rect(Rect2(o + Vector2(-0.22,0.18) * s, Vector2(0.44,0.32) * s), c); for x in [-0.17,0.17]: ci.draw_circle(o + Vector2(x,-0.12) * s, s * 0.12, Color(0.05,0.02,0.02)); ci.draw_line(o + Vector2(x*0.5,0.3) * s, o + Vector2(x*0.5,0.5) * s, Color(0.05,0.02,0.02), L * 0.5)
		"ring": ci.draw_arc(o + Vector2(0,0.14) * s, s * 0.38, 0, TAU, 30, Color("d8b060"), L * 1.5, true); ci.draw_colored_polygon(P.call([[0,-0.6],[0.22,-0.38],[0,-0.12],[-0.22,-0.38]]), w)
		"amulet": ci.draw_arc(o + Vector2(0,-0.25) * s, s * 0.42, -0.4, PI + 0.4, 24, Color("d8b060"), L * 0.7, true); ci.draw_colored_polygon(P.call([[0,0.02],[0.24,0.28],[0,0.62],[-0.24,0.28]]), w)
		"talisman": ci.draw_rect(Rect2(o - Vector2(0.34,0.5) * s, Vector2(0.68,1.0) * s), Color("8a6a38")); ci.draw_rect(Rect2(o - Vector2(0.24,0.4) * s, Vector2(0.48,0.8) * s), Color("2a2016")); ci.draw_arc(o, s * 0.18, 0, TAU, 20, w, L * 0.7, true); ci.draw_line(o - Vector2(0,0.32) * s, o + Vector2(0,0.32) * s, w, L * 0.5)
		"weapon", "dmg", "m_dmg", "great", "cry", "aspd": ci.draw_line(o + Vector2(-0.42,0.42) * s, o + Vector2(0.45,-0.45) * s, w, L * 1.5, true); ci.draw_line(o + Vector2(-0.4,0.06) * s, o + Vector2(-0.06,0.4) * s, Color("d8b060"), L, true); if k == "aspd": ci.draw_line(o + Vector2(0.42,0.42) * s, o + Vector2(-0.45,-0.45) * s, c, L * 1.2, true)
		"reroll": ci.draw_arc(o, s * 0.42, 0.5, PI * 1.05, 20, w, L, true); ci.draw_arc(o, s * 0.42, PI + 0.5, TAU + 0.15, 20, c, L, true); ci.draw_colored_polygon(P.call([[0.24,-0.02],[0.62,-0.02],[0.43,0.26]]), c); ci.draw_colored_polygon(P.call([[-0.24,0.02],[-0.62,0.02],[-0.43,-0.26]]), w)
		"flask": ci.draw_colored_polygon(P.call([[-0.12,-0.6],[0.12,-0.6],[0.12,-0.2],[0.4,0.3],[0.28,0.6],[-0.28,0.6],[-0.4,0.3],[-0.12,-0.2]]), Color("4a3a24")); ci.draw_colored_polygon(P.call([[-0.24,0.06],[0.24,0.06],[0.35,0.32],[0.25,0.54],[-0.25,0.54],[-0.35,0.32]]), c)
		"coin", "m_gold", "sp_coin": ci.draw_circle(o, s * 0.46, Color("d8a030")); ci.draw_circle(o, s * 0.34, Color("8a6018")); ci.draw_rect(Rect2(o - Vector2(0.1,0.1) * s, Vector2(0.2,0.2) * s), Color("f0d070"))
		"move": for i in 3: var x := -0.4 + i * 0.3; ci.draw_polyline(P.call([[x,-0.36],[x+0.3,0],[x,0.36]]), w.lerp(c, i * 0.3), L, true)
		"armor", "battle": ci.draw_colored_polygon(P.call([[-0.42,-0.46],[0,-0.6],[0.42,-0.46],[0.38,0.12],[0,0.64],[-0.38,0.12]]), c); ci.draw_line(o + Vector2(0,-0.5) * s, o + Vector2(0,0.5) * s, w, L * 0.8)
		"crit": ci.draw_arc(o, s * 0.42, 0, TAU, 30, w, L * 0.7, true); for i in 4: var d := Vector2.from_angle(i * PI / 2) * s; ci.draw_line(o + d * 0.22, o + d * 0.66, c, L * 0.8)
		"lock": ci.draw_rect(Rect2(o + Vector2(-0.34,-0.05) * s, Vector2(0.68,0.55) * s), c); ci.draw_arc(o + Vector2(0,-0.08) * s, s * 0.24, PI, TAU, 16, c, L, true)
		_: ci.draw_colored_polygon(P.call([[0,-0.6],[0.16,-0.16],[0.6,0],[0.16,0.16],[0,0.6],[-0.16,0.16],[-0.6,0],[-0.16,-0.16]]), w); ci.draw_circle(o, s * 0.14, c)
