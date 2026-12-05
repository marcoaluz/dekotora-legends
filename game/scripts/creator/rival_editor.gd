extends Control
## T-314: tela RIVAIS do editor de rivais (Modo Criador, so PC com mouse). Esquerda: lista com ate 30 espacos (comeca
## com 20) e semaforo dos 2 niveis (T-375); direita: ficha do rival escolhido, os 2 niveis (editar na garagem, copiar) e o
## teste rapido. Barra de cima: novo, duplicar, excluir, ordenar, buscar, desfazer/refazer, JSON, congelar, menu.
## Cada alteracao grava na hora (RivalStore); backup do dia em user://backups/. Atalhos: Ctrl+N novo, Ctrl+D duplicar,
## Del excluir, Ctrl+F buscar, Ctrl+Z / Ctrl+Y desfazer/refazer, Ctrl+E / Ctrl+I exportar/importar, Ctrl+1..2 editar o
## nivel na garagem, F5 testar corrida, Esc volta ao menu. Depuracao/prints: -- --creator --editor-select=ID
## --editor-view=list|sheet|levels|compare|voice --shot=ABS.png --window=1920x1080.

var gs: Node
var _list_box: VBoxContainer
var _list_scroll: ScrollContainer
var _sheet_box: VBoxContainer
var _sheet_scroll: ScrollContainer
var _search: LineEdit
var _sort_btn: Button
var _msg: Label
var _del_btn: Button
var _del_armed: bool = false
var _dialog: FileDialog
var _view: String = ""
var quiet: bool = false                        # tests: no sounds


func _ready() -> void:
	gs = get_node("/root/GameState")
	gs.rival_test = {}
	gs.pending_stage = null
	theme = dense_theme()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = UiTheme.NIGHT
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	var margin: MarginContainer = UiKit.screen_margin(12, 8)
	add_child(margin)
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 6)
	margin.add_child(root)
	root.add_child(_toolbar())
	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 8)
	root.add_child(body)
	body.add_child(_list_panel())
	body.add_child(_sheet_panel())
	_msg = UiTheme.label("", 12, UiTheme.CYAN)
	_msg.name = "Status"
	root.add_child(_msg)
	var made: String = RivalStore.daily_backup()
	_args()
	if RivalSession.current_id == "" or not RivalCatalog.exists(RivalSession.current_id):
		var ids: Array[String] = RivalSession.ordered(RivalCatalog.ids())
		RivalSession.current_id = ids[0] if not ids.is_empty() else ""
	refresh()
	if RivalSession.message != "":
		say(RivalSession.message)
		RivalSession.message = ""
	elif made != "":
		say(Tr.t("creator.msg.backup", [ProjectSettings.globalize_path(made)]))
	if not RivalStore.writable():
		say(Tr.t("creator.msg.read_only"))
	DebugShot.force_window(self)
	DebugShot.arm(self)
	if "--editor-sizes" in OS.get_cmdline_user_args():   # depuracao: o que alarga a tela
		get_tree().create_timer(1.0).timeout.connect(_print_sizes)


func _print_sizes() -> void:
	var all: Array = []
	for c in find_children("*", "Control", true, false):
		all.append([(c as Control).get_combined_minimum_size().x, String(get_path_to(c))])
	all.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) > float(b[0]))
	for i in mini(40, all.size()):
		print("SIZE %.0f %s" % [float(all[i][0]), String(all[i][1])])


## The game theme in a smaller size: this screen is for the PC with a mouse (lots of fields).
static func dense_theme() -> Theme:
	var t: Theme = UiTheme.make().duplicate(true) as Theme
	t.set_default_font_size(12)
	for ty in ["Button", "OptionButton", "CheckButton", "LineEdit", "SpinBox", "Label"]:
		t.set_font_size("font_size", ty, 12)
	t.set_font_size("font_size", "PopupMenu", 13)
	t.set_constant("v_separation", "PopupMenu", 4)
	t.set_constant("separation", "HBoxContainer", 6)
	t.set_constant("separation", "VBoxContainer", 4)
	t.set_constant("h_separation", "Button", 5)
	t.set_constant("icon_max_width", "Button", 14)
	for st in ["normal", "hover", "pressed", "disabled", "focus"]:
		var b: StyleBox = t.get_stylebox(st, "Button").duplicate()
		b.content_margin_left = 6
		b.content_margin_right = 6
		b.content_margin_top = 3
		b.content_margin_bottom = 3
		t.set_stylebox(st, "Button", b)
	for st2 in ["normal", "focus"]:
		var e: StyleBox = t.get_stylebox(st2, "LineEdit").duplicate()
		e.content_margin_left = 6
		e.content_margin_right = 6
		e.content_margin_top = 3
		e.content_margin_bottom = 3
		t.set_stylebox(st2, "LineEdit", e)
	return t


