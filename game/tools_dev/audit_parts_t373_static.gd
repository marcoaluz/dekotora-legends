extends RefCounted
## T-373 parte 1: auditoria ESTATICA de cada peca (.tres + catalog.json + .glb), sem montar no caminhao.
## Chamado por tools_dev/audit_parts_t373.gd (fase "static"). Devolve um Dictionary por peca (id -> registro) e
## um registro por modelo .glb (accessory_id -> registro), prontos para o JSON/relatorio.

const PARTS_DIR := "res://data/parts/"
const ID_RE := "^[a-z0-9]+(_[a-z0-9]+)*$"
## encaixe do catalogo -> slot esperado no PartDef (o resto: slot == encaixe sem _r/_l)
const SLOT_OF_SOCKET: Dictionary = {"mural_r": "mural", "plate_rear": "plate", "andon": "andon"}


static func load_parts() -> Array[PartDef]:
	var out: Array[PartDef] = []
	var files: Array = Array(DirAccess.get_files_at(PARTS_DIR))
	files.sort()
	for f in files:
		if String(f).ends_with(".tres"):
			var d: PartDef = load(PARTS_DIR + String(f)) as PartDef
			if d != null:
				d.set_meta("file", String(f).get_basename())
				out.append(d)
	return out


static func _i18n(lang: String) -> Dictionary:
	var txt: String = FileAccess.get_file_as_string("res://data/i18n/%s.json" % lang)
	var j: Variant = JSON.parse_string(txt)
	return j if j is Dictionary else {}


## Registro de cada peca: nomes, slot x encaixe, ponto de montagem, duplicatas por (modelo, variante).
static func audit_parts(parts: Array[PartDef], catalog: AccessoryCatalog) -> Dictionary:
	var pt: Dictionary = _i18n("pt-BR")
	var en: Dictionary = _i18n("en")
	var re := RegEx.create_from_string(ID_RE)
	var out: Dictionary = {}
	var by_look: Dictionary = {}
	for d in parts:
		var id: String = String(d.id)
		var e: Dictionary = catalog.entry(d.accessory_id)
		var issues: Array = []
		if re.search(id) == null:
			issues.append("id fora do padrao snake_case")
		if String(d.get_meta("file")) != id:
			issues.append("arquivo %s.tres com id %s" % [d.get_meta("file"), id])
		if d.display_key != "part." + id:
			issues.append("display_key %s (esperado part.%s)" % [d.display_key, id])
		if not pt.has(d.display_key):
			issues.append("sem nome pt-BR")
		if not en.has(d.display_key):
			issues.append("sem nome en")
		if e.is_empty():
			issues.append("accessory_id %s fora do catalogo" % d.accessory_id)
		else:
			var model: String = String(e.get("model", ""))
			if model != "" and model.get_file().get_basename() != d.accessory_id:
				issues.append("arquivo do modelo %s com outro nome" % model.get_file())
			if model != "" and not ResourceLoader.exists(model):
				issues.append("modelo %s nao existe" % model)
			var sock: String = String(e.get("socket", ""))
			if sock != "":
				var want: String = String(SLOT_OF_SOCKET.get(sock, sock.trim_suffix("_r").trim_suffix("_l")))
				if RoofBox.is_roofbox(e):
					want = "roof_box"
				if String(d.slot) != want and String(d.slot) != sock:
					issues.append("slot %s mas encaixe do catalogo %s" % [d.slot, sock])
		if id != d.accessory_id and not e.is_empty() and String(e.get("model", "")) != "":
			pass                                          # (variante de cor de um modelo: normal, ver by_look)
		var look: String = "%s|%s" % [d.accessory_id, JSON.stringify(d.variant, "", true)]
		if not by_look.has(look):
			by_look[look] = []
		(by_look[look] as Array).append(id)
		out[id] = {"id": id, "slot": String(d.slot), "accessory": d.accessory_id, "retired": RetiredParts.has(id),
			"socket": String(e.get("socket", "")), "fit": String(e.get("fit", "")), "mount": String(e.get("mount_point", "")),
			"factory_of": d.factory_of, "reward_of": d.reward_of, "issues": issues, "same_look": []}
	for look in by_look:
		var ids: Array = by_look[look]
		if ids.size() > 1:
			for id in ids:
				out[id]["same_look"] = ids.filter(func(x: String) -> bool: return x != id)
	return out


