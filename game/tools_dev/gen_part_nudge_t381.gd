extends SceneTree
## T-381 (auditoria das pecas, parte 2): mede e grava a tabela do PartNudge (res://assets/vehicles/dekotora/truck/
## part_nudge.json). Sem tela. Para cada caminhao (10 cargas x 6 cabines + Canter, so onde a loja deixa) e cada peca da
## lista, monta a peca SEM ajuste (PartNudge.disabled) pelo jogo de verdade (TruckNode.apply_loadout) e mede com
## PartOverlap. Peca certa (ok/encosta, fora das zonas protegidas): nada. Por no montado (lado R, L...):
##  - solta (folga > 2 cm): anda ate o ponto da lataria mais perto, parando a END_GAP dele;
##  - enterrada (2 a MAX_PUSH): sai pelo primeiro eixo da regra do encaixe (AXES) que deixa a peca encostando sem entrar
##    (busca de 5 em 5 mm e depois de 1 em 1 mm).
## O ajuste so entra na tabela se a peca inteira (todos os nos ja ajustados) fica ok/encosta e sem zona protegida.
## Uso (raiz do projeto): godot --headless --path game -s res://tools_dev/gen_part_nudge_t381.gd -- [--parts=id1,id2]
##   [--models=stem1,stem2] [--dry] (so imprime) [--merge] (mantem o que ja esta na tabela para as outras pecas/modelos)

const BODIES: Array = ["base", "leve", "longo", "graneleira", "alubox", "pinkbox", "tanker", "tarp", "dump"]
const CABS: Array = ["chata", "jac", "curta", "americana", "flat_wide", "flat_quad"]
const DEFAULT_PARTS: Array = ["stack_j_amber", "stack_neon_twin", "stack_side_triple", "skirt_chrome_rails",
	"aux_cannon", "aux_led_bar", "aux_round_lamps_pair", "aux_square_pair", "aux_twin_round",
	"boxlight_block_l", "boxlight_block_r", "boxlight_bulb_l", "boxlight_bulb_r", "boxlight_dash_l", "boxlight_dash_r",
	"boxlight_neon_l", "boxlight_neon_r", "dump_tarp_roll", "boxlight_block_rear", "boxlight_bulb_rear",
	"boxlight_dash_rear", "boxlight_neon_rear", "boxlight_block_top", "boxlight_bulb_top", "boxlight_dash_top",
	"boxlight_neon_top"]
## encaixe (slot) -> eixos para tirar a peca de dentro, em ordem de preferencia ("out" = para fora do lado da peca)
const AXES: Dictionary = {
	"exhaust_stacks": [],              # (preso no poste da quina da carga, 2-3 cm: aceito, AUDITORIA_PECAS Parte 2)
	"aux_lights": ["-z", "+y", "-y"],
	"box_light_r": ["out"], "box_light_l": ["out"], "box_light_rear": ["+z"], "box_light_top": ["+y"],
	"side_skirts": ["out", "-y"],
	"dump_cover": ["+y"],
}
const END_GAP: float = 0.002       # m: a peca solta para a isto da lataria
const MAX_PUSH: float = 0.06       # m: mais que isto para sair nao e ajuste fino (fica de fora)

var _jobs: Array = []
var _job: Dictionary = {}
var _wait: int = 0
var _t: TruckNode
var _key: String = ""
var _dry: bool = false
var _merge: bool = false
var _out: Dictionary = {}
var _log: Array = []
var _solids: Dictionary = {}


func _initialize() -> void:
	var parts: Array = DEFAULT_PARTS.duplicate()
	var models: PackedStringArray = []
	for a in OS.get_cmdline_user_args():
		var v: String = a.get_slice("=", 1)
		if a.begins_with("--parts="):
			parts = Array(v.split(",", false))
		elif a.begins_with("--models="):
			models = v.split(",", false)
		elif a == "--dry":
			_dry = true
		elif a == "--merge":
			_merge = true
	PartNudge.disabled = true
	if _merge:
		_out = PartNudge.table().duplicate(true)
		for stem in _out.keys():                       # (as pecas que vao ser medidas agora saem e entram de novo)
			for id in parts:
				(_out[stem] as Dictionary).erase(id)
	var gs: Node = root.get_node("GameState")
	var combos: Array = []
	for b in BODIES:
		for c in CABS:
			combos.append([b, c])
	combos.append(["canter", "canter"])
	for bc in combos:
		var stem: String = TruckNode.model_path(String(bc[0]), String(bc[1])).get_file().get_basename()
		if not models.is_empty() and not stem in models:
			continue
		for id in parts:
			var d: PartDef = gs.part(String(id))
			if d == null or not PartRules.fits(d, String(bc[0]), String(bc[1])):
				continue
			_jobs.append({"body": bc[0], "cab": bc[1], "stem": stem, "def": d})
	print("T381N jobs: %d" % _jobs.size())


