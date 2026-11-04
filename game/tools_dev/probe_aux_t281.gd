extends SceneTree
## T-281: sonda dos farois auxiliares em todos os para-choques da frente (sem tela).
##   godot --headless --path game -s res://tools_dev/probe_aux_t281.gd -- [--stems=base_jac,canter] [--bumpers=fb_basic,...]
##       [--aux=aux_round_lamps_pair|all] [--lip=ID|all] [--map] [--verbose] [--strict]
## Para cada cabine (bau medio + Canter) x para-choque instalado (o de fabrica = "sem"): monta o caminhao como o jogo
## (TruckNode.apply_loadout), confere se o farol MONTOU, em que modo (frente / embaixo / em cima / aba), onde, e roda a
## conferencia FrontFit.problems (encosta sem entrar, fora das zonas protegidas). `--map` desenha a grade da frente medida
## (. vao, # estrutura, * luz da peca, - linha do teto permitido). Linha final: PROBE_AUX_T281 ok=N falhou=M.

const STEMS: Array[String] = ["base_chata", "base_jac", "base_curta", "base_americana", "base_flat_wide", "base_flat_quad", "canter"]
const AUXES: Array[String] = ["aux_round_lamps_pair", "aux_square_pair", "aux_twin_round", "aux_led_bar", "aux_cannon"]
const LIPS: Array[String] = ["bumper_extension_lip", "lip_checker_step", "lip_neon_splitter", "lip_led_wing", "lip_gold_bar"]

var _stems: Array[String] = []
var _bumpers: Array[String] = []
var _aux: String = "aux_round_lamps_pair"
var _auxes: Array[String] = []
var _lips: Array[String] = [""]
var _map: bool = false
var _verbose: bool = false
var _strict: bool = false
var _jobs: Array = []
var _ok: int = 0
var _bad: int = 0
var _modes: Dictionary = {}
var _frame: int = 0


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--stems="):
			_stems.assign(a.get_slice("=", 1).split(",", false))
		elif a.begins_with("--bumpers="):
			_bumpers.assign(a.get_slice("=", 1).split(",", false))
		elif a.begins_with("--aux="):
			var v: String = a.get_slice("=", 1)
			if v == "all":
				_auxes = AUXES.duplicate()
			else:
				_auxes.assign(v.split(",", false))
		elif a.begins_with("--lip="):
			var w: String = a.get_slice("=", 1)
			_lips = LIPS.duplicate() if w == "all" else Array(w.split(",", false), TYPE_STRING, "", null)
		elif a == "--map":
			_map = true
		elif a == "--verbose":
			_verbose = true
		elif a == "--strict":                     # (recusa da regra conta como falha)
			_strict = true
	if _stems.is_empty():
		_stems = STEMS.duplicate()
	if _bumpers.is_empty():
		_bumpers = all_bumpers()
	if _auxes.is_empty():
		_auxes = [_aux]
	for s in _stems:
		for b in _bumpers:
			for x in _auxes:
				for l in _lips:
					_jobs.append([s, b, x, l])


## Os 18 para-choques da frente que estao na loja (PartDef ids) + "sem" (o de fabrica).
static func all_bumpers() -> Array[String]:
	var out: Array[String] = ["sem"]
	for f in DirAccess.get_files_at("res://data/parts"):
		if not f.trim_suffix(".remap").ends_with(".tres"):
			continue
		var d: PartDef = load("res://data/parts/" + f.trim_suffix(".remap")) as PartDef
		if d != null and String(d.slot) == "front_bumper" and not RetiredParts.has(String(d.id)):
			out.append(String(d.id))
	return out


func _process(_dt: float) -> bool:
	_frame += 1
	if _jobs.is_empty():
		print("PROBE_AUX_T281 ok=%d falhou=%d modos=%s" % [_ok, _bad, str(_modes)])
		quit(0 if _bad == 0 else 1)
		return true
	var j: Array = _jobs.pop_front()
	_aux = String(j[2])
	_run(String(j[0]), String(j[1]), String(j[3]))
	return false


func _run(stem: String, bumper: String, lip: String = "") -> void:
	var body: String = "canter" if stem == "canter" else stem.get_slice("_", 0)
	var cab: String = "canter" if stem == "canter" else stem.substr(stem.find("_") + 1)
	var gs: Node = root.get_node("GameState")
	var t := TruckNode.new()
	t.body_kind = body
	t.cab_kind = cab
	root.add_child(t)
	var defs: Array[PartDef] = []
	if bumper != "sem":
		defs.append(gs.part(bumper))
	if lip != "":
		defs.append(gs.part(lip))
	defs.append(gs.part(_aux))
	t.apply_loadout(defs, {})
	var data: Dictionary = TruckSockets.for_model(TruckNode.model_path(body, cab))
	var inst: Dictionary = {"aux_lights": _aux}
	if lip != "":
		inst["front_lip"] = lip
	if bumper != "sem":
		inst["front_bumper"] = bumper
	var rule: String = PartRules.reason_key(gs.part(_aux), body, cab, inst)
	var node: Node3D = null
	var sock: Node = t.model.find_child("SOCKET_aux_lights", true, false)
	if sock != null:
		for c in sock.get_children():
			if c is Node3D and not c.is_queued_for_deletion():
				node = c
	var mounted: bool = node != null and bool(node.get_meta("front_ok", false))
	var mode: String = String(node.get_meta("aux_mode", "face")) if mounted else "-"
	var probs: Array[String] = []
	if mounted:
		probs = FrontFit.problems(t.model, data, AccessoryCatalog.get_instance().entry(_aux), node)
	# (coerente: montou sem problema e a regra deixa, ou a regra recusa com motivo; T-281: so a extensao no para-choque de
	#  fabrica das planas/Canter recusa)
	var good: bool = (mounted and probs.is_empty() and rule == "") or (rule != "" and not _strict)
	if good:
		_ok += 1
	else:
		_bad += 1
	_modes[mode] = int(_modes.get(mode, 0)) + 1
	print("%-15s %-18s %-20s %-18s %-5s modo=%-6s regra=%-20s %s" % [stem, bumper, _aux, lip, "OK" if good else "FALHA", mode,
			rule if rule != "" else "cabe", "" if probs.is_empty() else str(probs)])
	if _verbose and mounted:
		print("    spot=", node.get_meta("aux_spot", {}))
	if _map:
		_print_map(BumperFace.of_model(t.model, data), FrontShape.aux_cap(data))
	root.remove_child(t)
	t.free()


static func _print_map(f: Dictionary, cap: float) -> void:
	if f.is_empty():
		print("    (sem frente medida)")
		return
	var nx: int = int(f["nx"])
	var ny: int = int(f["ny"])
	var step: int = maxi(1, nx / 60)
	for j in range(ny, -1, -1):
		var y: float = BumperFace.yj(f, j)
		var line: String = "    %5.2f " % y
		for i in range(0, nx + 1, step):
			var z: float = BumperFace.zat(f, i, j)
			var ch: String = "." if is_nan(z) else ("*" if BumperFace.lit_at(f, i, j) else "#")
			line += ch
		if absf(y - cap) < BumperFace.DY * 0.5:
			line += "  <- teto permitido"
		print(line)
