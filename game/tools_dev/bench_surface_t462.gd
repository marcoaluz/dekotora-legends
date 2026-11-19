extends SceneTree
## T-462: micro-benchmark of the per-vertex mesh building of the road generators (SurfaceTool calls per vertex
## versus packed arrays + one create_from_arrays), and of generate_normals. Run:
##   godot --headless --path game -s res://tools_dev/bench_surface_t462.gd


func _initialize() -> void:
	var n: int = 300000
	var t0: int = Time.get_ticks_usec()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in n:
		var v := Vector3(float(i % 977), 0.0, float(i / 977))
		st.set_color(Color(0.5, 0.5, 0.5))
		st.set_uv(Vector2(v.x, v.z) * 0.2)
		st.add_vertex(v)
	var t1: int = Time.get_ticks_usec()
	st.generate_normals()
	var t2: int = Time.get_ticks_usec()
	var a1: Array = st.commit_to_arrays()
	var t3: int = Time.get_ticks_usec()
	var vs := PackedVector3Array()
	var cs := PackedColorArray()
	var us := PackedVector2Array()
	for i in n:
		var v := Vector3(float(i % 977), 0.0, float(i / 977))
		cs.append(Color(0.5, 0.5, 0.5))
		us.append(Vector2(v.x, v.z) * 0.2)
		vs.append(v)
	var t4: int = Time.get_ticks_usec()
	var arr: Array = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = vs
	arr[Mesh.ARRAY_COLOR] = cs
	arr[Mesh.ARRAY_TEX_UV] = us
	var st2 := SurfaceTool.new()
	st2.create_from_arrays(arr)
	st2.generate_normals()
	var a2: Array = st2.commit_to_arrays()
	var t5: int = Time.get_ticks_usec()
	print("BENCH_T462 surfacetool add %d ms, normals %d ms, commit %d ms | packed add %d ms, create+normals+commit %d ms | iguais=%s" % [
		(t1 - t0) / 1000, (t2 - t1) / 1000, (t3 - t2) / 1000, (t4 - t3) / 1000, (t5 - t4) / 1000,
		str(a1[Mesh.ARRAY_VERTEX] == a2[Mesh.ARRAY_VERTEX] and a1[Mesh.ARRAY_NORMAL] == a2[Mesh.ARRAY_NORMAL]
			and a1[Mesh.ARRAY_COLOR] == a2[Mesh.ARRAY_COLOR] and a1[Mesh.ARRAY_TEX_UV] == a2[Mesh.ARRAY_TEX_UV])])
	quit()
