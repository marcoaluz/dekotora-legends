extends SceneTree
## T-408: onde estao as faces no mesmo plano (z-fighting) de uma peca MONTADA pelo jogo (TruckNode.apply_loadout).
## Sem tela. Uso (raiz do projeto):
##   "$GODOT" --headless --path game -s res://tools_dev/probe_zfight_t408.gd -- --ids=id1,id2 [--cab=chata] [--body=base]
##     [--max=12] (pares listados por peca)
## Linha PROBE408Z <id> mixed=N same=N e, por par, o no/material de cada face, o centro (espaco do modelo) e a normal.

var _ids: PackedStringArray = []
var _cab: String = "chata"
var _body: String = "base"
var _max: int = 12
var _truck: TruckNode
var _i: int = -1
var _wait: int = 0


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		var v: String = a.get_slice("=", 1)
		if a.begins_with("--ids="):
			_ids = v.split(",", false)
		elif a.begins_with("--cab="):
			_cab = v
		elif a.begins_with("--body="):
			_body = v
		elif a.begins_with("--max="):
			_max = int(v)
	_truck = TruckNode.new()
	_truck.body_kind = _body
	_truck.cab_kind = _cab
	_truck.chrome_mode = "day"
	root.add_child(_truck)


func _process(_dt: float) -> bool:
	if _wait > 0:
		_wait -= 1
		return false
	if _i >= 0:
		_measure(_ids[_i])
	_i += 1
	if _i >= _ids.size():
		print("PROBE408Z OK")
		return true
	var d: PartDef = load("res://data/parts/%s.tres" % _ids[_i]) as PartDef
	var defs: Array[PartDef] = [d]
	_truck.apply_loadout(defs, {})
	_wait = 1
	return false


func _measure(id: String) -> void:
	var model: Node3D = _truck.model
	var list: Array = []
	for n in _truck.part_nodes(id):
		for mi in [n] + n.find_children("*", "MeshInstance3D", true, false):
			if not mi is MeshInstance3D or (mi as MeshInstance3D).mesh == null:
				continue
			var m: MeshInstance3D = mi as MeshInstance3D
			if m.visibility_range_begin > 0.0 or m.has_meta("lod") or m.has_meta("part_lod") or String(m.name).contains("_lod"):
				continue
			if not m.is_visible_in_tree():
				continue
			for t in MeshAudit.tris(m.mesh, PartFit.rel_xform(m, model)):
				t[4] = "%s/%s" % [m.name, t[4]]
				list.append(t)
	var cp: Dictionary = MeshAudit.coplanar(list)
	print("PROBE408Z %s %s/%s tris=%d mixed=%d same=%d by=%s" % [id, _cab, _body, list.size(), int(cp["mixed"]),
		int(cp["same"]), cp["by_mat"]])
	# pares (mesma regra do MeshAudit.coplanar, listando o centro)
	var shown: int = 0
	for i in list.size():
		if shown >= _max:
			break
		var a: Array = list[i]
		var n: Vector3 = PartOverlap.outward(a[0], a[1], a[2])
		if n == Vector3.ZERO:
			continue
		var cen: Vector3 = ((a[0] as Vector3) + a[1] + a[2]) / 3.0
		for j in range(i + 1, list.size()):
			var b: Array = list[j]
			var nb: Vector3 = PartOverlap.outward(b[0], b[1], b[2])
			if nb.dot(n) < 0.999:
				continue
			var cb: Vector3 = ((b[0] as Vector3) + b[1] + b[2]) / 3.0
			if cen.distance_to(cb) > 0.5 or absf((cen - (b[0] as Vector3)).dot(nb)) > MeshAudit.PLANE_EPS:
				continue
			if MeshAudit._in_tri(cen, b[0], b[1], b[2]) or MeshAudit._in_tri(cb, a[0], a[1], a[2]):
				print("PROBE408Z   %s x %s em %s n=%s" % [a[4], b[4], cen.snapped(Vector3.ONE * 0.001), n.snapped(Vector3.ONE * 0.01)])
				shown += 1
				break
