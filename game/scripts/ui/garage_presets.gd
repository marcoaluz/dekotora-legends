class_name GaragePresets
extends RefCounted
## T-273: MODELO > SALVOS da garagem. Modelos salvos separados de CABINE e de CARGA (ate ProfileBuilds.MAX_PRESETS de
## cada, com nome). Esquerda: CABINE / CARGA, o campo do nome e SALVAR MODELO (fixos) e os cartoes dos modelos da parte
## (rolagem). Direita: o modelo escolhido com o que vai entrar e o que falta (nao tem / nao cabe), CARREGAR MODELO e
## APAGAR (confirmacao no DialogoDekotora, T-466). Tudo passa pelo GameState (grava, avisa a rede e redesenha a tela).

## Parte mostrada ("cab" | "body"). Fica entre um redesenho e outro.
static var kind: String = "cab"
## Texto digitado no campo do nome de cada parte (o redesenho da tela recria o campo).
static var drafts: Dictionary = {}
## Modelo esperando a confirmacao do APAGAR ("" = nenhum).
static var confirm_delete: String = ""


## T-466: "Apagar o modelo salvo?" (DialogoDekotora, perigo): answers "sim" / "nao" (Esc / Back = "nao").
static func ask_delete(parent: Node, preset_name: String) -> DialogoDekotora:
	return Dialogos.confirmar(Tr.t("garage.presets.delete_q"), Tr.t("garage.presets.delete_text", [preset_name]),
			Tr.t("garage.presets.delete"), Tr.t("menu.cancel"), true, {"nome": "PresetDelete", "icone": "trash", "pai": parent})


static func sel_id(k: String, name: String) -> String:
	return "%s:%s" % [k, name]


## Nome da cabine/carga em uso (para o texto e a sugestao de nome).
static func current_name(gs: Node, k: String) -> String:
	if k == ProfileBuilds.CAB:
		return Tr.t("cab." + BuildOps.cab_key(gs))
	return Tr.t("body." + String(gs.profile.get("body", "base")))


static func _parts_count(b: Dictionary) -> int:
	return (b.get("installed", {}) as Dictionary).size()


