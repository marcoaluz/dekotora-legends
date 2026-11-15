extends TestCase
## T-408 (remodelagem): modelos refeitos sem triangulo virado (luz invertida) nem faces no mesmo plano com materiais
## diferentes (z-fighting). Medida = MeshAudit (a mesma da auditoria T-373). Rodar: -- --only=mesh_t408

const IN_TREE := true
const T := preload("res://tests/test_part_overlap_scene_t373.gd")
## Normais: estes vinham com triangulos virados (auditoria secao 8.5, item 1).
const NO_FLIP: Array[String] = ["fb_standard_chrome", "rb_decorative", "aux_twin_round", "visor_chrome_louver"]
## Z-fighting (auditoria secao 8.5, item 2): montados na chata/base, sem par de faces no mesmo plano com materiais
## diferentes. Fica de fora fb_wrap_chrome (1 par na aba feita no jogo, BumperWrap) e trim_led_band (LED do friso, jogo).
const NO_ZFIGHT: Array[String] = ["boxlight_block_top", "boxlight_block_r", "boxlight_block_rear", "ladder_neon",
	"ladder_chrome", "ladder_green", "rb_square_row", "rb_round_twin", "rb_double_deck", "rb_neon_rows", "rb_grand_panel",
	"fb_fan_plate", "fb_fan_chrome", "fb_box_amber", "fb_box_steps", "fb_smooth_chrome", "fb_deck_neon", "fb_wrap_tower",
	"fb_wrap_deck4", "deck_cap_trio", "deck_led_box", "deck_lace", "deck_painted_wings", "roofbox_chrome", "roofbox_led",
	"roofcyl_chrome", "grille_honey_sun"]


static func _tris(node: Node3D) -> Array:
	var list: Array = []
	for n in [node] + node.find_children("*", "MeshInstance3D", true, false):
		if not (n is MeshInstance3D) or (n as MeshInstance3D).mesh == null:
			continue
		var m: MeshInstance3D = n as MeshInstance3D
		if m.visibility_range_begin > 0.0 or String(m.name).contains("_lod"):
			continue
		list.append_array(MeshAudit.tris(m.mesh, PartFit.rel_xform(m, node)))
	return list


func test_models_without_flipped_triangles() -> void:
	var cat: AccessoryCatalog = AccessoryCatalog.get_instance()
	for id in NO_FLIP:
		var node: Node3D = cat.instantiate(id)
		check(node != null, "%s abre" % id)
		if node == null:
			continue
		var w: Dictionary = MeshAudit.winding(_tris(node))
		check_eq(int(w["flipped"]), 0, "%s sem triangulo virado" % id)
		check(int(w["tris"]) > 100, "%s tem malha" % id)
		node.free()


func test_dump_tarp_winding_follows_normal() -> void:
	# lona da cacamba feita no jogo: rolo, aba e cintas do lado direito vinham ao contrario (38 triangulos)
	var node: Node3D = DumpCover.build({"half_w": 1.15, "top_y": 1.9, "front_z": -3.0, "rear_z": 1.5})
	var w: Dictionary = MeshAudit.winding(_tris(node))
	check_eq(int(w["flipped"]), 0, "lona sem triangulo virado")
	check_eq(int(w["tris"]), 242, "lona com a mesma malha")
	node.free()


func test_visor_louver_blades_not_inside_out() -> void:
	# laminas da viseira cromada: o recalc do Blender escolhia o lado de dentro (volume negativo)
	var node: Node3D = AccessoryCatalog.get_instance().instantiate("visor_chrome_louver")
	var vol: float = 0.0
	for t in _tris(node):
		if String(t[4]) != "chrome":
			continue
		vol -= (t[0] as Vector3).dot((t[1] as Vector3).cross(t[2])) / 6.0
	check(vol > 0.0, "laminas cromadas com volume positivo (veio %.4f)" % vol)
	node.free()


func test_mounted_parts_without_zfighting() -> void:
	var gs: Node = Engine.get_main_loop().root.get_node("GameState")
	var t: TruckNode = T.make_truck("base", "chata")
	for id in NO_ZFIGHT:
		var d: PartDef = gs.part(id)
		check(d != null, "%s existe" % id)
		if d == null:
			continue
		var defs: Array[PartDef] = [d]
		t.apply_loadout(defs, {})
		var list: Array = []
		for n in t.part_nodes(id):
			for mi in [n] + (n as Node).find_children("*", "MeshInstance3D", true, false):
				var m: MeshInstance3D = mi as MeshInstance3D
				if m == null or m.mesh == null or m.visibility_range_begin > 0.0 or m.has_meta("lod") \
						or m.has_meta("part_lod") or String(m.name).contains("_lod") or not m.is_visible_in_tree():
					continue
				list.append_array(MeshAudit.tris(m.mesh, PartFit.rel_xform(m, t.model)))
		check(list.size() > 50, "%s montada" % id)
		check_eq(int(MeshAudit.coplanar(list)["mixed"]), 0, "%s sem faces no mesmo plano com materiais diferentes" % id)
		T.unmount(t, defs)
	T.drop_truck(t)


func test_canter_horn_rests_on_the_visor() -> void:
	# T-408: no Canter a buzina fica em cima do teto da cabine, na faixa da viseira: sobe ate apoiar nela (HornClear)
	var gs: Node = Engine.get_main_loop().root.get_node("GameState")
	var t: TruckNode = T.make_truck("canter", "canter")
	for pair in [["horn_ship", "visor_v_band"], ["horn_twin_long", "visor_chrome_v"], ["horn_ship", "visor_chrome_louver"]]:
		var defs: Array[PartDef] = [gs.part(String(pair[0])), gs.part(String(pair[1]))]
		var faces: Dictionary = T.mount(t, defs)
		var r: Dictionary = PartOverlap.pair(faces[pair[0]], faces[pair[1]])
		check(String(r["verdict"]) != "enterrada", "%s x %s nao entram (veio %s %.3f m)" % [pair[0], pair[1], r["verdict"],
			float(r["depth_max"])])
		var lifted: bool = false
		for n in t.part_nodes(String(pair[0])):
			lifted = lifted or (n as Node).has_meta(HornClear.META)
		check(lifted, "%s subiu por causa da viseira" % pair[0])
		T.unmount(t, defs)
	# sem viseira a buzina continua no teto (nada muda)
	var solo: Array[PartDef] = [gs.part("horn_ship")]
	T.mount(t, solo)
	for n in t.part_nodes("horn_ship"):
		check(not (n as Node).has_meta(HornClear.META), "sem viseira a buzina nao sobe")
	T.unmount(t, solo)
	T.drop_truck(t)


func test_horn_lift_rule() -> void:
	var visor: Array[AABB] = [AABB(Vector3(-1, 2.13, -7.2), Vector3(2, 0.16, 0.8))]          # topo em 2,29
	check_near(HornClear.lift_for(AABB(Vector3(0.4, 2.245, -7.0), Vector3(0.5, 0.2, 0.6)), visor), 0.049, 0.001, "sobe 4,9 cm")
	check_eq(HornClear.lift_for(AABB(Vector3(0.4, 2.40, -7.0), Vector3(0.5, 0.2, 0.6)), visor), 0.0, "ja por cima: nao sobe")
	check_eq(HornClear.lift_for(AABB(Vector3(0.4, 2.245, -5.0), Vector3(0.5, 0.2, 0.6)), visor), 0.0, "longe da viseira")
	check_eq(HornClear.lift_for(AABB(Vector3(0.4, 1.9, -7.0), Vector3(0.5, 0.2, 0.6)), visor), 0.0, "mais de 10 cm: nao mexe")
