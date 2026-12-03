extends TestCase
## T-592: na garagem o botao de acao da ficha (USAR ESTE MODELO, USAR ESTA CABINE, COMPRAR, COMPRAR E INSTALAR,
## INSTALAR, REMOVER, VENDER...) fica numa barra FIXA embaixo da ficha: sempre dentro da area visivel, sem rolar, com a
## interface do PC (1,0) e com a do celular (1,35, a maior do UiScale), numa tela de 1200x540. A ficha tecnica longa
## rola por cima da barra. Prints do Marco (celular 2712x1220): o botao ficava abaixo da dobra e parecia nao existir.
## Tambem: a lista de encaixes abre no lugar dos cartoes (nada cortado embaixo dela) e a caixa do Oyassan fica no
## centro, sem cobrir a lista nem a ficha.

const IN_TREE := true
const SCREEN := Vector2i(1200, 540)
const SCALES: Array[float] = [1.0, 1.35]


func _root() -> Window:
	return (Engine.get_main_loop() as SceneTree).root


func _gs() -> Node:
	return _root().get_node("GameState")


func _settle(n: Node) -> void:
	for pass_i in 4:
		_sort(n)


func _sort(n: Node) -> void:
	if n is Control:
		(n as Control).update_minimum_size()
	if n is Container:
		(n as Container).notification(Container.NOTIFICATION_SORT_CHILDREN)
	for c in n.get_children():
		_sort(c)


## Abre a garagem na tela de 1200x540 com o fator `f` (devolve [cena, tamanho antigo, fator antigo]).
func _open(f: float) -> Array:
	var root: Window = _root()
	var old: Array = [root.size, root.content_scale_factor]
	root.size = SCREEN
	root.content_scale_factor = f
	var gs: Node = _gs()
	gs.new_profile()
	gs.profile["money"] = 1000                       # pouco dinheiro: COMPRAR desligado com o motivo embaixo (pior caso)
	gs.profile["fame"] = 900
	var scene: Node = (load("res://scenes/garage/garage.tscn") as PackedScene).instantiate()
	root.add_child(scene)
	_layout(scene)
	return [scene, old]


func _layout(scene: Node) -> void:
	var ui: Control = scene._ui["root"] as Control
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)   # acompanha a tela do fator novo
	_settle(ui)


func _close(opened: Array) -> void:
	var scene: Node = opened[0]
	scene.free()
	_root().size = opened[1][0]
	_root().content_scale_factor = opened[1][1]
	_gs().new_profile()


## Confere a barra da ficha aberta agora: tem botao, esta fora da rolagem e cada botao cabe inteiro na placa e na tela.
func _check_foot(scene: Node, tag: String, want: String = "") -> void:
	_layout(scene)
	var foot: Control = scene._ui["sheet_foot"] as Control
	var sc: ScrollContainer = (scene._ui["sheet"] as Control).get_parent() as ScrollContainer
	var plate: Control = scene._ui["right_panel"] as Control
	var vp: Rect2 = scene.get_viewport().get_visible_rect()
	check(foot.visible, "%s: barra de acoes a vista" % tag)
	check(not sc.is_ancestor_of(foot), "%s: a barra nao rola com a ficha" % tag)
	var buttons: Array[Node] = foot.find_children("*", "Button", true, false)
	check(not buttons.is_empty(), "%s: barra com botao" % tag)
	var texts: PackedStringArray = []
	for n in buttons:
		var b: Button = n as Button
		var r: Rect2 = b.get_global_rect()
		texts.append(b.text)
		check(r.size.y >= 30.0 and r.size.x >= 60.0, "%s: %s com tamanho de toque (%s)" % [tag, b.text, r.size])
		check(plate.get_global_rect().grow(1.0).encloses(r), "%s: %s dentro da placa da ficha (%s em %s)" % [tag, b.text, r, plate.get_global_rect()])
		check(vp.grow(1.0).encloses(r), "%s: %s dentro da tela (%s em %s)" % [tag, b.text, r, vp])
	if want != "":
		check(want in texts, "%s: a barra tem %s (veio %s)" % [tag, want, texts])
	var prim: Button = foot.find_child("Primary", true, false) as Button
	if prim != null:
		check(prim.get_global_rect().size.y >= 40.0, "%s: acao principal (neon) alta, ~44 dp no celular" % tag)
	check(sc.get_global_rect().size.y >= 40.0, "%s: sobra lugar para a ficha rolar (%.0f)" % [tag, sc.get_global_rect().size.y])


func _other_body(gs: Node, owned: bool) -> String:
	var cur: String = String(gs.profile.get("body", ""))
	for k in GarageLists.BODIES:
		if String(k) != cur and gs.body_owned(String(k)) == owned:
			return String(k)
	return ""


