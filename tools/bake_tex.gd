extends SceneTree
## Запекает текстуры и HDRI-панорамы: godot --path . -s tools/bake_tex.gd
const NAMES := ["soil","sand","rock","cobble","brick","flag","wood","bark","metal","cloth","plaster","tiles"]
func _init() -> void:
	run.call_deferred()
func shot(vp: SubViewport) -> Image:
	vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	await process_frame
	await RenderingServer.frame_post_draw
	return vp.get_texture().get_image()
func mk(size: Vector2i, sh: String, hdr: bool) -> Array:
	var vp := SubViewport.new(); vp.size = size; vp.transparent_bg = true; vp.use_hdr_2d = hdr
	var r := ColorRect.new(); r.size = size
	var m := ShaderMaterial.new(); m.shader = load(sh); r.material = m
	vp.add_child(r); root.add_child(vp)
	return [vp, m]
func run() -> void:
	var a := mk(Vector2i(1024,1024), "res://tools/tex_bake.gdshader", false)
	for k in NAMES.size():
		for o in 3:
			a[1].set_shader_parameter("kind", k); a[1].set_shader_parameter("out_mode", o)
			var im: Image = await shot(a[0])
			if "--png" in OS.get_cmdline_user_args(): im.save_png("user://%s_%d.png" % [NAMES[k], o])
			im.generate_mipmaps(o == 1)
			var src := Image.COMPRESS_SOURCE_SRGB if o == 0 else (Image.COMPRESS_SOURCE_NORMAL if o == 1 else Image.COMPRESS_SOURCE_GENERIC)
			if o > 0: im.convert(Image.FORMAT_RGB8)
			im.compress(Image.COMPRESS_S3TC, src if o != 1 else Image.COMPRESS_SOURCE_GENERIC)
			ResourceSaver.save(ImageTexture.create_from_image(im), "res://assets/textures/%s_%s.res" % [NAMES[k], ["a","n","r"][o]], ResourceSaver.FLAG_COMPRESS)
		print("tex ", NAMES[k])
	var b := mk(Vector2i(2048,1024), "res://tools/sky_bake.gdshader", true)
	for k in 3:
		b[1].set_shader_parameter("biome", k)
		var im: Image = await shot(b[0])
		im.convert(Image.FORMAT_RGBH)
		im.generate_mipmaps()
		im.compress(Image.COMPRESS_BPTC)
		ResourceSaver.save(ImageTexture.create_from_image(im), "res://assets/textures/hdri_%d.res" % k, ResourceSaver.FLAG_COMPRESS)
		print("sky ", k, " fmt ", im.get_format())
	quit()
