extends Control
## T-370: tela FASES do editor (Modo Criador, so PC). Uma linha por fase (data/stages/): nome, placa de duracao (lida da
## musica), botao Ouvir, personagem (menu com retrato), nivel do caminhao do rival e avisos (chefe sem personagem, sem
## musica, duracao fora de 2:30..6:00, musica trocada sem recalibrar). Cada mudanca grava na hora (StageCatalog).
## T-375: botao VOZ em cada fase (toca a voz do personagem escolhido: a entrada do chefe quando existir, senao uma fala
## de inicio de duelo; legenda japones · romaji · portugues na barra de baixo), Banco de vozes e o volume do editor.
## Botao "Exportar mapa" -> docs/MAPA_FASES_PERSONAGENS.md. Depuracao: -- --creator --shot=ABS.png --window=1920x1080.

const MAP_DOC := "res://../docs/MAPA_FASES_PERSONAGENS.md"
const PORTRAIT_PX: int = 28

var _rows: VBoxContainer
var _msg: Label
var _player: AudioStreamPlayer
var _playing_id: String = ""
var quiet: bool = false                        # tests: no sounds


func _ready() -> void:
	theme = load("res://scripts/creator/rival_editor.gd").dense_theme()   # T-375: same dense theme as RIVAIS (the rows overflowed the window)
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
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root.add_child(scroll)
	_rows = VBoxContainer.new()
	_rows.name = "Rows"
	_rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_rows.add_theme_constant_override("separation", 6)
	scroll.add_child(_rows)
	_msg = UiTheme.label("", 12, UiTheme.CYAN)
	_msg.name = "Status"
	root.add_child(_msg)
	_player = AudioStreamPlayer.new()
	_player.bus = "Music"
	add_child(_player)
	_player.finished.connect(func() -> void:
		_playing_id = ""
		refresh())
	refresh()
	DebugShot.force_window(self)
	DebugShot.arm(self)


func _toolbar() -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 4)
	h.add_child(UiKit._icon_rect("flag", 16, UiTheme.PINK))
	h.add_child(UiKit.heading(Tr.t("creator.stage.title"), 17))
	h.add_child(UiKit.spacer())
	RivalVoiceView.volume_slider(h)                           # T-375: the editor's own volume
	_tool(h, "creator.voice.bank", "volume-2", func() -> void: SceneFader.go(get_tree(), RivalVoiceView.BANK_SCENE), "Voices").tooltip_text = Tr.t("creator.voice.bank")
	_tool(h, "creator.stage.export", "save", export_map, "Export")
	_tool(h, "creator.tab.rivals", "users", func() -> void: SceneFader.go(get_tree(), CreatorGate.EDITOR_SCENE), "Rivals")
	_tool(h, "creator.btn.menu", "house", func() -> void: SceneFader.go(get_tree(), "res://scenes/menu/main_menu.tscn"), "Menu")
	return h


func _tool(parent: Control, key: String, icon_name: String, cb: Callable, node_name: String) -> Button:
	var b: Button = GarageStyle.chip_button(Tr.t(key), icon_name, false, 24)
	b.name = node_name
	b.clip_text = false
	b.pressed.connect(cb)
	parent.add_child(b)
	return b


func say(text: String) -> void:
	_msg.text = text


func refresh() -> void:
	for c in _rows.get_children():
		c.queue_free()
		_rows.remove_child(c)
	var stages: Array[StageDef] = StageCatalog.all()
	if stages.is_empty():
		_rows.add_child(UiTheme.label(Tr.t("creator.stage.none"), 14, UiTheme.TEXT_DIM))
	for s in stages:
		_rows.add_child(_row(s))