func _process(_dt: float) -> bool:
	if _job.is_empty():
		if _jobs.is_empty():
			_finish()
			return true
		_job = _jobs.pop_front()
		var k: String = "%s:%s" % [_job["body"], _job["cab"]]
		if k != _key:
			if _t != null:
				root.remove_child(_t)
				_t.free()
			_solids.clear()
			_t = TruckNode.new()
			_t.body_kind = String(_job["body"])
			_t.cab_kind = String(_job["cab"])
			_t.chrome_mode = "day"
			root.add_child(_t)
			_key = k
		var defs: Array[PartDef] = [_job["def"]]
		_t.apply_loadout(defs, {})
		_wait = 1
		return false
	if _wait > 0:
		_wait -= 1
		return false
	_measure()
	_job = {}
	return false


static func _is_part(n: Node) -> bool:
	return String(n.name).begins_with("acc_")


func _solid() -> PartOverlap.Solid:
	var sk: String = "%s|%s|%s|%s" % [_key, _t.get("_mirror_sides"), _t.get("_fender_on"), _t.get("_stack_on")]   # T-428
	if not _solids.has(sk):
		_solids[sk] = PartOverlap.make_solid(PartOverlap.faces_of([_t.model], _t.model, _is_part))
	return _solids[sk]


static func _shift(f: PackedVector3Array, d: Vector3) -> PackedVector3Array:
	var out := PackedVector3Array()
	out.resize(f.size())
	for i in f.size():
		out[i] = f[i] + d
	return out


static func good(r: Dictionary, zones: Array) -> bool:
	return String(r["verdict"]) in ["ok", "encosta"] and zones.is_empty()


func _measure() -> void:
	var d: PartDef = _job["def"]
	var id: String = String(d.id)
	var model: Node3D = _t.model
	var data: Dictionary = _t.sockets_data()
	var solid: PartOverlap.Solid = _solid()
	var nodes: Array[Node3D] = _t.part_nodes(id)
	var all: PackedVector3Array = PartOverlap.faces_of(nodes, model)
	if all.is_empty():
		return
	var r0: Dictionary = PartOverlap.against(all, solid)
	var z0: Array = PartOverlap.zone_hits(data, String(d.slot), all, false)
	if good(r0, z0):
		return
	var moves: Array = []
	for n in nodes:
		var f: PackedVector3Array = PartOverlap.faces_of([n], model)
		moves.append(_fix_node(f, solid, String(d.slot), data))
	var moved := PackedVector3Array()
	for i in nodes.size():
		moved.append_array(_shift(PartOverlap.faces_of([nodes[i]], model), moves[i]))
	var r1: Dictionary = PartOverlap.against(moved, solid)
	var z1: Array = PartOverlap.zone_hits(data, String(d.slot), moved, false)
	var line: String = "%s %s: antes %s %s (entra %.3f, folga %s) -> %s %s (entra %.3f, folga %s) %s" % [_job["stem"], id,
		r0["verdict"], r0["severity"], r0["depth_max"], _g(r0), r1["verdict"], r1["severity"], r1["depth_max"], _g(r1),
		moves]
	if good(r1, z1):
		var list: Array = []
		for m in moves:
			list.append([snappedf((m as Vector3).x, 0.0005), snappedf((m as Vector3).y, 0.0005), snappedf((m as Vector3).z, 0.0005)])
		if not _out.has(_job["stem"]):
			_out[_job["stem"]] = {}
		_out[_job["stem"]][id] = list
		_log.append("OK   " + line)
	else:
		_log.append("FICA " + line + (" zonas %s" % [z1] if not z1.is_empty() else ""))
	print(_log[-1])


static func _g(r: Dictionary) -> String:
	return "%.3f" % float(r["gap"]) if float(r["gap"]) < INF else "inf"


