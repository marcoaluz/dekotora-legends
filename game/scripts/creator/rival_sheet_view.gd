class_name RivalSheetView
extends RefCounted
## T-314 (editor only): FICHA DO RIVAL. Nome (e o nome no letreiro, escrita japonesa SO no caminhao/mundo, T-309),
## brasao, retrato (importar de docs/Referencias/ ou de qualquer pasta; vai para assets/ui/portraits/rivals/), figura 3D,
## voz/personalidade (T-375: com OUVIR e a lista das falas, RivalVoiceView), dificuldade base e agressividade, chefe (e "caminhao do chefe N"), Fama/Destaque minimos para
## aceitar o desafio, onde aparece na Campanha (com o nivel forcado por etapa), etapa planejada e notas. Cada campo
## grava ao confirmar (Enter, sair do campo ou escolher).

const PORTRAIT_DIR := "res://assets/ui/portraits/rivals/"
const REF_DIR := "../docs/Referencias/"          # relative to the game folder


static func build(box: VBoxContainer, ed: Node, rv: RivalDef) -> void:
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 10)
	box.add_child(head)
	head.add_child(RivalListView.portrait(rv, Vector2(70, 84)))
	var hv := VBoxContainer.new()
	hv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(hv)
	hv.add_child(UiKit.heading(RivalDef.shown_name(rv).to_upper(), 20, GarageStyle.TEXT))
	hv.add_child(_cap(Tr.t("creator.id_line", [String(rv.id), RivalListView.personality(rv), RivalListView.campaign_text(String(rv.id))]), GarageStyle.DIM, 11))
	var pr := HBoxContainer.new()
	pr.add_theme_constant_override("separation", 4)
	hv.add_child(pr)
	var imp: Button = EditorLayout.keep_text(GarageStyle.chip_button(Tr.t("creator.btn.portrait"), "folder-open", false, 26))
	imp.name = "ImportPortrait"
	imp.pressed.connect(func() -> void: _pick_portrait(ed))
	pr.add_child(imp)
	var none: Button = EditorLayout.keep_text(GarageStyle.chip_button(Tr.t("creator.btn.no_portrait"), "", false, 26))
	none.pressed.connect(func() -> void: ed.change_rival(func(r: RivalDef) -> void: r.portrait = "", true))
	pr.add_child(none)
	box.add_child(_section("creator.sec.sheet"))
	var g := GridContainer.new()
	g.name = "SheetGrid"
	g.columns = 2
	g.add_theme_constant_override("h_separation", 8)
	g.add_theme_constant_override("v_separation", 4)
	box.add_child(g)
	_text(g, ed, "creator.f.name", rv.display_name, func(r: RivalDef, v: String) -> void: r.display_name = v)
	_text(g, ed, "creator.f.kanji", rv.kanji, func(r: RivalDef, v: String) -> void: r.kanji = v)
	_text(g, ed, "creator.f.crest", rv.crest, func(r: RivalDef, v: String) -> void: r.crest = v.substr(0, 1).to_upper(), 1)
	var figs: Array = [""] + RivalFigure.MODELS.keys()
	for other in RivalCatalog.all():                          # T-380: also the portrait figures (T-366: boss_punk_goth...)
		if other.figure != "" and not figs.has(other.figure):  # (before, only "rival1" was listed and saving a sheet
			figs.append(other.figure)                          # could lose a portrait figure)
	if rv.figure != "" and not figs.has(rv.figure):
		figs.append(rv.figure)
	_choice(g, ed, "creator.f.figure", figs.map(func(f: Variant) -> String: return Tr.t("creator.figure_none") if String(f) == "" else String(f)),
		maxi(figs.find(rv.figure), 0), func(r: RivalDef, i: int) -> void: r.figure = String(figs[i]))
	_voice_choice(g, ed, rv)                                  # T-375: boss, rival and player voices; Ouvir below
	_choice(g, ed, "creator.f.difficulty", [Tr.t("options.boss_diff.0"), Tr.t("options.boss_diff.1"), Tr.t("options.boss_diff.2")],
		clampi(rv.difficulty, 0, 2), func(r: RivalDef, i: int) -> void: r.difficulty = i)
	_number(g, ed, "creator.f.aggression", roundi(rv.aggression * 100.0), 0, 100, func(r: RivalDef, v: int) -> void: r.aggression = float(v) / 100.0)
	_check(g, ed, "creator.f.boss", rv.boss, func(r: RivalDef, on: bool) -> void:
		r.boss = on
		if on and r.boss_rank == 0:
			r.boss_rank = 1)
	_number(g, ed, "creator.f.boss_rank", rv.boss_rank, 0, 9, func(r: RivalDef, v: int) -> void: r.boss_rank = v)
	_choice(g, ed, "creator.f.levels", [Tr.t("creator.levels_one"), Tr.t("creator.levels_two")], rv.level_count() - 1,
		func(r: RivalDef, i: int) -> void: r.levels = i + 1)      # T-380: "níveis = 1" (nível único, os últimos chefes)
	_number(g, ed, "creator.f.min_fame", rv.min_fame, 0, 99999, func(r: RivalDef, v: int) -> void: r.min_fame = v)
	_number(g, ed, "creator.f.min_destaque", rv.min_destaque, 0, 99999, func(r: RivalDef, v: int) -> void: r.min_destaque = v)
	var stages: Array = [""]
	for st in CampaignDef.main().all_stages():
		stages.append(String(st.id))
	_choice(g, ed, "creator.f.planned", stages.map(func(s: Variant) -> String: return Tr.t("creator.none") if String(s) == "" else String(s)),
		maxi(stages.find(rv.planned_stage), 0), func(r: RivalDef, i: int) -> void: r.planned_stage = String(stages[i]))
	RivalVoiceView.build(box, ed, rv)                         # T-375: OUVIR, falas da voz, Banco de vozes, volume do editor
	RivalBehaviorView.build(box, ed, rv)                      # T-606: Comportamento (perfil, ajustes, 2a fase, Testar)
	_appears(box, ed, rv)
	var notes := LineEdit.new()
	notes.name = "Notes"
	notes.placeholder_text = Tr.t("creator.f.notes")
	notes.text = rv.notes
	notes.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	notes.text_submitted.connect(func(v: String) -> void: ed.change_rival(func(r: RivalDef) -> void: r.notes = v))
	notes.focus_exited.connect(func() -> void:
		if notes.text != rv.notes:
			ed.change_rival(func(r: RivalDef) -> void: r.notes = notes.text))
	box.add_child(notes)


