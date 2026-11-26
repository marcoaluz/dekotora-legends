class_name RivalLevelsView
extends RefCounted
## T-314 (editor only): OS 2 NIVEIS do rival (T-375: 1 inicial, 2 final/ultra) e o TESTE RAPIDO. Cada nivel: semaforo,
## modelo, numeros (massa, torque, 0-100, destaque), os problemas do validador, EDITAR NA GARAGEM, copiar do nivel
## anterior / do meu caminhao / de outro rival e limpar. Aviso quando o nivel 2 fica mais fraco que o 1.
## Teste rapido: duelo 1 contra 1 na rota e hora escolhidas (nada vai para o perfil), so a abertura do duelo, e a
## comparacao lado a lado com o caminhao do jogador.

const TIERS: Array[String] = ["creator.tier.1", "creator.tier.2"]         # T-375: inicial, final (ultra)
const ROUTES: Array[String] = ["kanto_1_coast", "kanto_2_viaduct", "kanto_3_mountain"]
const TIMES: Array[String] = ["day", "dusk", "night", "dawn", "night_rain"]   # T-354: + noite com chuva (RaceClimate)

static var test_route: int = 2
static var test_time: int = 2
static var test_level: int = 1


static func build(box: VBoxContainer, ed: Node, rv: RivalDef, compare_open: bool = false) -> void:
	var id: String = String(rv.id)
	var sec: Label = UiKit.heading(Tr.t("creator.sec.levels" if rv.level_count() >= 2 else "creator.sec.level_single").to_upper(), 14, GarageStyle.CYAN)
	sec.name = "Levels"
	box.add_child(sec)
	var stats: Dictionary = {}
	var count: int = rv.level_count()                         # T-380: 1 = single level (no Level 2, no ladder warning)
	for n in range(1, count + 1):
		stats[n] = RivalTruck.stats(RivalCatalog.level(id, n))
	var warns: Array = RivalTruck.ladder_warnings(stats) if count >= 2 else []
	if count == 1:
		var one: Label = GarageStyle.text(Tr.t("creator.single_level_hint"), 11, GarageStyle.DIM)
		one.name = "SingleLevel"
		box.add_child(one)
	if not warns.is_empty():
		var w: Label = GarageStyle.text("", 12, GarageStyle.GOLD)
		w.name = "LadderWarnings"
		var lines: PackedStringArray = []
		for x in warns:
			lines.append(Tr.t("creator.warn." + String(x["what"]), [RivalDef.shown_name(rv), int(x["level"]), int(x["level"]) - 1]))
		w.text = "\n".join(lines)
		box.add_child(w)
	var ex: Array[Dictionary] = RivalExclusive.for_rival(RivalExclusive.current(), id)   # T-382: exclusivas que colidem
	if not ex.is_empty():
		var xs: PackedStringArray = []
		for x in ex:
			xs.append(RivalExclusive.text(x))
		var xl: Label = GarageStyle.text("\n".join(xs), 12, GarageStyle.GOLD)
		xl.name = "ExclusiveWarnings"
		xl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		box.add_child(xl)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	box.add_child(row)
	for n in range(1, count + 1):
		row.add_child(_card(ed, rv, n, stats[n]))
	_other_copy(box, ed, rv)
	_quick_test(box, ed)
	if compare_open:
		box.add_child(compare_table(ed.gs, rv))