## Parte fixa (acima da rolagem) e cartoes dos modelos da parte escolhida.
static func build(fixed: VBoxContainer, box: VBoxContainer, scr: Node, sel: String, out: Dictionary) -> void:
	out.clear()
	var gs: Node = scr.gs
	if not ProfileBuilds.is_kind(kind):
		kind = ProfileBuilds.CAB
	var row := HBoxContainer.new()
	row.name = "PresetKinds"
	row.add_theme_constant_override("separation", 4)
	fixed.add_child(row)
	for k in ProfileBuilds.KINDS:
		var kk: String = String(k)
		var n: int = gs.presets(kk).size()
		var b: Button = GarageStyle.chip_button("%s %d/%d" % [Tr.t("garage.presets.kind." + kk).to_upper(), n, ProfileBuilds.max_presets(gs.profile)],
				"car_front" if kk == ProfileBuilds.CAB else "package", kk == kind, 32)
		GarageKeys.fit(b, 12, 9)
		b.name = "Kind_" + kk
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(func() -> void:
			if kind != kk:
				kind = kk
				confirm_delete = ""
				AudioBus.play_ui("ui_select")
				scr._sel = ""
				scr.stage.focus_view("front" if kk == ProfileBuilds.CAB else "side")
				scr._refresh())
		row.add_child(b)
	var cur: Dictionary = ProfileBuilds.capture(gs.profile, kind)
	var info: Label = GarageStyle.text(Tr.t("garage.presets.in_use", [current_name(gs, kind), _parts_count(cur)]), 11, GarageStyle.DIM)
	info.name = "InUse"
	fixed.add_child(info)
	var save_row := HBoxContainer.new()
	save_row.name = "SaveRow"
	save_row.add_theme_constant_override("separation", 4)
	fixed.add_child(save_row)
	var suggestion: String = ProfileBuilds.suggest_name(gs.profile, kind, current_name(gs, kind))
	var ed := LineEdit.new()
	ed.name = "PresetName"
	ed.max_length = ProfileBuilds.NAME_MAX
	ed.placeholder_text = suggestion
	ed.text = String(drafts.get(kind, ""))
	ed.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ed.custom_minimum_size = Vector2(60, 30)
	ed.add_theme_font_size_override("font_size", 14)              # visor de vidro (tema da garagem, T-333)
	save_row.add_child(ed)
	var sb: Button = GarageKeys.key(Tr.t("garage.presets.save"), "save", false, 32, 13, false)
	sb.name = "SavePreset"
	save_row.add_child(sb)
	var hint: Label = GarageStyle.text("", 11, GarageStyle.DIM)
	hint.name = "SaveHint"
	fixed.add_child(hint)
	var update_hint := func(t: String) -> void:
		var nm: String = t if ProfileBuilds.clean_name(t) != "" else suggestion
		var why: String = ProfileBuilds.save_block(gs.profile, kind, nm)
		hint.text = Tr.t("garage.presets.full", [ProfileBuilds.max_presets(gs.profile)]) if why == "full" else (Tr.t("garage.presets.replace")
				if ProfileBuilds.find_preset(gs.profile, kind, nm) >= 0 else "")
		if why == "full" and VipState.on():                     # T-496: o VIP guarda +5 (so com o interruptor)
			hint.text += " " + VipUi.presets_note(gs.profile)
		hint.add_theme_color_override("font_color", GarageStyle.BAD if why == "full" else GarageStyle.DIM)
		hint.visible = hint.text != ""
		sb.disabled = why != ""
	update_hint.call(ed.text)
	ed.text_changed.connect(func(t: String) -> void:
		drafts[kind] = t
		update_hint.call(t))
	var do_save := func() -> void:
		var nm: String = ProfileBuilds.clean_name(ed.text)
		if nm == "":
			nm = suggestion
		var why: String = gs.save_preset(kind, nm)
		if why != "":
			AudioBus.play_ui("ui_error")
			scr.flash(Tr.t("garage.presets.full", [ProfileBuilds.max_presets(gs.profile)]) if why == "full" else Tr.t("garage.presets.no_name"))
			return
		drafts.erase(kind)
		AudioBus.play_ui("ui_buy")
		scr._sel = sel_id(kind, nm)
		scr.flash(Tr.t("garage.presets.saved", [nm]))
		scr._refresh()
	sb.pressed.connect(do_save)
	ed.text_submitted.connect(func(_t: String) -> void: do_save.call())
	var list: Array = gs.presets(kind)
	if list.is_empty():
		box.add_child(GarageStyle.text(Tr.t("garage.presets.empty." + kind), 12, GarageStyle.DIM))
		return
	var g: GridContainer = GarageCards.grid()
	box.add_child(g)
	for pr in list:
		if not (pr is Dictionary):
			continue
		var p: Dictionary = pr
		var nm2: String = String(p.get("name", "?"))
		var id: String = sel_id(kind, nm2)
		var pl: Dictionary = gs.preset_plan(kind, nm2)
		var miss: int = (pl.get("missing", []) as Array).size()
		var from: String = String(p.get("from", ""))
		var cinfo: Dictionary = {"id": id, "name": nm2, "kind": "cabs" if kind == ProfileBuilds.CAB else "bodies",
			"thumb": from, "fallback": "cabs" if kind == ProfileBuilds.CAB else "bodies", "state": GarageCards.State.OWNED,
			"selected": id == sel,
			"status": Tr.t("garage.presets.card_missing", [miss]) if miss > 0 else Tr.t("garage.presets.card_parts", [_parts_count(p)]),
			"status_color": UiTheme.WARN if miss > 0 else Color(0, 0, 0, 0)}
		var c: PanelContainer = GarageCards.card(cinfo, Callable(scr, "_select"), Callable(scr, "_focus_primary"))
		g.add_child(c)
		out[id] = c


