class_name GarageActionBar
extends RefCounted
## T-592: the ACTION BAR of the garage sheet. The buttons of the item (USAR ESTE MODELO, USAR ESTA CABINE, COMPRAR,
## COMPRAR E INSTALAR, INSTALAR, REMOVER, VENDER, REPARAR...) sit in a bar pinned under the sheet (`SheetFoot`,
## GarageLayout), always in view; the long technical sheet scrolls above it. Same pattern as ACEITAR in the freight
## market: the action where the thumb is. Marco's phone prints: the button was under the fold and looked missing.
## Bar = a groove + the neon (main action) + the reason it is off + secondary keys 2 by 2.

## T-592: onde vao os botoes de acao da ficha. Na garagem = a barra fixa embaixo da ficha (`SheetFoot`, sempre a vista:
## a ficha longa rola por cima dela); fora dela (sem a barra) = o titulo "Acoes" e os botoes no proprio `box`, como antes.
## Avisos sobre a acao (o que sai ao instalar, falta de unidade) ficam no `box`; o motivo de nao poder vai junto do botao.
static func of(box: VBoxContainer) -> VBoxContainer:
	var foot: Object = box.get_meta("sheet_foot", null) as Object
	if foot is VBoxContainer and is_instance_valid(foot):
		var f: VBoxContainer = foot as VBoxContainer
		if f.get_child_count() == 0 or f.get_child(0).is_queued_for_deletion():
			f.add_child(GarageKit.groove())            # sulco no aco: separa a barra do que rola
		return f
	GarageSheet.section(box, "garage.sheet_actions")
	return box


## T-592: teclas secundarias da barra de acoes. Uma so = largura toda com icone; duas ou mais = lado a lado, de 2 em 2,
## sem icone (texto longo quebra em 2 linhas, nunca corta). `specs` = [{name, text, icon, press: Callable, disabled}].
static func keys(ab: VBoxContainer, specs: Array) -> Array[Button]:
	var out: Array[Button] = []
	if specs.size() == 1:
		var d: Dictionary = specs[0]
		var b1: Button = GarageSheet.secondary(ab, String(d["text"]), String(d.get("icon", "")))
		_spec(b1, d)
		out.append(b1)
		return out
	var row: HBoxContainer = null
	for i in specs.size():
		if i % 2 == 0:
			row = HBoxContainer.new()
			row.name = "KeyRow%d" % (i / 2)
			row.add_theme_constant_override("separation", 4)
			ab.add_child(row)
		var d2: Dictionary = specs[i]
		var b: Button = GarageKeys.key(String(d2["text"]), "", false, 34, 13, false)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.size_flags_stretch_ratio = 1.0
		GarageKeys.fit(b, 13, 10, true)
		b.tooltip_text = String(d2["text"])
		row.add_child(b)
		_spec(b, d2)
		out.append(b)
	return out


static func _spec(b: Button, d: Dictionary) -> void:
	b.name = String(d.get("name", b.name))
	b.disabled = bool(d.get("disabled", false))
	var cb: Callable = d.get("press", Callable()) as Callable
	if cb.is_valid():
		b.pressed.connect(cb)


## Acoes da peca na barra `ab` (T-592): o neon (COMPRAR E INSTALAR / INSTALAR), o motivo, e as teclas (SO COMPRAR,
## VER NO CAMINHAO / VOLTAR AO ATUAL, REMOVER, VENDER) de 2 em 2. Os avisos do que sai ao instalar ficam na ficha (`box`).
static func part(box: VBoxContainer, ab: VBoxContainer, scr: Node, d: PartDef, st: int) -> void:
	var gs: Node = scr.gs
	var id: String = String(d.id)
	var specs: Array = []
	if not gs.owns(id):
		var why: String = gs.can_buy(d)
		var b: Button = GarageSheet.primary(ab, Tr.t("garage.buy_install"), "check")   # o preco esta na linha de estado, logo acima
		b.disabled = why != ""
		b.pressed.connect(func() -> void: scr.buy_install(id))
		GarageSheet.reason(ab, why)
		specs.append({"name": "BuyOnly", "text": Tr.t("garage.buy_only"), "icon": "package", "disabled": why != "",
				"press": func() -> void: scr.shop.buy_only(d)})
	elif st != GarageCards.State.INSTALLED:
		var bi: Button = GarageSheet.primary(ab, Tr.t("garage.install"), "check")
		bi.disabled = gs.can_install(id) != ""                # T-272 etapa 3: mesma regra do GameState/servidor
		bi.pressed.connect(func() -> void:
			AudioBus.play_ui("ui_select")
			gs.install(id))
	var back_cb: Callable = func() -> void:
		AudioBus.play_ui("ui_select")
		scr.end_preview()
	var remove_cb: Callable = func() -> void:
		AudioBus.play_ui("ui_select")
		gs.uninstall(String(d.slot))
	var sell_cb: Callable = func() -> void:
		AudioBus.play_ui("ui_buy")
		gs.sell(id)
	if scr.preview.part_id == id:
		specs.append({"name": "PreviewBack", "text": Tr.t("garage.preview_back"), "icon": "rotate-ccw", "press": back_cb})
	elif st != GarageCards.State.INSTALLED:
		specs.append({"name": "PreviewShow", "text": Tr.t("garage.preview_show"), "icon": "eye",
				"press": func() -> void: scr.preview_part(id)})
	if st == GarageCards.State.INSTALLED:
		specs.append({"name": "Remove", "text": Tr.t("garage.remove"), "icon": "rotate-ccw", "press": remove_cb})
	if gs.owns(id):
		specs.append({"name": "Sell", "text": "%s  +%s" % [Tr.t("garage.sell"), Tr.yen(EcoGame.sell_value(gs, d))], "icon": "coins",
				"press": sell_cb})
	keys(ab, specs)
	if st != GarageCards.State.INSTALLED:                   # T-272 etapa 3 (P9): avisa o que sai ao instalar (grade x frisos)
		for s in PartRules.conflicts_of(String(d.slot)):
			if gs.installed_id(String(s)) != "":
				var sw: Label = GarageSheet.note(box, Tr.t("garage.exclusive_swap", [Tr.t("part." + gs.installed_id(String(s)))]), KitPalette.LED_AMBER)
				sw.name = "ExclusiveSwap"
		if String(d.slot) in ["front_bumper", "front_lip"] and gs.installed_id("aux_lights") != "":   # T-272 e4a (P14); T-281: extensao
			var inst: Dictionary = (gs.profile["installed"] as Dictionary).duplicate()
			inst[String(d.slot)] = id
			if not PartRules.drop_dependents(inst, String(gs.profile.get("body", "base")), String(gs.profile.get("cab", ""))).is_empty():
				var ad: Label = GarageSheet.note(box, Tr.t("garage.aux_drop"), KitPalette.LED_AMBER)
				ad.name = "AuxDrop"
