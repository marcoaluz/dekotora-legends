extends TestCase
## T-273 na garagem de verdade: trocar a cabine pela ficha deixa a outra no padrao, PINTURA com CARGA / CABINE,
## MODELO > SALVOS com SALVAR MODELO, CARREGAR MODELO (lista do que falta) e APAGAR (dois toques).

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


func _open() -> Node:
	var gs: Node = _gs()
	gs.new_profile()
	gs.profile["money"] = 3000000
	gs.profile["fame"] = 900
	for id in ["visor_single_line", "mural_koi"]:   # T-389: era visor_basic (classica, saiu da loja)
		gs.buy(gs.part(id))
		gs.install(id)
	GaragePresets.kind = "cab"
	GaragePresets.drafts.clear()
	GaragePresets.confirm_delete = ""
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


func test_cab_switch_from_the_sheet_goes_to_default_and_back() -> void:
	var scene: Node = _open()
	var gs: Node = _gs()
	scene.set_tab("model")
	scene._set_sub("cab", false)
	scene._select("jac")
	(scene._right.find_child("Primary", true, false) as Button).pressed.emit()
	check_eq(CabCatalog.normalize(gs.profile["cab"]), "jac", "usa a JAC")
	check(not (gs.profile["installed"] as Dictionary).has("visor"), "JAC no padrao")
	check_eq(scene.stage.truck.cab_kind, "jac", "o palco montou a JAC")
	scene._select("chata")
	(scene._right.find_child("Primary", true, false) as Button).pressed.emit()
	check_eq(String(gs.profile["installed"].get("visor", "")), "visor_single_line", "chata voltou com a viseira")
	scene.free()
	gs.new_profile()


func test_paint_has_cargo_and_cab() -> void:
	var scene: Node = _open()
	var gs: Node = _gs()
	scene.set_tab("parts")
	scene._set_sub("paint", false)
	_settle(scene)
	var cab_btn: Button = scene._left.find_child("PaintPart_cab", true, false) as Button
	check(cab_btn != null and scene._left.find_child("PaintPart_body", true, false) != null, "botoes CARGA e CABINE")
	cab_btn.pressed.emit()
	check_eq(GarageShop.paint_part, "cab", "pintando a cabine")
	scene._refresh()
	var blue: Button = null
	for b in scene._left.find_children("*", "Button", true, false):
		if (b as Button).tooltip_text.begins_with(Tr.t("paint.azul")):
			blue = b
	check(blue != null, "cor azul na grade")
	if blue != null:
		blue.pressed.emit()
	check_eq(gs.paint_of("cab"), "#1d3f8a", "cabine azul")
	check_eq(gs.paint_of("body"), "#e9eef5", "carga continua branca")
	check(_texts(scene._right).contains(Tr.t("garage.paint_part.cab")), "ficha mostra a cor da cabine")
	GarageShop.paint_part = "body"
	scene.free()
	gs.new_profile()


func test_save_load_delete_in_saved_tab() -> void:
	var scene: Node = _open()
	var gs: Node = _gs()
	scene.set_tab("model")
	scene._set_sub("saved", false)
	_settle(scene)
	var fixed: Control = scene._ui["left_fixed"]
	var ed: LineEdit = fixed.find_child("PresetName", true, false) as LineEdit
	var sb: Button = fixed.find_child("SavePreset", true, false) as Button
	check(ed != null and sb != null, "campo do nome e SALVAR MODELO")
	ed.text = "Exposição"
	ed.text_changed.emit("Exposição")
	sb.pressed.emit()
	check_eq(gs.presets("cab").size(), 1, "salvou o modelo de cabine")
	check(scene._cards.has("cab:Exposição"), "cartao do modelo na lista")
	check(_texts(scene._right).contains("Exposição"), "ficha do modelo escolhido")
	gs.select_cab("jac")
	gs.sell("visor_single_line")
	scene._select("cab:Exposição")
	check(_texts(scene._right).contains(Tr.t("garage.presets.why.not_owned")), "ficha lista o que falta")
	(scene._right.find_child("Primary", true, false) as Button).pressed.emit()
	check(not (gs.profile["installed"] as Dictionary).has("visor"), "peca vendida nao entra")
	scene._sel = "cab:Exposição"
	scene._refresh()
	Dialogos.fechar_todos()
	var del: Button = scene._right.find_child("DeletePreset", true, false) as Button
	del.pressed.emit()
	check_eq(gs.presets("cab").size(), 1, "1o toque so pede confirmacao")
	var dlg: DialogoDekotora = Dialogos.atual()            # T-466: confirmacao no DialogoDekotora
	check(dlg != null and dlg.name == "PresetDelete", "confirmacao aberta")
	if dlg != null:
		(dlg.buttons["nao"] as Button).pressed.emit()
	check_eq(gs.presets("cab").size(), 1, "CANCELAR nao apaga")
	del = scene._right.find_child("DeletePreset", true, false) as Button
	del.pressed.emit()
	dlg = Dialogos.atual()
	if dlg != null:
		(dlg.buttons["sim"] as Button).pressed.emit()
	check_eq(gs.presets("cab").size(), 0, "apagou")
	(fixed.find_child("Kind_body", true, false) as Button).pressed.emit()
	check_eq(GaragePresets.kind, "body", "lista da carga")
	GaragePresets.kind = "cab"
	scene.free()
	gs.new_profile()


func test_saved_tab_row_fits_left_panel_and_limit() -> void:
	# a garagem e desenhada na base 960x540 com "expand": 1920x1080, 1600x900 e 1366x768 tem o mesmo layout (T-271);
	# os prints das 3 resolucoes estao em docs/capturas_t273/
	var scene: Node = _open()
	var gs: Node = _gs()
	for i in 10:
		gs.save_preset("cab", "Modelo número %d" % i)
	scene.set_tab("model")
	scene._set_sub("saved", false)
	_settle(scene)
	var left: Control = scene._ui["left_panel"]
	var fixed: Control = scene._ui["left_fixed"]
	var row: Control = fixed.find_child("SaveRow", true, false) as Control
	check(row != null and row.get_combined_minimum_size().x <= left.size.x + 1.0,
		"linha do nome cabe no painel (%.0f <= %.0f)" % [row.get_combined_minimum_size().x if row else -1.0, left.size.x])
	var sb: Button = fixed.find_child("SavePreset", true, false) as Button
	check(sb != null and sb.disabled, "cheio (10) desliga SALVAR")
	check(_texts(fixed).contains(Tr.t("garage.presets.full", [ProfileBuilds.MAX_PRESETS])), "aviso do limite")
	check_eq(scene._cards.size(), 10, "10 cartoes na lista")
	scene.free()
	gs.new_profile()
