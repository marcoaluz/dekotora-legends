extends TestCase
## T-272 etapa 6 (traseira; docx do Marco, imagem 10 + texto; P8, P12): para-choque traseiro de fabrica e comprados
## ENCOSTADOS no caminhao (topo no fundo da carga, longarina/suportes ate a peca), sem placa de fabrica (P8), placas
## compraveis na frente e atras (molduras com LED/luz) e contorno de LED da porta de tras (P12).

const IN_TREE := true
const BODIES: Array[String] = ["leve", "base", "longo", "graneleira", "canter", "alubox", "tarp", "pinkbox", "tanker", "dump"]
const PLATES: Array[String] = ["plate_chrome_front", "plate_led_front", "plate_bulbs_front", "plate_wing_front",
	"rear_plate_custom", "plate_led_rear", "plate_bulbs_rear", "plate_wing_rear"]
const REAR_LED: Array[String] = ["boxlight_dash_rear", "boxlight_bulb_rear", "boxlight_block_rear", "boxlight_neon_rear"]
const OPEN: Array[String] = ["graneleira", "tarp", "tanker", "dump"]


func _stems() -> Array[String]:
	var out: Array[String] = []
	for body in BODIES:
		for cab in (["canter"] if body == "canter" else Array(CabCatalog.IDS)):
			out.append("canter" if body == "canter" else "%s_%s" % [body, cab])
	return out


func _model(stem: String) -> Array:
	var data: Dictionary = TruckSockets.for_model("dekotora_truck_" + stem + ".glb")
	var m: Node3D = PartFit.load_model(TruckNode.MODEL_DIR + "dekotora_truck_" + stem + ".glb", String(data["body"]), String(data["cab"]))
	return [m, data]


func _truck(body: String, cab: String, ids: Array) -> TruckNode:
	var t := TruckNode.new()
	t.body_kind = body
	t.cab_kind = cab
	Engine.get_main_loop().root.add_child(t)
	var defs: Array[PartDef] = []
	for id in ids:
		defs.append(TruckConfig.part_def(String(id)))
	t.apply_loadout(defs)
	return t


# ---------------------------------------------------------------- medida (encaixes)

func test_rear_measured_in_every_truck() -> void:
	for stem in _stems():
		var data: Dictionary = TruckSockets.for_model("dekotora_truck_" + stem + ".glb")
		var rb: Dictionary = TruckSockets.socket(data, "rear_bumper")
		var r: Dictionary = rb.get("rear", {})
		check(not r.is_empty(), "%s: traseira medida (rear_bumper.rear)" % stem)
		if r.is_empty():
			continue
		var top: float = float(rb["anchor"][1])
		check(top <= float(r["sill_y"]) and top >= float(r["sill_y"]) - 0.03, "%s: topo da peca encostado no fundo da carga (%.3f / %.3f)" % [stem, top, float(r["sill_y"])])
		check_eq((r["rails"] as Dictionary).size(), 2, "%s: as 2 longarinas achadas" % stem)
		check(not (r["hide_parts"] as Array).is_empty(), "%s: conjunto de fabrica que some com a peca" % stem)
		for k in ["plate_front", "plate_rear"]:
			check(TruckSockets.socket(data, k).has("anchor"), "%s: encaixe %s" % [stem, k])
		var body: String = String(data["body"])
		check_eq(TruckSockets.socket(data, "box_light_rear").has("strips"), not body in OPEN or body != "tanker",   # T-283 (D4)
				"%s: contorno da porta no bau fechado e nas cargas abertas (menos o tanque)" % stem)


# ---------------------------------------------------------------- para-choque encostado

func test_bought_bumper_touches_cargo_and_rails_reach_it() -> void:
	for row in [["base", "chata"], ["leve", "jac"], ["canter", ""], ["alubox", "flat_wide"], ["dump", "americana"], ["tanker", "chata"]]:
		for id in ["rb_torpedo", "rb_basic"]:
			var t: TruckNode = _truck(String(row[0]), String(row[1]), [id])
			var data: Dictionary = TruckSockets.for_model(TruckNode.model_path(t.body_kind, t.cab_kind))
			var r: Dictionary = RearFit.rear(data)
			var part: Node3D = RearFit.part_node(t.model)
			check(part != null, "%s %s: montou" % [row, id])
			if part == null:
				t.free()
				continue
			var pb: AABB = PartFit.aabb_in(part, t.model)
			check(float(r["sill_y"]) - pb.end.y <= 0.03 and pb.end.y <= float(r["sill_y"]) + 0.005,
					"%s %s: topo no fundo da carga (%.3f / %.3f)" % [row, id, pb.end.y, float(r["sill_y"])])
			var need: int = 0
			for k in r["rails"]:
				if not bool(r["rails"][k].get("touch", false)) and pb.position.z - float(r["rails"][k]["z"]) > RearFit.RAIL_GAP:
					need += 1
			var mount: Node = t.model.find_child(RearFit.NODE, true, false)
			var n: int = 0 if mount == null else mount.get_child_count()
			check(n >= need, "%s %s: longarina continua ate a peca nos %d lados (%d suportes)" % [row, id, need, n])
			if mount != null:
				for b in mount.get_children():
					var bb: AABB = PlateSpot.rel_transform(b, t.model) * ((b as MeshInstance3D).mesh.get_aabb())
					check(absf(bb.end.z - pb.position.z) <= 0.01, "%s %s: suporte encosta na frente da peca" % [row, id])
			t.free()


