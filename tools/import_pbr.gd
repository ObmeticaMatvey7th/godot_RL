extends SceneTree
## Переводит исходники textures_src/*.jpg в сжатые текстуры игры: godot --path . -s tools/import_pbr.gd -- [имена через запятую]
## Значение — прежняя текстура, под среднюю яркость которой подгоняется новая
const LUM := {"forest_floor":"soil","forrest_sand_01":"sand","mossy_rock":"rock","bark_brown_02":"bark","cobblestone_floor_08":"cobble","burned_ground_01":"soil","castle_brick_broken_06":"brick","damaged_plaster":"plaster","clay_roof_tiles_02":"tiles","medieval_wood":"wood","monastery_stone_floor":"flag","mossy_stone_wall":"rock","worn_mossy_plasterwall":"rock","dark_wooden_planks":"wood","rust_coarse_01":"metal","rough_linen":"cloth"}
func _init() -> void: run.call_deferred()
func stat(im: Image) -> Array: # средняя линейная яркость, 2 и 98 процентили красного канала
	var c := im.duplicate() as Image
	if c.is_compressed(): c.decompress()
	c.convert(Image.FORMAT_RGBA8); c.resize(64, 64, Image.INTERPOLATE_TRILINEAR); var s := 0.0; var v: Array = []
	for y in 64:
		for x in 64: var p := c.get_pixel(x, y); s += p.srgb_to_linear().get_luminance(); v.append(p.r)
	v.sort(); return [s / 4096.0, v[80], v[4015]]
func run() -> void:
	var vp := SubViewport.new(); vp.size = Vector2i(2048, 2048); vp.transparent_bg = true; var r := ColorRect.new(); r.size = Vector2(2048, 2048); var m := ShaderMaterial.new(); m.shader = load("res://tools/pbr_pack.gdshader"); r.material = m; vp.add_child(r); root.add_child(vp)
	var a := OS.get_cmdline_user_args(); var names: Array = LUM.keys() if a.is_empty() else Array(a[0].split(","))
	for n in names:
		var t0 := Time.get_ticks_msec(); var src := func(s: String) -> Image: return Image.load_from_file(ProjectSettings.globalize_path("res://textures_src/%s_%s.jpg" % [n, s]))
		var d: Image = src.call("d"); var h: Image = src.call("h"); h.convert(Image.FORMAT_L8); var hs := stat(h); var lo: float = stat((load("res://assets/textures/%s_a.res" % LUM[n]) as Texture2D).get_image())[0]; var ln: float = stat(d)[0]; var g := clampf(pow(lo / maxf(ln, 0.001), 0.65), 0.6, 2.0)
		m.set_shader_parameter("hgt", ImageTexture.create_from_image(h)); m.set_shader_parameter("hr", Vector2(hs[1], hs[2])); m.set_shader_parameter("gain", g)
		for o in 3:
			m.set_shader_parameter("mode", o); m.set_shader_parameter("src", ImageTexture.create_from_image(d if o == 0 else src.call(["", "n", "r"][o])))
			vp.render_target_update_mode = SubViewport.UPDATE_ONCE; await process_frame; await RenderingServer.frame_post_draw
			var im := vp.get_texture().get_image(); if o > 0: im.convert(Image.FORMAT_RGB8)
			im.generate_mipmaps(o == 1); im.compress(Image.COMPRESS_BPTC if o < 2 else Image.COMPRESS_S3TC, Image.COMPRESS_SOURCE_GENERIC); ResourceSaver.save(ImageTexture.create_from_image(im), "res://assets/textures/pbr/%s_%s.res" % [n, ["a", "n", "r"][o]], ResourceSaver.FLAG_COMPRESS)
		print("PBR %s яркость %.3f -> %.3f gain %.2f, %d мс" % [n, ln, lo, g, Time.get_ticks_msec() - t0])
	quit()
