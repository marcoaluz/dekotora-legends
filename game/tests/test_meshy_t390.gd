extends TestCase
## T-390: os modelos da Meshy convertidos (blender/scripts/build_t390_meshy.py) carregam no Godot e respeitam o
## combinado: triângulos no orçamento do celular, tamanho real plausível (metros), pivô no lugar certo (base, costas,
## topo, centro ou aro), um MeshInstance3D com o nome M_<id> (nenhum vira VehicleWheel3D pelo sufixo), texturas de
## no máximo 1024 px e o LOD do interior mais leve que o modelo cheio.

const DIRS: Array[String] = ["res://assets/vehicles/dekotora/interior/meshy/",
		"res://assets/vehicles/dekotora/accessories/meshy/", "res://assets/props/workshop/"]
## maior lado plausível (metros) de cada objeto real; fora disso a escala está errada
const REAL_MAX: Dictionary = {
	"seat_t390": [1.0, 1.4], "steer_t390": [0.45, 0.75], "dash_t390": [0.5, 1.2], "cluster_digital_t390": [0.4, 0.7],
	"cluster_hybrid_t390": [0.4, 0.7], "cb_radio_t390": [0.15, 0.45], "bumper_meshy": [2.2, 3.0],
	"chrome_rim": [0.5, 0.75], "stack_single": [1.4, 3.0], "grille_meshy": [1.2, 2.2], "turbo_meshy": [0.25, 0.5],
	"airbag_meshy": [0.2, 0.45], "air_compressor": [0.7, 1.3], "desk_lamp": [0.35, 0.9], "soda_can": [0.08, 0.14],
	"enamel_mug": [0.07, 0.15], "fire_ext": [0.4, 0.7], "fuel_jug": [0.35, 0.6], "factory_lamp": [0.35, 0.9],
	"floor_jack": [0.5, 1.0], "metal_shelf": [1.5, 2.2], "oil_drum": [0.8, 1.0], "wall_fan": [0.4, 0.8],
	"route_map": [0.6, 1.4], "worktable": [1.4, 2.2], "tool_cabinet": [0.8, 1.3], "pegboard": [0.9, 1.6],
	"wall_clock": [0.25, 0.5], "ashtray": [0.1, 0.2]}
## teto do pedido 23F: props pequenos 2.000, médios 5.000, banco/painel/volante 6.000 (peça externa: 4.500, como a loja)
const CLASS_MAX: Dictionary = {"INTERIOR DA CABINE": 6000, "PEÇA EXTERNA": 4500, "PROP DE GARAGEM/OFICINA": 5000,
		"PROP DE CENÁRIO/FASE": 5000}
const SMALL_PROPS: Array[String] = ["soda_can", "enamel_mug", "fire_ext", "fuel_jug", "ashtray", "wall_clock",
		"oil_drum"]
const TEX_MAX: int = 1024
const TOL: float = 0.01


func _entries() -> Array:
	var out: Array = []
	for d in DIRS:
		if not DirAccess.dir_exists_absolute(d):
			continue
		for f in DirAccess.get_files_at(d):
			if f.ends_with(".json"):
				var txt: String = FileAccess.get_file_as_string(d + f)
				var info: Dictionary = JSON.parse_string(txt) as Dictionary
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
		var mesh: Mesh = mi.mesh
		for s in mesh.get_surface_count():
			var arr: Array = mesh.surface_get_arrays(s)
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
			var mat: Material = mi.get_active_material(s)
			mats.append(mat)
	root.free()
	return {"tris": tris, "box": box, "names": names, "mats": mats, "count": found.size()}


func test_every_converted_model_loads_within_budget_and_scale() -> void:
	var entries: Array = _entries()
	check(entries.size() >= 20, "modelos convertidos encontrados (%d)" % entries.size())
	for info in entries:
		var id: String = String(info["id"])
		var m: Dictionary = _measure(String(info["_glb"]))
		check(not m.is_empty(), "%s: .glb carrega" % id)
		if m.is_empty():
			continue
		check_eq(int(m["count"]), 1, "%s: um MeshInstance3D só" % id)
		check(("M_" + id) in m["names"], "%s: nó M_%s (veio %s)" % [id, id, str(m["names"])])
		var tris: int = int(m["tris"])
		# o exportador do glTF descarta triângulos de área zero (sobram alguns da casca em voxels): até 3 % a menos
		var jt: int = int(info["tris"])
		check(tris <= jt and tris >= int(jt * 0.97), "%s: triangulos como no .json (%d x %d)" % [id, tris, jt])
		var cap: int = int(CLASS_MAX.get(String(info["class"]), 5000))
		if id in SMALL_PROPS:
			cap = 2000
		check(tris <= cap, "%s: %d triangulos <= %d" % [id, tris, cap])
		var box: AABB = m["box"]
		var sz: Array = info["size_m"]
		check_near(box.size.x, float(sz[0]), TOL, "%s: largura" % id)
		check_near(box.size.y, float(sz[1]), TOL, "%s: altura" % id)
		check_near(box.size.z, float(sz[2]), TOL, "%s: profundidade" % id)
		var big: float = maxf(box.size.x, maxf(box.size.y, box.size.z))
		var rng: Array = REAL_MAX.get(id, [0.0, 99.0])
		check(big >= float(rng[0]) and big <= float(rng[1]),
				"%s: maior lado %.3f m fora do real plausivel %s" % [id, big, str(rng)])
		var fr: Array = info.get("front", [0, 0, -1])
		_check_pivot(id, String(info["pivot"]), box, float(fr[2]) > 0.0)
		for mat in m["mats"]:
			_check_material(id, mat as BaseMaterial3D, info)


