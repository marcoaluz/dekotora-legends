extends TestCase
## T-428 (T-408 fatia 3a, opcao b do Marco): na cacamba com cabine chata, americana e HAYATE, o protetor perfurado do
## escapamento de fabrica (tubo `mesh_perf`, 2 aneis e a ponta cromada) sai quando ha escapamento alto da oficina
## (StackHide + `hide_parts` dos encaixes exhaust_stacks_r/l, medidos em blender/scripts/lib/t428_measure.py).
## Sem peca o protetor fica; na JAC e na curta nada muda (o escapamento alto fica na frente do protetor).
## O que ainda encosta (escapamentos dos chefes; J e chamine de protecao na americana) fica no KNOWN_COMBO do
## test_part_overlap_scene_t373 com o motivo (opcao c do Marco).

const IN_TREE := true
const T := preload("res://tests/test_part_overlap_scene_t373.gd")
const FLAT: Array[String] = ["chata", "americana", "flat_wide", "flat_quad"]
## pecas da loja que passam a caber (enterrada leve aceita: LEVE_OK = preso no poste da quina da carga)
const FIT: Dictionary = {"stack_neon_twin": ["chata", "americana", "flat_wide", "flat_quad"],
	"stack_j_amber": ["chata", "flat_wide", "flat_quad"]}


static func _perf_tris(t: TruckNode) -> int:
	var n: int = 0
	for mi in t.model.find_children("truck_mesh_perf", "MeshInstance3D", true, false):
		var m: Mesh = (mi as MeshInstance3D).mesh
		for si in m.get_surface_count():
			var idx: PackedInt32Array = m.surface_get_arrays(si)[Mesh.ARRAY_INDEX]
			for k in range(0, idx.size(), 3):
				if idx[k] != idx[k + 1] or idx[k] != idx[k + 2]:     # (triangulo degenerado = superficie vazia)
					n += 1
	return n


func test_hide_parts_only_on_flat_cabs() -> void:
	for cab in ["chata", "jac", "curta", "americana", "flat_wide", "flat_quad"]:
		var data: Dictionary = TruckSockets.for_model(TruckNode.model_path("dump", cab))
		for side in ["r", "l"]:
			var hp: Array = TruckSockets.socket(data, "exhaust_stacks_" + side).get("hide_parts", [])
			if cab in FLAT:
				var mats: Dictionary = {}
				for d in hp:
					mats[String(d["m"])] = int(mats.get(String(d["m"]), 0)) + 1
				check_eq([int(mats.get("truck_chrome", 0)), int(mats.get("truck_mesh_perf", 0)), hp.size()], [3, 1, 4],
						"%s %s: protetor, 2 aneis e ponta" % [cab, side])
			else:
				check(hp.is_empty(), "%s %s: sem protetor a esconder (escapamento na frente dele)" % [cab, side])


func test_guard_hides_with_stack_and_comes_back() -> void:
	var gs: Node = Engine.get_main_loop().root.get_node("GameState")
	for cab in ["chata", "jac"]:
		var t: TruckNode = T.make_truck("dump", cab)
		var before: int = _perf_tris(t)
		check(before > 0, "%s: protetor de fabrica aparece sem peca (%d triangulos)" % [cab, before])
		var defs: Array[PartDef] = [gs.part("stack_j_amber")]
		T.mount(t, defs)
		var with_part: int = _perf_tris(t)
		if cab == "chata":
			check_eq(with_part, 0, "chata: protetor some com o escapamento alto")
		else:
			check_eq(with_part, before, "jac: protetor fica (escapamento na frente dele)")
		T.unmount(t, defs)
		var none: Array[PartDef] = []
		t.apply_loadout(none, {})
		check_eq(_perf_tris(t), before, "%s: sem a peca o protetor volta inteiro" % cab)
		T.drop_truck(t)


func test_shop_stacks_fit_on_dump() -> void:
	var gs: Node = Engine.get_main_loop().root.get_node("GameState")
	for id in FIT:
		for cab in FIT[id]:
			var t: TruckNode = T.make_truck("dump", String(cab))
			var d: PartDef = gs.part(String(id))
			var defs: Array[PartDef] = [d]
			var f: PackedVector3Array = T.mount(t, defs)[String(id)]
			var r: Dictionary = PartOverlap.against(f, T.truck_solid(t))
			var why: String = T.judge(d, r, PartOverlap.zone_hits(t.sockets_data(), String(d.slot), f))
			check(why == "", "%s na cacamba/%s: %s" % [id, cab, why])
			T.unmount(t, defs)
			T.drop_truck(t)


## A lona da cacamba (dump_tarp_roll) com o escapamento alto: lona sem entrar na lataria e sem cruzar o escapamento.
func test_tarp_with_stack_unchanged() -> void:
	var gs: Node = Engine.get_main_loop().root.get_node("GameState")
	for cab in ["chata", "americana", "flat_wide"]:
		var t: TruckNode = T.make_truck("dump", cab)
		var defs: Array[PartDef] = [gs.part("dump_tarp_roll"), gs.part("stack_neon_twin")]
		var faces: Dictionary = T.mount(t, defs)
		var solid: PartOverlap.Solid = T.truck_solid(t)
		var tarp: PackedVector3Array = faces["dump_tarp_roll"]
		var r: Dictionary = PartOverlap.against(tarp, solid)
		check(String(r["verdict"]) in ["ok", "encosta"], "%s: lona %s (entra %.3f)" % [cab, r["verdict"], r["depth_max"]])
		var p: Dictionary = PartOverlap.pair(tarp, faces["stack_neon_twin"])
		check(String(p.get("verdict", "")) != "enterrada", "%s: lona x escapamento %s" % [cab, p.get("verdict", "")])
		T.unmount(t, defs)
		T.drop_truck(t)
