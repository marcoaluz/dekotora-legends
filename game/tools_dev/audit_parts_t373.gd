extends SceneTree
## T-373 parte 1: auditoria das pecas. Sem tela (headless). Mede, sem mexer em nada:
##  - static: cada .tres + catalog.json + .glb (nomes, slot x encaixe, escala, pivo, orientacao, normais invertidas,
##    z-fighting, materiais, triangulos, colisao, peca repetida com outro nome);
##  - matrix: cada peca (fora as retiradas) sozinha em cada cabine (6 + Canter; carga = a 1a onde a peca cabe), montada
##    pelo jogo de verdade (TruckNode.apply_loadout): entra na lataria? solta no ar? cobre zona protegida? tamanho;
##  - random: 200 montagens aleatorias (semente fixa 373) com uma peca por encaixe (PartRules: so o que a loja deixa) e
##    a medida peca x peca e peca x caminhao.
## Medida = PartOverlap (scripts/truck/part_overlap.gd). Resultado: docs/capturas/pecas/medidas_t373.json (+ resumo no
## console). O relatorio legivel e docs/AUDITORIA_PECAS.md.
## Uso (raiz do projeto): godot --headless --path game -s res://tools_dev/audit_parts_t373.gd -- [--phase=static,matrix,random]
##   [--limit=N] (so as N primeiras pecas/montagens, para testar) [--combos=200] [--seed=373] [--only=id1,id2]
##   [--out=ABS.json]
##  - mounted: cada peca montada numa cabine (chata, ou a 1a onde cabe): faces no mesmo plano (z-fighting) da peca
##    ja esticada/encaixada e da peca com a lataria a menos de 1 mm.
##  - bodies: as pecas da carga/lateral/traseira (BODY_SLOTS) em cada carga (cabine chata; Canter no Canter): a matriz
##    usa so a 1a carga onde a peca cabe (base), e ha pecas que mudam de carga para carga (para-lama, saia, escapamento).
## Fase que nao roda fica com o resultado anterior do mesmo JSON (da para refazer so uma fase).

const Static := preload("res://tools_dev/audit_parts_t373_static.gd")
const CABS: Array = [["chata", ""], ["jac", ""], ["curta", ""], ["americana", ""], ["flat_wide", ""], ["flat_quad", ""],
	["canter", "canter"]]
const BODY_PREF: Array = ["base", "graneleira", "tarp", "dump", "tanker", "alubox", "leve", "longo", "pinkbox"]
const BODIES: Array = ["base", "leve", "longo", "graneleira", "alubox", "pinkbox", "tanker", "tarp", "dump", "canter"]
const BODY_SLOTS: Array = ["exhaust_stacks", "ladder", "side_skirts", "underglow", "fenders", "steps", "box_light_r",
	"box_light_l", "box_light_top", "box_light_rear", "rocket", "rear_bumper", "plate", "horn", "cargo_sign", "gate_r", "gate_l",
	"gate_rear", "dump_cover", "hubcaps"]
const FRONT_W: Array = ["front_bumper", "front_lip", "grille", "front_trim", "visor", "andon", "mirror_stay", "aux_lights", "plate_front", "roof_box"]
const BOX_W: Array = ["rear_bumper", "box_light_rear", "rear_paint", "plate", "gate_rear", "rocket", "box_light_top", "roof_paint", "cargo_sign", "dump_cover"]
const BOX_L: Array = ["side_skirts", "underglow", "mural", "box_light_r", "box_light_l", "gate_r", "gate_l", "fenders"]

var _phases: PackedStringArray = ["static", "matrix", "random"]
var _limit: int = 0
var _combos: int = 200
var _seed: int = 373
var _only: PackedStringArray = []
var _out: String = ""
var _catalog: AccessoryCatalog
var _parts: Array[PartDef] = []
var _by_id: Dictionary = {}
var _result: Dictionary = {"static_parts": {}, "static_models": {}, "same_geometry": [], "matrix": [], "random": [],
	"mounted": {}, "bodies": []}
var _jobs: Array = []                 # [{kind, body, cab, defs, tag}]
var _job: Dictionary = {}
var _wait: int = 0
var _truck: TruckNode
var _truck_key: String = ""
var _solids: Dictionary = {}          # chave do estado da lataria -> PartOverlap.Solid
var _t0: int = 0
var _tm: Dictionary = {"truck": 0, "loadout": 0, "solid": 0, "against": 0, "pairs": 0}


