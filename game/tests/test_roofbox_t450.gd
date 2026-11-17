extends TestCase
## T-450 (pedido do Marco: "a segunda parte do teto esta ficando so em baixo; quando coloco para instalar POR CIMA ele nao
## faz nada" + "colocar tambem outros tetos ... tipo cilindros que tem no teto normal"):
##  - os deques de caixa sem face plana (sobrancelhas neon, capa de 3 luzes) levam a peca POR CIMA, em pes (RoofPerch);
##  - a ficha mostra a posicao DE FATO e, quando a pedida nao cabe, diz o motivo (nunca falha calado);
##  - 7 pecas novas da Segunda parte do teto (dados, miniatura, nome, sozinhas no teto, por cima e por baixo do deque).

const IN_TREE := true
const OV := preload("res://tests/test_part_overlap_scene_t373.gd")
const PERCH_DECKS: Array[String] = ["deck_eyebrow", "deck_cap_trio"]
const NEW_IDS: Array[String] = ["roofcyl_triple_chrome", "roofcyl_stand_row", "roofcyl_pods_quad", "roofcyl_horns",
	"roofbox_bulb_bar", "roofbox_rack_lamps", "roofbox_kanji_sign"]


func _gs() -> Node:
	var gs: Node = Engine.get_main_loop().root.get_node("GameState")
	gs.new_profile()
	gs.profile["money"] = 5000000
	gs.profile["fame"] = 900
	return gs


static func _body(cab: String) -> String:
	return "canter" if cab == "canter" else "longo"


func _truck(body: String, cab: String, ids: Array[String], styles: Dictionary = {}) -> TruckNode:
	var t := TruckNode.new()
	t.body_kind = body
	t.cab_kind = cab
	Engine.get_main_loop().root.add_child(t)
	var defs: Array[PartDef] = []
	for id in ids:
		defs.append(TruckConfig.part_def(id))
	t.apply_loadout(defs, styles)
	return t


func _node(t: TruckNode, acc: String) -> Node3D:
	for n in t.model.find_children("acc_%s*" % acc, "Node3D", true, false):
		if not n.is_queued_for_deletion():
			return n as Node3D
	return null


func test_perch_rule() -> void:
	var c := AccessoryCatalog.get_instance()
	for cb in OV.CABS:
		var cab: String = String(cb[0])
		var data: Dictionary = DeckStack.truck_data(_body(cab), cab)
		for deck in PERCH_DECKS:
			for box in ["roofbox_chrome", "roofbox_led", "roofcyl_twin_led"]:
				# (nas planas HAYATE o teto ja e alto: com as sobrancelhas o bau passa do limite e a ficha diz isso)
				var ok: bool = RoofBox.top_ok(data, deck, box)
				check(ok or RoofBox.why_not(data, deck, box, RoofBox.POS_TOP) == "too_tall",
					"%s POR CIMA do %s em %s (ou motivo: alto demais)" % [box, deck, cab])
				if ok:
					check_eq(String(RoofBox.arrange(data, deck, box, RoofBox.POS_TOP).get("pos", "")), RoofBox.POS_TOP,
						"%s/%s/%s: vale POR CIMA" % [cab, deck, box])
		check(not DeckStack.fits(data, "deck_eyebrow", "deck_pods_round"), "deque em cima das sobrancelhas continua proibido")
		check(not DeckStack.accepts_top("deck_eyebrow"), "as sobrancelhas nao viram base de deque (%s)" % cab)
	check(RoofPerch.applies(c.entry("deck_eyebrow"), c.entry("roofbox_led")), "sobrancelhas levam bau em pes")
	check(not RoofPerch.applies(c.entry("deck_led_box"), c.entry("roofbox_led")), "deque com face plana: apoio normal")


