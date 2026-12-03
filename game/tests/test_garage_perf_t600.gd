extends TestCase
## T-600 item 6: the OFICINA tab in the garage (switch progressao_desempenho). Replaces MECANICA; exhaust, sound and
## horn move to DECORACAO; the 6 categories as rows >= 44 dp on the phone (UiScale 1,35) with the segments and the price
## or the padlock with the reason; the sheet with the 6 bars before/after and MELHORAR in the pinned bar (T-592), inside
## the screen without scrolling; buying moves the level and the money; the demo shows N4/N5 as "versao completa".

const IN_TREE := true
const SCREEN := Vector2i(1200, 540)


func _root() -> Window:
	return (Engine.get_main_loop() as SceneTree).root


func _gs() -> Node:
	return _root().get_node("GameState")


func _sort(n: Node) -> void:
	if n is Control:
		(n as Control).update_minimum_size()
	if n is Container:
		(n as Container).notification(Container.NOTIFICATION_SORT_CHILDREN)
	for c in n.get_children():
		_sort(c)


func _layout(scene: Node) -> void:
	var ui: Control = scene._ui["root"] as Control
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for i in 4:
		_sort(ui)


func _flags(on: bool) -> void:
	var f := EconomyFlags.new()
	f.progressao_desempenho = on
	f.progressao_travas_campanha = on
	EconomyFlags.use_for_tests(f)


func _open(f: float, money: int = 100000) -> Array:
	var root: Window = _root()
	var old: Array = [root.size, root.content_scale_factor]
	root.size = SCREEN
	root.content_scale_factor = f
	var gs: Node = _gs()
	gs.new_profile()
	gs.profile["money"] = money
	var scene: Node = (load("res://scenes/garage/garage.tscn") as PackedScene).instantiate()
	root.add_child(scene)
	_layout(scene)
	return [scene, old]


func _close(o: Array) -> void:
	(o[0] as Node).free()
	_root().size = o[1][0]
	_root().content_scale_factor = o[1][1]
	_gs().new_profile()


func _has_text(n: Node, txt: String) -> bool:
	if (n is Label and (n as Label).text.contains(txt)) or (n is RichTextLabel and (n as RichTextLabel).text.contains(txt)):
		return true
	for c in n.get_children():
		if _has_text(c, txt):
			return true
	return false


func test_switch_off_keeps_the_old_mechanics_tab() -> void:
	_flags(false)
	var ids: Array = []
	for t in GarageCategories.tabs():
		ids.append(String(t[0]))
	check_eq(ids, ["model", "parts", "mech", "repair"], "desligado: MECANICA como antes")
	check(not GarageCategories.has_sub("parts", "exhaust"), "desligado: escape continua na mecanica")
	EconomyFlags.use_for_tests(null)


