extends TestCase
## T-271: garagem em 3 areas. Miniaturas reais de todas as pecas/modelos/cabines (com reserva quando falta), estados
## do cartao com texto e icone (nao so cor), layout por proporcao (esquerda ~27%, centro livre, direita ~24%), ficha
## unica com dados reais e as acoes comprar/instalar/remover/vender/pre-visualizar, sem mudar precos nem regras.

const IN_TREE := true


func _gs() -> Node:
	return Engine.get_main_loop().root.get_node("GameState")


func _settle(n: Node) -> void:
	for pass_i in 3:
		_sort(n)


func _sort(n: Node) -> void:
	if n is Container:
		(n as Container).notification(Container.NOTIFICATION_SORT_CHILDREN)
	for c in n.get_children():
		_sort(c)


func _open(money: int = 300000, fame: int = 0) -> Node:
	var gs: Node = _gs()
	gs.new_profile()
	gs.profile["money"] = money
	gs.profile["fame"] = fame
	var scene: Node = (load("res://scenes/garage/garage.tscn") as PackedScene).instantiate()
	Engine.get_main_loop().root.add_child(scene)
	_settle(scene)
	return scene


func _texts(n: Node) -> String:
	var out: PackedStringArray = []
	for l in n.find_children("*", "Label", true, false):
		out.append((l as Label).text)
	for b in n.find_children("*", "Button", true, false):
		out.append((b as Button).text)
	return " | ".join(out)


func test_every_part_body_and_cab_has_a_thumbnail() -> void:
	var missing: PackedStringArray = []
	for d in _gs().all_parts():
		if not PartThumbs.has("parts", String(d.id)):
			missing.append(String(d.id))
	for b in GarageLists.BODIES:
		if not PartThumbs.has("bodies", String(b)):
			missing.append("body " + String(b))
	for c in CabCatalog.IDS:
		if not PartThumbs.has("cabs", String(c)):
			missing.append("cab " + String(c))
	check(missing.is_empty(), "miniatura renderizada para tudo (tools_dev/make_thumbs_t271.gd); faltam: %s" % ", ".join(missing))


func test_missing_thumbnail_falls_back_to_icon() -> void:
	var f: PanelContainer = PartThumbs.frame("parts", "peca_que_nao_existe", "front", 60.0)
	var img: TextureRect = f.find_child("Image", true, false) as TextureRect
	check(img != null and img.texture != null, "sem arquivo: icone de reserva no lugar")
	check(not bool(img.get_meta("thumb", true)), "marcado como reserva (nao como miniatura)")
	var ok: PanelContainer = PartThumbs.frame("parts", "fb_wrap_deck_wide", "front", 60.0)
	check(bool((ok.find_child("Image", true, false) as TextureRect).get_meta("thumb", false)), "com arquivo: a miniatura")
	f.free()
	ok.free()


func test_card_states_have_text_and_icon() -> void:
	var seen: Dictionary = {}
	for st in GarageCards.State.values():
		var h: HBoxContainer = GarageCards.status_line(st, 12000, 120)
		var l: Label = h.get_child(1) as Label
		var ic: TextureRect = h.get_child(0) as TextureRect
		check(l.text.strip_edges() != "" and ic.texture != null, "estado %d: icone e texto" % st)
		seen[l.text] = true
		h.free()
	check(seen.size() >= 5, "estados diferentes tem textos diferentes (nao so a cor): %s" % ", ".join(seen.keys()))


func test_three_areas_by_proportion() -> void:
	var scene: Node = _open()
	var mid: Control = scene._ui["mid"]
	var w: float = mid.size.x
	var lw: float = (scene._ui["left_panel"] as Control).size.x / w
	var rw: float = (scene._ui["right_panel"] as Control).size.x / w
	var cw: float = (scene._ui["center"] as Control).size.x / w
	check(absf(lw - 0.27) < 0.04, "painel esquerdo ~27%% (%.2f)" % lw)
	check(absf(rw - 0.24) < 0.04, "painel direito ~24%% (%.2f)" % rw)
	check(cw > 0.42, "centro livre para o caminhao (%.2f)" % cw)
	var vp: Rect2 = scene.get_viewport().get_visible_rect()
	for b in (scene._ui["root"] as Node).find_children("*", "Button", true, false):
		var bb: Button = b as Button
		if bb.is_visible_in_tree() and not bb.clip_text:
			check(bb.size.x + 0.5 >= bb.get_minimum_size().x, "botao %s sem texto cortado" % bb.name)
			check(vp.grow(1.0).encloses(bb.get_global_rect()) or (scene._left as Control).is_ancestor_of(bb) or (scene._right as Control).is_ancestor_of(bb),
					"botao %s dentro da tela" % bb.name)
	scene.free()


