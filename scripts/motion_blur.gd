class_name MotionBlurEffect
extends CompositorEffect
## Размытие в движении по буферу скоростей (учитывает и камеру, и сами объекты)
var strength := 0.28
var rd: RenderingDevice
var shader: RID
var pipe: RID
var samp: RID
func _init() -> void:
	effect_callback_type = CompositorEffect.EFFECT_CALLBACK_TYPE_POST_TRANSPARENT
	needs_motion_vectors = true
	RenderingServer.call_on_render_thread(_setup)
func _setup() -> void:
	rd = RenderingServer.get_rendering_device()
	if rd == null: return
	var src := RDShaderSource.new()
	src.source_compute = FileAccess.get_file_as_string("res://shaders/motion_blur.comp.txt").replace("#[compute]\n", "")
	var spv := rd.shader_compile_spirv_from_source(src)
	if spv.compile_error_compute != "":
		push_error(spv.compile_error_compute); return
	shader = rd.shader_create_from_spirv(spv); pipe = rd.compute_pipeline_create(shader)
	var st := RDSamplerState.new(); st.min_filter = RenderingDevice.SAMPLER_FILTER_LINEAR; st.mag_filter = RenderingDevice.SAMPLER_FILTER_LINEAR
	samp = rd.sampler_create(st)
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE and rd:
		if shader.is_valid(): rd.free_rid(shader)
		if samp.is_valid(): rd.free_rid(samp)
func _render_callback(_t: int, data: RenderData) -> void:
	if rd == null or not pipe.is_valid(): return
	var b := data.get_render_scene_buffers() as RenderSceneBuffersRD
	if b == null: return
	var sz := b.get_internal_size()
	if sz.x == 0 or sz.y == 0: return
	if not b.has_texture("mblur", "tmp"):
		b.create_texture("mblur", "tmp", RenderingDevice.DATA_FORMAT_R16G16B16A16_SFLOAT, RenderingDevice.TEXTURE_USAGE_SAMPLING_BIT | RenderingDevice.TEXTURE_USAGE_STORAGE_BIT, RenderingDevice.TEXTURE_SAMPLES_1, sz, 1, 1, true, false)
	var col := b.get_color_layer(0); var vel := b.get_velocity_layer(0); var tmp := b.get_texture_slice("mblur", "tmp", 0, 0, 1, 1)
	if not vel.is_valid(): return
	_pass(col, vel, tmp, sz, 0.0); _pass(tmp, vel, col, sz, 1.0)
func _pass(a: RID, v: RID, o: RID, sz: Vector2i, cp: float) -> void:
	var u: Array[RDUniform] = []
	for i in 3:
		var x := RDUniform.new(); x.binding = i
		if i < 2: x.uniform_type = RenderingDevice.UNIFORM_TYPE_SAMPLER_WITH_TEXTURE; x.add_id(samp); x.add_id([a, v][i])
		else: x.uniform_type = RenderingDevice.UNIFORM_TYPE_IMAGE; x.add_id(o)
		u.append(x)
	var uset := UniformSetCacheRD.get_cache(shader, 0, u); var pc := PackedFloat32Array([sz.x, sz.y, strength, cp]).to_byte_array()
	var cl := rd.compute_list_begin(); rd.compute_list_bind_compute_pipeline(cl, pipe); rd.compute_list_bind_uniform_set(cl, uset, 0); rd.compute_list_set_push_constant(cl, pc, pc.size())
	rd.compute_list_dispatch(cl, ceili(sz.x / 8.0), ceili(sz.y / 8.0), 1); rd.compute_list_end()