static func _card(ed: Node, rv: RivalDef, n: int, st: Dictionary) -> PanelContainer:
	var id: String = String(rv.id)
	var lv: RivalLevelDef = RivalCatalog.level(id, n)
	var status: String = RivalValidator.status(lv)
	var p: PanelContainer = GarageStyle.panel()
	p.name = "Level%d" % n
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 3)
	p.add_child(v)
	var h := HBoxContainer.new()
	h.add_child(RivalListView.dot(status, n))
	var t: Label = UiKit.heading("%s %d · %s" % [Tr.t("creator.level").to_upper(), n, Tr.t(TIERS[n - 1])], 13, GarageStyle.TEXT)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(t)
	v.add_child(h)
	v.add_child(_cap(Tr.t("creator.status." + status), RivalListView.DOT.get(status, GarageStyle.DIM), 11))
	if lv != null and not lv.is_empty():
		v.add_child(_cap("%s · %s · %s" % [Tr.t("body." + lv.body), Tr.t("cab." + (lv.cab if lv.cab != "" else "chata")),
			Tr.t("creator.parts_n", [int(st["parts"])])], GarageStyle.DIM, 10))
		v.add_child(GarageStyle.text(stats_line(st), 11, GarageStyle.TEXT))
		if not lv.custom_mech():
			v.add_child(_cap(Tr.t("creator.bot_mech"), GarageStyle.DIM, 9))
		var iss: Array = RivalValidator.issues(lv)
		for i in mini(iss.size(), 3):
			v.add_child(GarageStyle.text("• " + RivalValidator.text(iss[i]), 10, GarageStyle.BAD))
		if iss.size() > 3:
			v.add_child(_cap(Tr.t("creator.more_issues", [iss.size() - 3]), GarageStyle.BAD, 10))
	else:
		v.add_child(GarageStyle.text(Tr.t("creator.level_empty_hint"), 11, GarageStyle.DIM))
	var edit: Button = UiKit.primary_button(Tr.t("creator.btn.edit_garage"), "wrench", Vector2(0, 30))
	edit.name = "Edit%d" % n
	edit.add_theme_font_size_override("font_size", 13)
	edit.pressed.connect(func() -> void: ed.edit_level(n))
	v.add_child(edit)
	if n > 1:
		_small(v, "creator.btn.copy_prev", func() -> void:
			var prev: RivalLevelDef = RivalCatalog.level(id, n - 1)
			if prev == null or prev.is_empty():
				ed.say(Tr.t("creator.msg.prev_empty"))
				return
			ed.set_level(_copy_of(prev, n)), "CopyPrev%d" % n)
	_small(v, "creator.btn.copy_mine", func() -> void:
		var lv2 := RivalLevelDef.new()
		lv2.level = n
		lv2.capture_from(RivalSandbox.real_profile(ed.gs), false)
		ed.set_level(lv2), "CopyMine%d" % n)
	_small(v, "creator.btn.clear", func() -> void:
		var e := RivalLevelDef.new()
		e.level = n
		ed.set_level(e), "Clear%d" % n)
	return p


static func _small(v: VBoxContainer, key: String, cb: Callable, node_name: String) -> void:
	var b: Button = GarageStyle.chip_button(Tr.t(key), "", false, 24)
	b.name = node_name
	EditorLayout.keep_text(b)
	b.add_theme_font_size_override("font_size", 11)
	b.pressed.connect(cb)
	v.add_child(b)


static func _copy_of(src: RivalLevelDef, n: int) -> RivalLevelDef:
	var lv: RivalLevelDef = RivalLevelDef.from_dict(src.to_dict())
	lv.level = n
	return lv


## "Copiar de outro rival": rival + level -> level of this rival.
static func _other_copy(box: VBoxContainer, ed: Node, rv: RivalDef) -> void:
	box.add_child(GarageStyle.text(Tr.t("creator.copy_other"), 12, GarageStyle.DIM))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	box.add_child(row)
	var src := OptionButton.new()
	src.name = "CopySource"
	var keys: Array = []
	for other in RivalCatalog.all():
		for n in range(1, RivalCatalog.LEVELS + 1):
			var lv: RivalLevelDef = RivalCatalog.level(String(other.id), n)
			if lv != null and not lv.is_empty() and other != rv:
				keys.append([String(other.id), n])
				src.add_item("%s · %s %d" % [RivalDef.shown_name(other), Tr.t("creator.level"), n])
	src.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	EditorLayout.slim(src, 120.0)                            # T-508: a long rival name never widens the sheet
	row.add_child(src)
	var to := OptionButton.new()
	to.name = "CopyTarget"
	for n in range(1, (rv.level_count() if rv != null else RivalCatalog.LEVELS) + 1):   # T-394: single level = only N1
		to.add_item(Tr.t("creator.to_level", [n]))
	row.add_child(to)
	var go: Button = GarageStyle.chip_button(Tr.t("creator.btn.copy"), "", false, 26)
	go.name = "CopyOther"
	EditorLayout.keep_text(go)
	go.disabled = keys.is_empty()
	go.pressed.connect(func() -> void:
		var k: Array = keys[src.selected]
		ed.set_level(_copy_of(RivalCatalog.level(String(k[0]), int(k[1])), to.selected + 1)))
	row.add_child(go)