func test_stock_bumper_braced_and_hidden_under_part() -> void:
	var t: TruckNode = _truck("base", "chata", [])
	var mount: Node = t.model.find_child(RearFit.NODE, true, false)
	check(mount != null and mount.get_child_count() == 4, "medio de fabrica: barra solta ganha longarina + chapa dos 2 lados")
	t.apply_loadout([TruckConfig.part_def("rb_target")] as Array[PartDef])
	var data: Dictionary = TruckSockets.for_model(TruckNode.model_path("base", "chata"))
	var boxes: Array[AABB] = []
	var mats: Array[String] = []
	RearFit.add_hidden(data, true, boxes, mats)
	var left: int = _inside(t, boxes, mats)
	check_eq(left, 0, "com a peca o para-choque de fabrica some")
	t.apply_loadout([] as Array[PartDef])
	mount = t.model.find_child(RearFit.NODE, true, false)
	check(mount != null and mount.get_child_count() == 4, "tirou a peca: de fabrica volta com os suportes")
	t.free()


## Triangulos do caminhao (sem pecas e LODs) com os 3 vertices dentro de uma caixa (do material dela; FrameFit.boxes_for).
func _inside(t: TruckNode, all_boxes: Array[AABB], mats: Array[String]) -> int:
	var n: int = 0
	for mi in t.model.find_children("*", "MeshInstance3D", true, false):
		var m: MeshInstance3D = mi as MeshInstance3D
		if m.mesh == null or FrameFit._in_part(m, t.model) or m.has_meta("lod") or not m.visible:
			continue
		var boxes: Array[AABB] = FrameFit.boxes_for(m, all_boxes, mats)
		if boxes.is_empty():
			continue
		var tr: Transform3D = PartFit.rel_xform(m, t.model)
		var f: PackedVector3Array = m.mesh.get_faces()
		for k in range(0, f.size(), 3):
			if (f[k + 1] - f[k]).cross(f[k + 2] - f[k]).length_squared() < 1e-12:
				continue                                 # (triangulo degenerado de superficie vazia, FrameFit._without)
			for b in boxes:
				var g: AABB = b.grow(-0.002)
				if g.has_point(tr * f[k]) and g.has_point(tr * f[k + 1]) and g.has_point(tr * f[k + 2]):
					n += 1
					break
	return n


# ---------------------------------------------------------------- placas

func test_no_factory_plate_in_any_model() -> void:
	for body in ["base", "pinkbox", "graneleira", "dump"]:
		var t: TruckNode = _truck(body, "chata", [])
		var data: Dictionary = TruckSockets.for_model(TruckNode.model_path(body, "chata"))
		var boxes: Array[AABB] = []
		var mats: Array[String] = []
		for d in RearFit.rear(data)["plate_parts"]:
			boxes.append(TruckSockets.aabb_of(d["b"]))
			mats.append(String(d["m"]).trim_prefix("truck_"))
		var n: int = _inside(t, boxes, mats)
		check_eq(n, 0, "%s: sem o retangulo branco da placa de fabrica (P8)" % body)
		check(t.plates == null or not t.plates._on.has(true), "%s: sem placa" % body)
		t.free()


func test_every_plate_fits_front_and_rear_of_every_body() -> void:
	var c := AccessoryCatalog.get_instance()
	for stem in ["base_chata", "leve_jac", "longo_curta", "graneleira_americana", "canter", "alubox_flat_wide", "tarp_flat_quad",
			"pinkbox_jac", "tanker_chata", "dump_curta"]:
		var md: Array = _model(stem)
		for id in PLATES:
			check(TruckConfig.part_def(id) != null, "%s tem PartDef" % id)
			var probs: Array[String] = PartFit.check_part(md[0], md[1], c, id)
			check(probs.is_empty(), "%s %s: %s" % [stem, id, str(probs)])
		(md[0] as Node3D).free()