func test_workshop_tab_rows_sheet_and_buy() -> void:
	_flags(true)
	var ids: Array = []
	for t in GarageCategories.tabs():
		ids.append(String(t[0]))
	check_eq(ids, ["model", "parts", "perf", "repair"], "OFICINA no lugar de MECANICA")
	for s in ["exhaust", "sound", "horn"]:
		check(GarageCategories.has_sub("parts", s), "%s foi para a DECORACAO" % s)
	for f in [1.0, 1.35]:
		var o: Array = _open(f)
		var scene: Node = o[0]
		var gs: Node = _gs()
		var tag: String = "x%.2f" % f
		scene.set_tab("perf")
		_layout(scene)
		var vp: Rect2 = scene.get_viewport().get_visible_rect()
		for c in PerfCatalog.categories():
			var row: Control = scene._left.find_child("Perf_" + String(c), true, false) as Control
			check(row != null, "%s: linha de %s" % [tag, c])
			if row != null:
				check(row.get_global_rect().size.y >= 41.5, "%s: linha %s com 42 unidades (~44 dp no celular)" % [tag, c])
		var foot: Control = scene._ui["sheet_foot"] as Control
		var prim: Button = foot.find_child("Primary", true, false) as Button
		check(prim != null and not prim.disabled, "%s: MELHORAR aceso (N2 sem trava, com dinheiro)" % tag)
		if prim != null:
			check(vp.grow(1.0).encloses(prim.get_global_rect()), "%s: MELHORAR dentro da tela sem rolar" % tag)
			check(prim.get_global_rect().size.y >= 40.0, "%s: MELHORAR alto (~44 dp)" % tag)
			check(prim.text.contains(Tr.yen(PerfRules.price("tires", 2))), "%s: MELHORAR mostra o preco" % tag)
		var bars: Node = scene._sheet.find_child("PerfBars", true, false)
		check(bars != null and bars.get_child_count() == 6, "%s: 6 barras antes/depois" % tag)
		var grip: PerfBar = scene._sheet.find_child("Bar_grip", true, false) as PerfBar
		check(grip != null and grip.changes and grip.nxt > grip.cur, "%s: pneu N2 acende a barra de aderencia" % tag)
		var brk: PerfBar = scene._sheet.find_child("Bar_brake_m", true, false) as PerfBar
		check(brk != null and not brk.changes, "%s: pneu nao mexe na frenagem" % tag)
		var money0: int = gs.money()
		prim.pressed.emit()
		_layout(scene)
		check_eq(PerfProfile.level(gs.profile, "tires"), 2, "%s: comprou Pneus N2" % tag)
		check_eq(gs.money(), money0 - PerfRules.price("tires", 2), "%s: pagou" % tag)
		var lock: Button = (scene._ui["sheet_foot"] as Control).find_child("Primary", true, false) as Button
		check(lock != null and lock.disabled, "%s: N3 trancado sem a fase 3" % tag)
		var why: Label = (scene._ui["sheet_foot"] as Control).find_child("Reason", true, false) as Label
		check(why != null and why.text.contains("3"), "%s: motivo da trava a vista (%s)" % [tag, why.text if why != null else "-"])
		var price_l: Label = scene._left.find_child("Perf_tires", true, false).find_child("Price", true, false) as Label
		check(price_l != null and price_l.text == Tr.t("perf.lock_short", [3]), "%s: linha mostra o cadeado da fase 3" % tag)
		scene._select("engine")
		_layout(scene)
		check_eq(scene._sel, "engine", "%s: tocar na linha escolhe a categoria" % tag)
		scene.set_tab("parts")
		scene._set_sub("exhaust", false)
		_layout(scene)
		check(scene._left.get_child_count() > 0 and scene._sheet.get_child_count() > 0, "%s: escape na decoracao: lista e ficha" % tag)
		check(_has_text(scene._left, Tr.t("garage.look_only_hint")), "%s: escape avisa 'so visual e som'" % tag)
		check(not _has_text(scene._sheet, Tr.t("garage.torque")), "%s: ficha do escape sem torque (vai no nivel de Turbo)" % tag)
		_close(o)
	EconomyFlags.use_for_tests(null)


func test_demo_shows_full_game_levels_as_locked() -> void:
	_flags(true)
	GameEdition.use_for_tests(GameEdition.demo_def())
	var o: Array = _open(1.0, 9999999)
	var scene: Node = o[0]
	var gs: Node = _gs()
	PerfProfile.set_level(gs.profile, "engine", 3)
	scene.set_tab("perf")
	scene._select("engine")
	_layout(scene)
	var prim: Button = (scene._ui["sheet_foot"] as Control).find_child("Primary", true, false) as Button
	check(prim != null and prim.disabled, "demo: N4 nao se compra")
	var why: Label = (scene._ui["sheet_foot"] as Control).find_child("Reason", true, false) as Label
	check(why != null and why.text == Tr.t("perf.reason.edition"), "demo: motivo 'versao completa'")
	GameEdition.use_for_tests(null)
	_close(o)
	EconomyFlags.use_for_tests(null)
