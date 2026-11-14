extends SceneTree
## T-386 (decisao 2 do Marco: neon de chao rente ao chassi): sonda, sem tela. Para cada caminhao e lado, mede o que ha
## em volta da linha do neon (UnderglowFit.layout), na malha inteira do caminhao (sem rodas, sem pecas):
##  - ACIMA: raios para cima a partir do topo da peca (y + Y_HI), em 4 x da largura do canal e z de 2 em 2 cm;
##  - PARA DENTRO: raios para o centro do caminhao a partir da face de dentro do canal, na altura do topo.
## Uso: godot --headless --path game -s res://tools_dev/probe_underglow_ceil_t386.gd -- [--only=base_chata,canter]

const XS: Array[float] = [-0.045, -0.015, 0.015, 0.045]
const DZ: float = 0.02
const REACH: float = 2.0


func _initialize() -> void:
	var only: PackedStringArray = []
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--only="):
			only = a.get_slice("=", 1).split(",", false)
	var files: Array = Array(DirAccess.get_files_at(TruckSockets.DIR))
	files.sort()
	for f in files:
		if not String(f).ends_with(".json") or String(f).ends_with(".surf.json"):
			continue
		var stem: String = String(f).get_basename()
		if not only.is_empty() and not stem.replace("dekotora_truck_", "") in only:
			continue
		var data: Dictionary = TruckSockets.for_model(stem + ".glb")
		if String(data.get("body", "")) == "carreta":
			continue
		var model: Node3D = PartFit.load_model(TruckNode.MODEL_DIR + stem + ".glb", String(data.get("body", "")), String(data.get("cab", "")))
		_names.clear()
		var tm := TriangleMesh.new()
		tm.create_from_faces(_faces(model))
		for side in ["R", "L"]:
			print(_side(tm, data, side, stem))
			if "--profile" in OS.get_cmdline_user_args():
				print(_profile(tm, data, side))
		for a in OS.get_cmdline_user_args():
			if a.begins_with("--cut="):
				print(_cut(tm, float(a.get_slice("=", 1))))
		model.free()
	quit()


static var _names: Array = []      # [primeira face, nome] em ordem
static var _last: String = ""


## Faces do caminhao como a conferencia do neon ve (sem rodas/SOCKET/MOUNT/acc_, sem LOD, sem lampadas/brilhos).
static func _faces(model: Node3D) -> PackedVector3Array:
	var out := PackedVector3Array()
	for c in model.find_children("*", "MeshInstance3D", true, false):
		var mi: MeshInstance3D = c as MeshInstance3D
		if mi.mesh == null or PartFitSeat._skip_truck(mi, model) or mi.has_meta("lod") or not mi.is_visible_in_tree():
			continue
		if mi.visibility_range_begin > 0.0 or String(mi.name).contains("_lod"):
			continue
		var t: Transform3D = PartFit.rel_xform(mi, model)
		for s in mi.mesh.get_surface_count():
			var mat: Material = mi.get_active_material(s)
			var nm: String = mat.resource_name if mat != null else ""
			if nm.begins_with("lamp_") or nm.begins_with("glow_"):
				continue
			var arr: Array = mi.mesh.surface_get_arrays(s)
			var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
			var cnt: int = idx.size() if not idx.is_empty() else v.size()
			_names.append([out.size() / 3, "%s/%s" % [mi.name, nm]])
			for i in range(0, cnt - 2, 3):
				out.append(t * v[idx[i] if not idx.is_empty() else i])
				out.append(t * v[idx[i + 1] if not idx.is_empty() else i + 1])
				out.append(t * v[idx[i + 2] if not idx.is_empty() else i + 2])
	return out


static func _name_of(face: int) -> String:
	var out: String = "?"
	for e in _names:
		if int(e[0]) <= face:
			out = String(e[1])
	return out


static func _ray(tm: TriangleMesh, o: Vector3, d: Vector3) -> float:
	var r: Dictionary = tm.intersect_ray(o, d)
	if r.is_empty():
		return INF
	_last = _name_of(int(r.get("face_index", -1)))
	return (r["position"] as Vector3).distance_to(o)


