extends Control
## T-370: tela FASES do editor (Modo Criador, so PC). Uma linha por fase (data/stages/): nome, placa de duracao (lida da
## musica), botao Ouvir, personagem (menu com retrato), nivel do caminhao do rival e avisos (chefe sem personagem, sem
## musica, duracao fora de 2:30..6:00, musica trocada sem recalibrar). Cada mudanca grava na hora (StageCatalog).
## T-375: botao VOZ em cada fase (toca a voz do personagem escolhido: a entrada do chefe quando existir, senao uma fala
## de inicio de duelo; legenda japones · romaji · portugues na barra de baixo), Banco de vozes e o volume do editor.
## Botao "Exportar mapa" -> docs/MAPA_FASES_PERSONAGENS.md. Depuracao: -- --creator --shot=ABS.png --window=1920x1080.
## T-380: as 12 fases da Campanha oficial; a placa mostra a duracao da fase (musica + 5 s); seletores de ROTA e de HORA/CLIMA
## (dia, entardecer, noite, com ou sem chuva); nivel do caminhao com "nivel unico" (fases 11 e 12); avisos novos: musica
## provisoria (f03) e rival sem o nivel pronto. O titulo original da musica (kanji) aparece na dica do nome do arquivo.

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
	var bar: HBoxContainer = EditorLayout.toolbar("flag", Tr.t("creator.stage.title"))   # T-508: the keys wrap
	var h: HFlowContainer = EditorLayout.tools(bar)
	var vol := HBoxContainer.new()
	h.add_child(vol)
	RivalVoiceView.volume_slider(vol)                         # T-375: the editor's own volume
	_tool(h, "creator.voice.bank", "volume-2", func() -> void: SceneFader.go(get_tree(), RivalVoiceView.BANK_SCENE), "Voices").tooltip_text = Tr.t("creator.voice.bank")
	_tool(h, "creator.stage.export", "save", export_map, "Export")
	_tool(h, "creator.tab.freight", "truck", func() -> void: SceneFader.go(get_tree(), "res://scenes/creator/freight_editor.tscn"), "Freight")   # T-513
	_tool(h, "creator.tab.rivals", "users", func() -> void: SceneFader.go(get_tree(), CreatorGate.EDITOR_SCENE), "Rivals")
	_tool(h, "creator.btn.menu", "house", func() -> void: SceneFader.go(get_tree(), "res://scenes/menu/main_menu.tscn"), "Menu")
	return bar