func _initialize() -> void:
	_t0 = Time.get_ticks_msec()
	for a in OS.get_cmdline_user_args():
		var v: String = a.get_slice("=", 1)
		if a.begins_with("--phase="):
			_phases = v.split(",", false)
		elif a.begins_with("--limit="):
			_limit = int(v)
		elif a.begins_with("--combos="):
			_combos = int(v)
		elif a.begins_with("--seed="):
			_seed = int(v)
		elif a.begins_with("--only="):
			_only = v.split(",", false)
		elif a.begins_with("--out="):
			_out = v
	if _out == "":
		_out = ProjectSettings.globalize_path("res://").path_join("../docs/capturas/pecas/medidas_t373.json").simplify_path()
	DirAccess.make_dir_recursive_absolute(_out.get_base_dir())
	if FileAccess.file_exists(_out):                 # fases que nao rodam agora ficam com o resultado anterior
		var old: Variant = JSON.parse_string(FileAccess.get_file_as_string(_out))
		if old is Dictionary:
			for k in _result:
				if (old as Dictionary).has(k):
					_result[k] = old[k]
	for ph in [["static", ["static_parts", "static_models", "same_geometry"]], ["matrix", ["matrix"]], ["random", ["random"]],
			["mounted", ["mounted"]], ["bodies", ["bodies"]]]:
		if ph[0] in _phases:
			for k in ph[1]:
				_result[k] = {} if k in ["static_parts", "static_models", "mounted"] else []
	_catalog = AccessoryCatalog.get_instance()
	_parts = Static.load_parts()
	for d in _parts:
		_by_id[String(d.id)] = d
	if "static" in _phases:
		_result["static_parts"] = Static.audit_parts(_parts, _catalog)
		_result["static_models"] = Static.audit_models(_catalog)
		_result["same_geometry"] = Static.same_geometry(_result["static_models"])
		print("T373 static: %d pecas, %d modelos (%.1f s)" % [_parts.size(), (_result["static_models"] as Dictionary).size(), _secs()])
	if "matrix" in _phases:
		_make_matrix_jobs()
	if "random" in _phases:
		_make_random_jobs()
	if "mounted" in _phases:
		_make_mounted_jobs()
	if "bodies" in _phases:
		_make_body_jobs()
	print("T373 jobs: %d" % _jobs.size())


func _secs() -> float:
	return (Time.get_ticks_msec() - _t0) / 1000.0


func _active_parts() -> Array[PartDef]:
	var out: Array[PartDef] = []
	for d in _parts:
		if RetiredParts.has(String(d.id)):
			continue
		if not _only.is_empty() and not String(d.id) in _only:
			continue
		out.append(d)
	if _limit > 0 and out.size() > _limit:
		out = out.slice(0, _limit)
	return out


func _make_matrix_jobs() -> void:
	var list: Array = []
	for cb in CABS:
		for d in _active_parts():
			var body: String = String(cb[1])
			if body == "":
				for b in BODY_PREF:
					if PartRules.fits(d, String(b), String(cb[0])):
						body = String(b)
						break
			if body == "" or not PartRules.fits(d, body, String(cb[0])):
				_result["matrix"].append({"part": String(d.id), "cab": String(cb[0]), "body": "", "verdict": "nao_cabe",
					"reason": PartRules.reason_key(d, "base", String(cb[0]))})
				continue
			var defs: Array[PartDef] = [d]
			list.append({"kind": "matrix", "body": body, "cab": String(cb[0]), "defs": defs, "tag": String(d.id)})
	list.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["body"] + a["cab"] < b["body"] + b["cab"])
	_jobs.append_array(list)


func _make_body_jobs() -> void:
	var list: Array = []
	for d in _active_parts():
		if not String(d.slot) in BODY_SLOTS:
			continue
		for b in BODIES:
			var cab: String = "canter" if b == "canter" else "chata"
			if b == "base" or not PartRules.fits(d, String(b), cab):
				continue                                   # (base/chata ja esta na matriz)
			var defs: Array[PartDef] = [d]
			list.append({"kind": "bodies", "body": String(b), "cab": cab, "defs": defs, "tag": String(d.id)})
	list.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["body"] + a["cab"] < b["body"] + b["cab"])
	_jobs.append_array(list)


