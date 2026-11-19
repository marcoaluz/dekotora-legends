class_name MenuProfileChip
extends Button
## T-485: entrance of the Profile on the main menu, at the top right before the money / fame plates: the player's
## photo in a round gold frame (AvatarBadge) and the driver name on the same lacquered wood as the plates. Pressing it
## = MenuHome.chosen("profile"). Focus (keyboard / controller): cyan dot ring on the photo.

const PX: float = 40.0

var badge: AvatarBadge
var name_label: Label


func build(gs: Node, player_name: String) -> void:
	name = "ProfileChip"
	focus_mode = Control.FOCUS_ALL
	tooltip_text = Tr.t("profile.menu")
	var sb: StyleBoxFlat = UiTheme.box(MenuPlates.LACQUER, UiTheme.GOLD, 2, 4, 6)
	sb.shadow_color = Color(0, 0, 0, 0.45)
	sb.shadow_size = 4
	sb.shadow_offset = Vector2(1, 3)
	var hover: StyleBoxFlat = sb.duplicate() as StyleBoxFlat
	hover.bg_color = MenuPlates.LACQUER.lightened(0.12)
	hover.border_color = UiTheme.GOLD.lightened(0.3)
	for st in ["normal", "disabled"]:
		add_theme_stylebox_override(st, sb)
	for st in ["hover", "pressed", "focus", "hover_pressed"]:
		add_theme_stylebox_override(st, hover)
	var h := HBoxContainer.new()
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_theme_constant_override("separation", 7)
	add_child(h)
	badge = AvatarBadge.make(AvatarDraw.local(gs), PX)
	badge.chosen = true
	h.add_child(badge)
	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_theme_constant_override("separation", -4)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_child(v)
	v.add_child(UiTheme.label(Tr.t("profile.menu").to_upper(), 8, Color("#d8c39a")))
	name_label = UiTheme.label(player_name, 14, UiTheme.GOLD)
	name_label.add_theme_font_override("font", UiTheme.heading_font(true))
	v.add_child(name_label)
	focus_entered.connect(func() -> void: badge.focused = true)
	focus_exited.connect(func() -> void: badge.focused = false)
	resized.connect(_fit_children)
	_fit_children()


## Button is not a container: the row fills it (padding of the plate's style).
func _fit_children() -> void:
	var h: Control = get_child(0) as Control
	if h == null:
		return
	var m: Vector2 = h.get_combined_minimum_size()
	custom_minimum_size = m + Vector2(16, 8)
	h.position = Vector2(8, 4)
	h.size = size - Vector2(16, 8)