func _args() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--editor-select="):
			RivalSession.current_id = a.substr(16)
		elif a.begins_with("--editor-view="):
			_view = a.substr(14)


func _toolbar() -> HBoxContainer:
	var bar: HBoxContainer = EditorLayout.toolbar("users", Tr.t("creator.title"))   # T-508: the keys wrap (never off the window)
	var h: HFlowContainer = EditorLayout.tools(bar)
	_tool(h, "creator.btn.new", "plus", new_rival, "Novo")
	_tool(h, "creator.btn.duplicate", "box", duplicate_rival, "Duplicar")
	_del_btn = _tool(h, "creator.btn.delete", "trash", delete_rival, "Excluir")
	_tool(h, "", "rotate-ccw", undo, "Undo").tooltip_text = Tr.t("creator.btn.undo") + " (Ctrl+Z)"
	_tool(h, "", "chevron_right", redo, "Redo").tooltip_text = Tr.t("creator.btn.redo") + " (Ctrl+Y)"
	_tool(h, "creator.btn.import", "folder-open", import_json, "Import")
	_tool(h, "creator.btn.export", "save", export_json, "Export")
	_tool(h, "creator.btn.freeze", "lock", freeze, "Freeze")
	_tool(h, "creator.tab.stages", "flag", func() -> void: SceneFader.go(get_tree(), "res://scenes/creator/stage_editor.tscn"), "Stages")   # T-370
	_tool(h, "creator.voice.bank", "volume-2", func() -> void: SceneFader.go(get_tree(), RivalVoiceView.BANK_SCENE), "Voices").tooltip_text = Tr.t("creator.voice.bank")   # T-375
	_tool(h, "creator.btn.menu", "house", func() -> void: SceneFader.go(get_tree(), "res://scenes/menu/main_menu.tscn"), "Menu")
	return bar


func _tool(parent: Control, key: String, icon_name: String, cb: Callable, node_name: String) -> Button:
	var b: Button = EditorLayout.keep_text(GarageStyle.chip_button(Tr.t(key) if key != "" else "", icon_name, false, 24))
	b.name = node_name
	b.pressed.connect(cb)
	parent.add_child(b)
	return b


func _list_panel() -> PanelContainer:
	var p: PanelContainer = GarageStyle.panel()
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p.size_flags_stretch_ratio = 36.0
	p.custom_minimum_size = Vector2(250, 0)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	p.add_child(v)
	var top := HBoxContainer.new()
	v.add_child(top)
	_search = LineEdit.new()
	_search.name = "Search"
	_search.placeholder_text = Tr.t("creator.search")
	_search.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_search.text = RivalSession.search
	_search.text_changed.connect(func(t: String) -> void:
		RivalSession.search = t
		_build_list())
	top.add_child(_search)
	_sort_btn = _tool(top, "", "list", func() -> void:
		RivalSession.next_sort()
		refresh(), "Ordenar")
	_list_scroll = TouchScroll.new()
	_list_scroll.name = "ListScroll"
	_list_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_list_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(_list_scroll)
	_list_box = VBoxContainer.new()
	_list_box.name = "List"
	_list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list_box.add_theme_constant_override("separation", 3)
	_list_scroll.add_child(_list_box)
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 4)
	v.add_child(foot)
	_tool(foot, "creator.btn.space", "plus", func() -> void:
		RivalSession.spaces = mini(RivalSession.spaces + 1, RivalCatalog.MAX_RIVALS)
		_build_list(), "AddSpace")
	_tool(foot, "creator.btn.up", "chevron_up", func() -> void: move_rival(-1), "Up")
	_tool(foot, "creator.btn.down", "chevron_down", func() -> void: move_rival(1), "Down")
	return p


func _sheet_panel() -> PanelContainer:
	var p: PanelContainer = GarageStyle.panel()
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p.size_flags_stretch_ratio = 64.0
	p.clip_contents = true
	_sheet_scroll = TouchScroll.new()
	_sheet_scroll.name = "SheetScroll"
	_sheet_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	p.add_child(_sheet_scroll)
	_sheet_box = VBoxContainer.new()
	_sheet_box.name = "Sheet"
	_sheet_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_sheet_box.add_theme_constant_override("separation", 6)
	_sheet_scroll.add_child(_sheet_box)
	return p


# ---------------------------------------------------------------- redesenho

func refresh() -> void:
	_sort_btn.text = Tr.t("creator.sort." + RivalSession.sort_mode)
	_build_list()
	_build_sheet()


func _build_list() -> void:
	_clear(_list_box)
	RivalListView.build(_list_box, self)


