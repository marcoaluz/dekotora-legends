extends TestCase
## T-272 etapa 4b (teto e laterais; docx do Marco, imagens 7, 8 e 9): deque que estica ate a carga nas cabines planas
## HAYATE (P10), contorno de LED do bau com LEDs grandes e 4 modelos, para-lamas por eixo (1/2/3 eixos de tras, medidos por
## raios; o de fabrica some), escada com trilho 0,30 m acima do teto e caixa de LED 0,24 m (P11), escada da quina larga
## de novo, escapamentos com luz maior e degraus com LED.

const IN_TREE := true
const FENDERS: Array[String] = ["fender_extension", "fender_chrome_ribs", "fender_led_dots", "fender_neon_line", "fender_checker_led"]
const STYLES: Array[String] = ["dash", "bulb", "block", "neon"]
const AXLES := {"leve": 1, "canter": 1, "base": 2, "graneleira": 2, "alubox": 2, "tarp": 2, "pinkbox": 2, "tanker": 2,
	"dump": 2, "longo": 3}


func _model(stem: String) -> Array:
	var data: Dictionary = TruckSockets.for_model("dekotora_truck_" + stem + ".glb")
	var m: Node3D = PartFit.load_model(TruckNode.MODEL_DIR + "dekotora_truck_" + stem + ".glb", String(data["body"]), String(data["cab"]))
	return [m, data]


func _stems() -> Array[String]:
	var out: Array[String] = []
	for body in AXLES:
		for cab in (["canter"] if body == "canter" else Array(CabCatalog.IDS)):
			out.append("canter" if body == "canter" else "%s_%s" % [body, cab])
	return out


# ---------------------------------------------------------------- para-lamas por eixo

func test_fender_socket_has_one_axle_per_rear_axle_in_every_truck() -> void:
	for stem in _stems():
		var data: Dictionary = TruckSockets.for_model("dekotora_truck_" + stem + ".glb")
		var body: String = String(data["body"])
		for side in ["r", "l"]:
			var s: Dictionary = TruckSockets.socket(data, "fenders_" + side)
			check_eq((s.get("axles", []) as Array).size(), int(AXLES[body]), "%s %s: um para-lama por eixo de tras" % [stem, side])
			for a in s.get("axles", []):
				check(float(a["r_in"]) >= float(a["r"]) + 0.04, "%s: lado de dentro longe do pneu" % stem)
				check(float(a["x_lim"]) <= float(a["x_out"]) + 0.031, "%s: nao passa do rodado mais que 3 cm" % stem)


func test_fender_pure_math_shrinks_where_room_is_short_and_skips_blocked() -> void:
	var a := {"r_in": 0.565, "room": [null, 0.70, 0.60, 0.58, null, null, null]}
	var r: Array[float] = FenderFit.outer_radii(a, 0.05)
	check_near(r[0], 0.615, 1e-6, "livre = espessura cheia")
	check_near(r[2], 0.594, 1e-6, "aperta = encosta com folga")
	check_eq(r[3], -1.0, "sem espaco = sem arco")
	check_eq(FenderFit.runs(r), [[0, 2], [4, 6]], "dois trechos (o raio sem espaco separa)")
	check_eq(FenderFit.runs([0.6, 0.6, -1.0, 0.6, 0.6, 0.6] as Array[float]), [[3, 5]], "trecho de 2 raios nao e feito")


func test_every_fender_mounts_on_both_sides_without_touching_tires() -> void:
	var c := AccessoryCatalog.get_instance()
	for stem in ["leve_chata", "canter", "base_jac", "longo_curta", "tanker_flat_wide", "dump_americana", "graneleira_flat_quad"]:
		var md: Array = _model(stem)
		for id in FENDERS:
			var probs: Array[String] = PartFit.check_part(md[0], md[1], c, id)
			check(probs.is_empty(), "%s %s: %s" % [stem, id, str(probs)])
		(md[0] as Node3D).free()


func test_fender_axles_built_match_the_truck() -> void:
	var c := AccessoryCatalog.get_instance()
	for stem in ["leve_jac", "base_chata", "longo_chata", "canter"]:
		var md: Array = _model(stem)
		var n: Node3D = c.attach(md[0], "fender_led_dots", "R")
		check(n != null and n.visible, "%s: montou" % stem)
		check_eq(int(n.get_meta("fender_axles", 0)), int(AXLES[String(md[1]["body"])]), "%s: um arco por eixo" % stem)
		var leds: int = 0
		for mi in n.find_children("*", "MeshInstance3D", true, false):
			if String(mi.name).ends_with("deco_led"):
				leds += 1
		check(leds == 1, "%s: LED em malha propria (cor separada)" % stem)
		(md[0] as Node3D).free()