func _make_mounted_jobs() -> void:
	var list: Array = []
	for d in _active_parts():
		for cb in CABS:
			var body: String = String(cb[1])
			if body == "":
				for b in BODY_PREF:
					if PartRules.fits(d, String(b), String(cb[0])):
						body = String(b)
						break
			if body != "" and PartRules.fits(d, body, String(cb[0])):
				var defs: Array[PartDef] = [d]
				list.append({"kind": "mounted", "body": body, "cab": String(cb[0]), "defs": defs, "tag": String(d.id)})
				break
	list.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["body"] + a["cab"] < b["body"] + b["cab"])
	_jobs.append_array(list)


## Z-fighting da peca montada: faces dela no mesmo plano (materiais diferentes / repetidas) e faces dela coladas na
## lataria (a menos de MeshAudit.PLANE_EPS, mesma frente).
func _measure_mounted(job: Dictionary) -> void:
	var d: PartDef = job["defs"][0]
	var id: String = String(d.id)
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
			list.append_array(MeshAudit.tris(m.mesh, PartFit.rel_xform(m, model)))
	var own: Dictionary = MeshAudit.coplanar(list)
	var box: AABB = AABB()
	for i in list.size():
		box = AABB(list[i][0], Vector3.ZERO) if i == 0 else box.expand(list[i][0])
		box = box.expand(list[i][1]).expand(list[i][2])
	var near: PackedVector3Array = PartOverlap.near_faces(_truck_solid(), box.grow(0.002))
	var both: Array = list.duplicate()
	for i in range(0, near.size() - 2, 3):
		both.append([near[i], near[i + 1], near[i + 2], Vector3.ZERO, "lataria", -1])
	var all: Dictionary = MeshAudit.coplanar(both)
	var with_body: int = 0
	for k in all["by_mat"]:
		if String(k).contains("lataria") and String(k) != "lataria x lataria":
			with_body += int(all["by_mat"][k])
	var w: Dictionary = MeshAudit.winding(list)
	_result["mounted"][id] = {"cab": job["cab"], "body": job["body"], "tris": list.size(), "zfight": own["mixed"],
		"dup_faces": own["same"], "zfight_body": with_body, "flipped": w["flipped"], "by_mat": own["by_mat"],
		"where": _box_txt(own["where"])}


func _slots() -> Array:
	var nav: Script = load("res://scripts/ui/garage_deco_nav.gd")      # (usa autoload: carregar em tempo de execucao)
	var out: Array = []
	for area in nav.get_script_constant_map().get("AREAS", []):
		out.append_array(area[1])
	return out


func _make_random_jobs() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = _seed
	var by_slot: Dictionary = {}
	for d in _parts:
		if RetiredParts.has(String(d.id)):
			continue
		if not by_slot.has(String(d.slot)):
			by_slot[String(d.slot)] = []
		(by_slot[String(d.slot)] as Array).append(d)
	var slots: Array = _slots()
	if slots.is_empty():
		slots = by_slot.keys()
		slots.sort()
	var list: Array = []
	var n: int = _combos if _limit <= 0 else mini(_combos, _limit)
	for i in n:
		var body: String = String(BODIES[rng.randi_range(0, BODIES.size() - 1)])
		var cab: String = "canter" if body == "canter" else String(CabCatalog.IDS[rng.randi_range(0, CabCatalog.IDS.size() - 1)])
		var installed: Dictionary = {}
		var order: Array = slots.duplicate()
		for k in range(order.size() - 1, 0, -1):            # embaralha com o mesmo rng (deterministico)
			var j: int = rng.randi_range(0, k)
			var tmp: Variant = order[k]
			order[k] = order[j]
			order[j] = tmp
		for slot in order:
			if rng.randf() > 0.8 or not by_slot.has(String(slot)):
				continue
			var cands: Array = (by_slot[String(slot)] as Array).filter(
					func(d: PartDef) -> bool: return PartRules.fits(d, body, cab, installed))
			if cands.is_empty():
				continue
			var pick: PartDef = cands[rng.randi_range(0, cands.size() - 1)]
			installed[String(slot)] = String(pick.id)
			PartRules.drop_conflicts(installed, String(slot))
		PartRules.drop_dependents(installed, body, cab)
		var defs: Array[PartDef] = []
		for s in installed:
			defs.append(_by_id[installed[s]])
		list.append({"kind": "random", "body": body, "cab": cab, "defs": defs, "tag": "combo_%03d" % i})
	list.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["body"] + a["cab"] + a["tag"] < b["body"] + b["cab"] + b["tag"])
	_jobs.append_array(list)