func _row(s: StageDef) -> PanelContainer:
	var p: PanelContainer = GarageStyle.panel()
	p.name = "Row_" + String(s.id)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 3)
	p.add_child(v)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	v.add_child(h)
	var title: Label = UiKit.heading("%d.%d  %s" % [s.chapter, s.order, Tr.t(s.name_key)], 15)
	title.custom_minimum_size = Vector2(230, 0)
	title.clip_text = true
	h.add_child(title)
	h.add_child(StagePlate.make(s, true))
	var play: Button = GarageStyle.chip_button(Tr.t("creator.stage.stop") if _playing_id == String(s.id) else Tr.t("creator.stage.play"),
		"pause" if _playing_id == String(s.id) else "play", false, 24)
	play.name = "Play"
	play.disabled = not s.has_music()
	play.pressed.connect(func() -> void: toggle_play(String(s.id)))
	h.add_child(play)
	var music: Label = UiTheme.label(s.music.get_file() if s.music != "" else "—", 12, UiTheme.TEXT_DIM)
	music.custom_minimum_size = Vector2(150, 0)
	music.clip_text = true
	h.add_child(music)
	h.add_child(UiKit.spacer())
	h.add_child(UiTheme.label(Tr.t("creator.stage.character"), 12, UiTheme.TEXT_DIM))
	h.add_child(_character_menu(s))
	var info := HBoxContainer.new()
	info.add_theme_constant_override("separation", 12)
	v.add_child(info)
	var voice: Button = GarageStyle.chip_button(Tr.t("creator.stage.voice"), "", false, 24)   # T-375 (2nd row: the 1st is full)
	voice.name = "Voice"
	voice.clip_text = false
	voice.custom_minimum_size.x = 80.0
	voice.pressed.connect(func() -> void: play_voice(String(s.id)))
	info.add_child(voice)
	info.add_child(UiTheme.label(Tr.t("creator.stage.level"), 12, UiTheme.TEXT_DIM))   # T-375: moved to the 2nd row (the 1st
	info.add_child(_level_menu(s))                                                     # overflowed the window with the toolbar)
	if s.has_music():
		info.add_child(UiTheme.label(Tr.t("creator.stage.time", [s.duration_text(), StageDef.mmss(s.ref_time()), StageDef.mmss(s.time_limit())]), 12, UiTheme.CYAN))
		info.add_child(UiTheme.label(Tr.t("creator.stage.length", ["%.2f" % (s.calibrated_length_m / 1000.0), int(s.extra_length_m)]), 12, UiTheme.TEXT_DIM))
	for w in s.warnings():
		var wl: Label = UiTheme.label("⚠ " + Tr.t("creator.stage.warn." + w), 12, UiTheme.WARN)
		wl.name = "Warn_" + w
		info.add_child(wl)
	return p


func _character_menu(s: StageDef) -> OptionButton:
	var ob := OptionButton.new()
	ob.name = "Character"
	ob.custom_minimum_size = Vector2(190, 0)
	var chars: Array[CharacterDef] = CharacterRegistry.racers(false)
	var sel: int = -1
	for i in chars.size():
		var c: CharacterDef = chars[i]
		ob.add_item(("★ " if c.is_boss() else "") + c.display_name, i)
		var tex: Texture2D = _portrait_icon(String(c.id))
		if tex != null:
			ob.set_item_icon(i, tex)
		ob.set_item_metadata(i, String(c.id))
		if String(c.id) == s.character_id:
			sel = i
	ob.selected = sel
	ob.item_selected.connect(func(idx: int) -> void: set_character(String(s.id), String(ob.get_item_metadata(idx))))
	return ob


func _level_menu(s: StageDef) -> OptionButton:
	var ob := OptionButton.new()
	ob.name = "Level"
	ob.custom_minimum_size = Vector2(170, 0)
	for n in 3:
		ob.add_item(Tr.t("creator.stage.level_%d" % n), n)
	ob.selected = clampi(s.rival_level, 0, 2)
	ob.item_selected.connect(func(idx: int) -> void: set_level(String(s.id), idx))
	return ob


func _portrait_icon(char_id: String) -> Texture2D:
	var path: String = CharacterRegistry.portrait_of(char_id)
	if path == "":
		return null
	var tex: Texture2D = load(path) as Texture2D
	if tex == null:
		return null
	var img: Image = tex.get_image()
	if img == null:
		return tex
	if img.is_compressed():
		img.decompress()
	var side: int = mini(img.get_width(), int(img.get_height() * 0.8))       # the face: top square of the bust
	img = img.get_region(Rect2i((img.get_width() - side) / 2, 0, side, side))
	img.resize(PORTRAIT_PX, PORTRAIT_PX, Image.INTERPOLATE_LANCZOS)
	return ImageTexture.create_from_image(img)