func test_installed_fender_hides_the_stock_fender_and_removing_restores() -> void:
	var t := TruckNode.new()
	t.body_kind = "base"
	t.cab_kind = "chata"
	Engine.get_main_loop().root.add_child(t)
	var before: int = _ring_tris(t)
	check(before > 0, "para-lama de fabrica existe (%d triangulos no anel)" % before)
	t.apply_loadout([TruckConfig.part_def("fender_extension")] as Array[PartDef])
	check_eq(_ring_tris(t), 0, "o novo esconde o de fabrica")
	t.apply_loadout([] as Array[PartDef])
	check_eq(_ring_tris(t), before, "sem para-lama novo o de fabrica volta")
	t.free()


func _ring_tris(t: TruckNode) -> int:
	var data: Dictionary = TruckSockets.for_model(TruckNode.model_path(t.body_kind, t.cab_kind))
	var rings: Array = FenderFit.stock_rings(data)
	var n: int = 0
	for mi in t.model.find_children("*", "MeshInstance3D", true, false):
		var m: MeshInstance3D = mi as MeshInstance3D
		if m.mesh == null or FrameFit._in_part(m, t.model) or FrameFit._is_wheel(m, t.model) or m.has_meta("lod"):
			continue
		var tr: Transform3D = PartFit.rel_xform(m, t.model)
		var f: PackedVector3Array = m.mesh.get_faces()
		for k in range(0, f.size(), 3):
			if FenderFit.in_ring(tr * f[k], rings) and FenderFit.in_ring(tr * f[k + 1], rings) and FenderFit.in_ring(tr * f[k + 2], rings):
				n += 1
	return n


# ---------------------------------------------------------------- contorno de LED grande

func test_led_contour_strips_are_inside_the_box_and_wide() -> void:
	for stem in ["base_chata", "pinkbox_jac", "longo_curta", "canter", "alubox_flat_wide"]:
		var data: Dictionary = TruckSockets.for_model("dekotora_truck_" + stem + ".glb")
		var bx: Dictionary = data["measure"]["box"]
		for k in ["box_light_r", "box_light_l", "box_light_top"]:
			var s: Dictionary = TruckSockets.socket(data, k)
			check_near(float(s.get("strip_w", 0.0)), 0.06, 1e-6, "%s %s: faixa de 6 cm" % [stem, k])
			check(not (s.get("strips", []) as Array).is_empty(), "%s %s: tem faixas" % [stem, k])
			for g in s.get("strips", []):
				for p in [g["a"], g["b"]]:
					var off: Vector3 = Vector3(float(g["w"][0]), float(g["w"][1]), float(g["w"][2])) * 0.03
					var nrm := Vector3(absf(float(g["n"][0])), absf(float(g["n"][1])), absf(float(g["n"][2])))
					for q in [Vector3(float(p[0]), float(p[1]), float(p[2])) + off, Vector3(float(p[0]), float(p[1]), float(p[2])) - off]:
						# (na direcao da normal a faixa fica na face; nas outras, dentro da carroceria)
						var ok: bool = (nrm.x > 0.5 or absf(q.x) <= float(bx["half_w"]) + 0.002) 								and (nrm.y > 0.5 or (q.y <= float(bx["top_y"]) + 0.002 and q.y >= float(bx["bottom_y"]) - 0.002)) 								and q.z >= float(bx["front_z"]) - 0.002 and q.z <= float(bx["rear_z"]) + 0.002
						check(ok, "%s %s: faixa dentro da carroceria (%s)" % [stem, k, str(q)])


func test_every_contour_style_fits_on_both_sides_and_roof() -> void:
	var c := AccessoryCatalog.get_instance()
	for stem in ["base_chata", "pinkbox_flat_quad", "canter"]:
		var md: Array = _model(stem)
		for st in STYLES:
			for suf in ["r", "l", "top"]:
				var id: String = "boxlight_%s_%s" % [st, suf]
				check(TruckConfig.part_def(id) != null, "%s tem PartDef" % id)
				var probs: Array[String] = PartFit.check_part(md[0], md[1], c, id)
				check(probs.is_empty(), "%s %s: %s" % [stem, id, str(probs)])
		(md[0] as Node3D).free()


# ---------------------------------------------------------------- deque na plana HAYATE

