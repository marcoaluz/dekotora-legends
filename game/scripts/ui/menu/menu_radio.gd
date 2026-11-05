class_name MenuRadio
extends PanelContainer
## T-300: the truck's CB radio at the bottom right of the main menu: a dark set with an amber LCD that types the
## progress summary as radio messages (campaign, next freight, loads waiting at the counter, horn tip), one every
## few seconds. `messages(gs)` is pure (tests).

const SHOW_S: float = 5.5
const TYPE_CPS: float = 46.0
const AMBER := Color("#ffb347")

var lcd: Label
var _msgs: PackedStringArray = PackedStringArray()
var _i: int = 0
var _t: float = 0.0
var _led: ColorRect


## Radio lines built from the profile (all texts from pt-BR.json).
static func messages(gs: Node) -> PackedStringArray:
	var out := PackedStringArray()
	var routes: Array = FreightMarket.all_routes()
	var won: int = 0
	var next: RouteDef = null
	for r in routes:
		if gs.route_won(String(r.id)):
			won += 1
		elif next == null and gs.route_unlocked(r):
			next = r
	out.append(Tr.t("menu.radio_campaign", [won, routes.size()]))
	out.append(Tr.t("menu.next", [Tr.t("route." + String(next.id))]) if next != null else Tr.t("menu.all_done"))
	var loads: int = 0
	for c in gs.contract_board():
		if gs.contract_block_reason(c) == "":
			loads += 1
	out.append(Tr.t("menu.radio_loads", [loads]))
	out.append(Tr.t("menu.radio_horn"))
	return out


func build(gs: Node) -> void:
	name = "MenuRadio"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb: StyleBoxFlat = UiTheme.box(Color("#0c0d10"), Color("#3a3d45"), 2, 7, 8)
	sb.shadow_color = Color(0, 0, 0, 0.5)
	sb.shadow_size = 5
	add_theme_stylebox_override("panel", sb)
	custom_minimum_size = Vector2(270, 0)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	add_child(h)
	var side := VBoxContainer.new()
	side.add_theme_constant_override("separation", -2)
	h.add_child(side)
	var k := Label.new()
	k.text = "無線"
	k.add_theme_font_override("font", MenuBanner.kanji_font())
	k.add_theme_font_size_override("font_size", 13)
	k.add_theme_color_override("font_color", AMBER)
	side.add_child(k)
	var ch := HBoxContainer.new()
	ch.add_theme_constant_override("separation", 4)
	side.add_child(ch)
	_led = ColorRect.new()
	_led.color = Color("#ff3b30")
	_led.custom_minimum_size = Vector2(6, 6)
	_led.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ch.add_child(_led)
	ch.add_child(UiTheme.label("CH 19", 8, Color("#8c8f99")))
	var screen := PanelContainer.new()
	var lsb: StyleBoxFlat = UiTheme.box(Color("#1d1408"), Color("#4a3410"), 1, 3, 6)
	screen.add_theme_stylebox_override("panel", lsb)
	screen.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(screen)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", -3)
	screen.add_child(v)
	v.add_child(UiTheme.label(Tr.t("menu.radio_title").to_upper(), 8, Color(AMBER, 0.55)))
	lcd = UiTheme.label("", 12, AMBER)
	lcd.add_theme_font_override("font", UiTheme.heading_font(true))
	lcd.add_theme_color_override("font_outline_color", Color(AMBER, 0.25))
	lcd.add_theme_constant_override("outline_size", 4)
	lcd.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lcd.custom_minimum_size = Vector2(196, 30)
	v.add_child(lcd)
	_msgs = messages(gs)
	_show(0)


func _show(i: int) -> void:
	_i = i % maxi(_msgs.size(), 1)
	_t = 0.0
	lcd.text = _msgs[_i] if not _msgs.is_empty() else ""
	lcd.visible_characters = 0


func _process(delta: float) -> void:
	_t += delta
	lcd.visible_characters = mini(int(_t * TYPE_CPS), lcd.text.length())
	_led.modulate.a = 1.0 if fmod(_t, 1.2) < 0.15 or lcd.visible_characters < lcd.text.length() else 0.35
	if _t >= SHOW_S:
		_show(_i + 1)


## Message on the LCD now (tests).
func current() -> String:
	return lcd.text