func test_model_sheets_keep_use_button_in_view() -> void:
	for f in SCALES:
		var o: Array = _open(f)
		var scene: Node = o[0]
		var gs: Node = _gs()
		var tag: String = "x%.2f" % f
		scene.set_tab("model")
		_check_foot(scene, tag + " carroceria em uso", Tr.t("garage.use_body"))
		var mine: String = _other_body(gs, true)
		check(mine != "", "perfil novo tem outro bau (para trocar sem comprar)")
		scene._select(mine)
		_check_foot(scene, tag + " bau ja seu (" + mine + ")", Tr.t("garage.use_body"))
		var sc: ScrollContainer = (scene._ui["sheet"] as Control).get_parent() as ScrollContainer
		if f > 1.2:                                     # a ficha e maior que o lugar: e por isso que precisa da barra
			check(sc.get_v_scroll_bar().max_value > sc.get_global_rect().size.y + 1.0, "%s: a ficha do bau rola (e maior que a placa)" % tag)
		var buy: String = _other_body(gs, false)
		scene._select(buy)
		_check_foot(scene, tag + " bau para comprar (" + buy + ")", Tr.t("garage.buy"))
		scene._set_sub("cab", false)
		var cur_cab: String = CabCatalog.normalize(gs.profile.get("cab", ""))
		_check_foot(scene, tag + " cabine em uso", Tr.t("garage.use_cab"))
		for c in CabCatalog.IDS:
			if String(c) != cur_cab and not TruckNode.FIXED_CAB.has(String(gs.profile.get("body", ""))):
				scene._select(String(c))
				_check_foot(scene, tag + " cabine " + String(c), Tr.t("garage.use_cab"))
				var b: Button = scene._right.find_child("Primary", true, false) as Button
				check(b != null and not b.disabled, "%s: USAR ESTA CABINE aceso" % tag)
				break
		_close(o)


func test_part_and_mech_sheets_keep_actions_in_view() -> void:
	for f in SCALES:
		var o: Array = _open(f)
		var scene: Node = o[0]
		var gs: Node = _gs()
		var tag: String = "x%.2f" % f
		var mine: PartDef = gs.part("fb_basic")
		gs.add_owned(mine)
		gs.install("fb_basic")
		scene.set_tab("parts")
		scene._pick_slot("front_bumper", true)
		scene._select("fb_basic")
		_check_foot(scene, tag + " peca instalada", Tr.t("garage.remove"))
		check(scene._right.find_child("Sell", true, false) != null, "%s: VENDER na barra" % tag)
		scene.preview_part("fb_box_steps")
		_check_foot(scene, tag + " previa da peca", Tr.t("garage.buy_install"))
		check(scene._right.find_child("Reason", true, false) != null, "%s: motivo (sem dinheiro) junto do botao" % tag)
		check(scene._right.find_child("PreviewBack", true, false) != null, "%s: VOLTAR AO ATUAL na barra" % tag)
		scene.end_preview()
		scene.set_tab("mech")
		scene._select("eng_v8")
		_check_foot(scene, tag + " motor", Tr.t("garage.buy"))
		_close(o)


func test_slot_list_takes_the_cards_place() -> void:
	for f in SCALES:
		var o: Array = _open(f)
		var scene: Node = o[0]
		var tag: String = "x%.2f" % f
		scene.set_tab("parts")
		scene._slot_list = true
		scene._refresh()
		_layout(scene)
		var left: VBoxContainer = scene._left
		check(left.find_child("SlotListPanel", true, false) != null, "%s: lista aberta na area dos cartoes" % tag)
		check(left.find_child("SlotCards", true, false) == null, "%s: sem cartoes espremidos embaixo da lista" % tag)
		var fixed: Control = scene._ui["left_fixed"] as Control
		check(fixed.get_combined_minimum_size().y < 60.0, "%s: a parte fixa continua so com o seletor (%.0f)" % [tag, fixed.get_combined_minimum_size().y])
		_close(o)


func test_mechanic_box_stays_in_the_center() -> void:
	for f in SCALES:
		var o: Array = _open(f)
		var scene: Node = o[0]
		var tag: String = "x%.2f" % f
		var talk: MechanicTalkBox = scene.get("_talk") as MechanicTalkBox
		if talk == null:                                  # sem retrato do Oyassan nesta copia: nada a conferir
			_close(o)
			continue
		talk.quiet = true
		scene.set_tab("model")
		scene.mechanic_say("tab_model", true)
		_layout(scene)
		var r: Rect2 = talk.get_global_rect()
		var vp: Rect2 = scene.get_viewport().get_visible_rect()
		check(talk.visible and r.size.y > 0.0, "%s: Oyassan falando" % tag)
		check(vp.grow(1.0).encloses(r), "%s: caixa dentro da tela" % tag)
		for k in ["left_panel", "right_panel"]:
			check(not r.intersects((scene._ui[k] as Control).get_global_rect().grow(-1.0)), "%s: caixa nao cobre %s" % [tag, k])
		check(not r.intersects((scene._ui["back"] as Control).get_global_rect()), "%s: caixa nao cobre a barra de baixo" % tag)
		check(r.size.y <= vp.size.y * 0.32, "%s: caixa baixa (%.0f de %.0f)" % [tag, r.size.y, vp.size.y])
		var lbl: Label = null
		for n in talk.find_children("*", "Label", true, false):
			if (n as Label).text == talk.current_text():
				lbl = n as Label
		check(lbl != null and lbl.visible_characters_behavior == TextServer.VC_CHARS_AFTER_SHAPING,
				"%s: a fala inteira ja ocupa as linhas dela (nao cresce enquanto digita)" % tag)
		talk.skip()
		_close(o)