func test_deck_stretches_back_to_the_cargo_only_on_deep_roofs() -> void:
	var c := AccessoryCatalog.get_instance()
	for row in [["base_flat_wide", true], ["alubox_flat_quad", true], ["base_chata", false], ["base_jac", false]]:
		var md: Array = _model(String(row[0]))
		for id in ["deck_cap_trio", "deck_led_box", "deck_pods_round"]:
			var n: Node3D = c.attach(md[0], id)
			var tail: Node = n.find_child(DeckTail.NAME, true, false)
			check_eq(tail != null, bool(row[1]), "%s %s: deque estica = %s" % [row[0], id, str(row[1])])
			if tail != null:
				var s: Dictionary = TruckSockets.socket(md[1], "andon")
				var b: AABB = PartFit.aabb_in(n, md[0])
				check(b.end.z >= float(s["roof_end_z"]) - 0.05, "%s %s: vai ate o fim do teto (%.2f / %.2f)" % [row[0], id, b.end.z, float(s["roof_end_z"])])
				check(TruckSockets.aabb_of(s["box"]).grow(PartFit.TOL).encloses(b), "%s %s: dentro da caixa do deque" % [row[0], id])
			n.get_parent().remove_child(n)
			n.free()
		(md[0] as Node3D).free()


# ---------------------------------------------------------------- escada, escapamento e degraus

func test_ladder_rails_pass_the_roof_by_030_and_led_box_is_024() -> void:
	for stem in ["base_chata", "base_curta", "leve_chata", "alubox_curta"]:
		var data: Dictionary = TruckSockets.for_model("dekotora_truck_" + stem + ".glb")
		var s: Dictionary = TruckSockets.socket(data, "ladder_r")
		var top: float = float(s["anchor"][1]) + float(s["height"])
		check_near(top - float(data["measure"]["cab"]["roof_shell_y"]), 0.30, 0.011, "%s: trilho 0,30 m acima do teto" % stem)
		check(TruckSockets.aabb_of(s["box"]).end.y >= top + 0.24, "%s: caixa de LED de 0,24 m cabe" % stem)
	for stem in ["base_jac", "base_flat_wide"]:                # (o deque passa por cima da escada: ela para embaixo dele)
		var data: Dictionary = TruckSockets.for_model("dekotora_truck_" + stem + ".glb")
		var lb: AABB = TruckSockets.aabb_of(TruckSockets.socket(data, "ladder_r")["box"])
		check(not PartFit.overlap(lb, TruckSockets.aabb_of(TruckSockets.socket(data, "andon")["box"])), "%s: escada embaixo do deque" % stem)
	var c := AccessoryCatalog.get_instance()
	for stem in ["base_americana", "pinkbox_americana", "graneleira_americana", "canter"]:
		var data: Dictionary = TruckSockets.for_model("dekotora_truck_" + stem + ".glb")
		check_near(float(TruckSockets.socket(data, "ladder_r").get("width", 0.0)), 0.34, 1e-6, "%s: escada da quina larga (0,34 m)" % stem)
		var md: Array = _model(stem)
		for id in ["ladder_chrome", "ladder_neon"]:
			var probs: Array[String] = PartFit.check_part(md[0], md[1], c, id)
			check(probs.is_empty(), "%s %s: %s" % [stem, id, str(probs)])
		(md[0] as Node3D).free()


func test_stacks_keep_the_model_and_have_bigger_lights() -> void:
	var c := AccessoryCatalog.get_instance()
	for row in [["stack_neon_twin", "deco_neon", 0.18], ["stack_j_amber", "lamp_amber", 0.66], ["stack_side_triple", "deco_neon", 0.30]]:
		var n: Node3D = c.instantiate(String(row[0]))
		var h: float = 0.0
		for mi in n.find_children("*", "MeshInstance3D", true, false):
			var m: MeshInstance3D = mi as MeshInstance3D
			for s in m.mesh.get_surface_count():
				var mat: Material = m.mesh.surface_get_material(s)
				if mat != null and mat.resource_name == String(row[1]):
					h = maxf(h, m.mesh.get_aabb().size.y)
		check(h >= float(row[2]) - 0.01, "%s: luz maior (%.2f m)" % [row[0], h])
		n.free()


func test_led_steps_are_the_approved_steps_plus_led() -> void:
	var c := AccessoryCatalog.get_instance()
	for row in [["step_metal_led", "step_metal"], ["kw_steps_led", "kw_steps"]]:
		var e: Dictionary = c.entry(TruckConfig.part_def(String(row[0])).accessory_id)     # T-429: modelos da oficina
		var base: Dictionary = c.entry(TruckConfig.part_def(String(row[1])).accessory_id)
		check_eq(String(e.get("mount_point", "")), String(base.get("mount_point", "")), "%s: mesmo lugar do aprovado" % row[0])
		check("deco_led" in (e.get("materials_used", []) as Array), "%s: LED com cor propria" % row[0])
		check(DecoStyle.is_deco(e), "%s: cor do LED escolhida na garagem" % row[0])
		check(int(e["triangles"]) > int(base["triangles"]), "%s: aprovado + LED" % row[0])
		check(PartRules.fits(TruckConfig.part_def(String(row[0])), "base", "jac"), "%s cabe" % row[0])
