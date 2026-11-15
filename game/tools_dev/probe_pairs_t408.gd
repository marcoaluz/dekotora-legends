extends SceneTree
## T-408: pecas montadas juntas pelo jogo, peca x caminhao e peca x peca (PartOverlap, a regra do teste T-373).
## Sem tela. Uso (raiz do projeto):
##   "$GODOT" --headless --path game -s res://tools_dev/probe_pairs_t408.gd -- --cab=canter --body=canter
##     --parts=horn_ship,visor_v_band [--cab=... varias montagens: --jobs=cab:body:a+b;cab:body:c]
## Linhas PROBE408P.

const T := preload("res://tests/test_part_overlap_scene_t373.gd")

var _jobs: Array = []


func _initialize() -> void:
	var cab: String = "chata"
	var body: String = "base"
	var parts: PackedStringArray = []
	for a in OS.get_cmdline_user_args():
		var v: String = a.get_slice("=", 1)
		if a.begins_with("--cab="):
			cab = v
		elif a.begins_with("--body="):
			body = v
		elif a.begins_with("--parts="):
			parts = v.split(",", false)
		elif a.begins_with("--jobs="):
			for j in v.split(";", false):
				var p: PackedStringArray = j.split(":")
				_jobs.append([p[0], p[1], p[2].split("+", false)])
	if not parts.is_empty():
		_jobs.append([cab, body, parts])


func _process(_dt: float) -> bool:
	if _jobs.is_empty():
		print("PROBE408P OK")
		return true
	var job: Array = _jobs.pop_front()
	var gs: Node = root.get_node("GameState")
	var t: TruckNode = T.make_truck(String(job[1]), String(job[0]))
	var defs: Array[PartDef] = []
	for id in job[2]:
		defs.append(gs.part(String(id)))
	var faces: Dictionary = T.mount(t, defs)
	var solid: PartOverlap.Solid = T.truck_solid(t)
	for id in faces:
		var r: Dictionary = PartOverlap.against(faces[id], solid)
		print("PROBE408P %s/%s %s x caminhao: %s %s entra %.3f (%d pts) cruza %d arestas %.3f folga %.3f" % [job[0], job[1], id,
			r["verdict"], r["severity"], r["depth_max"], r["inside"], r["cross_edges"], r["cross_depth"], minf(float(r["gap"]), 9.0)])
	var ids: Array = faces.keys()
	for i in ids.size():
		for k in range(i + 1, ids.size()):
			var p: Dictionary = PartOverlap.pair(faces[ids[i]], faces[ids[k]])
			print("PROBE408P %s/%s %s x %s: %s %s entra %.3f (%d pts) cruza %d %.3f onde %s" % [job[0], job[1], ids[i], ids[k],
				p.get("verdict", ""), p.get("severity", ""), float(p.get("depth_max", 0.0)), int(p.get("inside", 0)),
				int(p.get("cross_edges", 0)), float(p.get("cross_depth", 0.0)), p.get("where", "")])
	T.unmount(t, defs)
	T.drop_truck(t)
	return false