func _process(_dt: float) -> bool:
	if _job.is_empty():
		if _jobs.is_empty():
			_finish()
			return true
		_job = _jobs.pop_front()
		var key: String = "%s:%s" % [_job["body"], _job["cab"]]
		if key != _truck_key:
			if _truck != null:
				_truck.get_parent().remove_child(_truck)
				_truck.free()
			_solids.clear()
			var tt: int = Time.get_ticks_usec()
			_truck = TruckNode.new()
			_truck.body_kind = String(_job["body"])
			_truck.cab_kind = String(_job["cab"])
			_truck.chrome_mode = "day"
			root.add_child(_truck)
			_truck_key = key
			_tm["truck"] += Time.get_ticks_usec() - tt
		var tl: int = Time.get_ticks_usec()
		_truck.apply_loadout(_job["defs"], {})
		_tm["loadout"] += Time.get_ticks_usec() - tl
		_wait = 1
		return false
	if _wait > 0:                                  # 1 quadro: as pecas antigas saem da arvore (queue_free)
		_wait -= 1
		return false
	if _job["kind"] == "mounted":
		_measure_mounted(_job)
	else:
		_measure(_job)
	_job = {}
	var left: int = _jobs.size()
	if left % 100 == 0:
		print("T373 faltam %d (%.0f s)" % [left, _secs()])
	return false


static func _is_part(n: Node) -> bool:      # T-381: os suportes do para-choque traseiro (RB_MOUNT) contam como da peca
	return String(n.name).begins_with("acc_") or String(n.name) == RearFit.NODE


func _truck_solid() -> PartOverlap.Solid:
	var key: String = "%s|%s|%s|%s|%s|%s" % [_truck_key, _truck.get("_mirror_sides"), _truck.get("_fender_on"),
		_rear_sig(), PartSnap.hide_boxes(_truck.model), _truck.get("_stack_on")]   # T-381: suporte escondido pela peca encostada
	if not _solids.has(key):
		var ts: int = Time.get_ticks_usec()
		_solids[key] = PartOverlap.make_solid(PartOverlap.faces_of([_truck.model], _truck.model, _is_part))
		PartOverlap.near_faces(_solids[key], AABB(Vector3.ZERO, Vector3.ONE * 0.01))   # (monta a grade aqui: conta no tempo do solido)
		_tm["solid"] += Time.get_ticks_usec() - ts
	return _solids[key]


func _rear_sig() -> String:
	var rp: Node3D = RearFit.part_node(_truck.model)
	return String(rp.name) if rp != null else "-"


