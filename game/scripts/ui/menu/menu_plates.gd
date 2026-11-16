class_name MenuPlates
extends HBoxContainer
## T-300: money, fame and player code at the top right of the main menu, in the yard's style: two lacquered wooden
## tags with a gold icon (coins = money, star = fame; T-309: no Japanese script in the UI) and the player code on a
## registration-style plate (white plate, green letters). Values come from GameState when built.

const LACQUER := Color("#2a120c")
const PLATE_GREEN := Color("#0f6b3a")

var money_label: Label
var fame_label: Label
var code_label: Label
var fuel_label: Label                    # T-434: only with the `combustivel` switch on


func build(gs: Node) -> void:
	name = "MenuPlates"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	alignment = BoxContainer.ALIGNMENT_END
	add_theme_constant_override("separation", 6)
	money_label = _tag("coins", Tr.t("menu.plate_money"), Tr.yen(int(gs.money())), UiTheme.GOLD)
	fame_label = _tag("star", Tr.t("menu.plate_fame"), str(int(gs.fame())), Color("#ffd6ea"))
	var fi: Dictionary = EcoUi.fuel_info(gs)
	if not fi.is_empty():
		fuel_label = _tag("fuel", Tr.t("eco.fuel"), "%s · %s" % [fi["value"], fi["next"]], UiTheme.BAD if bool(fi["empty"]) else UiTheme.TEXT)
	code_label = _plate(String(gs.profile.get("player_code", "")))


func _tag(icon_name: String, caption: String, value: String, value_col: Color) -> Label:
	var p := PanelContainer.new()
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb: StyleBoxFlat = UiTheme.box(LACQUER, UiTheme.GOLD, 2, 4, 8)
	sb.shadow_color = Color(0, 0, 0, 0.45)
	sb.shadow_size = 4
	sb.shadow_offset = Vector2(1, 3)
	p.add_theme_stylebox_override("panel", sb)
	add_child(p)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 7)
	p.add_child(h)
	var k: TextureRect = UiKit._icon_rect(icon_name, 16.0, UiTheme.GOLD)
	k.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(k)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", -4)
	h.add_child(v)
	var c: Label = UiTheme.label(caption.to_upper(), 8, Color("#d8c39a"))
	v.add_child(c)
	var val: Label = UiTheme.label(value, 14, value_col)
	val.add_theme_font_override("font", UiTheme.heading_font(true))
	v.add_child(val)
	return val


func _plate(code: String) -> Label:
	var p := PanelContainer.new()
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb: StyleBoxFlat = UiTheme.box(Color("#f4f2ea"), PLATE_GREEN, 2, 5, 8)
	sb.shadow_color = Color(0, 0, 0, 0.45)
	sb.shadow_size = 4
	sb.shadow_offset = Vector2(1, 3)
	p.add_theme_stylebox_override("panel", sb)
	add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", -5)
	p.add_child(v)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 5)
	top.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(top)
	top.add_child(UiTheme.label(Tr.t("menu.plate_code").to_upper(), 8, PLATE_GREEN))
	var val: Label = UiTheme.label(code, 15, PLATE_GREEN)
	val.add_theme_font_override("font", UiTheme.heading_font(true))
	val.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(val)
	return val
