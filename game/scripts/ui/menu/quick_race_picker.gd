class_name QuickRacePicker
extends Control
## T-354: CORRIDA RAPIDA: escolhe o trecho (treino = a pista de sempre, ou um dos trechos ja liberados pela Fama) e o
## clima (horario do trecho, noite, noite com chuva, dia, entardecer) e corre. Kit da T-328 (placa de aco, grupos de
## vidro, teclas do painel; CORRER em neon = a acao da tela). A corrida rapida nao grava recorde, nao conta encontro com
## o rival e paga como antes (GameState.pending_quick). Depuracao/capturas: --quick-route=<id|test>, --quick-climate=<id>.

signal back_pressed
signal race_pressed

const TEST := "test"                                 # a pista de treino de sempre (sem trecho)

## Ultima escolha (so memoria; volta ao padrao ao fechar o jogo).
static var last_route: String = TEST
static var last_climate: String = ""

var routes: Array[String] = []                       # ids na ordem das teclas (TEST primeiro)
var climates: Array[String] = []                     # "" = horario do trecho, depois RaceClimate.IDS
var route_id: String = TEST
var climate: String = ""
var ui: Dictionary = {}
var _gs: Node


func _ready() -> void:
	_gs = get_node("/root/GameState")
	theme = GarageKit.theme()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	routes = available_routes(_gs)
	climates = [""]
	climates.append_array(RaceClimate.IDS)
	route_id = last_route if last_route in routes else TEST
	climate = last_climate if last_climate in climates else ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--quick-route=") and a.substr(14) in routes:
			route_id = a.substr(14)
		elif a.begins_with("--quick-climate=") and a.substr(16) in climates:
			climate = a.substr(16)
	var margin := MarginContainer.new()
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for side in [["margin_left", 18], ["margin_right", 18], ["margin_top", 12], ["margin_bottom", 12]]:
		margin.add_theme_constant_override(String(side[0]), int(side[1]))
	add_child(margin)
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var col := VBoxContainer.new()
	col.name = "Column"
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_theme_constant_override("separation", 8)
	margin.add_child(col)
	var title: HBoxContainer = GarageKitBars.title(Tr.t("quick.title"), "bolt")
	col.add_child(title)
	var plate: PanelContainer = GarageKit.plate(8)
	plate.name = "Plate"
	plate.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(plate)
	var scroll := TouchScroll.new()
	scroll.name = "Scroll"
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	plate.add_child(scroll)
	var box := VBoxContainer.new()
	box.name = "Content"
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation", 6)
	scroll.add_child(box)
	var g1: VBoxContainer = OptionsKit.group(box, Tr.t("quick.route"))
	var rnames: Array = []
	for r in routes:
		rnames.append(route_name(r))
	ui["route_keys"] = OptionsKit.choice(g1, Tr.t("quick.route"), rnames, routes.find(route_id),
		func(i: int) -> void: _pick_route(routes[i]))
	var g2: VBoxContainer = OptionsKit.group(box, Tr.t("quick.climate"))
	var cnames: Array = []
	for c in climates:
		cnames.append(Tr.t(RaceClimate.key(c)))
	ui["climate_keys"] = OptionsKit.choice(g2, Tr.t("quick.climate"), cnames, climates.find(climate),
		func(i: int) -> void: _pick_climate(climates[i]))
	if RivalDifficulty.enabled():                     # T-606: Dificuldade dos rivais (switch dificuldade_ajustavel)
		var g3: VBoxContainer = OptionsKit.group(box, Tr.t("options.rival_difficulty"))
		var side: HBoxContainer = OptionsKit.row(g3, Tr.t("options.rival_difficulty"), "Level")
		ui["difficulty"] = RivalDifficultyRow.selector(_gs)
		side.add_child(ui["difficulty"])
	OptionsKit.hint(box, Tr.t("quick.hint"))
	var foot := HBoxContainer.new()
	foot.name = "Footer"
	foot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	foot.add_theme_constant_override("separation", 12)
	var back: Button = GarageKeys.key(Tr.t("menu.back"), "chevron-left", false, 46.0, 17, false)
	back.name = "Back"
	back.custom_minimum_size.x = 132
	back.pressed.connect(func() -> void: back_pressed.emit())
	back.add_to_group(BackNav.GROUP)                  # T-362: Esc / Voltar do Android = este botao
	foot.add_child(back)
	var gap := Control.new()
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	foot.add_child(gap)
	var go: NeonButton = NeonButton.make(Tr.t("quick.go"), Vector2(220, 50))
	go.name = "Go"
	go.pressed.connect(press_go)
	foot.add_child(go)
	col.add_child(foot)
	ui.merge({"root": self, "chips": title, "right_panel": plate, "back": back, "go": go})
	DebugShot.arm(self)
	go.grab_focus.call_deferred()


## Trechos que a corrida rapida oferece: o treino + os liberados pela Fama (a mesma regra do Mercado; nada novo libera).
static func available_routes(gs: Node) -> Array[String]:
	var out: Array[String] = [TEST]
	var dev: bool = bool((Engine.get_main_loop() as SceneTree).root.get_node("Settings").get("dev_unlock"))
	for id in ["kanto_1_coast", "kanto_2_viaduct", "kanto_3_mountain"]:
		var r: RouteDef = load("res://data/routes/%s.tres" % id) as RouteDef
		if r != null and (dev or bool(gs.route_unlocked(r))):
			out.append(id)
	return out


static func route_name(id: String) -> String:
	return Tr.t("quick.test") if id == TEST else Tr.t("scenery." + String((load("res://data/routes/%s.tres" % id) as RouteDef).scenery))


func _pick_route(id: String) -> void:
	route_id = id
	last_route = id


func _pick_climate(c: String) -> void:
	climate = c
	last_climate = c


## Prepares GameState for the quick race (no stage, no contract, no rival test) and asks the menu to open it.
func press_go() -> void:
	prepare(_gs, route_id, climate)
	race_pressed.emit()


static func prepare(gs: Node, rid: String, cl: String) -> void:
	gs.pending_stage = null
	gs.pending_contract = {}
	gs.rival_test = {}
	gs.pending_route = null if rid == TEST else load("res://data/routes/%s.tres" % rid) as RouteDef
	gs.pending_climate = RaceClimate.sanitize(cl)
	gs.pending_quick = true
	EcoGame.before_race(gs, "quick")                # T-434: reparo de estrada gratis (a rapida nao gasta combustivel)