## Choose the character of a stage (saved on the spot; the next race of that stage uses its rival).
func set_character(stage_id: String, char_id: String) -> bool:
	var s: StageDef = StageCatalog.find(stage_id)
	if s == null or not CharacterRegistry.exists(char_id):
		return false
	s.character_id = char_id
	var ok: bool = StageCatalog.save(s) == OK
	say(("%s → %s" % [Tr.t(s.name_key), CharacterRegistry.find(char_id).display_name]) if ok else "?")
	return ok


func set_level(stage_id: String, level: int) -> bool:
	var s: StageDef = StageCatalog.find(stage_id)
	if s == null:
		return false
	s.rival_level = clampi(level, 0, 2)
	return StageCatalog.save(s) == OK


## T-375: the voice of the character of the stage, in context (EditorVoice bus). Returns the play result ({} = no voice).
func play_voice(stage_id: String) -> Dictionary:
	var s: StageDef = StageCatalog.find(stage_id)
	var c: CharacterDef = s.character() if s != null else null
	if c == null:
		return {}
	var rv: RivalDef = c.rival()
	var vid: String = rv.voice if rv != null and rv.voice != "" else c.voice_id      # the race uses the rival's voice
	if VoiceBank.voice(vid) == null:
		say(Tr.t("creator.stage.voice_none", [c.display_name]))
		return {}
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var lid: String = EditorVoice.context_line(vid, rng)
	if lid == "":
		say(Tr.t("creator.voice.sample_none"))
		return {}
	var r: Dictionary = EditorVoice.of(self).play(vid, lid)
	var t: String = "%s: %s" % [c.display_name, EditorVoice.caption(r["text"] as Dictionary)]
	say(t if bool(r["ok"]) else "%s   (%s)" % [t, Tr.t("creator.voice.no_audio")])
	return r


func toggle_play(stage_id: String) -> void:
	if _playing_id == stage_id:
		_player.stop()
		_playing_id = ""
	else:
		var s: StageDef = StageCatalog.find(stage_id)
		if s == null or s.stream() == null or quiet:
			return
		_player.stream = s.stream()
		_player.play()
		_playing_id = stage_id
	refresh()


## docs/MAPA_FASES_PERSONAGENS.md: stage -> duration -> music -> character -> level -> voice.
static func map_markdown() -> String:
	var L: PackedStringArray = PackedStringArray()
	L.append("# Mapa de fases e personagens (T-370)")
	L.append("")
	L.append("Gerado pelo editor (Modo Criador > Fases > Exportar mapa). Não edite à mão.")
	L.append("")
	L.append("| Fase | Duração | Música | Personagem | Nível do caminhão | Voz |")
	L.append("|---|---|---|---|---|---|")
	for s in StageCatalog.all():
		var c: CharacterDef = s.character()
		var voice: String = (c.voice_id if c.voice_id != "" else "(a escolher)") if c != null else "—"
		if c != null and VoiceBank.voice(c.voice_id) != null and VoiceBank.voice(c.voice_id).uso == "jogador":
			voice += " (provisória: voz de jogador)"           # T-375
		var lv: String = "automático" if s.rival_level == 0 else "nível %d" % s.rival_level
		L.append("| %s %s | %s | %s | %s | %s | %s |" % ["**%s**" % s.id if s.boss else String(s.id), "(chefe)" if s.boss else "",
			s.duration_text() if s.has_music() else "—", s.music.get_file() if s.music != "" else "—",
			c.display_name if c != null else "—", lv, voice])
	return "\n".join(L) + "\n"


func export_map() -> String:
	var path: String = ProjectSettings.globalize_path(MAP_DOC)
	var f: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		say("?")
		return ""
	f.store_string(map_markdown())
	f.close()
	say(Tr.t("creator.stage.exported", [path]))
	return path
