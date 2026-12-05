class_name DrivingDiary
extends Control
## T-300: "Diário de direção", a small side screen of the main menu: the driver's summary (money, fame,
## stretches won) and the records of each route (best time, best position, status), read from the profile
## (`routes_done`); nothing new is saved. Also holds NOVA CARREIRA (with the confirmation of the main menu).
## T-335 (kit de UI, docs/DIRECAO_UI.md): marca CD + faixa DIÁRIO DE DIREÇÃO em ouro com o brasão do livro; placas de
## madeira com TRECHOS VENCIDOS, DINHEIRO e FAMA; uma placa de aço com o REGISTRO DE TRECHOS = a página pautada de um
## caderno de bordo (DiaryKit) com uma entrada por trecho e o carimbo VENCIDO / ABERTO ou o cadeado; rodapé com VOLTAR
## (tecla) e NOVA CARREIRA como tecla vermelha com tampa de segurança (SafetyKey). Sem neon: nada aqui é a ação que a
## tela convida a fazer. Os textos e as regras (rows) não mudaram; só a aparência.

signal back_pressed
signal new_career_pressed

var first_button: Button
## Pieces of the screen (tests, entrance): root, left_panel, chips, back, career, page, scroll, list, count.
var ui: Dictionary = {}
var _intro: Array[Tween] = []


## Rows of the records table: [route name, best time, best position, status] (pure, tests).
static func rows(gs: Node) -> Array:
	var out: Array = []
	var done: Dictionary = gs.profile.get("routes_done", {})
	for r in FreightMarket.all_routes():
		var rec: Dictionary = done.get(String(r.id), {})
		# T-328: m:ss,cc like the result screen (it used to round to whole seconds) and no impossible debug times
		var t: String = RaceRecord.shown(rec, String(r.id), Tr.t("diary.none"))
		var pos: String = Tr.t("diary.position", [int(rec["best_position"])]) if rec.has("best_position") else Tr.t("diary.none")
		var st: String = "diary.status_won" if gs.route_won(String(r.id)) else ("diary.status_open" if gs.route_unlocked(r) else "diary.status_locked")
		out.append([Tr.t("route." + String(r.id)), t, pos, Tr.t(st)])
	return out


## What the logbook page prints about each stretch (T-335, read only): the same texts as `rows` plus the status id,
## the crest of the scenery, the small printed line (scenery · km · rival) and the Fame a locked stretch asks for.
static func entries(gs: Node) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var table: Array = rows(gs)
	var routes: Array[RouteDef] = FreightMarket.all_routes()
	for i in routes.size():
		var r: RouteDef = routes[i]
		var row: Array = table[i]
		var rival: RivalDef = RivalCatalog.find(String(r.rival_id))
		var sub: String = "%s · %s km" % [Tr.t("scenery." + String(r.scenery)), FreightMarket._km(r)]
		if rival != null:
			sub += " · %s: %s" % [Tr.t("campaign.rival"), RivalDef.shown_name(rival)]
		var st: String = "won" if gs.route_won(String(r.id)) else ("open" if gs.route_unlocked(r) else "locked")
		out.append({"id": String(r.id), "name": String(row[0]), "time": String(row[1]), "pos": String(row[2]),
			"status_text": String(row[3]), "status": st, "sub": sub, "fame_required": r.fame_required,
			"kamon": String(FreightKit.SCENERY_KAMON.get(String(r.scenery), "road"))})
	return out


func build(gs: Node) -> void:
	DiaryDebug.before(gs)                              # --diary-demo=... (so no perfil de demonstracao)
	name = "DrivingDiary"
	theme = GarageKit.theme()                          # fontes do kit (sem reserva japonesa, T-309)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for side in [["margin_left", 18], ["margin_right", 18], ["margin_top", 12], ["margin_bottom", 12]]:
		margin.add_theme_constant_override(String(side[0]), int(side[1]))
	add_child(margin)
	var root := VBoxContainer.new()
	root.name = "Column"
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_theme_constant_override("separation", 8)
	margin.add_child(root)
	ui = {"root": self}
	root.add_child(_header(gs))
	root.add_child(_log_plate(gs))
	root.add_child(_footer())
	GarageKitBars.intro.call_deferred(ui)
	_start_intro.call_deferred()
	if DiaryDebug.arg() == "career":                   # --diary-demo=career (capturas)
		DiaryDebug.after.call_deferred(self)
	elif DiaryDebug.arg() == "bosses":                 # T-606: --diary-demo=bosses rola ate os chefes (capturas)
		DiaryBosses.scroll_debug.call_deferred(self)


