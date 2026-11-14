extends "res://scripts/ui/garage_screen.gd"
## T-314: MODO DE EDICAO do rival = a propria garagem (garage_screen.gd), com o caminhao do nivel no palco. O GameState
## recebe o perfil-sandbox (RivalSandbox: tudo liberado, sem custo, sem limite de dinheiro/Fama/peso, nada vai para o
## perfil do jogador nem para a rede); as regras de encaixe, a camera (arrastar gira, sem giro automatico), dia/noite e
## a previa sao as da garagem. Cada alteracao vira o nivel e grava data/rivals/<id>/nivel_<n>.tres (desfazer/refazer).
## Barra de cima: numeros do caminhao (massa, torque, 0-100, destaque) com os do caminhao do jogador; barra do rival:
## nivel 1/2 (T-394: so o N1 nos rivais de nivel unico, Renji Kuroda e Daichi Shirogane), avisos (nivel 2 mais fraco que o
## 1, problemas do validador), desfazer, refazer, testar corrida e voltar a ficha. Atalhos: Ctrl+Z / Ctrl+Y, Ctrl+1..2
## troca o nivel, F5 testa a corrida, Esc volta a ficha.

const GAME_STATE := "res://scripts/autoload/game_state.gd"

var _rv: RivalDef
var _rbar: HBoxContainer
var _warn: Label
var _mine: Dictionary = {}
var _restoring: bool = false
var _levels_stats: Dictionary = {}


func _ready() -> void:
	var g: Node = get_node("/root/GameState")
	for a in OS.get_cmdline_user_args():                 # depuracao/prints: abrir a garagem direto num rival/nivel
		if a.begins_with("--editor-select="):
			RivalSession.current_id = a.substr(16)
		elif a.begins_with("--editor-level="):
			RivalSession.current_level = clampi(int(a.substr(15)), 1, RivalCatalog.LEVELS)
	var rv0: RivalDef = RivalCatalog.find(RivalSession.current_id)
	if rv0 != null:                                      # T-394: a single-level rival never opens a Level 2
		RivalSession.current_level = clampi(RivalSession.current_level, 1, rv0.level_count())
	RivalSandbox.enter(g, RivalSession.current_id, RivalSession.current_level)
	_rv = RivalCatalog.find(RivalSession.current_id)
	var tmp: Node = load(GAME_STATE).new()               # numeros do caminhao do jogador (perfil real, sem tocar nele)
	tmp.profile = RivalSandbox.real_profile(g)
	_mine = RivalTruck.stats_of_state(tmp)
	tmp.free()
	super._ready()
	gs.profile_changed.connect(_on_sandbox_changed)
	_build_rival_bar()
	_refresh_bar()


func _exit_tree() -> void:
	if RivalSandbox.active():                          # seguranca: o perfil do jogador sempre volta
		RivalSandbox.leave(get_node("/root/GameState"))


func _wire_bottom() -> void:
	GarageLayout.wire_bottom(self)
	var back: Button = _ui["back"]
	for c in back.pressed.get_connections():
		back.pressed.disconnect(c["callable"])
	back.text = Tr.t("creator.btn.back_sheet")
	back.pressed.connect(back_to_editor)


func _refresh() -> void:
	super._refresh()
	if _rbar != null:
		_refresh_bar()


## Each change of the sandbox profile = the level: saved now, with undo.
func _on_sandbox_changed() -> void:
	if _restoring or not RivalSandbox.active():
		return
	var id: String = RivalSandbox.rival_id
	var before: Variant = RivalStore.snapshot(id)
	if RivalStore.save_level(id, RivalSandbox.capture(gs)) != OK:
		flash(Tr.t("creator.msg.save_error"))
		return
	RivalStore.commit(id, before)
	_levels_stats.clear()
	_refresh_bar()


func back_to_editor() -> void:
	preview.clear()
	RivalSandbox.leave(gs)
	RivalSession.message = Tr.t("creator.msg.garage_saved", [RivalSession.current_level])
	SceneFader.go(get_tree(), CreatorGate.EDITOR_SCENE)