func _build_sheet() -> void:
	_clear(_sheet_box)
	var rv: RivalDef = RivalCatalog.find(RivalSession.current_id)
	if rv == null:
		_sheet_box.add_child(UiKit.heading(Tr.t("creator.no_rival"), 16, UiTheme.TEXT_DIM, false))
		_sheet_box.add_child(GarageStyle.text(Tr.t("creator.no_rival_hint"), 12, GarageStyle.DIM))
		return
	RivalSheetView.build(_sheet_box, self, rv)
	RivalLevelsView.build(_sheet_box, self, rv, _view == "compare")
	if _view in ["levels", "compare", "voice", "behavior"]:     # T-375: --editor-view=voice; T-606: =behavior (runs Testar)
		var target: Node = _sheet_box.find_child({"compare": "CompareTable", "voice": "VoiceBlock", "behavior": "BehaviorTest"}.get(_view, "Levels"), true, false)
		if _view == "behavior" and target != null:
			(target.find_child("TestBehavior", true, false) as Button).pressed.emit()
		_scroll_to.call_deferred(target)
		_view = "" if _view != "compare" else _view


func _scroll_to(target: Node) -> void:
	if target is Control and is_instance_valid(target):
		await get_tree().process_frame
		_sheet_scroll.scroll_vertical = int((target as Control).position.y)


func _clear(c: Control) -> void:
	for n in c.get_children():
		c.remove_child(n)
		n.queue_free()


func say(text: String) -> void:
	_msg.text = text


func select(id: String) -> void:
	if id == RivalSession.current_id:
		return
	RivalSession.current_id = id
	_del_armed = false
	_del_btn.text = Tr.t("creator.btn.delete")
	refresh()


# ---------------------------------------------------------------- acoes

## Changes the selected rival: `edit.call(rv)`, saves at once, records undo. Only the list redraws (focus stays).
func change_rival(edit: Callable, redraw_sheet: bool = false) -> void:
	var id: String = RivalSession.current_id
	var rv: RivalDef = RivalCatalog.find(id)
	if rv == null:
		return
	var before: Variant = RivalStore.snapshot(id)
	edit.call(rv)
	if RivalStore.save_rival(rv) != OK:
		say(Tr.t("creator.msg.save_error"))
		return
	RivalStore.commit(id, before)
	say(Tr.t("creator.msg.saved"))
	_build_list()
	if redraw_sheet:
		_build_sheet()


## Writes level `lv` of the selected rival (copy buttons, clear), with undo.
func set_level(lv: RivalLevelDef) -> void:
	var id: String = RivalSession.current_id
	var before: Variant = RivalStore.snapshot(id)
	if RivalStore.save_level(id, lv) != OK:
		say(Tr.t("creator.msg.save_error"))
		return
	RivalStore.commit(id, before)
	say(Tr.t("creator.msg.level_saved", [lv.level]))
	refresh()


func new_rival() -> void:
	var id: String = RivalStore.create(Tr.t("creator.new_name"))
	if id == "":
		say(Tr.t("creator.msg.full", [RivalCatalog.MAX_RIVALS]))
		return
	RivalSession.current_id = id
	say(Tr.t("creator.msg.created"))
	refresh()


func duplicate_rival() -> void:
	var id: String = RivalStore.duplicate_rival(RivalSession.current_id)
	if id == "":
		say(Tr.t("creator.msg.full", [RivalCatalog.MAX_RIVALS]))
		return
	RivalSession.current_id = id
	say(Tr.t("creator.msg.duplicated"))
	refresh()


## Two clicks: the 1st arms ("Confirmar?"), the 2nd deletes (undo brings it back).
func delete_rival() -> void:
	if RivalCatalog.find(RivalSession.current_id) == null:
		return
	if not _del_armed:
		_del_armed = true
		_del_btn.text = Tr.t("creator.btn.delete_confirm")
		say(Tr.t("creator.msg.delete_hint"))
		return
	_del_armed = false
	_del_btn.text = Tr.t("creator.btn.delete")
	RivalStore.delete_rival(RivalSession.current_id)
	var ids: Array[String] = RivalSession.ordered(RivalCatalog.ids())
	RivalSession.current_id = ids[0] if not ids.is_empty() else ""
	say(Tr.t("creator.msg.deleted"))
	refresh()


## Moves the selected rival one position up/down in the list (swaps the slot with the neighbour).
func move_rival(step: int) -> void:
	var rv: RivalDef = RivalCatalog.find(RivalSession.current_id)
	if rv == null:
		return
	var target: int = clampi((rv.slot if rv.slot > 0 else RivalStore.free_slot()) + step, 1, RivalCatalog.MAX_RIVALS)
	for other in RivalCatalog.all():
		if other != rv and other.slot == target:
			var b2: Variant = RivalStore.snapshot(String(other.id))
			other.slot = rv.slot
			RivalStore.save_rival(other)
			RivalStore.commit(String(other.id), b2)
	change_rival(func(r: RivalDef) -> void: r.slot = target)
	refresh()