static func _side(tm: TriangleMesh, data: Dictionary, side: String, stem: String) -> String:
	var lay: Dictionary = UnderglowFit.layout(data, side)
	if lay.is_empty():
		return "%s %s: sem linha" % [stem, side]
	var x: float = float(lay["x"])
	var sx: float = float(lay["sx"])
	var y: float = float(lay["y"])
	var top: float = y + UnderglowFit.Y_HI
	var cap: float = INF
	for w in UnderglowFit.wheels(data, sx):
		cap = minf(cap, float(w[1]) - UnderglowFit.AXLE_GAP)
	var ups: Array[float] = []
	var cz: Array[float] = []          # por z: o mais baixo dos 4 x (altura absoluta)
	var ins: Array[float] = []
	var spans_txt: Array[String] = []
	for sp in lay["spans"]:
		var v: Vector2 = sp
		var smin: float = INF
		var who: String = ""
		var z: float = v.x + 0.01
		while z < v.y:
			var zmin: float = INF
			for dx in XS:
				var d: float = _ray(tm, Vector3(x + dx, top + 0.0005, z), Vector3.UP)
				ups.append(d)
				zmin = minf(zmin, d)
				if d < smin:
					smin = d
					who = "%s@z%.2f" % [_last, z]
			cz.append(top + zmin)
			ins.append(_ray(tm, Vector3(x - sx * 0.045, top - 0.01, z), Vector3(-sx, 0, 0)))
			z += DZ
		spans_txt.append("[%.2f..%.2f %s %s]" % [v.x, v.y, ("%.3f" % smin) if smin < INF else "-", who])
	ups.sort()
	ins.sort()
	cz.sort()
	var qa: Array[String] = []
	for p in [0.0, 0.05, 0.1, 0.15, 0.25, 0.5]:
		qa.append(("%.3f" % cz[mini(cz.size() - 1, int(p * cz.size()))]) if not cz.is_empty() and cz[mini(cz.size() - 1, int(p * cz.size()))] < INF else "-")
	if "--short" in OS.get_cmdline_user_args():
		return "%s %s: topo=%.3f teto(q0,5,10,15,25,50)=%s n=%d" % [stem.replace("dekotora_truck_", ""), side, top, ",".join(qa), cz.size()]
	var q := func(a: Array[float], p: float) -> String:
		if a.is_empty():
			return "-"
		var val: float = a[mini(a.size() - 1, int(p * a.size()))]
		return "%.3f" % val if val < INF else "inf"
	return "%s %s: x=%.3f y=%.3f topo=%.3f folga_eixo=%.3f | ACIMA min=%s p10=%s p50=%s p90=%s | DENTRO min=%s p50=%s | %s" % [
		stem.replace("dekotora_truck_", ""), side, x, y, top, cap - top, q.call(ups, 0.0), q.call(ups, 0.1), q.call(ups, 0.5),
		q.call(ups, 0.9), q.call(ins, 0.0), q.call(ins, 0.5), " ".join(spans_txt)]


## Perfil: altura do que esta acima da linha (x do neon), de 10 em 10 cm da frente a traseira; '*' = dentro de um trecho.
static func _profile(tm: TriangleMesh, data: Dictionary, side: String) -> String:
	var lay: Dictionary = UnderglowFit.layout(data, side)
	var x: float = float(lay["x"])
	var out: Array[String] = []
	var z: float = -12.0
	while z < 0.5:
		var d: float = _ray(tm, Vector3(x, 0.05, z), Vector3.UP)
		if d < INF:
			var mark: String = ""
			for sp in lay["spans"]:
				if z >= (sp as Vector2).x and z <= (sp as Vector2).y:
					mark = "*"
			out.append("%s%.1f:%.2f(%s)" % [mark, z, 0.05 + d, _last.get_slice("/", 1)])
		z += 0.1
	return "   perfil %s: %s" % [side, " ".join(out)]


## Corte transversal em z: para cada x (de 5 em 5 cm), a 1a coisa acima do chao.
static func _cut(tm: TriangleMesh, z: float) -> String:
	var out: Array[String] = []
	var x: float = -1.3
	while x <= 1.3001:
		var d: float = _ray(tm, Vector3(x, 0.05, z), Vector3.UP)
		out.append("%.2f:%s" % [x, ("%.2f" % (0.05 + d)) if d < INF else "-"])
		x += 0.05
	return "   corte z=%.2f: %s" % [z, " ".join(out)]
