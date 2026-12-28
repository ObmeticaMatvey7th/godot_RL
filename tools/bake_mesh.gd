extends SceneTree
## Запекает модели параллельно на всех ядрах: godot --path . -s tools/bake_mesh.gd -- [chars|props] [фильтр]
var jobs: Array = []
var res: Array = []
func _init() -> void:
	run.call_deferred()
func work(i: int) -> void:
	var j: Array = jobs[i]
	res[i] = (j[1] as Callable).call().build(j[2]) if j.size() > 2 else (j[1] as Callable).call()
func run() -> void:
	var a := OS.get_cmdline_user_args(); var what := a[0] if a.size() > 0 else "all"; var flt := a[1] if a.size() > 1 else ""
	var t0 := Time.get_ticks_msec()
	if what != "props": jobs.append_array(load("res://tools/bake_chars.gd").jobs())
	if what != "chars":
		jobs.append_array(load("res://tools/bake_props.gd").jobs()); jobs.append_array(load("res://tools/bake_props.gd").foliage_jobs())
	if flt != "": jobs = jobs.filter(func(j): return (j[0] as String).contains(flt))
	res.resize(jobs.size())
	var g := WorkerThreadPool.add_group_task(work, jobs.size(), maxi(2, OS.get_processor_count() - 2), true)
	WorkerThreadPool.wait_for_group_task_completion(g)
	var tris := 0
	for i in jobs.size():
		var n: String = jobs[i][0]; var arr: Array = res[i]
		if arr == null or arr.is_empty() or (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).is_empty(): push_error("empty " + n); continue
		var m: ArrayMesh
		if n.begins_with("f_"): m = ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		else:
			var im := ImporterMesh.new(); im.add_surface(Mesh.PRIMITIVE_TRIANGLES, arr); im.generate_lods(25.0, 60.0, []); m = im.get_mesh()
		tris += (arr[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
		ResourceSaver.save(m, "res://assets/meshes/%s.res" % n, ResourceSaver.FLAG_COMPRESS)
	print("meshes ", jobs.size(), " tris ", tris, " ms ", Time.get_ticks_msec() - t0)
	quit()
