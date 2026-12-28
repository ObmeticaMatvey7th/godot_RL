extends SceneTree
## Собирает материалы персонажей (scripts/mats.gd) в три массива текстур: godot --path . -s tools/import_mats.gd
const DR := {"oga_bone_porose": Vector2(0.55,0.15), "oga_bone_warts": Vector2(0.6,0.1), "oga_flesh_rotten_red": Vector2(0.55,-0.35), "oga_roots_clew": Vector2(0.95,-0.15), "oga_skin_human_pale": Vector2(0.6,-0.1)}
const SIZE := 2048
func _init() -> void: run.call_deferred()
func pic(p: String) -> Image: return Image.load_from_file(ProjectSettings.globalize_path("res://textures_src/" + p)) if FileAccess.file_exists("res://textures_src/" + p) else null
func tx(i: Image) -> ImageTexture:
	if i == null: return null
	i.generate_mipmaps(); return ImageTexture.create_from_image(i)
func stat(im: Image) -> Array: # средний линейный цвет, процентили яркости, среднее зелёного (шероховатость)
	var c := im.duplicate() as Image; c.convert(Image.FORMAT_RGBA8); c.resize(64, 64, Image.INTERPOLATE_TRILINEAR); var s := Color(0,0,0); var g := 0.0; var v: Array = []
	for y in 64:
		for x in 64: var p := c.get_pixel(x, y); s += p.srgb_to_linear(); g += p.g; v.append(p.r * 0.3 + p.g * 0.59 + p.b * 0.11)
	v.sort(); return [s / 4096.0, v[80], v[4015], g / 4096.0]
func run() -> void:
	var t0 := Time.get_ticks_msec(); var vp := SubViewport.new(); vp.size = Vector2i(SIZE, SIZE); vp.transparent_bg = true; var r := ColorRect.new(); r.size = Vector2(SIZE, SIZE); var m := ShaderMaterial.new(); m.shader = load("res://tools/mats_pack.gdshader"); r.material = m; vp.add_child(r); root.add_child(vp)
	var out: Array = [[], [], []]; var mean := PackedColorArray()
	for i in range(1, Mats.L.size()):
		var n: String = Mats.L[i][0]; var der := n.begins_with("oga_"); var d := pic(n + ("_d.png" if der else "_d.jpg")); var h := pic(n + "_h.jpg"); var arm := pic(n + "_r.jpg"); var ao := pic(n + "_ao.jpg"); var ro := pic(n + "_rough.jpg"); var me := pic(n + "_metal.jpg")
		if d == null or (not der and arm == null and ro == null): push_error("нет исходника " + n); quit(1); return
		var ds := stat(d); var hs := ds if der or h == null else stat(h)
		for q in [["col", tx(d)], ["nrm", tx(pic(n + "_n.jpg"))], ["hgt", tx(h)], ["ao_t", tx(ao)], ["ro_t", tx(arm if arm else ro)], ["me_t", tx(me)], ["derive", der], ["arm", arm != null], ["has_ao", ao != null], ["has_me", me != null], ["hr", Vector2(hs[1], hs[2])], ["dro", DR.get(n, Vector2(0.7, 0.0))]]: m.set_shader_parameter(q[0], q[1])
		for o in 3:
			m.set_shader_parameter("mode", o); vp.render_target_update_mode = SubViewport.UPDATE_ONCE; await process_frame; await RenderingServer.frame_post_draw
			var im := vp.get_texture().get_image()
			if o == 2: mean.append(Color(ds[0].r, ds[0].g, ds[0].b, stat(im)[3]))
			if o > 0: im.convert(Image.FORMAT_RGB8)
			im.generate_mipmaps(o == 1); im.compress_from_channels(Image.COMPRESS_BPTC if o < 2 else Image.COMPRESS_S3TC, Image.USED_CHANNELS_RGBA if o == 0 else Image.USED_CHANNELS_RGB); out[o].append(im)
		print("MAT %d %s ср.цвет %s шерох %.2f" % [i, n, mean[-1].to_html(false), mean[-1].a])
	for o in 3:
		var arr: Array[Image] = []; for q in out[o]: arr.append(q)
		var t := Texture2DArray.new(); t.create_from_images(arr); t.set_meta("mean", mean); ResourceSaver.save(t, "res://assets/textures/pbr/mats_%s.res" % ["a","n","r"][o], ResourceSaver.FLAG_COMPRESS)
	print("MATS готово, мс ", Time.get_ticks_msec() - t0); quit()