static func _quick_test(box: VBoxContainer, ed: Node) -> void:
	box.add_child(UiKit.heading(Tr.t("creator.sec.test").to_upper(), 14, GarageStyle.CYAN))
	var row: HFlowContainer = EditorLayout.flow()            # T-508: rows of the test wrap on a narrow window
	box.add_child(row)
	_opt(row, "TestRoute", ROUTES.map(func(r: String) -> String: return Tr.t("route." + r)), test_route, func(i: int) -> void: test_route = i)
	_opt(row, "TestTime", TIMES.map(func(t: String) -> String: return Tr.t("creator.time." + t)), test_time, func(i: int) -> void: test_time = i)
	var lv_names: Array = []
	var rv_t: RivalDef = RivalCatalog.find(RivalSession.current_id) if RivalSession.current_id != "" else null
	var count: int = rv_t.level_count() if rv_t != null else RivalCatalog.LEVELS     # T-394: single level = only N1
	for n in range(1, count + 1):
		lv_names.append(Tr.t("creator.level_n", [n]))
	test_level = clampi(test_level, 1, count)
	_opt(row, "TestLevel", lv_names, test_level - 1, func(i: int) -> void: test_level = i + 1)
	var row2: HFlowContainer = EditorLayout.flow()
	box.add_child(row2)
	var race: Button = UiKit.primary_button(Tr.t("creator.btn.test_race"), "flag", Vector2(0, 30))
	race.name = "TestRace"
	race.add_theme_font_size_override("font_size", 13)
	race.pressed.connect(func() -> void: test_race(ed, false))
	row2.add_child(race)
	var intro: Button = GarageStyle.chip_button(Tr.t("creator.btn.test_intro"), "play", false, 30)
	intro.name = "TestIntro"
	EditorLayout.keep_text(intro)
	intro.pressed.connect(func() -> void: test_race(ed, true))
	row2.add_child(intro)
	var cmp: Button = GarageStyle.chip_button(Tr.t("creator.btn.compare"), "eye", false, 30)
	cmp.name = "Compare"
	EditorLayout.keep_text(cmp)
	cmp.pressed.connect(func() -> void:
		var tbl: Node = box.find_child("CompareTable", false, false)
		if tbl != null:
			tbl.queue_free()
		else:
			box.add_child(compare_table(ed.gs, RivalCatalog.find(RivalSession.current_id))))
	row2.add_child(cmp)
	box.add_child(_cap(Tr.t("creator.test_hint"), GarageStyle.DIM, 10))


static func _opt(row: Container, node_name: String, names: Array, sel: int, cb: Callable) -> void:
	var ob := OptionButton.new()
	ob.name = node_name
	for n in names:
		ob.add_item(String(n))
	ob.selected = sel
	ob.item_selected.connect(cb)
	row.add_child(ob)


## Duel 1 v 1 against the selected rival with the chosen level, route and time. Nothing goes to the profile (no money,
## damage, record or encounter); the result screen (or the end of the opening) comes back here.
static func test_race(ed: Node, intro_only: bool) -> void:
	if prepare_test(ed.gs, intro_only):
		SceneFader.go(ed.get_tree(), "res://scenes/race/race3d.tscn")