## "Onde aparece": the stages of the campaign data that use this rival, each with the level of that race (by encounters
## or forced).
static func _appears(box: VBoxContainer, ed: Node, rv: RivalDef) -> void:
	var st: Array = RivalReport.stages_of(String(rv.id))
	box.add_child(_cap(Tr.t("creator.appears"), GarageStyle.DIM, 11))
	if st.is_empty():
		box.add_child(GarageStyle.text(Tr.t("creator.appears_none"), 11, GarageStyle.DIM))
		return
	var opts: Array = [Tr.t("creator.by_encounters")]
	for n in range(1, rv.level_count() + 1):                     # T-375: 2 levels (T-380: 1 = single level)
		opts.append(Tr.t("creator.level_n", [n]))
	for s in st:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		box.add_child(row)
		var sid: String = String(s["stage"])
		var txt: String = Tr.t("creator.stage_line", [int(s["chapter"]), int(s["number"]), Tr.t("route." + String(s["route"]))])
		if bool(s["boss"]):
			txt += " · " + Tr.t("creator.boss_duel")
		var l: Label = GarageStyle.text(txt, 12, GarageStyle.TEXT)
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(l)
		var ob := OptionButton.new()
		ob.name = "StageLevel_" + sid
		for o in opts:
			ob.add_item(String(o))
		ob.selected = clampi(int(rv.stage_levels.get(sid, 0)), 0, rv.level_count())
		EditorLayout.slim(ob, 120.0)
		ob.item_selected.connect(func(i: int) -> void: ed.change_rival(func(r: RivalDef) -> void:
			var d: Dictionary = r.stage_levels.duplicate()
			if i == 0:
				d.erase(sid)
			else:
				d[sid] = i
			r.stage_levels = d))
		row.add_child(ob)


static func _section(key: String) -> Label:
	var l: Label = UiKit.heading(Tr.t(key).to_upper(), 14, GarageStyle.CYAN)
	return l


static func _label(g: GridContainer, key: String) -> void:
	var l: Label = GarageStyle.text(Tr.t(key), 12, GarageStyle.DIM, false)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	g.add_child(l)


static func _text(g: GridContainer, ed: Node, key: String, value: String, apply: Callable, max_len: int = 40) -> void:
	_label(g, key)
	var e := LineEdit.new()
	e.name = "F_" + key.get_slice(".", 2)
	e.text = value
	e.max_length = max_len
	e.custom_minimum_size = Vector2(110, 26)
	e.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var push := func(v: String) -> void:
		if v != value:
			ed.change_rival(func(r: RivalDef) -> void: apply.call(r, v))
	e.text_submitted.connect(push)
	e.focus_exited.connect(func() -> void: push.call(e.text))
	g.add_child(e)


