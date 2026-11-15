extends TestCase
## T-420: modelos da Meshy dos lotes 2 (placas em branco), 3 (detalhes de caminhão) e 4 (objetos de fase), convertidos
## por blender/scripts/build_t420_props.py: carregam no Godot, triângulos no orçamento (4.500 placas/detalhes, 6.000
## objetos de fase), tamanho real como no .json, pivô na base (centro do chão), nó M_<id>, textura de cor de no máximo
## 1024 px, LOD1 com menos da metade dos triângulos e do mesmo tamanho, texturas extraídas com compressão VRAM.

const ROOT: String = "res://assets/props/meshy_t420/"
const SUBS: Array[String] = ["signs", "truck", "stage"]
const CLASS_MAX: Dictionary = {"PLACA DE ESTRADA": 4500, "DETALHE DE CAMINHÃO": 4500, "OBJETO DE FASE": 6000}
const TEX_MAX: int = 1024
const TOL: float = 0.01


func _entries() -> Array:
	var out: Array = []
	for sub in SUBS:
		var d: String = ROOT + sub + "/"
		if not DirAccess.dir_exists_absolute(d):
			continue
		for f in DirAccess.get_files_at(d):
			if f.ends_with(".json"):
				var info: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(d + f)) as Dictionary
				info["_glb"] = d + f.replace(".json", ".glb")
				out.append(info)
	return out


func _meshes(n: Node, xf: Transform3D, out: Array) -> void:
	var t: Transform3D = xf
	if n is Node3D:
		t = xf * (n as Node3D).transform
	if n is MeshInstance3D:
		out.append([n, t])
	for c in n.get_children():
		_meshes(c, t, out)


func _measure(path: String) -> Dictionary:
	var ps: PackedScene = load(path) as PackedScene
	if ps == null:
		return {}
	var root: Node = ps.instantiate()
	var found: Array = []
	_meshes(root, Transform3D.IDENTITY, found)
	var tris: int = 0
	var box := AABB()
	var first: bool = true
	var names: Array[String] = []
	var mats: Array = []
	for pair in found:
		var mi: MeshInstance3D = pair[0]
		var t: Transform3D = pair[1]
		names.append(String(mi.name))
		for s in mi.mesh.get_surface_count():
			var arr: Array = mi.mesh.surface_get_arrays(s)
			var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
			var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			tris += (idx.size() if idx.size() > 0 else verts.size()) / 3
			for v in verts:
				var p: Vector3 = t * v
				if first:
					box = AABB(p, Vector3.ZERO)
					first = false
				else:
					box = box.expand(p)
			mats.append(mi.get_active_material(s))
	root.free()
	return {"tris": tris, "box": box, "names": names, "mats": mats, "count": found.size()}


func test_all_lots_present() -> void:
	var lots: Dictionary = {}
	for info in _entries():
		lots[int(info["lot"])] = int(lots.get(int(info["lot"]), 0)) + 1
	check(int(lots.get(2, 0)) >= 6, "lote 2: 6 placas (%d)" % int(lots.get(2, 0)))
	check(int(lots.get(3, 0)) >= 8, "lote 3: 8 detalhes (%d)" % int(lots.get(3, 0)))
	check(int(lots.get(4, 0)) >= 15, "lote 4: 15 objetos (%d)" % int(lots.get(4, 0)))