## Deslocamento de UM no (espaco do modelo) que deixa ele encostado sem entrar; ZERO se nao precisa ou nao achou.
func _fix_node(f: PackedVector3Array, solid: PartOverlap.Solid, slot: String, data: Dictionary) -> Vector3:
	var r: Dictionary = PartOverlap.against(f, solid)
	var z: Array = PartOverlap.zone_hits(data, slot, f, false)
	if good(r, z):
		return Vector3.ZERO
	if r["verdict"] == "solta":
		var pq: Array = closest_pair(f, solid)
		if pq.is_empty():
			return Vector3.ZERO
		var v: Vector3 = (pq[1] as Vector3) - (pq[0] as Vector3)
		if v.length() <= END_GAP or v.length() > PartNudge.MAX_NUDGE:
			return Vector3.ZERO
		return v * (1.0 - END_GAP / v.length())
	if r["verdict"] != "enterrada":
		return Vector3.ZERO
	var side: float = signf(PartOverlap.box_of(f).get_center().x)
	for ax in AXES.get(slot, ["-z", "+y", "out"]):
		var dir: Vector3 = _axis(String(ax), side)
		var found: float = -1.0
		var step: float = 0.005
		var dd: float = step
		while dd <= MAX_PUSH + 1e-6:                     # (modo rapido: so a peca entrando; a conferencia final e completa)
			var rr: Dictionary = PartOverlap.against(_shift(f, dir * dd), solid, null, false)
			if String(rr["verdict"]) in ["ok", "encosta"]:
				found = dd
				break
			dd += step
		if found < 0.0:
			continue
		var lo: float = found - step                     # (refina de 1 em 1 mm para tras)
		var best: float = found
		var k: float = found - 0.001
		while k > lo + 1e-6:
			var rr2: Dictionary = PartOverlap.against(_shift(f, dir * k), solid, null, false)
			if not String(rr2["verdict"]) in ["ok", "encosta"]:
				break
			best = k
			k -= 0.001
		var rf: Dictionary = PartOverlap.against(_shift(f, dir * best), solid)
		if String(rf["verdict"]) in ["ok", "encosta"]:
			return dir * best
	return Vector3.ZERO


static func _axis(ax: String, side: float) -> Vector3:
	match ax:
		"-z":
			return Vector3.FORWARD
		"+z":
			return Vector3.BACK
		"+y":
			return Vector3.UP
		"-y":
			return Vector3.DOWN
		"out":
			return Vector3(side if side != 0.0 else 1.0, 0.0, 0.0)
	return Vector3.UP


## [ponto da peca, ponto da lataria] mais perto um do outro (ate 10 cm), ou [] se nada perto.
static func closest_pair(f: PackedVector3Array, s: PartOverlap.Solid) -> Array:
	var best: float = INF
	var out: Array = []
	var near: PackedVector3Array = PartOverlap.near_faces(s, PartOverlap.box_of(f).grow(0.10))
	if near.is_empty():
		return out
	for p in PartOverlap.sample(f):
		for i in range(0, near.size() - 2, 3):
			var q: Vector3 = PartOverlap.closest_on_tri(p, near[i], near[i + 1], near[i + 2])
			var dist: float = p.distance_squared_to(q)
			if dist < best:
				best = dist
				out = [p, q]
	return out


func _finish() -> void:
	if _t != null:
		root.remove_child(_t)
		_t.free()
	var stems: Array = _out.keys()
	stems.sort()
	var sorted: Dictionary = {}
	for s in stems:
		var ids: Array = (_out[s] as Dictionary).keys()
		ids.sort()
		var inner: Dictionary = {}
		for i in ids:
			inner[i] = _out[s][i]
		if not inner.is_empty():
			sorted[s] = inner
	var n: int = 0
	for s in sorted:
		n += (sorted[s] as Dictionary).size()
	print("T381N ajustes: %d (pecas x caminhoes), ficam sem ajuste: %d" % [n, _log.filter(func(l: String) -> bool: return l.begins_with("FICA")).size()])
	if _dry:
		quit()
		return
	var path: String = ProjectSettings.globalize_path(PartNudge.TABLE)
	var fa := FileAccess.open(path, FileAccess.WRITE)
	fa.store_string(JSON.stringify({"version": 1, "tool": "tools_dev/gen_part_nudge_t381.gd", "nudge": sorted}, "  ", false) + "\n")
	fa.close()
	print("T381N gravado %s" % path)
	quit()
