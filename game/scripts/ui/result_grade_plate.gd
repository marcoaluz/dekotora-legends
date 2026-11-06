class_name ResultGradePlate
extends Control
## T-308 (B2) / T-310: the race grade as a metal seal, like a racing game rating: dark navy face, a metal frame in the
## colour of the grade (S gold with a glow, A silver, B bronze, C steel), a big letter S / A / B / C and "NOTA" under
## it; a glint crosses it after it lands. No Japanese script (T-309). The grade itself is RaceGrade.of (unchanged).
## `set_stamp(k)` animates the entrance: k = 0 hidden, scales down from big with a small overshoot, k = 1 landed. The
## seal is a child placed by hand (a Container would reset its scale).

const SIZE := Vector2(82, 84)
const METAL: Array[Color] = [Color("#ffd24a"), Color("#e3e8f2"), Color("#cf8a4c"), Color("#8a93a8")]
const LETTER_COL: Array[Color] = [Color("#ffe28a"), Color("#f4f7ff"), Color("#f0b27a"), Color("#c3c9d6")]

var grade: int = RaceGrade.C
var _plate: PanelContainer
var _big: Label
var _caption: Label
var _glint: ShineSweep
var _k: float = 1.0


func setup(g: int) -> void:
	grade = clampi(g, 0, 3)
	name = "GradePlate"
	custom_minimum_size = SIZE
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var frame: GoldFrame = GoldFrame.make(METAL[grade], KitPalette.NAVY)     # T-328: kit gold frame (accent = grade metal)
	frame.set_glow(1.0 if grade == RaceGrade.S else 0.0)
	_plate = frame
	add_child(_plate)
	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", -8)
	_plate.add_child(v)
	_big = Label.new()
	_big.text = RaceGrade.letter(grade)
	_big.add_theme_font_override("font", KitPalette.display(true))
	_big.add_theme_font_size_override("font_size", 54)
	_big.add_theme_color_override("font_color", LETTER_COL[grade])
	_big.add_theme_color_override("font_outline_color", Color(METAL[grade], 0.5))
	_big.add_theme_constant_override("outline_size", 2)
	_big.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.7))
	_big.add_theme_constant_override("shadow_offset_y", 2)
	_big.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(_big)
	_caption = KitPalette.label(Tr.t("result.grade").to_upper(), KitPalette.display(), 11, Color(METAL[grade], 0.9))
	_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(_caption)
	_glint = ShineSweep.new()
	_glint.every = 2.6
	_glint.alpha = 0.22
	add_child(_glint)
	resized.connect(_place)
	_place()
	set_stamp(_k)


func _place() -> void:
	if _plate == null:
		return
	_plate.position = Vector2.ZERO
	_plate.size = size
	_plate.pivot_offset = size * 0.5
	_glint.position = Vector2.ZERO
	_glint.size = size


## 0 = hidden, 1 = landed. Scales down from 1.9x with a small bounce at the end.
func set_stamp(k: float) -> void:
	_k = clampf(k, 0.0, 1.0)
	if _plate == null:
		return
	_plate.visible = _k > 0.0
	var s: float
	if KitPalette.reduced_fx():                     # T-328: "Reduzir efeitos": only fades in
		_plate.scale = Vector2.ONE
		_plate.rotation = 0.0
		_plate.modulate = Color(1, 1, 1, _k)
		_glint.visible = false
		return
	if _k < 0.7:
		s = lerpf(1.9, 0.92, _k / 0.7)
	else:
		s = lerpf(0.92, 1.0, (_k - 0.7) / 0.3)
	_plate.scale = Vector2(s, s)
	_plate.modulate = Color(1, 1, 1, clampf(_k / 0.35, 0.0, 1.0))
	_plate.rotation = deg_to_rad(-6.0 * (1.0 - _k))
	_glint.visible = _k >= 1.0


## Seconds since it landed (glint), -1 = off.
func set_glint(s: float) -> void:
	if _glint != null:
		_glint.set_time(s)


func letter_text() -> String:
	return _big.text if _big != null else ""
