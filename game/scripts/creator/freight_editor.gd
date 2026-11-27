extends Control
## T-513: tela ROTAS DE FRETE do editor (Modo Criador, so PC). Uma linha por rota de frete (data/freight_routes/): nome
## (kanji na dica), placa de duracao (musica + 2 s, lida do arquivo), Ouvir/Parar, arquivo da musica (titulo original e
## origem na dica), seletores de TRECHO, HORA/CLIMA e TRANSITO, tempos (musica, referencia, prazo), comprimento calibrado e
## avisos (sem musica, duracao fora de 2:30..6:00, musica trocada/trecho ou transito mudado sem recalibrar, musica que nao
## e de frete, trecho inexistente). Cada mudanca grava na hora (FreightRouteCatalog). "Exportar mapa" = o mesmo do FASES
## (docs/MAPA_FASES_PERSONAGENS.md, com as rotas de frete no fim). Layout do EditorLayout (T-508: cabe em 960x540).
## Depuracao: -- --creator-freight --shot=ABS.png --window=960x540 (DebugShot).

const SCENE := "res://scenes/creator/freight_editor.tscn"
const STAGES_SCENE := "res://scenes/creator/stage_editor.tscn"
const ROUTES: Array[String] = ["kanto_1_coast", "kanto_2_viaduct", "kanto_3_mountain"]

var _rows: VBoxContainer
var _msg: Label
var _player: AudioStreamPlayer
var _playing_id: String = ""
var quiet: bool = false                        # tests: no sounds


func _ready() -> void:
	theme = load("res://scripts/creator/rival_editor.gd").dense_theme()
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
	_msg.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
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
	var bar: HBoxContainer = EditorLayout.toolbar("truck", Tr.t("creator.freight.title"))
	var h: HFlowContainer = EditorLayout.tools(bar)
	var vol := HBoxContainer.new()
	h.add_child(vol)
	RivalVoiceView.volume_slider(vol)
	_tool(h, "creator.stage.export", "save", export_map, "Export")
	_tool(h, "creator.tab.stages", "flag", func() -> void: SceneFader.go(get_tree(), STAGES_SCENE), "Stages")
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
	var all: Array[FreightRouteDef] = FreightRouteCatalog.all()
	if all.is_empty():
		_rows.add_child(UiTheme.label(Tr.t("creator.freight.none"), 14, UiTheme.TEXT_DIM))
	for r in all:
		_rows.add_child(_row(r))


func _row(r: FreightRouteDef) -> PanelContainer:
	var p: PanelContainer = GarageStyle.panel()
	p.name = "Row_" + String(r.id)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 3)
	p.add_child(v)
	var h: HFlowContainer = EditorLayout.flow(8)
	v.add_child(h)
	var title: Label = UiKit.heading("%s  %s" % [String(r.id).to_upper(), Tr.t(r.name_key)], 15)
	title.custom_minimum_size = Vector2(220, 0)
	title.clip_text = true
	title.mouse_filter = Control.MOUSE_FILTER_PASS
	title.tooltip_text = r.kanji                                 # world only: the kanji never goes in the UI text (T-309)
	h.add_child(title)
	h.add_child(StagePlate.make(r, false))
	var play: Button = GarageStyle.chip_button(Tr.t("creator.stage.stop") if _playing_id == String(r.id) else Tr.t("creator.stage.play"),
		"pause" if _playing_id == String(r.id) else "play", false, 24)
	play.name = "Play"
	EditorLayout.keep_text(play)
	play.disabled = not r.has_music()
	play.pressed.connect(func() -> void: toggle_play(String(r.id)))
	h.add_child(play)
	var music: Label = UiTheme.label(r.music.get_file() if r.music != "" else "—", 12, UiTheme.TEXT_DIM)
	music.name = "MusicFile"
	music.mouse_filter = Control.MOUSE_FILTER_PASS
	music.tooltip_text = "%s\n%s" % [r.music_title, r.music_source]
	music.custom_minimum_size = Vector2(110, 0)
	music.clip_text = true
	h.add_child(music)
	var info: HFlowContainer = EditorLayout.flow(10)
	v.add_child(info)
	info.add_child(_route_menu(r))
	info.add_child(_climate_menu(r))
	info.add_child(_traffic_menu(r))
	if r.has_music():
		info.add_child(UiTheme.label(Tr.t("creator.freight.time", [r.duration_text(), StageDef.mmss(r.ref_time()), StageDef.mmss(r.deadline())]), 12, UiTheme.CYAN))
		info.add_child(UiTheme.label(Tr.t("creator.stage.length", ["%.2f" % (r.calibrated_length_m / 1000.0), int(r.extra_length_m)]), 12, UiTheme.TEXT_DIM))
	for w in r.warnings():
		var wl: Label = UiTheme.label("⚠ " + Tr.t("creator.stage.warn." + w), 12, UiTheme.WARN)
		wl.name = "Warn_" + w
		info.add_child(wl)
	for l in h.get_children() + info.get_children():
		if l is Label:
			(l as Label).vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return p