## Costas = lado oposto à face de ver: +Z nos props/peças (olham para -Z), -Z no interior que olha para o motorista.
func _check_pivot(id: String, kind: String, b: AABB, faces_driver: bool) -> void:
	var c: Vector3 = b.get_center()
	var back_z: float = b.position.z if faces_driver else b.end.z
	match kind:
		"base":
			check_near(b.position.y, 0.0, TOL, "%s: pivo na base (chao)" % id)
			check_near(c.x, 0.0, TOL, "%s: base centrada em X" % id)
			check_near(c.z, 0.0, TOL, "%s: base centrada em Z" % id)
		"back":
			check_near(back_z, 0.0, TOL, "%s: pivo nas costas" % id)
			check_near(c.y, 0.0, TOL, "%s: costas no meio da altura" % id)
			check_near(c.x, 0.0, TOL, "%s: costas centradas em X" % id)
		"back_base":
			check_near(back_z, 0.0, TOL, "%s: pivo nas costas" % id)
			check_near(b.position.y, 0.0, TOL, "%s: pivo embaixo" % id)
		"top":
			check_near(b.end.y, 0.0, TOL, "%s: pivo no topo (pendurado)" % id)
			check_near(c.x, 0.0, TOL, "%s: topo centrado em X" % id)
		"center":
			check(c.length() < TOL, "%s: pivo no centro (%s)" % [id, str(c)])
		"rim":
			check_near(c.x, 0.0, TOL, "%s: centro do aro em X" % id)
			check_near(c.y, 0.0, TOL, "%s: centro do aro em Y" % id)
			check(b.position.z < 0.0 and b.end.z > 0.0, "%s: plano do aro passa pelo pivo" % id)
		_:
			check(false, "%s: pivo desconhecido %s" % [id, kind])


func _check_material(id: String, mat: BaseMaterial3D, info: Dictionary) -> void:
	check(mat != null, "%s: material" % id)
	if mat == null:
		return
	var alb: Texture2D = mat.albedo_texture
	check(alb != null, "%s: textura de cor" % id)
	var tex: Dictionary = info["textures"]
	for t in [alb, mat.normal_texture, mat.roughness_texture, mat.emission_texture]:
		if t != null:
			check(t.get_width() <= TEX_MAX and t.get_height() <= TEX_MAX,
					"%s: textura <= %d px (%dx%d)" % [id, TEX_MAX, t.get_width(), t.get_height()])
	check((mat.normal_texture != null) == (tex.get("normal") != null), "%s: normal como no .json" % id)
	check((mat.emission_texture != null) == (tex.get("emission") != null), "%s: emissao como no .json" % id)


func test_interior_has_lighter_lod() -> void:
	for info in _entries():
		if String(info["class"]) != "INTERIOR DA CABINE":
			continue
		var id: String = String(info["id"])
		check(info.has("lod1"), "%s: LOD1 do interior" % id)
		if not info.has("lod1"):
			continue
		var lod: Dictionary = info["lod1"]
		var m: Dictionary = _measure(String(lod["path"]))
		check(not m.is_empty(), "%s: LOD1 carrega" % id)
		if m.is_empty():
			continue
		check(int(m["tris"]) * 2 < int(info["tris"]), "%s: LOD1 com menos da metade (%d de %d)" % [id, int(m["tris"]),
				int(info["tris"])])
		var sz: Array = info["size_m"]
		var b: AABB = m["box"]
		check(absf(b.size.y - float(sz[1])) < 0.05, "%s: LOD1 do mesmo tamanho" % id)


## As texturas que o Godot extrai dos .glb nascem sem compressão (compress/mode=0, 4x mais memória): depois do
## --import, rodar tools/import_textures_3d.sh nas pastas (VRAM + mipmaps; *_nrm como mapa de normais).
func test_extracted_textures_are_vram_compressed() -> void:
	var n: int = 0
	for d in DIRS + ["res://assets/vehicles/dekotora/interior/meshy/lod/"]:
		if not DirAccess.dir_exists_absolute(d):
			continue
		for f in DirAccess.get_files_at(d):
			if not (f.ends_with(".jpg.import") or f.ends_with(".png.import")):
				continue
			n += 1
			var cfg := ConfigFile.new()
			check(cfg.load(d + f) == OK, "%s: .import legivel" % f)
			check_eq(int(cfg.get_value("params", "compress/mode", -1)), 2, "%s: compressao VRAM" % f)
			check(bool(cfg.get_value("params", "mipmaps/generate", false)), "%s: mipmaps" % f)
			if f.contains("_nrm"):
				check_eq(int(cfg.get_value("params", "compress/normal_map", 0)), 1, "%s: mapa de normais" % f)
	check(n >= 50, "texturas extraidas encontradas (%d)" % n)
