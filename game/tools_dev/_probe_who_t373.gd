extends SceneTree
## Which truck meshes contain the points of part P that are inside the truck.
var _t: TruckNode
var _f: int = 0
var part: String = "fender_extension"
var body: String = "alubox"
var cab: String = "chata"

func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--part="): part = a.get_slice("=", 1)
		if a.begins_with("--body="): body = a.get_slice("=", 1)
		if a.begins_with("--cab="): cab = a.get_slice("=", 1)
	_t = TruckNode.new()
	_t.body_kind = body
	_t.cab_kind = cab
	root.add_child(_t)

func _process(_d: float) -> bool:
	_f += 1
	if _f == 1:
		var defs: Array[PartDef] = [root.get_node("GameState").part(part)]
		_t.apply_loadout(defs, {})
		return false
	if _f < 3:
		return false
	var model: Node3D = _t.model
	var f: PackedVector3Array = PartOverlap.faces_of(_t.part_nodes(part), model)
	var pts: PackedVector3Array = PartOverlap.sample(f)
	var counts: Dictionary = {}
	for mi in model.find_children("*", "MeshInstance3D", true, false):
		var m: MeshInstance3D = mi as MeshInstance3D
		if String(m.name).begins_with("acc_") or m.mesh == null or not m.is_visible_in_tree() or m.has_meta("lod") or m.visibility_range_begin > 0:
			continue
		var anc: Node = m
		var skip := false
		while anc != null and anc != model:
			if String(anc.name).begins_with("acc_"):
				skip = true
			anc = anc.get_parent()
		if skip:
			continue
		var s: PartOverlap.Solid = PartOverlap.make_solid(PartOverlap.faces_of([m], model))
		var n: int = 0
		var dmax: float = 0.0
		for p in pts:
			if s.box.grow(0.01).has_point(p) and PartOverlap.is_inside(PartOverlap.votes(s, p)):
				var d: float = PartOverlap.surface_dist(s, p, 0.3)
				if d > 0.004:
					n += 1
					dmax = maxf(dmax, d)
		if n > 0:
			var mats: Array = []
			for k in m.mesh.get_surface_count():
				var mt: Material = m.get_active_material(k)
				mats.append(mt.resource_name if mt != null else "-")
			counts[str(model.get_path_to(m))] = "%d pts, ate %.3f m, mats %s, caixa %s" % [n, dmax, mats, s.box]
	for k in counts:
		print("WHO ", k, " : ", counts[k])
	quit()
	return true