func _header(gs: Node) -> HBoxContainer:
	var head := HBoxContainer.new()
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	head.add_child(GarageKitBars.title(Tr.t("menu.diary").to_upper(), "book"))
	head.add_child(UiKit.spacer())
	var routes: Array = FreightMarket.all_routes()
	var won: int = 0
	for r in routes:
		if gs.route_won(String(r.id)):
			won += 1
	var chips := HBoxContainer.new()
	chips.name = "Chips"
	chips.mouse_filter = Control.MOUSE_FILTER_IGNORE
	chips.add_theme_constant_override("separation", 6)
	chips.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	chips.add_child(GarageKitBars.plate("won", "laurel", Tr.t("diary.won_plate"), "%d/%d" % [won, routes.size()], KitPalette.GOLD))
	chips.add_child(GarageKitBars.plate("money", "coin", Tr.t("garage.money"), Tr.yen(int(gs.money())), KitPalette.GOLD))
	chips.add_child(GarageKitBars.plate("fame", "star", Tr.t("garage.fame"), str(int(gs.fame())), KitPalette.CHROME))
	head.add_child(chips)
	ui["chips"] = chips
	return head


## The steel plate: REGISTRO DE TRECHOS (engraved) + count, a groove, the logbook page.
func _log_plate(gs: Node) -> PanelContainer:
	var plate: PanelContainer = GarageKit.plate(8)
	plate.name = "LogPlate"
	plate.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	plate.add_child(v)
	var top := HBoxContainer.new()
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(GarageKit.engraved(Tr.t("diary.board"), "book"))
	top.add_child(UiKit.spacer())
	var list: Array[Dictionary] = entries(gs)
	var count: Label = KitPalette.label(Tr.t("diary.count", [list.size()]), KitPalette.mono(), 12, KitPalette.TEXT_DIM)
	count.name = "Count"
	count.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top.add_child(count)
	v.add_child(top)
	v.add_child(GarageKit.groove())
	var page: PanelContainer = DiaryKit.page(list)
	DiaryBosses.append(page, gs)                       # T-606: the bosses' hints (switch chefes_personalidade)
	v.add_child(page)
	ui.merge({"left_panel": plate, "page": page, "scroll": page.get_meta("scroll"), "list": page.get_meta("list"), "count": count})
	return plate


func _footer() -> HBoxContainer:
	var foot := HBoxContainer.new()
	foot.name = "Footer"
	foot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	foot.add_theme_constant_override("separation", 10)
	var back: Button = GarageKeys.key(Tr.t("menu.back"), "chevron-left", false, 46.0, 17, false)
	back.name = "Back"
	back.custom_minimum_size.x = 132
	back.pressed.connect(func() -> void: back_pressed.emit())
	back.add_to_group(BackNav.GROUP)                  # T-362: Esc / Voltar do Android = este botao
	foot.add_child(back)
	foot.add_child(UiKit.spacer())
	var career: SafetyKey = SafetyKey.make(Tr.t("menu.new_career"), 46.0)
	career.name = "NewCareer"
	career.custom_minimum_size.x = 220
	career.opened.connect(func() -> void: new_career_pressed.emit())
	foot.add_child(career)
	first_button = back
	ui.merge({"back": back, "career": career})
	return foot


## The confirmation of NOVA CARREIRA was cancelled: the cover comes down and the focus goes back to the key.
func career_closed() -> void:
	var obj: Variant = ui.get("career")
	if not is_instance_valid(obj):
		return
	var k: SafetyKey = obj as SafetyKey
	k.close_cover()
	if k.is_inside_tree():
		k.grab_focus()


func _start_intro() -> void:
	if is_inside_tree() and is_instance_valid(ui.get("page")):
		_intro = DiaryKit.intro(ui["page"])


## The entrance can be skipped: the first touch / key / button shows the page done (the press still does its job).
func _input(event: InputEvent) -> void:
	if _intro.is_empty():
		return
	var press: bool = (event is InputEventMouseButton or event is InputEventScreenTouch or event is InputEventKey
		or event is InputEventJoypadButton) and event.is_pressed()
	if press:
		skip_intro()


func skip_intro() -> void:
	for tw in _intro:
		if tw != null and tw.is_valid():
			tw.custom_step(100.0)
	_intro.clear()
