class_name ResultHighlight
extends Control
## T-308 (B4): "NOVO RECORDE" banner of the result screen: a lacquered plate with a pink border, a gold icon (trophy,
## clock, star...; T-309: no Japanese script in the UI), the title and what improved ("3:02,10 (antes 3:05,40)"). A diagonal light sweeps over it every
## SHINE_EVERY seconds and the plate breathes a little (brighter modulate). Up to 2 highlights (RaceHighlights).
## `set_reveal(k)` slides it in; `set_shine(s)` = seconds since it appeared (deterministic, from the ceremony clock).

const SIZE := Vector2(232, 80)
const SHINE_EVERY: float = 1.8
const SHINE_S: float = 0.55
const ICONS: Dictionary = {"first_win": "trophy", "record_time": "clock", "grade": "star", "destaque": "zap"}

var items: Array = []
var _plate: PanelContainer
var _shine: Control
var _shine_x: float = -1.0
var _k: float = 1.0


## Title of one highlight (pure, tests).
static func title_of(h: Dictionary) -> String:
	return Tr.t("result.hl_" + String(h.get("kind", "")))


## Detail line of one highlight (pure, tests).
static func detail_of(h: Dictionary) -> String:
	match String(h.get("kind", "")):
		"first_win":
			return Tr.t("result.hl_first_win_detail", [ResultText.race_clock(float(h.get("new", 0.0)))])
		"record_time":
			return Tr.t("result.hl_was", [ResultText.race_clock(float(h.get("new", 0.0))), ResultText.race_clock(float(h.get("old", 0.0)))])
		"grade":
			return "%s → %s" % [RaceGrade.letter(int(h.get("old", 3))), RaceGrade.letter(int(h.get("new", 3)))]
		"destaque":
			return Tr.t("result.hl_was", [str(int(h.get("new", 0))), str(int(h.get("old", 0)))])
	return ""


func setup(list: Array) -> void:
	items = list.slice(0, 2)
	name = "Highlight"
	custom_minimum_size = SIZE
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if items.is_empty():
		return
	_plate = PanelContainer.new()
	_plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_plate.clip_contents = true
	var sb: StyleBoxFlat = UiTheme.box(MenuPlates.LACQUER, UiTheme.PINK, 2, 6, 6)
	sb.shadow_color = Color(UiTheme.PINK, 0.45)
	sb.shadow_size = 8
	_plate.add_theme_stylebox_override("panel", sb)
	add_child(_plate)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	_plate.add_child(h)
	var first: Dictionary = items[0]
	var ic: TextureRect = UiKit._icon_rect(String(ICONS.get(String(first.get("kind", "")), "star")), 26, UiTheme.GOLD)
	ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(ic)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", -3)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_child(v)
	var t: Label = UiTheme.label(title_of(first), 17, UiTheme.GOLD)
	t.add_theme_font_override("font", UiTheme.heading_font(true))
	v.add_child(_fit(t))
	v.add_child(_fit(UiTheme.label(detail_of(first), 13, UiTheme.TEXT)))
	if items.size() > 1:
		var second: Dictionary = items[1]
		v.add_child(_fit(UiTheme.label("+ %s %s" % [title_of(second), detail_of(second)], 11, Color("#ffd6ea"))))
	_shine = Control.new()
	_shine.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_shine.draw.connect(_draw_shine)
	add_child(_shine)
	resized.connect(_place)
	_place()
	set_reveal(_k)


## A label never pushes the plate wider than SIZE (ellipsis instead).
static func _fit(l: Label) -> Label:
	l.clip_text = true
	l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	l.custom_minimum_size = Vector2(10, 0)
	return l


func _place() -> void:
	if _plate == null:
		return
	_plate.position = Vector2.ZERO
	_plate.size = size
	_plate.pivot_offset = Vector2(0.0, size.y * 0.5)
	_shine.position = Vector2.ZERO
	_shine.size = size


## 0 = hidden, 1 = in place (slides from the left and widens).
func set_reveal(k: float) -> void:
	_k = clampf(k, 0.0, 1.0)
	if _plate == null:
		return
	_plate.visible = _k > 0.0                        # (this Control stays: it keeps the title centered)
	var e: float = 1.0 - pow(1.0 - _k, 3.0)
	_plate.scale = Vector2(lerpf(0.4, 1.0, e), 1.0)
	_plate.modulate.a = e


## `s` = seconds since it appeared: soft breathing glow + a light band crossing every SHINE_EVERY seconds.
func set_shine(s: float) -> void:
	if _plate == null or s < 0.0:
		return
	var breath: float = 1.0 + 0.18 * (0.5 + 0.5 * sin(s * TAU / 1.2))
	_plate.modulate = Color(breath, breath, breath, _plate.modulate.a)
	var ph: float = fmod(s, SHINE_EVERY)
	_shine_x = ph / SHINE_S if ph < SHINE_S else -1.0
	_shine.queue_redraw()


func _draw_shine() -> void:
	if _shine_x < 0.0 or _k < 1.0:
		return
	var w: float = size.x
	var x: float = lerpf(-60.0, w + 60.0, _shine_x)
	var band := PackedVector2Array([Vector2(x - 18, size.y), Vector2(x + 6, size.y), Vector2(x + 40, 0), Vector2(x + 16, 0)])
	var thin := PackedVector2Array([Vector2(x + 10, size.y), Vector2(x + 14, size.y), Vector2(x + 48, 0), Vector2(x + 44, 0)])
	var rect := PackedVector2Array([Vector2(3, 3), Vector2(w - 3, 3), Vector2(w - 3, size.y - 3), Vector2(3, size.y - 3)])
	for pair in [[band, Color(1.0, 0.95, 0.8, 0.28)], [thin, Color(1, 1, 1, 0.35)]]:
		for poly in Geometry2D.intersect_polygons(pair[0], rect):       # only inside the plate
			if poly.size() >= 3:
				_shine.draw_colored_polygon(poly, pair[1])