func _tool(parent: Control, key: String, icon_name: String, cb: Callable, node_name: String) -> Button:
	var b: Button = EditorLayout.keep_text(GarageStyle.chip_button(Tr.t(key), icon_name, false, 24))
	b.name = node_name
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
	var h: HFlowContainer = EditorLayout.flow(8)             # T-508: both rows wrap (they ran off the window at 960x540)
	v.add_child(h)
	var title: Label = UiKit.heading("%d.%d  %s" % [s.chapter, s.order, Tr.t(s.name_key)], 15)
	title.custom_minimum_size = Vector2(230, 0)
	title.clip_text = true
	h.add_child(title)
	h.add_child(StagePlate.make(s, true))
	var play: Button = GarageStyle.chip_button(Tr.t("creator.stage.stop") if _playing_id == String(s.id) else Tr.t("creator.stage.play"),
		"pause" if _playing_id == String(s.id) else "play", false, 24)
	play.name = "Play"
	EditorLayout.keep_text(play)
	play.disabled = not s.has_music()
	play.pressed.connect(func() -> void: toggle_play(String(s.id)))
	h.add_child(play)
	var music: Label = UiTheme.label(s.music.get_file() if s.music != "" else "—", 12, UiTheme.WARN if s.music_provisional else UiTheme.TEXT_DIM)
	music.name = "MusicFile"
	music.mouse_filter = Control.MOUSE_FILTER_PASS
	music.tooltip_text = "%s\n%s%s" % [s.music_title, s.music_source, ("\n" + s.music_note) if s.music_note != "" else ""]
	music.custom_minimum_size = Vector2(150, 0)
	music.clip_text = true
	h.add_child(music)
	h.add_child(UiKit.spacer())
	var who := HBoxContainer.new()
	h.add_child(who)
	who.add_child(UiTheme.label(Tr.t("creator.stage.character"), 12, UiTheme.TEXT_DIM))
	who.add_child(_character_menu(s))
	var info: HFlowContainer = EditorLayout.flow(12)
	v.add_child(info)
	var voice: Button = GarageStyle.chip_button(Tr.t("creator.stage.voice"), "", false, 24)   # T-375 (2nd row: the 1st is full)
	voice.name = "Voice"
	EditorLayout.keep_text(voice)
	voice.custom_minimum_size.x = 80.0
	voice.pressed.connect(func() -> void: play_voice(String(s.id)))
	info.add_child(voice)
	var lvl := HBoxContainer.new()                                                     # T-375: level on the 2nd row
	info.add_child(lvl)
	lvl.add_child(UiTheme.label(Tr.t("creator.stage.level"), 12, UiTheme.TEXT_DIM))
	lvl.add_child(_level_menu(s))
	info.add_child(_route_menu(s))                                                     # T-380
	info.add_child(_climate_menu(s))
	if s.has_music():
		info.add_child(UiTheme.label(Tr.t("creator.stage.time", [s.duration_text(), StageDef.mmss(s.ref_time()), StageDef.mmss(s.time_limit())]), 12, UiTheme.CYAN))
		info.add_child(UiTheme.label(Tr.t("creator.stage.length", ["%.2f" % (s.calibrated_length_m / 1000.0), int(s.extra_length_m)]), 12, UiTheme.TEXT_DIM))
	for w in s.warnings():
		var wl: Label = UiTheme.label("⚠ " + Tr.t("creator.stage.warn." + w), 12, UiTheme.WARN)
		wl.name = "Warn_" + w
		info.add_child(wl)
	for l in h.get_children() + info.get_children() + who.get_children() + lvl.get_children():
		if l is Label:
			(l as Label).vertical_alignment = VERTICAL_ALIGNMENT_CENTER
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
	ob.custom_minimum_size = Vector2(150, 0)
	var rv: RivalDef = CharacterRegistry.rival_of(s.character_id)
	if rv != null and rv.single_level():                      # T-380: one truck only (stages 11 and 12)
		ob.add_item(Tr.t("creator.stage.level_single"), 1)
		ob.selected = 0
		ob.disabled = true
		return ob
	for n in 3:
		ob.add_item(Tr.t("creator.stage.level_%d" % n), n)
	ob.selected = clampi(s.rival_level, 0, 2)
	ob.item_selected.connect(func(idx: int) -> void: set_level(String(s.id), idx))
	return ob


const ROUTES: Array[String] = ["kanto_3_mountain", "kanto_2_viaduct", "kanto_1_coast"]


func _route_menu(s: StageDef) -> OptionButton:
	var ob := OptionButton.new()
	ob.name = "Route"
	ob.custom_minimum_size = Vector2(130, 0)
	for i in ROUTES.size():
		ob.add_item(Tr.t("route." + ROUTES[i]), i)
	ob.selected = ROUTES.find(String(s.route_id))
	ob.tooltip_text = Tr.t("creator.stage.route")
	ob.item_selected.connect(func(idx: int) -> void: set_route(String(s.id), ROUTES[idx]))
	return ob


## Time of day + rain in one menu (RaceClimate.CAMPAIGN_IDS: night, night with rain, day, day with rain, dusk, dusk with rain).
func _climate_menu(s: StageDef) -> OptionButton:
	var ob := OptionButton.new()
	ob.name = "Climate"
	ob.custom_minimum_size = Vector2(150, 0)
	var cur: String = s.climate if s.climate != "" else String(s.time_of_day)
	for i in RaceClimate.CAMPAIGN_IDS.size():
		ob.add_item(Tr.t(RaceClimate.key(RaceClimate.CAMPAIGN_IDS[i])), i)
	ob.selected = RaceClimate.CAMPAIGN_IDS.find(cur)
	ob.tooltip_text = Tr.t("creator.stage.climate")
	ob.item_selected.connect(func(idx: int) -> void: set_climate(String(s.id), RaceClimate.CAMPAIGN_IDS[idx]))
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