func _measure(job: Dictionary) -> void:
	var model: Node3D = _truck.model
	var data: Dictionary = _truck.sockets_data()
	var solid: PartOverlap.Solid = _truck_solid()
	var faces_by: Dictionary = {}
	var part_solids: Dictionary = {}
	var recs: Array = []
	for d in job["defs"]:
		var id: String = String(d.id)
		var nodes: Array[Node3D] = _truck.part_nodes(id)
		var fn: Array = nodes.duplicate()
		if String(d.slot) == "rear_bumper" and model.get_node_or_null(RearFit.NODE) != null:
			fn.append(model.get_node(RearFit.NODE))
		var f: PackedVector3Array = PartOverlap.faces_of(fn, model)
		var rec: Dictionary = {"part": id, "slot": String(d.slot), "cab": job["cab"], "body": job["body"], "tag": job["tag"]}
		if nodes.is_empty() or f.is_empty():
			rec["verdict"] = "nao_montou" if nodes.is_empty() else "sem_malha"
			recs.append(rec)
			continue
		faces_by[id] = f
		var t1: int = Time.get_ticks_usec()
		var ps: PartOverlap.Solid = PartOverlap.make_solid(f)
		part_solids[id] = ps
		var r: Dictionary = PartOverlap.against(f, solid, ps, job["kind"] != "random")
		_tm["against"] += Time.get_ticks_usec() - t1
		var box: AABB = PartOverlap.box_of(f)
		var wheel: bool = TruckWheels.is_wheel_part(_catalog.entry(d.accessory_id))
		rec.merge({"verdict": r["verdict"], "severity": r["severity"], "rev": r["rev_edges"], "rev_inside": r["rev_inside"], "rev_depth": snappedf(float(r["rev_depth"]), 0.001), "cross_deep": r["cross_deep"], "depth": snappedf(float(r["depth_max"]), 0.001), "inside": r["inside"],
			"n": r["n"], "cross": r["cross_edges"], "cross_depth": snappedf(float(r["cross_depth"]), 0.001),
			"gap": snappedf(float(r["gap"]), 0.001) if float(r["gap"]) < INF else -1.0,
			"where": _box_txt(r["sunk_box"] if int(r["inside"]) > 0 else r["cross_where"]),
			"box": _box_txt(box), "zones": PartOverlap.zone_hits(data, String(d.slot), f, wheel), "ratio": _ratio(data, String(d.slot), box)})
		recs.append(rec)
	if job["kind"] == "random":
		var pairs: Array = []
		var ids: Array = faces_by.keys()
		var solids: Dictionary = part_solids
		var t2: int = Time.get_ticks_usec()
		for i in ids.size():
			for j in range(i + 1, ids.size()):
				var a: PackedVector3Array = faces_by[ids[i]]
				var b: PackedVector3Array = faces_by[ids[j]]
				if not PartOverlap.box_of(a).grow(PartOverlap.CONTACT).intersects(PartOverlap.box_of(b)):
					continue
				if not solids.has(ids[i]):
					solids[ids[i]] = PartOverlap.make_solid(a)
				if not solids.has(ids[j]):
					solids[ids[j]] = PartOverlap.make_solid(b)
				var r2: Dictionary = PartOverlap.pair(a, b, solids[ids[i]], solids[ids[j]])
				if r2["verdict"] in ["enterrada", "encosta", "cruza"]:
					pairs.append({"a": ids[i], "b": ids[j], "verdict": r2["verdict"], "severity": r2["severity"],
						"depth": snappedf(maxf(float(r2["depth_max"]), float(r2["cross_depth"])), 0.001),
						"inside": r2["inside"], "cross": r2["cross_edges"], "cross_deep": r2["cross_deep"], "where": _box_txt(r2["where"])})
		_tm["pairs"] += Time.get_ticks_usec() - t2
		_result["random"].append({"tag": job["tag"], "body": job["body"], "cab": job["cab"], "parts": recs, "pairs": pairs})
	elif job["kind"] == "bodies":
		_result["bodies"].append_array(recs)
	else:
		_result["matrix"].append_array(recs)


## Largura (ou comprimento) da peca / a da cabine ou da carga (tamanho certo do encaixe).
func _ratio(data: Dictionary, slot: String, box: AABB) -> float:
	var m: Dictionary = data.get("measure", {})
	var cab: Dictionary = m.get("cab", {})
	var bx: Dictionary = m.get("box", {})
	if slot in FRONT_W and cab.has("half_w"):
		return snappedf(box.size.x / (2.0 * float(cab["half_w"])), 0.01)
	if slot in BOX_W and bx.has("half_w"):
		return snappedf(box.size.x / (2.0 * float(bx["half_w"])), 0.01)
	if slot in BOX_L and bx.has("front_z"):
		return snappedf(box.size.z / absf(float(bx["rear_z"]) - float(bx["front_z"])), 0.01)
	return -1.0


static func _box_txt(b: AABB) -> String:
	if b.size == Vector3.ZERO and b.position == Vector3.ZERO:
		return ""
	return "(%.2f,%.2f,%.2f)-(%.2f,%.2f,%.2f)" % [b.position.x, b.position.y, b.position.z, b.end.x, b.end.y, b.end.z]


func _finish() -> void:
	if _truck != null:
		_truck.get_parent().remove_child(_truck)
		_truck.free()
	var f := FileAccess.open(_out, FileAccess.WRITE)
	f.store_string(JSON.stringify(_result, " ", false))
	f.close()
	var count: Dictionary = {}
	for r in _result["matrix"]:
		count[r["verdict"]] = int(count.get(r["verdict"], 0)) + 1
	var pv: Dictionary = {}
	for c in _result["random"]:
		for p in c["pairs"]:
			pv[p["verdict"]] = int(pv.get(p["verdict"], 0)) + 1
	print("T373 matriz: %s" % [count])
	print("T373 aleatorias: %d montagens, pares %s" % [(_result["random"] as Array).size(), pv])
	print("T373 gravado %s (%.0f s)" % [_out, _secs()])
	var tms: Dictionary = {}
	for k in _tm:
		tms[k] = snappedf(_tm[k] / 1e6, 0.1)
	print("T373 tempos (s): %s" % [tms])