func _route_menu(r: FreightRouteDef) -> OptionButton:
	var ob := OptionButton.new()
	ob.name = "Route"
	for i in ROUTES.size():
		ob.add_item(Tr.t("route." + ROUTES[i]), i)
	ob.selected = ROUTES.find(String(r.route_id))
	ob.tooltip_text = Tr.t("creator.stage.route")
	EditorLayout.slim(ob, 150.0)
	ob.item_selected.connect(func(idx: int) -> void: set_route(String(r.id), ROUTES[idx]))
	return ob


func _climate_menu(r: FreightRouteDef) -> OptionButton:
	var ob := OptionButton.new()
	ob.name = "Climate"
	for i in RaceClimate.CAMPAIGN_IDS.size():
		ob.add_item(Tr.t(RaceClimate.key(RaceClimate.CAMPAIGN_IDS[i])), i)
	ob.selected = RaceClimate.CAMPAIGN_IDS.find(r.climate_id())
	ob.tooltip_text = Tr.t("creator.stage.climate")
	EditorLayout.slim(ob, 140.0)
	ob.item_selected.connect(func(idx: int) -> void: set_climate(String(r.id), RaceClimate.CAMPAIGN_IDS[idx]))
	return ob


func _traffic_menu(r: FreightRouteDef) -> OptionButton:
	var ob := OptionButton.new()
	ob.name = "Traffic"
	for n in 3:
		ob.add_item(Tr.t("froute.traffic.%d" % n), n)
	ob.selected = clampi(r.traffic_level(), 0, 2)
	ob.tooltip_text = Tr.t("creator.freight.traffic")
	EditorLayout.slim(ob, 130.0)
	ob.item_selected.connect(func(idx: int) -> void: set_traffic(String(r.id), idx))
	return ob


## The base stretch of a route (saved; needs "recalibrar tudo": the editor warns "stale").
func set_route(id: String, route_id: String) -> bool:
	var r: FreightRouteDef = FreightRouteCatalog.find(id)
	if r == null or not ResourceLoader.exists("res://data/routes/%s.tres" % route_id):
		return false
	r.route_id = StringName(route_id)
	r.calibrated_duration = 0.0
	var ok: bool = FreightRouteCatalog.save(r) == OK
	refresh()
	return ok


## Time of day + rain ("day_rain" = day with rain...). Does not change the reference bot's time (no recalibration).
func set_climate(id: String, climate: String) -> bool:
	var r: FreightRouteDef = FreightRouteCatalog.find(id)
	if r == null or not climate in RaceClimate.CAMPAIGN_IDS:
		return false
	r.time_of_day = RaceClimate.time_id(climate)
	r.climate = climate if RaceClimate.rain(climate) else ""
	return FreightRouteCatalog.save(r) == OK


## Traffic 0 light / 1 normal / 2 heavy (changes the reference bot's time: needs "recalibrar tudo").
func set_traffic(id: String, level: int) -> bool:
	var r: FreightRouteDef = FreightRouteCatalog.find(id)
	if r == null:
		return false
	r.traffic = clampi(level, 0, 2)
	r.calibrated_duration = 0.0
	var ok: bool = FreightRouteCatalog.save(r) == OK
	refresh()
	return ok


func toggle_play(id: String) -> void:
	if _playing_id == id:
		_player.stop()
		_playing_id = ""
	else:
		var r: FreightRouteDef = FreightRouteCatalog.find(id)
		if r == null or r.stream() == null or quiet:
			return
		_player.stream = r.stream()
		_player.volume_db = AudioMixDef.current().music_player_db + MusicGainDef.gain_of_stream(r.stream())   # T-463
		_player.play()
		_playing_id = id
	refresh()


## Section of docs/MAPA_FASES_PERSONAGENS.md (the stage editor's "Exportar mapa" appends it).
static func map_section() -> String:
	var L: PackedStringArray = PackedStringArray()
	L.append("## Rotas de frete (T-513)")
	L.append("")
	L.append("Duração da rota = música + 2 s (margem só dos fretes). Prazo do contrato = referência × 1,2 (perecível × 0,8).")
	L.append("")
	L.append("| Rota | Nome | Duração da rota | Música (arquivo · título original) | Trecho | Hora/clima | Trânsito | Comprimento | Avisos |")
	L.append("|---|---|---|---|---|---|---|---|---|")
	for r in FreightRouteCatalog.all():
		var w: PackedStringArray = r.warnings()
		L.append("| %s | %s (%s) | %s (música %s) | %s · %s | %s | %s | %s | %s km | %s |" % [r.id, Tr.t(r.name_key), r.kanji,
			r.stage_time_text() if r.has_music() else "—", r.duration_text() if r.has_music() else "—",
			r.music.get_file() if r.music != "" else "—", r.music_title, Tr.t("route." + String(r.route_id)), Tr.t(RaceClimate.key(r.climate_id())),
			Tr.t("froute.traffic.%d" % r.traffic_level()), "%.2f" % (r.calibrated_length_m / 1000.0), ", ".join(w) if not w.is_empty() else "—"])
	return "\n".join(L) + "\n"


func export_map() -> String:
	var path: String = load("res://scripts/creator/stage_editor.gd").write_map()
	say(Tr.t("creator.stage.exported", [path]) if path != "" else "?")
	return path