## Sets GameState for the quick test (GameState.rival_test + route, no stage, no contract). false = nothing to test.
static func prepare_test(gs: Node, intro_only: bool) -> bool:
	var rv: RivalDef = RivalCatalog.find(RivalSession.current_id)
	var route: RouteDef = load("res://data/routes/%s.tres" % ROUTES[test_route]) as RouteDef
	if rv == null or route == null:
		return false
	gs.rival_test = {"rival": String(rv.id), "level": test_level, "time": TIMES[test_time], "intro_only": intro_only,
		"back": CreatorGate.EDITOR_SCENE}
	gs.pending_route = route
	gs.pending_stage = null
	gs.pending_contract = {}
	gs.pending_quick = false                      # T-354
	gs.last_duel_key = ""                         # always the full opening (not a rematch)
	return true


## "Comparar com o meu caminhao": my truck next to the levels.
static func compare_table(gs: Node, rv: RivalDef) -> GridContainer:
	var g := GridContainer.new()
	g.name = "CompareTable"
	var count: int = rv.level_count() if rv != null else RivalCatalog.LEVELS        # T-394: single level = 1 column
	g.columns = 2 + count
	g.add_theme_constant_override("h_separation", 12)
	var mine: Dictionary = RivalTruck.stats_of_state(gs)
	var cols: Array = [{"title": Tr.t("creator.my_truck"), "stats": mine, "body": String(RivalSandbox.real_profile(gs).get("body", "base")),
		"cab": CabCatalog.normalize(RivalSandbox.real_profile(gs).get("cab", ""))}]
	for n in range(1, count + 1):
		var lv: RivalLevelDef = RivalCatalog.level(String(rv.id), n) if rv != null else null
		cols.append({"title": Tr.t("creator.level_n", [n]), "stats": RivalTruck.stats(lv), "body": lv.body if lv != null else "",
			"cab": lv.cab if lv != null else ""})
	var rows: Array = [["", "title"], ["creator.cmp.model", "body"], ["creator.cmp.cab", "cab"], ["creator.cmp.parts", "parts"],
		["creator.cmp.mass", "mass"], ["creator.cmp.torque", "torque"], ["creator.cmp.zero100", "zero100"], ["creator.cmp.destaque", "destaque"]]
	for r in rows:
		g.add_child(GarageStyle.text(Tr.t(String(r[0])) if String(r[0]) != "" else "", 11, GarageStyle.DIM, false))
		for c in cols:
			var key: String = String(r[1])
			var txt: String = ""
			match key:
				"title": txt = String(c["title"])
				"body": txt = Tr.t("body." + String(c["body"])) if String(c["body"]) != "" else "—"
				"cab": txt = Tr.t("cab." + String(c["cab"])) if String(c["cab"]) != "" else "—"
				_: txt = stat_text(key, c["stats"] as Dictionary)
			g.add_child(UiKit.heading(txt, 12, GarageStyle.GOLD if key == "title" else GarageStyle.TEXT, key == "title"))
	return g


static func stat_text(key: String, st: Dictionary) -> String:
	if float(st.get("mass", 0.0)) <= 0.0:
		return "—"
	match key:
		"parts": return str(int(st["parts"]))
		"mass": return Tr.t("creator.unit.t", [num(float(st["mass"]) / 1000.0, 1)])
		"torque": return Tr.t("creator.unit.nm", [num(float(st["torque"]), 0)])
		"zero100": return Tr.t("creator.unit.s", [num(float(st["zero100"]), 1)])
		"destaque": return str(int(st["destaque"]))
	return ""


static func stats_line(st: Dictionary) -> String:
	return "%s · %s · %s · %s %s" % [stat_text("mass", st), stat_text("torque", st), stat_text("zero100", st), Tr.t("creator.cmp.destaque"),
		stat_text("destaque", st)]


## Number with the decimal mark of the language (pt-BR: comma).
static func num(v: float, dec: int) -> String:
	var s: String = ("%." + str(dec) + "f") % v
	return s.replace(".", ",") if Settings.language == "pt-BR" else s


## Caption (small, upper case) that wraps: long texts never widen the editor.
static func _cap(text: String, color: Color = GarageStyle.DIM, size: int = 11) -> Label:
	var l: Label = GarageStyle.caption(text, color, size)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(40, 0)
	return l