func test_perch_mounted_on_seven_cabs() -> void:
	for cb in OV.CABS:
		var cab: String = String(cb[0])
		var body: String = _body(cab)
		for deck in PERCH_DECKS:
			if not RoofBox.top_ok(DeckStack.truck_data(body, cab), deck, "roofbox_led"):
				continue
			var t: TruckNode = _truck(body, cab, [deck, "roofbox_led"])
			var dn: Node3D = _node(t, deck)
			var bn: Node3D = _node(t, "roofbox_led")
			check(dn != null and bn != null and dn.is_ancestor_of(bn), "%s/%s: o bau em cima do deque" % [cab, deck])
			if dn != null and bn != null:
				var db: AABB = _own_aabb(dn, bn, dn)             # (no espaco do deque: na americana ele vai inclinado)
				var posts: Array[Node] = bn.find_children(CrestStack.PREFIX + "*", "MeshInstance3D", true, false)
				var bb: AABB = _own_aabb(bn, null, dn)
				var bw: AABB = _own_aabb(bn, null, t)
				check(bb.position.y >= db.end.y - 0.01, "%s/%s: o bau fica acima do ponto mais alto do deque (%.3f x %.3f)" % [
					cab, deck, bb.position.y, db.end.y])
				check(posts.size() >= 4, "%s/%s: pes do bau ate o deque (%d)" % [cab, deck, posts.size()])
				var data: Dictionary = TruckSockets.for_model(TruckNode.model_path(body, cab))
				check(bw.end.y <= float(TruckSockets.socket(data, "andon")["stack_max_y"]) + 0.05, "%s/%s: abaixo do limite (%.2f)" % [
					cab, deck, bw.end.y])
			t.free()


## Caixa so da malha da peca `n` (sem a peca de cima `skip`, sem LOD1 e sem os pes SEAT_), no espaco de `t`.
func _own_aabb(n: Node3D, skip: Node3D, t: Node3D) -> AABB:
	var out: AABB = AABB()
	var first: bool = true
	var lod: Node = n.get_node_or_null("part_lod1")
	for mi in n.find_children("*", "MeshInstance3D", true, false):
		var m: MeshInstance3D = mi as MeshInstance3D
		if m.mesh == null or (skip != null and (skip == m or skip.is_ancestor_of(m))) or (lod != null and lod.is_ancestor_of(m)):
			continue
		if String(m.name).begins_with(SocketSeat.SEAT_PREFIX):
			continue
		var a: AABB = PartFit.rel_xform(m, t) * m.mesh.get_aabb()
		out = a if first else out.merge(a)
		first = false
	return out


func test_reasons() -> void:
	var data: Dictionary = DeckStack.truck_data("longo", "chata")
	check_eq(RoofBox.why_not(data, "", "roofbox_led", RoofBox.POS_TOP), "no_deck", "sem deque")
	check_eq(RoofBox.why_not(data, "deck_torii_daichi", "roofbox_chrome", RoofBox.POS_TOP), "top_shape", "torii nao leva nada em cima")
	check_eq(RoofBox.why_not(data, "deck_torii_daichi", "roofbox_chrome", RoofBox.POS_UNDER), "", "torii vai em cima do bau")
	check_eq(RoofBox.why_not(data, "deck_torii", "roofbox_chrome", RoofBox.POS_UNDER), "under_shape", "torii antigo nao empilha")
	check_eq(RoofBox.why_not(data, "deck_eyebrow", "roofbox_led", RoofBox.POS_TOP), "", "sobrancelhas: por cima vale")
	var fw: Dictionary = DeckStack.truck_data("longo", "flat_wide")
	check_eq(RoofBox.why_not(fw, "deck_led_cyan", "roofcyl_chrome", RoofBox.POS_TOP), "too_tall", "cabine baixa: alto demais")


