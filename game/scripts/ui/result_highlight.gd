class_name ResultHighlight
extends Control
## T-308 (B4) / T-310: "NOVO RECORDE" banner of the result header: a navy plate with a pink neon edge, a gold icon
## (trophy = first win, clock = record time, star = better grade, bolt = higher Destaque; no Japanese script, T-309),
## the title and what improved ("3:02,10 (antes 3:05,40)"); a second highlight gets a third line (T-312). A light band
## sweeps over it every few seconds and it breathes a little. Data = RaceHighlights (in the result).
## `set_reveal(k)` slides it in; `set_shine(s)` = seconds since it appeared (deterministic, from the ceremony clock).

const SIZE := Vector2(250, 46)
const SIZE_TWO := Vector2(250, 58)                # T-312: two highlights = one more line
const ICONS: Dictionary = {"first_win": "trophy", "record_time": "clock", "grade": "star", "destaque": "zap"}

var items: Array = []
var _plate: PanelContainer
var _shine: ShineSweep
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
	var sb: StyleBoxFlat = UiTheme.box(Color("#0b1222"), UiTheme.PINK, 2, 6, 5)
	sb.shadow_color = Color(UiTheme.PINK, 0.4)
	sb.shadow_size = 7
	_plate.add_theme_stylebox_override("panel", sb)
	add_child(_plate)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 7)
	_plate.add_child(h)
	var first: Dictionary = items[0]
	var ic: TextureRect = UiKit._icon_rect(String(ICONS.get(String(first.get("kind", "")), "star")), 22, UiTheme.GOLD)
	ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(ic)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", -3)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_child(v)
	var t: Label = UiKit.heading(title_of(first), 16, UiTheme.GOLD)
	v.add_child(_fit(t, 13))
	v.add_child(_fit(UiTheme.label(detail_of(first), 12, UiTheme.TEXT), 10))
	if items.size() > 1:                              # T-312: the second highlight gets its own line (was cut "destaque…")
		custom_minimum_size = SIZE_TWO
		var second: Label = UiKit.heading("%s  %s" % [title_of(items[1]), detail_of(items[1])], 11, Color(UiTheme.GOLD, 0.85), false)
		second.name = "Second"
		v.add_child(_fit(second, 9))
	_shine = ShineSweep.new()
	_shine.every = 1.8
	_shine.sweep_s = 0.55
	add_child(_shine)
	resized.connect(_place)
	_place()
	set_reveal(_k)


## A label never pushes the plate wider than SIZE: it shrinks down to `min_px` to fit (T-312; ellipsis only after that).
static func _fit(l: Label, min_px: int) -> Label:
	l.custom_minimum_size = Vector2(10, 0)
	return LabelFit.attach(l, min_px)


func _place() -> void:
	if _plate == null:
		return
	_plate.position = Vector2.ZERO
	_plate.size = size
	_plate.pivot_offset = Vector2(0.0, size.y * 0.5)
	_shine.position = Vector2.ZERO
	_shine.size = size


## 0 = hidden, 1 = in place (slides from the left and widens). This Control keeps its space either way.
func set_reveal(k: float) -> void:
	_k = clampf(k, 0.0, 1.0)
	if _plate == null:
		return
	_plate.visible = _k > 0.0
	_shine.visible = _k >= 1.0
	var e: float = 1.0 - pow(1.0 - _k, 3.0)
	_plate.scale = Vector2(lerpf(0.4, 1.0, e), 1.0)
	_plate.modulate.a = e


## `s` = seconds since it appeared: soft breathing glow + the light band.
func set_shine(s: float) -> void:
	if _plate == null or s < 0.0:
		return
	var breath: float = 1.0 + 0.16 * (0.5 + 0.5 * sin(s * TAU / 1.2))
	_plate.modulate = Color(breath, breath, breath, _plate.modulate.a)
	_shine.set_time(s)
