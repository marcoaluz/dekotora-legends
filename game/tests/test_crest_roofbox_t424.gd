extends TestCase
## T-424 (decisao do Marco: "aceita bau sim"): o torii do Daichi e o leque do Renji (Deque frontal, `stack.kind` "crest")
## aceitam TODAS as pecas da Segunda parte do teto (baus e cilindros, da loja e dos chefes) nas 7 cabines:
##  - regra: cabe (PartRules/RoofBox), sempre POR BAIXO (o bau no teto, o topo em cima, CrestStack), nunca o bau em cima
##    do topo, nunca o topo em cima de outro deque (2o nivel continua so caixa x canhoes);
##  - montado: o topo e filho do bau, encolhido entre K_MIN e K_MAX, ate a altura maxima do encaixe, sem entrar no bau
##    nem na lataria; LOD1 e luzes continuam.

const IN_TREE := true
const OV := preload("res://tests/test_part_overlap_scene_t373.gd")
const CRESTS: Array[String] = ["deck_torii_daichi", "deck_fan_renji"]
const BOXES: Array[String] = ["roofbox_chrome", "roofbox_led", "roofcyl_chrome", "roofcyl_twin_led", "roofbox_ryu_daichi",
	"roofbox_shrine_daichi"]


func _gs() -> Node:
	return Engine.get_main_loop().root.get_node("GameState")


func _cat() -> AccessoryCatalog:
	return AccessoryCatalog.get_instance()


static func _body(cab: String) -> String:
	return "canter" if cab == "canter" else "longo"


func test_rule_box_fits_under_the_crest_on_seven_cabs() -> void:
	var gs: Node = _gs()
	var c: AccessoryCatalog = _cat()
	for id in CRESTS:
		check(CrestStack.is_crest(c.entry(id)), "%s e topo de chefe (stack crest)" % id)
		check(not DeckStack.accepts_top(id), "%s nao leva nada em cima" % id)
		check(not DeckStack.fits(DeckStack.truck_data("longo", "chata"), "deck_kanji_rail", id), "%s nao vai em cima de deque" % id)
		check(not DeckStack.fits(DeckStack.truck_data("longo", "chata"), "deck_pods_round", id), "%s nao vai em cima de canhoes" % id)
	for cb in OV.CABS:
		var cab: String = String(cb[0])
		var body: String = _body(cab)
		var data: Dictionary = DeckStack.truck_data(body, cab)
		for id in CRESTS:
			for box in BOXES:
				check(PartRules.fits(gs.part(box), body, cab, {"andon": id}), "%s cabe com %s em %s" % [box, id, cab])
				check(RoofBox.fits_with_deck(body, cab, id, box), "%s junto do %s em %s" % [box, id, cab])
				for pos in RoofBox.POSITIONS:
					var arr: Dictionary = RoofBox.arrange(data, id, box, pos)
					check(String(arr.get("pos", "")) == RoofBox.POS_UNDER and String(arr.get("upper", "")) == id,
						"%s/%s em %s (%s): bau no teto, topo em cima (%s)" % [id, box, cab, pos, arr])
				check(not DeckStack.fits(data, id, box), "%s nao vai em cima do %s em %s" % [box, id, cab])
				var k: float = CrestStack.scale_on(data, c.entry(box), c.entry(id), TruckSockets.fit_scale(data, c.entry(box)))
				check(k >= CrestStack.K_MIN and k <= CrestStack.K_MAX, "%s em cima do %s em %s: escala %.2f" % [id, box, cab, k])


func test_mounted_on_top_of_the_box_seven_cabs() -> void:
	var gs: Node = _gs()
	var c: AccessoryCatalog = _cat()
	var n_ok: int = 0
	for cb in OV.CABS:
		var cab: String = String(cb[0])
		var body: String = _body(cab)
		var t: TruckNode = OV.make_truck(body, cab)
		var solid: PartOverlap.Solid = OV.truck_solid(t)
		var data: Dictionary = t.sockets_data()
		var sk: Dictionary = TruckSockets.socket(data, "andon")
		for id in CRESTS:
			for box in BOXES:
				var defs: Array[PartDef] = [gs.part(id), gs.part(box)]
				var faces: Dictionary = OV.mount(t, defs)
				var tn: Array = t.part_nodes(id)
				var bn: Array = t.part_nodes(box)
				check(tn.size() == 1 and bn.size() == 1, "%s e %s montados em %s" % [id, box, cab])
				if tn.size() != 1 or bn.size() != 1:
					OV.unmount(t, defs)
					continue
				var top: Node3D = tn[0]
				var low: Node3D = bn[0]
				check(top.get_parent() == low, "%s em cima do %s (filho dele) em %s" % [id, box, cab])
				var k: float = float(top.get_meta("crest_scale", 0.0))
				check(k >= CrestStack.K_MIN and k <= CrestStack.K_MAX, "%s/%s em %s: escala %.2f" % [id, box, cab, k])
				var ft: PackedVector3Array = faces[id]
				var fb: PackedVector3Array = faces[box]
				var top_y: float = -INF                          # (faces no espaco do modelo, como o encaixe)
				for p in ft:
					top_y = maxf(top_y, p.y)
				check(top_y <= float(sk["stack_max_y"]) + 0.02, "%s/%s em %s: topo %.3f <= %.3f" % [id, box, cab, top_y, float(sk["stack_max_y"])])
				var r: Dictionary = PartOverlap.pair(ft, fb)
				check(String(r["verdict"]) != "enterrada", "%s x %s em %s entram %.3f m" % [id, box, cab,
					maxf(float(r["depth_max"]), float(r["cross_depth"]))])
				var rt: Dictionary = PartOverlap.against(ft, solid)
				check(String(rt["verdict"]) != "enterrada", "%s nao entra na lataria em %s (%s)" % [id, cab, rt["verdict"]])
				check(top.get_node_or_null("part_lod1") != null, "%s com LOD1 em cima do bau" % id)
				n_ok += 1
				OV.unmount(t, defs)
		OV.drop_truck(t)
	check(n_ok == OV.CABS.size() * CRESTS.size() * BOXES.size(), "%d montagens conferidas" % n_ok)