func switch_level(n: int) -> void:
	if n == RivalSandbox.level_n or n < 1 or n > _level_count():
		return
	RivalSession.current_level = n
	_reload(RivalSandbox.rival_id)


## T-394: levels of the rival being edited (1 for Renji Kuroda / Daichi Shirogane, else 2).
func _level_count() -> int:
	var rv: RivalDef = RivalCatalog.find(RivalSandbox.rival_id) if RivalSandbox.rival_id != "" else null
	return rv.level_count() if rv != null else RivalCatalog.LEVELS


func _reload(id: String) -> void:
	_restoring = true
	RivalSandbox.load_level(gs, id, RivalSession.current_level)
	preview.clear()
	_sel = ""
	_levels_stats.clear()
	_refresh()
	_restoring = false


func undo() -> void:
	var id: String = RivalStore.undo()
	flash(Tr.t("creator.msg.undone") if id != "" else Tr.t("creator.msg.nothing"))
	if id == RivalSandbox.rival_id:
		_reload(id)


func redo() -> void:
	var id: String = RivalStore.redo()
	flash(Tr.t("creator.msg.redone") if id != "" else Tr.t("creator.msg.nothing"))
	if id == RivalSandbox.rival_id:
		_reload(id)


func test_race() -> void:
	RivalLevelsView.test_level = RivalSandbox.level_n
	preview.clear()
	RivalSandbox.leave(gs)
	RivalLevelsView.test_race(self, false)


# ---------------------------------------------------------------- barras

func _build_rival_bar() -> void:
	var chips: HBoxContainer = _ui["chips"]
	var top: Control = chips.get_parent()
	var title: Label = _ui.get("title") as Label         # T-333: o titulo e a GoldText da faixa (GarageKitBars.title)
	if title != null:
		title.text = Tr.t("creator.garage_title")
	var vb: Node = top.get_parent()
	var panel := PanelContainer.new()                  # fundo escuro: o letreiro neon do galpao fica atras da barra
	panel.name = "RivalBarPanel"
	panel.add_theme_stylebox_override("panel", GarageStyle.box(Color(GarageStyle.BG, 0.88), GarageStyle.EDGE, 1, 10, 5))
	vb.add_child(panel)
	vb.move_child(panel, top.get_index() + 1)
	_rbar = HBoxContainer.new()
	_rbar.name = "RivalBar"
	_rbar.add_theme_constant_override("separation", 6)
	panel.add_child(_rbar)
	var name: Label = GarageStyle.heading(RivalDef.shown_name(_rv).to_upper() if _rv != null else "?", 17, KitPalette.GOLD)
	name.name = "RivalName"
	_rbar.add_child(name)
	if _rv != null and _rv.boss:
		_rbar.add_child(EngravedTag.make(Tr.t("creator.boss_tag", [maxi(_rv.boss_rank, 1)]), 11))
	for n in range(1, _level_count() + 1):                     # T-394: single-level rival = only N1
		var b: Button = GarageStyle.chip_button("N%d" % n, "", false, 28)
		b.name = "Lv%d" % n
		b.clip_text = false
		b.custom_minimum_size.x = 46
		var k: int = n
		b.pressed.connect(func() -> void: switch_level(k))
		_rbar.add_child(b)
	_warn = GarageStyle.text("", 11, GarageStyle.GOLD, false)
	_warn.name = "Warnings"
	_warn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_warn.clip_text = true
	_rbar.add_child(_warn)
	for it in [["creator.btn.undo", "rotate-ccw", undo, "Undo"], ["creator.btn.redo", "chevron_right", redo, "Redo"],
			["creator.btn.test_race", "flag", test_race, "TestRace"]]:
		var b2: Button = GarageKeys.key(Tr.t(String(it[0])), String(it[1]), false, 28, 12, false)
		b2.name = String(it[3])
		b2.clip_text = false
		b2.pressed.connect(it[2])
		_rbar.add_child(b2)