func test_bought_plate_shows_plate_inside_frame_and_on_bumper_box() -> void:
	var t: TruckNode = _truck("base", "jac", ["plate_led_front", "plate_bulbs_rear"])
	t._place_plates()
	check(t.plates != null, "placas criadas")
	for i in 2:
		var part: Node3D = PlateFit.part_node(t.model, PlateFit.SOCKETS[i])
		check(part != null, "moldura %d montada" % i)
		var q: Transform3D = t.plates._local[t._plate_ids[i]]
		check(t.plates._on[t._plate_ids[i]], "placa %d visivel" % i)
		var fb: AABB = PartFit.aabb_in(part, t)
		check(fb.grow(0.002).has_point(q.origin), "placa %d dentro da moldura" % i)
	t.apply_loadout([TruckConfig.part_def("rb_torpedo"), TruckConfig.part_def("plate_led_rear")] as Array[PartDef])
	t._place_plates()
	var h: Dictionary = TruckPlateSpots.rear_holder(t, t.model)
	check(not h.is_empty(), "para-choque com caixa da placa")
	var part2: Node3D = PlateFit.part_node(t.model, "plate_rear")
	var fb2: AABB = PartFit.aabb_in(part2, t)
	var hb: AABB = h["box"]
	check(absf(fb2.get_center().x - hb.get_center().x) < 0.02 and absf(fb2.get_center().y - hb.get_center().y) < 0.03,
			"placa de tras na caixa da placa do para-choque")
	check(fb2.size.x <= hb.size.x * PlateFit.HOLDER_FIT + 0.01, "moldura cabe na caixa da placa")
	check(not t.plates._on[t._plate_ids[0]], "sem placa da frente comprada: sem placa na frente")
	t.free()


func test_bumper_plate_box_dark_without_plate_and_white_with() -> void:
	var t: TruckNode = _truck("base", "chata", ["rb_torpedo"])
	t._place_plates()
	var mi: MeshInstance3D = (TruckPlateSpots.rear_holder(t, t.model)["mesh"]) as MeshInstance3D
	check(mi.get_surface_override_material(0) != null, "sem placa: caixa da placa na cor da peca")
	t.apply_loadout([TruckConfig.part_def("rb_torpedo"), TruckConfig.part_def("rear_plate_custom")] as Array[PartDef])
	t._place_plates()
	mi = (TruckPlateSpots.rear_holder(t, t.model)["mesh"]) as MeshInstance3D
	check(mi.get_surface_override_material(0) == null, "com placa: fundo branco de volta")
	t.free()


func test_plate_layout_math() -> void:
	var e: Dictionary = {"dimensions_m": {"x": 0.5, "y": 0.3}, "plate_z": 0.01}
	var spot := Transform3D(Basis(Vector3.UP, PI) * Basis.from_scale(Vector3(0.4, 0.2, 1.0)), Vector3(0, 0.7, -11.0))
	var lay: Dictionary = PlateFit.layout(spot, e)
	check_near((lay["frame"] as Transform3D).basis.x.length(), 1.0, 1e-5, "moldura em tamanho nominal")
	check((lay["plate"] as Transform3D).origin.z < -11.0, "placa da frente fica na frente da moldura (-z)")
	var lay2: Dictionary = PlateFit.layout(spot, e, AABB(Vector3(-0.2, 0.6, -11.1), Vector3(0.4, 0.2, 0.1)))
	check((lay2["frame"] as Transform3D).basis.x.length() < 0.84, "caixa pequena: moldura encolhe para caber")


# ---------------------------------------------------------------- contorno da porta de tras e loja

func test_rear_door_led_contour_fits_closed_boxes_only() -> void:
	var c := AccessoryCatalog.get_instance()
	for stem in ["base_chata", "pinkbox_jac", "canter", "longo_flat_quad"]:
		var md: Array = _model(stem)
		for id in REAR_LED:
			check(TruckConfig.part_def(id) != null, "%s tem PartDef" % id)
			var probs: Array[String] = PartFit.check_part(md[0], md[1], c, id)
			check(probs.is_empty(), "%s %s: %s" % [stem, id, str(probs)])
		(md[0] as Node3D).free()
	for body in OPEN:                                # T-283 (D4): so o tanque continua sem
		check_eq(PartRules.reason_key(TruckConfig.part_def("boxlight_neon_rear"), body, "chata"), "reason.unfit_box" if body == "tanker" else "",
				"%s: contorno da porta" % body)


func test_slots_names_and_cab_or_cargo() -> void:
	check("plate_front" in ProfileBuilds.CAB_SLOTS, "placa da frente vai com a cabine (P17)")
	check(not "plate" in ProfileBuilds.CAB_SLOTS and not "box_light_rear" in ProfileBuilds.CAB_SLOTS, "placa de tras e LED da porta vao com a carga")
	check_eq(GarageDecoNav.area_of("plate_front"), "front", "placa da frente na FRENTE")
	check_eq(GarageDecoNav.area_of("box_light_rear"), "rear", "contorno da porta na TRASEIRA")
	var names: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/i18n/pt-BR.json"))
	for id in PLATES + REAR_LED:
		check(String(names.get("part." + id, "")) != "", "%s tem nome" % id)
	for k in ["slot.plate_front", "slot.box_light_rear"]:
		check(String(names.get(k, "")) != "", "%s tem nome" % k)
