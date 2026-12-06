class_name DiaryBosses
extends RefCounted
## T-606 (PROMPT 32 Parte 2, etapa 2; docs/CORRIDA_E_CHEFES.md 8.2): the bosses' page of the DIÁRIO DE DIREÇÃO. Under the
## stretches, one entry per Campaign boss (campaign order): his name and the nickname of his style; before the first win
## only the short hint of the duel opening and "win to reveal"; after a win the FULL hint (signature = what he does,
## weakness = how to beat him) and the red VENCIDO stamp. Only with the switch chefes_personalidade (BossProfile); off =
## nothing is added and the Diary is the one of before. Read only (the profile is never written).


## What the page prints about each boss (pure, tests). Empty with the switch off.
static func entries(gs: Node) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if not EconomyFlags.is_on("chefes_personalidade"):
		return out
	var camp: CampaignDef = CampaignDef.main()
	if camp == null:
		return out
	var order: Array[String] = []
	var won: Dictionary = {}
	var save: Dictionary = (gs.profile as Dictionary).duplicate(true)   # T-621: CampaignProgress.won may migrate old ids:
	for s in camp.all_stages():                                         # on a copy, so the Diary never writes the profile
		if not s.boss:
			continue
		var rid: String = String(s.rival_id)
		if rid == "":
			var r: RouteDef = s.route()
			rid = String(r.rival_id) if r != null else ""
		if rid == "":
			continue
		if not rid in order:
			order.append(rid)
		if CampaignProgress.won(save, String(s.id)):
			won[rid] = true
	for rid in order:
		var prof: BossProfile = BossProfile.find(StringName(rid))
		var rv: RivalDef = RivalCatalog.find(rid)
		if prof == null or rv == null:
			continue
		var beaten: bool = won.has(rid)
		out.append({"id": rid, "name": RivalDef.shown_name(rv), "style": Tr.t(prof.style_key), "beaten": beaten,
			"hint": Tr.t(prof.hint_key), "signature": Tr.t(prof.signature_key) if beaten else "",
			"weakness": Tr.t(prof.weakness_key) if beaten else ""})
	return out


## Adds the bosses' caption and entries to the logbook page (DiaryKit.page), above its empty ruled lines.
static func append(page: PanelContainer, gs: Node) -> void:
	var list_: Array[Dictionary] = entries(gs)
	if list_.is_empty():
		return
	var list: VBoxContainer = page.get_meta("list") as VBoxContainer
	var blank: Node = list.get_node_or_null("BlankLines")
	var rows: Array[Control] = page.get_meta("rows")
	var stamps: Array[Hanko] = page.get_meta("stamps")
	var head: HBoxContainer = DiaryKit._ruled(DiaryKit.LINE)
	head.name = "BossCaption"
	var gap := Control.new()
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	DiaryKit._cell(head, gap, DiaryKit.MARGIN_X - DiaryKit.PAD_L - 4.0)
	var cap: Label = FreightKit.display(Tr.t("diary.bosses_title").to_upper(), 12, DiaryKit.INK_DIM)
	cap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(cap)
	DiaryKit._end(head)
	_add(list, head, blank)
	for e in list_:
		var row: HBoxContainer = entry(e)
		_add(list, row, blank)
		rows.append(row)
		var hk: Hanko = row.find_child("Stamp", true, false) as Hanko
		if hk != null:
			stamps.append(hk)


static func _add(list: VBoxContainer, c: Control, blank: Node) -> void:
	list.add_child(c)
	if blank != null:
		list.move_child(c, blank.get_index())


## One boss on three ruled lines: crest, name · style, then the hint (or signature + weakness after a win), stamp.
static func entry(e: Dictionary) -> HBoxContainer:
	var beaten: bool = bool(e["beaten"])
	var row: HBoxContainer = DiaryKit._ruled(DiaryKit.LINE * 3.0)
	row.name = "BossEntry"
	row.set_meta("boss", e)
	var ink: Color = KitPalette.INK
	var crest: KamonIcon = KamonIcon.make("laurel" if beaten else "road", 22.0, Color(ink, 0.85))
	DiaryKit._cell(row, crest, DiaryKit.MARGIN_X - DiaryKit.PAD_L - 4.0)
	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	v.add_theme_constant_override("separation", 1)
	row.add_child(v)
	var nm: Label = FreightKit.display("%s · %s" % [String(e["name"]), String(e["style"]).to_upper()], 17, ink)
	nm.name = "BossName"
	nm.custom_minimum_size = Vector2(40, 0)
	v.add_child(LabelFit.attach(nm, 11))
	var lines: Array[String] = []
	if beaten:
		lines.append(Tr.t("diary.boss_signature", [String(e["signature"])]))
		lines.append(Tr.t("diary.boss_weakness", [String(e["weakness"])]))
	else:
		lines.append(Tr.t("diary.boss_hint", [String(e["hint"])]))
		lines.append(Tr.t("diary.boss_locked"))
	for i in lines.size():
		var l: Label = KitPalette.label(lines[i], KitPalette.text(), 12, ink if beaten or i == 0 else DiaryKit.INK_DIM)
		l.name = "BossLine%d" % i
		l.custom_minimum_size = Vector2(40, 0)
		l.autowrap_mode = TextServer.AUTOWRAP_OFF
		v.add_child(LabelFit.attach(l, 8))
	var cell := CenterContainer.new()
	cell.name = "Status"
	cell.mouse_filter = Control.MOUSE_FILTER_IGNORE
	DiaryKit._cell(row, cell, DiaryKit.COL_STATUS)
	if beaten:
		cell.add_child(DiaryKit.status({"status": "won", "status_text": Tr.t("diary.status_won"), "id": String(e["id"])}))
	DiaryKit._end(row)
	return row


## Captures (--diary-demo=bosses): scrolls the page down to the bosses once the layout is done.
static func scroll_debug(d: Control) -> void:
	if not is_instance_valid(d) or not d.is_inside_tree():
		return
	await d.get_tree().create_timer(1.2).timeout
	var page: Variant = (d.get("ui") as Dictionary).get("page")
	if not is_instance_valid(page):
		return
	var cap: Control = (page as Node).find_child("BossCaption", true, false) as Control
	var scroll: ScrollContainer = (page as Node).get_meta("scroll") as ScrollContainer
	if cap != null and scroll != null:
		scroll.scroll_vertical = int(cap.position.y)