func _refresh_bar() -> void:
	var cur: Dictionary = RivalTruck.stats_of_state(gs)
	_fill_stat_chips(cur)
	for n in range(1, RivalCatalog.LEVELS + 1):
		var b: Button = _rbar.get_node_or_null("Lv%d" % n) as Button
		if b != null:
			GarageStyle.style_chip(b, n == RivalSandbox.level_n)
	var lines: PackedStringArray = []
	if _levels_stats.is_empty():
		for n in range(1, _level_count() + 1):
			_levels_stats[n] = RivalTruck.stats(RivalCatalog.level(RivalSandbox.rival_id, n))
	_levels_stats[RivalSandbox.level_n] = cur
	for w in RivalTruck.ladder_warnings(_levels_stats):
		if int(w["level"]) == RivalSandbox.level_n or int(w["level"]) == RivalSandbox.level_n + 1:
			lines.append(Tr.t("creator.warn." + String(w["what"]), [RivalDef.shown_name(_rv) if _rv != null else "", int(w["level"]), int(w["level"]) - 1]))
	var iss: Array = RivalValidator.issues(RivalCatalog.level(RivalSandbox.rival_id, RivalSandbox.level_n))
	if not iss.is_empty():
		lines.append(Tr.t("creator.issues_n", [iss.size(), RivalValidator.text(iss[0])]))
	for w in RivalExclusive.for_rival(RivalExclusive.current(), RivalSandbox.rival_id):   # T-382: pecas exclusivas
		lines.append(RivalExclusive.text(w))
	_warn.text = "  ".join(lines) if not lines.is_empty() else Tr.t("creator.level_ok")
	_warn.add_theme_color_override("font_color", GarageStyle.GOLD if not lines.is_empty() else Color("#3fb26f"))
	_warn.tooltip_text = "\n".join(lines)


## Chips of the top bar: the numbers of this level, with the player's truck under them.
func _fill_stat_chips(cur: Dictionary) -> void:
	var chips: HBoxContainer = _ui["chips"]
	for c in chips.get_children():
		chips.remove_child(c)
		c.queue_free()
	for it in [["weight", "creator.cmp.mass", "mass"], ["gauge", "creator.cmp.torque", "torque"], ["zap", "creator.cmp.zero100", "zero100"],
			["trophy", "creator.cmp.destaque", "destaque"]]:
		var p := PanelContainer.new()
		p.name = "Stat_" + String(it[2])
		p.add_theme_stylebox_override("panel", GarageKitStyle.of(KitStyle.Kind.LACQUER, KitPalette.LACQUER).pad(8, 3, 9, 4))
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 5)
		p.add_child(h)
		var ic: TextureRect = UiKit._icon_rect(String(it[0]), 14, KitPalette.GOLD)
		ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(ic)
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", -2)
		h.add_child(v)
		v.add_child(GarageStyle.caption(Tr.t(String(it[1])), GarageStyle.DIM, 9))
		var val: Label = KitPalette.label(RivalLevelsView.stat_text(String(it[2]), cur), KitPalette.mono(), 14, KitPalette.CHROME)
		val.name = "Value"
		v.add_child(val)
		v.add_child(GarageStyle.caption(Tr.t("creator.you", [RivalLevelsView.stat_text(String(it[2]), _mine)]), GarageStyle.DIM, 9))
		chips.add_child(p)


func _unhandled_input(event: InputEvent) -> void:
	super._unhandled_input(event)
	if get_viewport().is_input_handled():
		return
	var k: InputEventKey = event as InputEventKey
	if k == null or not k.pressed or k.echo:
		return
	var handled: bool = true
	if k.ctrl_pressed and k.keycode == KEY_Z:
		redo() if k.shift_pressed else undo()
	elif k.ctrl_pressed and k.keycode == KEY_Y:
		redo()
	elif k.ctrl_pressed and k.keycode in [KEY_1, KEY_2]:
		switch_level(int(k.keycode - KEY_0))
	elif k.keycode == KEY_F5:
		test_race()
	elif k.keycode == KEY_ESCAPE:
		back_to_editor()
	else:
		handled = false
	if handled:
		get_viewport().set_input_as_handled()