func undo() -> void:
	var id: String = RivalStore.undo()
	say(Tr.t("creator.msg.undone") if id != "" else Tr.t("creator.msg.nothing"))
	if id != "" and RivalCatalog.exists(id):
		RivalSession.current_id = id
	refresh()


func redo() -> void:
	var id: String = RivalStore.redo()
	say(Tr.t("creator.msg.redone") if id != "" else Tr.t("creator.msg.nothing"))
	if id != "" and RivalCatalog.exists(id):
		RivalSession.current_id = id
	refresh()


func export_json() -> void:
	if RivalCatalog.find(RivalSession.current_id) == null:
		return
	_open_dialog(FileDialog.FILE_MODE_SAVE_FILE, RivalSession.current_id + ".json", func(path: String) -> void:
		var err: int = RivalJson.export_file(RivalSession.current_id, path)
		say(Tr.t("creator.msg.exported", [path]) if err == OK else Tr.t("creator.msg.save_error")))


func import_json() -> void:
	_open_dialog(FileDialog.FILE_MODE_OPEN_FILE, "", import_path)


## Imports a JSON (an existing id gets a new one: nothing is overwritten).
func import_path(path: String) -> String:
	var r: Dictionary = RivalJson.read_file(path)
	if not bool(r["ok"]):
		say(Tr.t(String(r["error"])))
		return ""
	if RivalCatalog.ids().size() >= RivalCatalog.MAX_RIVALS:
		say(Tr.t("creator.msg.full", [RivalCatalog.MAX_RIVALS]))
		return ""
	var data: Dictionary = r["data"]
	var id: String = RivalStore.free_id(String((data["rival"] as Dictionary)["id"]))
	(data["rival"] as Dictionary)["slot"] = RivalStore.free_slot()
	id = RivalJson.write(data, id)
	if id == "":
		say(Tr.t("creator.msg.save_error"))
		return ""
	RivalStore.commit(id, null)
	RivalSession.current_id = id
	say(Tr.t("creator.msg.imported", [id]))
	refresh()
	return id


func _open_dialog(mode: FileDialog.FileMode, file: String, done: Callable) -> void:
	if _dialog != null:
		_dialog.queue_free()
	_dialog = FileDialog.new()
	_dialog.access = FileDialog.ACCESS_FILESYSTEM
	_dialog.file_mode = mode
	_dialog.filters = PackedStringArray(["*.json"])
	var dir: String = ProjectSettings.globalize_path("user://creator/json/")
	DirAccess.make_dir_recursive_absolute(dir)
	_dialog.current_dir = dir
	if file != "":
		_dialog.current_file = file
	_dialog.file_selected.connect(func(p: String) -> void: done.call(p))
	add_child(_dialog)
	_dialog.popup_centered_ratio(0.7)


func freeze() -> void:
	var out: Dictionary = RivalReport.freeze()
	var r: Dictionary = out["result"]
	say(Tr.t("creator.msg.frozen", [int(r["ready_rivals"]), int(r["total"]), (r["problems"] as Array).size(), String(out["path"])]) if bool(out["ok"])
		else Tr.t("creator.msg.save_error"))


## Opens level `n` of the selected rival in the garage (sandbox).
func edit_level(n: int) -> void:
	if RivalCatalog.find(RivalSession.current_id) == null:
		return
	RivalSession.current_level = n
	SceneFader.go(get_tree(), CreatorGate.GARAGE_SCENE)


func _unhandled_key_input(event: InputEvent) -> void:
	var k: InputEventKey = event as InputEventKey
	if k == null or not k.pressed or k.echo:
		return
	var handled: bool = true
	if k.ctrl_pressed:
		match k.keycode:
			KEY_N: new_rival()
			KEY_D: duplicate_rival()
			KEY_F: _search.grab_focus()
			KEY_Z: redo() if k.shift_pressed else undo()
			KEY_Y: redo()
			KEY_E: export_json()
			KEY_I: import_json()
			KEY_1, KEY_2: edit_level(int(k.keycode - KEY_0))         # T-375: 2 levels
			_: handled = false
	else:
		match k.keycode:
			KEY_DELETE: delete_rival()
			KEY_F5: RivalLevelsView.test_race(self, false)
			KEY_ESCAPE: SceneFader.go(get_tree(), "res://scenes/menu/main_menu.tscn")
			_: handled = false
	if handled:
		get_viewport().set_input_as_handled()
