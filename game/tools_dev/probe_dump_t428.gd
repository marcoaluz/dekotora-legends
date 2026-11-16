extends SceneTree
## T-428: escapamento alto x cacamba. Para cada montagem, mostra ONDE a peca entra no caminhao (sunk_box/cross_where)
## e quais malhas do caminhao tem vertices perto (nome do no + caixa dos vertices no trecho). Sem tela. Uso:
##   "$GODOT" --headless --path game -s res://tools_dev/probe_dump_t428.gd -- --jobs=chata:dump:stack_j_amber;jac:dump:...
## Linhas PROBE428.

const T := preload("res://tests/test_part_overlap_scene_t373.gd")

var _jobs: Array = []


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--jobs="):
			for j in a.get_slice("=", 1).split(";", false):
				var p: PackedStringArray = j.split(":")
				_jobs.append([p[0], p[1], p[2]])


func _process(_dt: float) -> bool:
	if _jobs.is_empty():
		print("PROBE428 OK")
		return true
	var job: Array = _jobs.pop_front()
	var gs: Node = root.get_node("GameState")
	var t: TruckNode = T.make_truck(String(job[1]), String(job[0]))
	var d: PartDef = gs.part(String(job[2]))
	var defs: Array[PartDef] = [d]
	var faces: Dictionary = T.mount(t, defs)
	var f: PackedVector3Array = faces[String(d.id)]
	var solid: PartOverlap.Solid = T.truck_solid(t)
	var r: Dictionary = PartOverlap.against(f, solid)
	var pb: AABB = PartOverlap.box_of(f)
	print("PROBE428 %s/%s %s: %s %s entra %.3f peca %s sunk %s cross %s kit_stretch %.3f gap %.3f" % [job[0], job[1], job[2],
		r["verdict"], r["severity"], r["depth_max"], _b(pb), _b(r["sunk_box"]), _b(r["cross_where"]),
		TruckKit.stretch(String(job[1]), String(job[0])), TruckKit.gap(String(job[1]), String(job[0]))])
	var zone: AABB = (r["sunk_box"] as AABB).merge(r["cross_where"] as AABB).grow(0.03)
	if int(r["inside"]) == 0 and int(r["cross_edges"]) == 0:
		zone = pb.grow(0.05)
	_meshes(t.model, t.model, zone, String(job[0]))
	_meshes(t.model, t.model, AABB(Vector3(-3, 0, -12), Vector3(6, 6, 6)), String(job[0]) + " TODA", "perf")
	T.unmount(t, defs)
	T.drop_truck(t)
	return false


func _meshes(n: Node, root_n: Node3D, zone: AABB, tag: String, only: String = "") -> void:
	if n is MeshInstance3D and (n as MeshInstance3D).mesh != null and (only == "" or String(n.name).contains(only)):
		var mi: MeshInstance3D = n as MeshInstance3D
		var xf: Transform3D = root_n.global_transform.affine_inverse() * mi.global_transform
		var bx: AABB = AABB()
		var first: bool = true
		var cnt: int = 0
		for si in mi.mesh.get_surface_count():
			var v: PackedVector3Array = mi.mesh.surface_get_arrays(si)[Mesh.ARRAY_VERTEX]
			for p in v:
				var w: Vector3 = xf * p
				if zone.has_point(w):
					bx = AABB(w, Vector3.ZERO) if first else bx.expand(w)
					first = false
					cnt += 1
		if cnt > 0:
			print("PROBE428   %s malha %s: %d vertices no trecho, caixa %s" % [tag, mi.get_path(), cnt, _b(bx)])
	for c in n.get_children():
		_meshes(c, root_n, zone, tag, only)


func _b(b: AABB) -> String:
	return "[%.3f %.3f %.3f]..[%.3f %.3f %.3f]" % [b.position.x, b.position.y, b.position.z, b.end.x, b.end.y, b.end.z]
