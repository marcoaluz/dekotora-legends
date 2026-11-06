class_name ResultDamageRow
extends HBoxContainer
## T-310: one damaged part on the result screen: icon (hammer = amassada, wrench = quebrada), the part name, the state
## in its colour and a small integrity bar (durability left, from the result). `set_k(k)` = appear + short flash.
## T-328: kit look (text font for the name, display font for the state, LED colours, the gauge as 5 LED segments).

const ICONS: Dictionary = {"dent": "hammer", "broken": "wrench"}
const NAME_MIN_PX: int = 11                      # T-312: smallest size of the part name before it wraps
const NAME_LINES: int = 2                        # T-312: the longest damageable name (44 letters) fits in 2 lines

var state: String = "ok"
var integrity: float = 1.0
var _bar: Control


func setup(p: Dictionary) -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_constant_override("separation", 5)
	state = String(p.get("state", "ok"))
	integrity = 0.0 if state == "broken" else clampf(float(p.get("dur", 0.0)) / maxf(float(p.get("max", 1.0)), 0.001), 0.0, 1.0)
	var col: Color = KitPalette.LED_RED if state == "broken" else (KitPalette.LED_AMBER if state == "dent" else KitPalette.LED_GREEN)
	var ic: TextureRect = UiKit._icon_rect(String(ICONS.get(state, "wrench")), 13, col)
	ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER       # the name may take 2 lines
	add_child(ic)
	var n: Label = KitPalette.label(Tr.t("part." + String(p.get("id", ""))), KitPalette.text(), 12, KitPalette.TEXT)
	n.name = "PartName"
	n.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	n.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	n.custom_minimum_size = Vector2(20, 0)
	n.add_theme_constant_override("line_spacing", -4)     # 2 lines stay close (one row, not two)
	LabelFit.attach(n, NAME_MIN_PX, true, NAME_LINES)      # T-312: long names shrink a little, then use NAME_LINES lines (no "…")
	add_child(n)
	var s: Label = KitPalette.label(ResultText.state_name(state).to_upper(), KitPalette.display(), 12, col)
	s.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	add_child(s)
	_bar = Control.new()
	_bar.custom_minimum_size = Vector2(24, 14)
	_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_bar.draw.connect(_draw_bar)
	add_child(_bar)


func _draw_bar() -> void:
	var col: Color = KitPalette.led_for(integrity * 100.0)
	var lit: int = ceili(integrity * 5.0 - 0.001)
	for i in 5:                                       # 5 LED segments of integrity
		var r := Rect2(float(i) * 5.0, 3, 4, 8)
		_bar.draw_rect(r, col if i < lit else Color(col.darkened(0.8), 0.9))


## 0 hidden .. 1 shown; `flash` 0..1 brightens it for a moment.
func set_k(k: float, flash: float = 0.0) -> void:
	var b: float = 1.0 + 0.8 * flash
	modulate = Color(b, b, b, clampf(k * 2.0, 0.0, 1.0))