func test_models_load_within_budget_size_and_pivot() -> void:
	for info in _entries():
		var id: String = String(info["id"])
		var m: Dictionary = _measure(String(info["_glb"]))
		check(not m.is_empty(), "%s: .glb carrega" % id)
		if m.is_empty():
			continue
		check_eq(int(m["count"]), 1, "%s: um MeshInstance3D" % id)
		check(("M_" + id) in m["names"], "%s: nó M_%s (veio %s)" % [id, id, str(m["names"])])
		var tris: int = int(m["tris"])
		var jt: int = int(info["tris"])
		check(tris <= jt and tris >= int(jt * 0.97), "%s: triângulos como no .json (%d x %d)" % [id, tris, jt])
		var cap: int = int(CLASS_MAX.get(String(info["class"]), 4500))
		check(tris <= cap, "%s: %d triângulos <= %d" % [id, tris, cap])
		var box: AABB = m["box"]
		var sz: Array = info["size_m"]
		check_near(box.size.x, float(sz[0]), TOL, "%s: largura" % id)
		check_near(box.size.y, float(sz[1]), TOL, "%s: altura" % id)
		check_near(box.size.z, float(sz[2]), TOL, "%s: profundidade" % id)
		check_near(box.position.y, 0.0, TOL, "%s: pivô no chão" % id)
		if str(info.get("pivot", "base")) == "pole_axis":
			# T-425: poste com braço: o pivô é o eixo do poste (origem), não o centro da caixa (o braço sai para -Z)
			check(box.position.x < 0.0 and box.end.x > 0.0, "%s: eixo do poste dentro da caixa em X" % id)
			check(box.position.z < -0.5 and box.end.z > 0.0, "%s: braço para a frente (-Z) e base atrás da origem" % id)
		else:
			check_near(box.get_center().x, 0.0, TOL, "%s: base centrada em X" % id)
			check_near(box.get_center().z, 0.0, TOL, "%s: base centrada em Z" % id)
		var textured: int = 0
		for mat in m["mats"]:
			var bm: BaseMaterial3D = mat as BaseMaterial3D
			check(bm != null, "%s: material" % id)
			if bm == null:
				continue
			if bm.albedo_texture != null:
				textured += 1
			for t in [bm.albedo_texture, bm.normal_texture]:
				if t != null:
					check(t.get_width() <= TEX_MAX and t.get_height() <= TEX_MAX, "%s: textura <= %d px" % [id, TEX_MAX])
			check(bm.emission_texture == null, "%s: sem emissão da Meshy" % id)
		var chk: Dictionary = info["checks"]
		# peça toda de metal na Meshy (corrente, farol) vira só o material `chrome` (matcap da oficina), sem textura
		var all_chrome: bool = int(chk.get("chrome_tris", 0)) >= jt
		check(textured >= 1 or all_chrome, "%s: textura de cor (ou toda cromada)" % id)
		check_eq(int(chk.get("duplicate_faces", 0)), 0, "%s: sem faces duplicadas (z-fighting)" % id)


func test_lod1_lighter_same_size() -> void:
	for info in _entries():
		var id: String = String(info["id"])
		var lod: Dictionary = info["lod1"]
		var m: Dictionary = _measure(String(lod["path"]))
		check(not m.is_empty(), "%s: LOD1 carrega" % id)
		if m.is_empty():
			continue
		check(int(m["tris"]) * 2 < int(info["tris"]), "%s: LOD1 com menos da metade (%d de %d)" % [id, int(m["tris"]),
				int(info["tris"])])
		var b: AABB = m["box"]
		var sz: Array = info["size_m"]
		check(absf(b.size.y - float(sz[1])) < 0.06 * maxf(1.0, float(sz[1])), "%s: LOD1 do mesmo tamanho" % id)


## Depois do --import: bash tools/import_textures_3d.sh nas 6 pastas (VRAM + mipmaps; *_nrm como mapa de normais).
func test_extracted_textures_are_vram_compressed() -> void:
	var n: int = 0
	for sub in SUBS:
		for d in [ROOT + sub + "/", ROOT + sub + "/lod/"]:
			if not DirAccess.dir_exists_absolute(d):
				continue
			for f in DirAccess.get_files_at(d):
				if not (f.ends_with(".jpg.import") or f.ends_with(".png.import")):
					continue
				n += 1
				var cfg := ConfigFile.new()
				check(cfg.load(d + f) == OK, "%s: .import legível" % f)
				check_eq(int(cfg.get_value("params", "compress/mode", -1)), 2, "%s: compressão VRAM" % f)
				check(bool(cfg.get_value("params", "mipmaps/generate", false)), "%s: mipmaps" % f)
				if f.contains("_nrm"):
					check_eq(int(cfg.get_value("params", "compress/normal_map", 0)), 1, "%s: mapa de normais" % f)
	check(n >= 40, "texturas extraídas encontradas (%d)" % n)