func test_garage_sheet_shows_the_real_position_and_explains() -> void:
	var gs: Node = _gs()
	gs.profile["cab"] = "chata"
	gs.add_owned(gs.part("deck_torii_daichi"))
	gs.profile["installed"]["andon"] = "deck_torii_daichi"
	check(gs.buy(gs.part("roofbox_chrome")) and gs.install("roofbox_chrome"), "bau com o torii")
	var scene: Node = (load("res://scenes/garage/garage.tscn") as PackedScene).instantiate()
	Engine.get_main_loop().root.add_child(scene)
	scene._set_tab("parts")
	scene._slot = RoofBox.SLOT
	scene._refresh()
	scene.preview_part("roofbox_chrome")
	var top_b: Button = scene._right.find_child("Pos_top", true, false) as Button
	var under_b: Button = scene._right.find_child("Pos_under", true, false) as Button
	check(top_b != null and under_b != null, "botoes da posicao")
	if top_b != null and under_b != null:
		check(under_b.disabled and not top_b.disabled, "aceso = POR BAIXO (o que o caminhao mostra), POR CIMA clicavel")
		check(bool(top_b.get_meta("unfit", false)), "POR CIMA marcado como nao cabe")
	check(scene._right.find_child("RoofPosWarn", true, false) != null, "aviso: pediu por cima e esta por baixo")
	GarageRoofBox.pick(scene, "roofbox_chrome", RoofBox.POS_TOP)
	check(scene._msg.visible and String(scene._msg.text).find(Tr.t(gs.part("deck_torii_daichi").display_key)) >= 0,
		"o clique explica o motivo citando o deque")
	scene.queue_free()
	gs.new_profile()


func test_new_parts_data() -> void:
	var c := AccessoryCatalog.get_instance()
	for id in NEW_IDS:
		var d: PartDef = TruckConfig.part_def(id)
		check(d != null and String(d.slot) == RoofBox.SLOT, "%s no lugar Segunda parte do teto" % id)
		if d == null:
			continue
		var e: Dictionary = c.entry(id)
		check(RoofBox.is_roofbox(e), "%s e peca do teto no catalogo" % id)
		check(int(e.get("triangles", 99999)) <= 4500, "%s leve (%d triangulos)" % [id, int(e.get("triangles", 0))])
		check(ResourceLoader.exists("res://assets/ui/thumbs/parts/%s.png" % id), "%s tem miniatura" % id)
		check(Tr.t("part." + id) != "part." + id, "%s tem nome" % id)
		check(d.price > 0 and d.weight_kg > 0.0 and d.fame > 0, "%s tem preco, peso e Destaque" % id)
		check(String(d.rarity) in ["comum", "incomum", "rara"], "%s tem raridade" % id)


func test_new_parts_top_and_under_on_seven_cabs() -> void:
	for cb in OV.CABS:
		var cab: String = String(cb[0])
		var body: String = _body(cab)
		var data: Dictionary = DeckStack.truck_data(body, cab)
		for id in NEW_IDS:
			check(RoofBox.fits_with_deck(body, cab, "deck_led_box", id), "%s com o deque LED em %s" % [id, cab])
			check(RoofBox.top_ok(data, "deck_pods_round", id) or RoofBox.under_ok(data, "deck_pods_round", id),
				"%s com os canhoes em %s" % [id, cab])
		var t: TruckNode = _truck(body, cab, ["deck_led_box", "roofcyl_horns"])
		var dn: Node3D = _node(t, "deck_led_box")
		var bn: Node3D = _node(t, "roofcyl_horns")
		check(dn != null and bn != null and dn.is_ancestor_of(bn), "%s: cornetas POR CIMA do deque" % cab)
		t.free()
		t = _truck(body, cab, ["deck_led_box", "roofbox_kanji_sign"], {"roofbox_kanji_sign": {"pos": "under"}})
		dn = _node(t, "deck_led_box")
		bn = _node(t, "roofbox_kanji_sign")
		check(dn != null and bn != null and bn.is_ancestor_of(dn), "%s: deque POR CIMA do bau com letreiro" % cab)
		t.free()
