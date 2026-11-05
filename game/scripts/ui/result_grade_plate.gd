class_name ResultGradePlate
extends Control
## T-308 (B2): the race grade as a lacquered wooden plate (same look as the menu tags of T-300: dark lacquer, gold
## border): a big gold letter S / A / B / C with "NOTA" under it (T-309: no Japanese script in the UI). `set_stamp(k)` animates the
## fall: k = 0 hidden, rises to a big plate falling onto the panel, k = 1 landed (small overshoot). The plate is a
## child that this Control places by hand (a Container would reset its scale).

const SIZE := Vector2(84, 88)
const GRADE_COLORS: Array[Color] = [Color("#ffd86b"), Color("#f5cc5a"), Color("#d8c39a"), Color("#a79a86")]

var grade: int = RaceGrade.C
var _plate: PanelContainer
var _big: Label
var _letter: Label
var _k: float = 1.0


func setup(g: int) -> void:
	grade = clampi(g, 0, 3)
	name = "GradePlate"
	custom_minimum_size = SIZE
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_plate = PanelContainer.new()
	_plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb: StyleBoxFlat = UiTheme.box(MenuPlates.LACQUER, UiTheme.GOLD, 3, 6, 4)
	sb.shadow_color = Color(0, 0, 0, 0.55)
	sb.shadow_size = 6
	sb.shadow_offset = Vector2(2, 4)
	_plate.add_theme_stylebox_override("panel", sb)
	add_child(_plate)
	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", -6)
	_plate.add_child(v)
	_big = Label.new()
	_big.text = RaceGrade.letter(grade)
	_big.add_theme_font_override("font", UiTheme.heading_font(true))
	_big.add_theme_font_size_override("font_size", 54)
	_big.add_theme_color_override("font_color", GRADE_COLORS[grade])
	_big.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.6))
	_big.add_theme_constant_override("shadow_offset_y", 2)
	_big.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(_big)
	_letter = UiTheme.label(Tr.t("result.grade").to_upper(), 11, Color("#d8c39a"))
	_letter.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(_letter)
	resized.connect(_place)
	_place()
	set_stamp(_k)


func _place() -> void:
	if _plate == null:
		return
	_plate.position = Vector2.ZERO
	_plate.size = size
	_plate.pivot_offset = size * 0.5


## 0 = hidden, 1 = landed. Falls from 1.9x with a small bounce at the end.
func set_stamp(k: float) -> void:
	_k = clampf(k, 0.0, 1.0)
	if _plate == null:
		return
	_plate.visible = _k > 0.0
	var s: float
	if _k < 0.7:
		s = lerpf(1.9, 0.92, _k / 0.7)
	else:
		s = lerpf(0.92, 1.0, (_k - 0.7) / 0.3)
	_plate.scale = Vector2(s, s)
	_plate.modulate = Color(1, 1, 1, clampf(_k / 0.35, 0.0, 1.0))
	_plate.rotation = deg_to_rad(-6.0 * (1.0 - _k))


func letter_text() -> String:
	return _big.text if _big != null else ""