static func _choice(g: GridContainer, ed: Node, key: String, names: Array, selected: int, apply: Callable) -> void:
	_label(g, key)
	var ob := OptionButton.new()
	ob.name = "F_" + key.get_slice(".", 2)
	for n in names:
		ob.add_item(String(n))
	ob.selected = selected
	ob.custom_minimum_size = Vector2(110, 26)
	EditorLayout.slim(ob)
	ob.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ob.item_selected.connect(func(i: int) -> void: ed.change_rival(func(r: RivalDef) -> void: apply.call(r, i)))
	g.add_child(ob)


static func _number(g: GridContainer, ed: Node, key: String, value: int, lo: int, hi: int, apply: Callable) -> void:
	_label(g, key)
	var sb := SpinBox.new()
	sb.name = "F_" + key.get_slice(".", 2)
	sb.min_value = lo
	sb.max_value = hi
	sb.value = value
	sb.custom_minimum_size = Vector2(110, 26)
	sb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sb.value_changed.connect(func(v: float) -> void: ed.change_rival(func(r: RivalDef) -> void: apply.call(r, int(v))))
	g.add_child(sb)


static func _check(g: GridContainer, ed: Node, key: String, on: bool, apply: Callable) -> void:
	_label(g, key)
	var cb := CheckButton.new()
	cb.name = "F_" + key.get_slice(".", 2)
	cb.button_pressed = on
	cb.toggled.connect(func(v: bool) -> void: ed.change_rival(func(r: RivalDef) -> void: apply.call(r, v), true))
	g.add_child(cb)


## T-375: the voice picker (boss voices, then rival voices, then player voices; the provisional ones say so). Choosing
## saves the rival AND the voice_id of the character that races as this rival, and redraws the sheet (voice block).
static func _voice_choice(g: GridContainer, ed: Node, rv: RivalDef) -> void:
	_label(g, "creator.f.voice")
	var voices: Array = [""] + RivalVoiceView.picker_ids()
	if rv.voice != "" and not rv.voice in voices:
		voices.append(rv.voice)                               # a missing id stays visible (the warning explains it)
	var ob := OptionButton.new()
	ob.name = "F_voice"
	for v in voices:
		ob.add_item(RivalVoiceView.voice_label(String(v)))
	ob.selected = maxi(voices.find(rv.voice), 0)
	ob.custom_minimum_size = Vector2(110, 26)
	EditorLayout.slim(ob)                                     # T-508: the long voice names widened the whole editor
	ob.tooltip_text = ob.get_item_text(ob.selected)
	ob.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ob.item_selected.connect(func(i: int) -> void:
		var vid: String = String(voices[i])
		var c: CharacterDef = CharacterRegistry.of_rival(String(rv.id))
		if c != null and c.voice_id != vid:
			c.voice_id = vid
			CharacterRegistry.save(c)
		ed.change_rival(func(r: RivalDef) -> void: r.voice = vid, true))
	g.add_child(ob)


## FileDialog on docs/Referencias/; the picture is copied to assets/ui/portraits/rivals/<id>.<ext>.
static func _pick_portrait(ed: Node) -> void:
	var dlg := FileDialog.new()
	dlg.access = FileDialog.ACCESS_FILESYSTEM
	dlg.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	dlg.filters = PackedStringArray(["*.png, *.jpg, *.jpeg, *.webp"])
	var ref: String = ProjectSettings.globalize_path("res://").path_join(REF_DIR).simplify_path()
	dlg.current_dir = ref if DirAccess.dir_exists_absolute(ref) else ProjectSettings.globalize_path("res://")
	dlg.file_selected.connect(func(p: String) -> void:
		var res_path: String = import_portrait(RivalSession.current_id, p)
		if res_path == "":
			ed.say(Tr.t("creator.msg.portrait_error"))
			return
		ed.change_rival(func(r: RivalDef) -> void: r.portrait = res_path, true)
		ed.say(Tr.t("creator.msg.portrait_ok", [res_path]))
		dlg.queue_free())
	ed.add_child(dlg)
	dlg.popup_centered_ratio(0.7)


## Copies the picture into the project; returns its res:// path ("" = error). Godot imports it on the next start.
static func import_portrait(id: String, src: String) -> String:
	var ext: String = src.get_extension().to_lower()
	if not ext in ["png", "jpg", "jpeg", "webp"] or not FileAccess.file_exists(src):
		return ""
	var res_path: String = PORTRAIT_DIR + id + "." + ext
	var dst: String = ProjectSettings.globalize_path(res_path)
	DirAccess.make_dir_recursive_absolute(dst.get_base_dir())
	return res_path if DirAccess.copy_absolute(src, dst) == OK else ""


## Caption (small, upper case) that wraps: long texts never widen the editor.
static func _cap(text: String, color: Color = GarageStyle.DIM, size: int = 11) -> Label:
	var l: Label = GarageStyle.caption(text, color, size)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(40, 0)
	return l