func test_tabs_and_subcategories_switch_without_windows() -> void:
	var scene: Node = _open()
	for t in GarageCategories.TABS:
		scene.set_tab(String(t[0]))
		_settle(scene)
		check_eq(scene._tab, String(t[0]), "aba %s" % t[0])
		check(scene._right.get_child_count() > 0, "%s: ficha preenchida" % t[0])
		for s in GarageCategories.SUBS[String(t[0])]:
			scene._set_sub(String(s[0]), false)
			check(scene._left.get_child_count() > 0 and scene._right.get_child_count() > 0, "%s > %s: lista e ficha" % [t[0], s[0]])
	for w in Engine.get_main_loop().root.find_children("*", "Window", true, false):
		check(not (w as Window).visible or w is PopupMenu, "nenhuma janela aberta (%s)" % w.name)
	scene.free()


func test_sheet_buy_install_remove_sell_with_real_data() -> void:
	var scene: Node = _open(300000, 0)
	var gs: Node = _gs()
	scene.set_tab("parts")
	scene._pick_slot("front_bumper", true)
	var d: PartDef = null
	for x in gs.parts_for_slot("front_bumper"):
		if not gs.owns(String(x.id)) and x.fame_required == 0 and x.price > 0 and x.price < 300000 and gs.part_fits_truck(x):
			d = x
			break
	check(d != null, "peca compravel no para-choque")
	if d == null:
		scene.free()
		return
	var id: String = String(d.id)
	var money0: int = gs.money()
	scene._select(id)
	check(scene.preview.active() and scene.preview.part_id == id, "tocar no cartao = previa no caminhao")
	check_eq((scene._right.find_child("SheetName", true, false) as Label).text, Tr.t("part." + id), "ficha com o nome da peca")
	var txt: String = _texts(scene._right)
	check(txt.contains("%d kg" % int(d.weight_kg)), "peso real do PartDef na ficha")
	check(txt.contains(Tr.yen(d.price)), "preco real na ficha")
	check(txt.contains(Tr.t("garage.compare_with", [Tr.t("part." + gs.installed_id("front_bumper"))])), "comparado com a peca instalada")
	check_eq(gs.money(), money0, "previa nao gasta")
	(scene._right.find_child("Primary", true, false) as Button).pressed.emit()
	check(gs.owns(id) and gs.installed_id("front_bumper") == id, "COMPRAR E INSTALAR")
	check_eq(gs.money(), money0 - d.price, "cobrou o preco uma vez")
	check(not scene.preview.active(), "a previa acabou (virou o caminhao de verdade)")
	check(scene._right.find_child("Remove", true, false) != null, "instalada: botao REMOVER")
	(scene._right.find_child("Remove", true, false) as Button).pressed.emit()
	check_eq(gs.installed_id("front_bumper"), "", "REMOVER tira do caminhao")
	scene._select(id)
	var sell: Button = scene._right.find_child("Sell", true, false) as Button
	check(sell != null, "comprada: botao VENDER")
	sell.pressed.emit()
	check(not gs.owns(id) and gs.money() == money0 - d.price + int(float(d.price) * 0.5), "VENDER devolve 50%")
	scene.free()


func test_no_money_and_fame_messages() -> void:
	var scene: Node = _open(0, 0)
	scene.set_tab("parts")
	scene._pick_slot("front_bumper", true)
	scene._select("fb_wrap_deck_wide")
	var b: Button = scene._right.find_child("Primary", true, false) as Button
	check(b != null and b.disabled, "sem Fama/saldo: COMPRAR desligado")
	var r: Label = scene._right.find_child("Reason", true, false) as Label
	check(r != null and r.text != "", "e o motivo aparece (%s)" % (r.text if r != null else "-"))
	scene.free()


func test_model_and_mech_sheets() -> void:
	var scene: Node = _open(2000000, 0)
	var gs: Node = _gs()
	scene.set_tab("model")
	check(_texts(scene._right).contains(Tr.t("garage.spec_title")), "modelo atual: ficha tecnica real (GarageInfoPanel)")
	scene._select("pinkbox")
	var b: Button = scene._right.find_child("Primary", true, false) as Button
	check(b != null and b.disabled, "modelo pago sem Fama: COMPRAR desligado")
	gs.profile["fame"] = 9999
	scene._sel = ""
	scene._refresh()
	scene._select("pinkbox")
	(scene._right.find_child("Primary", true, false) as Button).pressed.emit()
	check(gs.body_owned("pinkbox") and String(gs.profile["body"]) == "pinkbox", "comprou e usa o modelo (mesma regra do GameState.buy_body)")
	scene.set_tab("mech")
	scene._select("eng_i6_tuned")
	var m0: int = gs.money()
	(scene._right.find_child("Primary", true, false) as Button).pressed.emit()
	check(gs.owns_mech("eng_i6_tuned") and gs.money() == m0 - int(gs.mech_def("eng_i6_tuned").get("price")), "comprou o motor pelo preco do EngineDef")
	gs.new_profile()
	scene.free()