## T-380: the route of a stage (saved; the stage keeps its own calibration: run "recalibrar tudo" after changing it).
func set_route(stage_id: String, route_id: String) -> bool:
	var s: StageDef = StageCatalog.find(stage_id)
	if s == null or not ResourceLoader.exists("res://data/routes/%s.tres" % route_id):
		return false
	s.route_id = StringName(route_id)
	s.calibrated_duration = 0.0                                # needs a new calibration (the editor warns "stale")
	var ok: bool = StageCatalog.save(s) == OK
	refresh()
	return ok


## T-380: time of day + rain of a stage ("day_rain" = day with rain...).
func set_climate(stage_id: String, climate: String) -> bool:
	var s: StageDef = StageCatalog.find(stage_id)
	if s == null or not climate in RaceClimate.CAMPAIGN_IDS:
		return false
	s.time_of_day = RaceClimate.time_id(climate)
	s.climate = climate if RaceClimate.rain(climate) else ""
	return StageCatalog.save(s) == OK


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
	var lid: String = EditorVoice.context_line(vid, rng, RivalAppearance.duel_context(rv, s.rival_level))   # T-394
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
		_player.volume_db = AudioMixDef.current().music_player_db + MusicGainDef.gain_of_stream(s.stream())   # T-463
		_player.play()
		_playing_id = stage_id
	refresh()


## docs/MAPA_FASES_PERSONAGENS.md: stage -> duration -> music -> character -> level -> voice.
static func map_markdown() -> String:
	var L: PackedStringArray = PackedStringArray()
	L.append("# Mapa de fases e personagens (T-370, Campanha oficial da T-380)")
	L.append("")
	L.append("Gerado pelo editor (Modo Criador > Fases > Exportar mapa). Não edite à mão. Duração da fase = música + 5 s.")
	L.append("")
	L.append("| Fase | Nome | Duração da fase | Música (arquivo · título original) | Chefe | Nível do caminhão | Rota · hora/clima | Voz |")
	L.append("|---|---|---|---|---|---|---|---|")
	for s in StageCatalog.all():
		var c: CharacterDef = s.character()
		var voice: String = (c.voice_id if c.voice_id != "" else "(a escolher)") if c != null else "—"
		if c != null and VoiceBank.voice(c.voice_id) != null and VoiceBank.voice(c.voice_id).uso == "jogador":
			voice += " (provisória: voz de jogador)"           # T-375
		var rv: RivalDef = c.rival() if c != null else null
		var lv: String = "automático" if s.rival_level == 0 else "nível %d" % s.rival_level
		if rv != null and rv.single_level():
			lv = "nível único (final)"
		elif rv != null and not RivalAppearance.level_ready(rv, s.rival_level):
			lv += " (não montado: usa o que existir)"
		var mus: String = ("%s · %s" % [s.music.get_file(), s.music_title]) if s.music != "" else "—"
		if s.music_provisional:
			mus += " **(PROVISÓRIA)**"
		var cl: String = s.climate if s.climate != "" else String(s.time_of_day)
		L.append("| %s | %s | %s (música %s) | %s | %s | %s | %s · %s | %s |" % ["**%s**" % s.id if s.boss else String(s.id), Tr.t(s.name_key),
			s.stage_time_text() if s.has_music() else "—", s.duration_text() if s.has_music() else "—", mus,
			c.display_name if c != null else "—", lv, Tr.t("route." + String(s.route_id)), Tr.t(RaceClimate.key(cl)), voice])
	L.append("")
	L.append(load("res://scripts/creator/freight_editor.gd").map_section())   # T-513: as rotas de frete no mesmo mapa
	return "\n".join(L) + "\n"


func export_map() -> String:
	var path: String = write_map()
	say(Tr.t("creator.stage.exported", [path]) if path != "" else "?")
	return path


## Writes docs/MAPA_FASES_PERSONAGENS.md (stages + T-513 freight routes); "" = could not write.
static func write_map() -> String:
	var path: String = ProjectSettings.globalize_path(MAP_DOC)
	var f: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return ""
	f.store_string(map_markdown())
	f.close()
	return path
