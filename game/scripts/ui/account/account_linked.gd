class_name AccountLinked
extends RefCounted
## T-551: what the player sees when a Google sign-in ends. `come_back` brings the game window to the front (the PC login
## happens in the browser; Windows may only blink the taskbar icon). `announce` opens the "account linked" dialog.
## It does not promise cloud save: the campaign progress still stays on this device (docs/DECISOES.md, T-551).


static func come_back(window: Window) -> void:
	if window == null or DisplayServer.get_name() == "headless" or OS.has_feature("mobile"):
		return
	if window.mode == Window.MODE_MINIMIZED:
		window.mode = Window.MODE_WINDOWED
	window.move_to_foreground()
	window.grab_focus()
	window.request_attention()


## T-551/T-553: "linked" mark (title screen and Options): not a button, a plate with a green panel lamp.
static func plate(label_text: String, height: float, font_px: int = 16) -> PanelContainer:
	var p := PanelContainer.new()
	p.name = "LinkedBadge"
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.custom_minimum_size = Vector2(0, height)
	p.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	var box := StyleBoxFlat.new()
	box.bg_color = Color(KitPalette.NIGHT, 0.86)
	box.border_color = KitPalette.LED_GREEN
	box.set_border_width_all(2)
	box.set_corner_radius_all(6)
	box.content_margin_left = 8.0
	box.content_margin_right = 12.0
	p.add_theme_stylebox_override("panel", box)
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 6)
	p.add_child(row)
	row.add_child(StatusLed.make(StatusLed.State.OK, 5.0))
	var l: Label = KitPalette.label(label_text, KitPalette.text(true), font_px, KitPalette.TEXT)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(l)
	return p


static func text(who: String) -> String:
	return Tr.t("account.linked_text", [who]) if who != "" else Tr.t("account.linked_text_plain")


static func announce(who: String) -> DialogoDekotora:
	return Dialogos.aviso(Tr.t("account.linked_title"), text(who), "", {"nome": "AccountLinkedDialog"})