## Ficha do painel direito: o modelo escolhido ou, sem escolha, o que e um modelo salvo.
static func sheet(box: VBoxContainer, scr: Node, sel: String) -> void:
	var gs: Node = scr.gs
	var sp: PackedStringArray = ProfileBuilds.split_arg(sel)
	if sel == "" or not ProfileBuilds.is_kind(sp[0]) or ProfileBuilds.find_preset(gs.profile, sp[0], sp[1]) < 0:
		box.add_child(GarageKit.engraved(Tr.t("garage.presets.title"), "book", 12))
		box.add_child(GarageStyle.text(Tr.t("garage.presets.help", [ProfileBuilds.max_presets(scr.gs.profile)]), 12, GarageStyle.DIM))
		box.add_child(GarageStyle.text(Tr.t("garage.presets.help2"), 12, GarageStyle.DIM))
		return
	var k: String = sp[0]
	var pl: Dictionary = gs.preset_plan(k, sp[1])
	var from: String = String(pl.get("from", ""))
	var from_name: String = Tr.t(("cab." if k == ProfileBuilds.CAB else "body.") + from) if from != "" else "?"
	GarageSheet.header(box, "cabs" if k == ProfileBuilds.CAB else "bodies", from, "cabs" if k == ProfileBuilds.CAB else "bodies",
			String(pl.get("name", sp[1])), Tr.t("garage.presets.sheet_sub." + k, [from_name]))
	var ab: VBoxContainer = GarageSheet.actions(box)   # T-592: barra fixa embaixo da ficha
	var lb: Button = GarageSheet.primary(ab, Tr.t("garage.presets.load"), "folder-open")
	lb.name = "Primary"
	lb.pressed.connect(func() -> void:
		var res: Dictionary = gs.load_preset(k, sp[1])
		if not bool(res.get("ok", false)):
			AudioBus.play_ui("ui_error")
			return
		AudioBus.play_ui("ui_buy")
		confirm_delete = ""
		var miss: int = (res.get("missing", []) as Array).size()
		scr.flash(Tr.t("garage.presets.loaded", [String(res["name"]), (res["install"] as Dictionary).size()])
				+ ("" if miss == 0 else "  " + Tr.t("garage.presets.loaded_missing", [miss]))))
	box.add_child(GarageStyle.text(Tr.t("garage.presets.load_hint." + k, [current_name(gs, k)]), 11, GarageStyle.DIM))
	var db: Button = GarageSheet.secondary(ab, Tr.t("garage.presets.delete"), "trash")
	db.name = "DeletePreset"
	db.pressed.connect(func() -> void:              # T-466: o 2o toque e o APAGAR do DialogoDekotora (antes: "toque de novo")
		confirm_delete = sel
		AudioBus.play_ui("ui_select")
		ask_delete(scr, sp[1]).answered.connect(func(id: String) -> void:
			confirm_delete = ""
			if id != "sim" or not is_instance_valid(scr):
				return
			if gs.delete_preset(k, sp[1]):
				AudioBus.play_ui("ui_select")
				scr.flash(Tr.t("garage.presets.deleted", [sp[1]]))
				scr._sel = ""
				scr._refresh()))
	var missing: Array = pl.get("missing", []) as Array
	if not missing.is_empty():                       # o que falta primeiro (e o que o jogador precisa ver)
		GarageSheet.section(box, "garage.presets.missing_title")
		for m in missing:
			var mid: String = String((m as Dictionary).get("id", ""))
			var why: String = String((m as Dictionary).get("why", ""))
			var ml: Label = GarageKit.lamp_text(box, "%s — %s" % [_item_name(gs, mid), Tr.t("garage.presets.why." + why)],
					KitPalette.LED_RED, 13, KitPalette.LED_RED.lightened(0.3))
			ml.name = "Missing"
	GarageSheet.section(box, "garage.presets.what")
	var inst: Dictionary = pl.get("install", {}) as Dictionary
	for slot in inst:
		var id: String = String(inst[slot])
		GarageKit.lamp_text(box, Tr.t("part." + id) if gs.part(id) != null else id, KitPalette.LED_GREEN, 13)
	if inst.is_empty():
		box.add_child(GarageStyle.text(Tr.t("garage.presets.no_parts"), 11, GarageStyle.DIM))
	var hex: String = String(pl.get("paint", ""))
	if hex != "":
		box.add_child(GarageSheet.paint_chip("PresetSwatch", Color(hex), 16.0))
		GarageSheet.stat(box, "paintbrush", Tr.t("garage.presets.paint"), _paint_name(hex))
	var dec: Array = pl.get("decals", []) as Array
	if not dec.is_empty():
		GarageSheet.stat(box, "sticker", Tr.t("garage.decals"), str(dec.size()))


static func _paint_name(hex: String) -> String:
	for pp in StyleCatalog.PAINTS:
		if String(pp["hex"]).to_lower() == hex.to_lower():
			return Tr.t("paint." + String(pp["id"]))
	return hex


static func _item_name(gs: Node, id: String) -> String:
	if id.begins_with("paint:"):
		return Tr.t("garage.presets.paint") + " " + _paint_name(id.substr(6))
	if id.begins_with("decal:"):
		return Tr.t("garage.decals") + " " + GarageDecals.decal_name(id.substr(6))
	return Tr.t("part." + id) if gs.part(id) != null else id
