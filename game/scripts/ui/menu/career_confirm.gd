class_name CareerConfirm
extends ColorRect
## T-335: the confirmation of NOVA CARREIRA in the UI kit (docs/DIRECAO_UI.md): the screen behind goes dark and a small
## steel plate fades in with the question, the warning in a dark glass window with a red lamp, CANCELAR (the safe key,
## focused first) and SIM, RECOMEÇAR as a wine-red key with its red lamp lit. No neon: erasing the career is not the
## action the screen invites. Same logic as before (main_menu does the reset on `confirmed`); only how it looks.

signal confirmed
signal cancelled

var cancel_button: Button
var confirm_button: Button
var plate: PanelContainer


static func make() -> CareerConfirm:
	return CareerConfirm.new()


func _init() -> void:
	name = "CareerConfirm"
	color = Color(KitPalette.NIGHT, 0.62)          # modal: darkens the screen and blocks clicks
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = GarageKit.theme()
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	plate = GarageKit.plate(4)
	plate.name = "ConfirmPlate"
	plate.custom_minimum_size = Vector2(470, 0)
	center.add_child(plate)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	plate.add_child(v)
	var head := HBoxContainer.new()
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	head.add_theme_constant_override("separation", 8)
	var ic := TextureRect.new()
	ic.texture = UiKit.icon("rotate-ccw")
	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ic.custom_minimum_size = Vector2(26, 26)
	ic.modulate = KitPalette.LED_RED
	ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	head.add_child(ic)
	var title: Label = KitPalette.label(Tr.t("menu.new_career_q").to_upper(), GoldText.tight_font(24, false), 24, KitPalette.TEXT)
	title.name = "Question"
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title.custom_minimum_size = Vector2(200, 0)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(title)
	v.add_child(head)
	var well: PanelContainer = GarageKit.well(KitPalette.NIGHT)
	v.add_child(well)
	var warn: Label = GarageKit.lamp_text(well.get_meta("inner"), Tr.t("menu.new_career_warn"), KitPalette.LED_RED, 15)
	warn.name = "Warning"
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_END
	row.add_theme_constant_override("separation", 10)
	v.add_child(row)
	cancel_button = GarageKeys.key(Tr.t("menu.cancel"), "chevron-left", false, 46.0, 17, false)
	cancel_button.name = "Cancel"
	cancel_button.custom_minimum_size.x = 150
	cancel_button.pressed.connect(func() -> void: cancelled.emit())
	row.add_child(cancel_button)
	confirm_button = GarageKeys.key(Tr.t("menu.confirm"), "rotate-ccw", false, 46.0, 17, true)
	confirm_button.name = "Confirm"
	confirm_button.custom_minimum_size.x = 210
	for st in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:   # wine-red key, red lamp lit
		var sb: GarageKitStyle = confirm_button.get_theme_stylebox(st) as GarageKitStyle
		if sb != null:
			sb.tint = KitPalette.WINE
			sb.led = KitPalette.LED_RED
			sb.led_on = true
	confirm_button.pressed.connect(func() -> void: confirmed.emit())
	row.add_child(confirm_button)
	GarageKeys.fit(cancel_button, 17, 12)
	GarageKeys.fit(confirm_button, 17, 12)


func _ready() -> void:
	cancel_button.grab_focus.call_deferred()        # the focus starts on the safe key
	if DisplayServer.get_name() == "headless":
		return
	modulate.a = 0.0                                 # the shade and the plate fade in (short: it is a question)
	create_tween().tween_property(self, "modulate:a", 1.0, 0.14)