## Registro de cada modelo .glb: escala/pivo/orientacao, malha (virados, degenerados, z-fighting), materiais,
## triangulos (real x catalogo), colisao, e um "hash" de geometria para achar o mesmo modelo com outro nome.
static func audit_models(catalog: AccessoryCatalog) -> Dictionary:
	var out: Dictionary = {}
	for e in catalog.data.get("accessories", []):
		var id: String = String(e["id"])
		var path: String = String(e.get("model", ""))
		if path == "":
			out[id] = {"id": id, "model": "", "note": "sem malha (pintura/arte gerada no jogo)", "issues": []}
			continue
		var node: Node3D = catalog.instantiate(id)
		if node == null:
			out[id] = {"id": id, "model": path, "issues": ["nao abre"]}
			continue
		out[id] = model_record(node, e)
		node.free()
	return out


static func model_record(node: Node3D, e: Dictionary) -> Dictionary:
	var issues: Array = []
	var list: Array = []
	var mats_all: Dictionary = {"names": {}, "empty": 0, "blender_copy": [], "repeated": [], "untextured": 0, "textured": 0}
	var odd_scale: Array = []
	var collision: int = 0
	var meshes: int = 0
	for n in [node] + node.find_children("*", "Node", true, false):
		if n is CollisionShape3D or n is CollisionObject3D:
			collision += 1
		if n is MeshInstance3D:                       # (empties escalados = marcadores SIGNAL_/TOP_: nao contam)
			var sc: Vector3 = (n as Node3D).scale
			if not sc.is_equal_approx(Vector3.ONE):
				odd_scale.append("%s %s" % [n.name, sc])
		if n is MeshInstance3D and (n as MeshInstance3D).mesh != null:
			var m: MeshInstance3D = n as MeshInstance3D
			if m.visibility_range_begin > 0.0 or String(m.name).contains("_lod"):
				continue
			meshes += 1
			list.append_array(MeshAudit.tris(m.mesh, PartFit.rel_xform(m, node)))
			var mt: Dictionary = MeshAudit.materials(m.mesh)
			for nm in mt["names"]:
				mats_all["names"][nm] = true
			mats_all["empty"] += int(mt["empty"])
			mats_all["blender_copy"].append_array(mt["blender_copy"])
			for r in mt["repeated"]:
				mats_all["repeated"].append("%s:%s" % [m.name, r])
			mats_all["untextured"] += (mt["untextured"] as Array).size()
			mats_all["textured"] += (mt["textured"] as Array).size()
	var w: Dictionary = MeshAudit.winding(list)
	var cp: Dictionary = MeshAudit.coplanar(list)
	var box: AABB = AABB()
	for i in list.size():
		var t: Array = list[i]
		box = AABB(t[0], Vector3.ZERO) if i == 0 else box
		box = box.expand(t[0]).expand(t[1]).expand(t[2])
	var tris: int = list.size()
	var cat_tris: int = int(e.get("triangles", 0))
	# o catalogo conta o que vai montado (2 lados, todas as rodas, faixa esticada): so avisa se o arquivo tem MAIS
	if cat_tris > 0 and float(tris) > float(cat_tris) * 1.10:
		issues.append("triangulos %d (catalogo diz %d)" % [tris, cat_tris])
	if tris > 4500 and not e.has("triangles_lod"):
		issues.append("%d triangulos sem LOD (orcamento 4500)" % tris)
	if int(w["flipped"]) > 0:
		issues.append("%d triangulos com normal invertida" % int(w["flipped"]))
	if int(w["degenerate"]) > 0:
		issues.append("%d triangulos degenerados" % int(w["degenerate"]))
	if int(cp["mixed"]) > 0:
		issues.append("%d pares de faces no mesmo plano com materiais diferentes (z-fighting)" % int(cp["mixed"]))
	if int(cp["same"]) > 0:
		issues.append("%d faces repetidas no mesmo plano" % int(cp["same"]))
	if int(mats_all["empty"]) > 0:
		issues.append("%d superficies sem material" % int(mats_all["empty"]))
	if not (mats_all["blender_copy"] as Array).is_empty():
		issues.append("materiais copia do Blender: %s" % ", ".join(mats_all["blender_copy"]))
	if not (mats_all["repeated"] as Array).is_empty():
		issues.append("material repetido em superficies da mesma malha: %s" % ", ".join(mats_all["repeated"]))
	if not odd_scale.is_empty():
		issues.append("escala diferente de 1 nos nos: %s" % ", ".join(odd_scale.slice(0, 4)))
	# pivo: onde fica a origem dentro da caixa (0 = canto de menor coordenada, 1 = maior), e medidas x catalogo
	var piv := Vector3.ZERO
	for k in 3:
		piv[k] = (0.0 - box.position[k]) / box.size[k] if box.size[k] > 1e-4 else 0.5
	var dm: Dictionary = e.get("dimensions_m", {})
	var dims_note: String = ""
	if not dm.is_empty() and not e.has("socket"):
		var want := Vector3(float(dm.get("x", 0)), float(dm.get("y", 0)), float(dm.get("z", 0)))   # (ja no eixo do Godot)
		var got: Vector3 = box.size
		var swapped: bool = absf(want.x - got.z) < 0.05 * maxf(want.x, 0.1) and absf(want.z - got.x) < 0.05 * maxf(want.z, 0.1) \
			and absf(want.x - want.z) > 0.1
		for k in 3:
			if want[k] > 0.05 and absf(got[k] - want[k]) / want[k] > 0.08:
				dims_note = "medida %s x catalogo %s" % [_v(got), _v(want)]
		if swapped:
			issues.append("orientacao: largura e comprimento trocados (%s x catalogo %s)" % [_v(got), _v(want)])
		elif dims_note != "":
			issues.append(dims_note)
	if piv.x < -0.05 or piv.x > 1.05 or piv.y < -0.05 or piv.y > 1.05 or piv.z < -0.05 or piv.z > 1.05:
		issues.append("pivo fora da caixa da peca (origem em %s da caixa)" % _v(piv))
	var key: String = "%d|%s|%s" % [tris, _v(box.position), _v(box.size)]
	return {"id": String(e["id"]), "model": String(e.get("model", "")), "tris": tris, "cat_tris": cat_tris, "meshes": meshes,
		"flipped": int(w["flipped"]), "degenerate": int(w["degenerate"]), "zfight": int(cp["mixed"]), "dup_faces": int(cp["same"]),
		"materials": (mats_all["names"] as Dictionary).keys(), "textured": int(mats_all["textured"]),
		"untextured": int(mats_all["untextured"]), "collision": collision, "box": [_a(box.position), _a(box.size)],
		"pivot": _a(piv), "geo_key": key, "issues": issues}


static func _v(v: Vector3) -> String:
	return "(%.2f, %.2f, %.2f)" % [v.x, v.y, v.z]


static func _a(v: Vector3) -> Array:
	return [snappedf(v.x, 0.001), snappedf(v.y, 0.001), snappedf(v.z, 0.001)]


## Modelos com a mesma geometria (mesmo numero de triangulos e mesma caixa) com ids diferentes.
static func same_geometry(models: Dictionary) -> Array:
	var groups: Dictionary = {}
	for id in models:
		var k: String = String(models[id].get("geo_key", ""))
		if k == "":
			continue
		if not groups.has(k):
			groups[k] = []
		(groups[k] as Array).append(id)
	var out: Array = []
	for k in groups:
		if (groups[k] as Array).size() > 1:
			out.append(groups[k])
	return out
