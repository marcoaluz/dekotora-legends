class_name PauseMenu
extends Control
## Pause of the race WITHOUT darkening the road (ATB-1), centred (T-138). T-362: redone with the UI kit (it was the
## last screen with the flat rounded cards): a small riveted steel plate, the title on a lacquer band, CONTINUAR as
## the one neon of the screen, the other actions as panel keys (REVANCHE / DESISTIR, CONFIGURAÇÕES / REVER CONTROLES,
## CÂMERA LIVRE when allowed). Same signals and the same order of the first three actions as before.

signal resume_pressed
signal rematch_pressed
signal giveup_pressed
signal options_pressed
signal controls_pressed           # T-362: "Rever controles" (the race opens the ControlsHint)
signal freecam_pressed            # T-181: free camera (only with `freecam_enabled`)

const PLATE_W: float = 348.0

var first_button: Button
var freecam_enabled: bool = false  # set BEFORE entering the tree (_ready builds the buttons)
var keys: Dictionary = {}          # id -> Button (tests)


func _ready() -> void:
	theme = KitPalette.theme()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	var plate: MetalPlate = MetalPlate.make(Color(KitPalette.STEEL_DARK, 0.94), 4)
	plate.name = "Plate"
	plate.custom_minimum_size.x = PLATE_W
	center.add_child(plate)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	plate.add_child(col)
	var band: TitleBand = TitleBand.make(KitPalette.NAVY_LIGHT, KitPalette.GOLD)
	band.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	band.row.add_child(KamonIcon.make("road", 22.0, KitPalette.GOLD))
	var title: GoldText = GoldText.make(Tr.t("race.paused"), 24, GoldText.Metal.GOLD)
	title.name = "Title"
	title.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	band.row.add_child(title)
	col.add_child(band)
	col.add_child(HudTrim.make("hazard", 5.0, KitPalette.GOLD))        # T-410: workshop warning tape under the title
	var go: NeonButton = NeonButton.make(Tr.t("race.resume"), Vector2(0, 48))
	go.pressed.connect(func() -> void: resume_pressed.emit())
	col.add_child(go)
	first_button = go
	keys["resume"] = go
	_row(col, [["rematch", Tr.t("race.rematch"), rematch_pressed], ["giveup", Tr.t("race.giveup"), giveup_pressed]])
	_row(col, [["options", Tr.t("menu.settings"), options_pressed], ["controls", Tr.t("race.review_controls"), controls_pressed]])
	if freecam_enabled:                            # T-181: way into the free camera on the phone (PC: also F1)
		_row(col, [["freecam", Tr.t("race.freecam"), freecam_pressed]])
	col.add_child(HudTrim.make("wave", 12.0))                           # T-410: seigaiha band at the foot of the plate


func _row(col: VBoxContainer, items: Array) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	col.add_child(row)
	for it in items:
		var k: Keycap = Keycap.make(String(it[1]), "", Vector2(0, 42))
		k.name = "Key_" + String(it[0])
		k.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		k.add_theme_font_size_override("font_size", 17)
		k.clip_text = false
		var sig: Signal = it[2]
		k.pressed.connect(func() -> void: sig.emit())
		row.add_child(k)
		keys[String(it[0])] = k
