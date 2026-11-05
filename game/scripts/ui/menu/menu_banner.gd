class_name MenuBanner
extends Button
## T-300: one item of the main menu as a painted banner (noren cloth, wooden/steel workshop plate or lit andon box)
## with its own Japanese pattern, the label in Portuguese and a gold brush kanji. It is a real Button: keyboard,
## controller (ui_up/ui_down/ui_accept) and touch work through Godot's focus system; the mouse hovering it grabs the
## focus, so "hover" and "focus" are the same state. Focus: the banner lights up, jumps a little, plays the relay click
## and emits `spotlight(id)` (the scene moves the camera). Press: 0.3 s confirm animation (flash + kanji stamp +
## taiko), then `confirmed(id)`.

signal spotlight(id: String)
signal confirmed(id: String)

const CONFIRM_S: float = 0.3
const PAD: float = 12.0              # outer glow room around the banner shape (px)
const SFX_FOCUS := "menu_relay"
const SFX_CONFIRM := "vs_taiko_hit"
const KANJI_FONT := "res://assets/fonts/YujiSyuku-Menu.ttf"

var id: String = ""
var label_text: String = ""
var kanji: String = ""
var look: Dictionary = {}
var small: bool = false
var lit: float = 0.0                 # 0..1 shown light (eases to the target)
var busy: bool = false               # confirm animation running
var quiet: bool = false              # no sound (first focus when the menu opens)

var _target: float = 0.0
var _flash: float = 0.0
var _holder: Control
var _face: ColorRect
var _mat: ShaderMaterial
var _kanji_l: Label
var _text_l: Label

static var _kanji_font: Font


func _init(item_id: String = "", text_: String = "", kanji_: String = "", look_: Dictionary = {}, small_: bool = false) -> void:
	id = item_id
	label_text = text_
	kanji = kanji_
	look = look_
	small = small_
	name = "Banner_" + item_id


static func kanji_font() -> Font:
	if _kanji_font == null:
		_kanji_font = load(KANJI_FONT) as Font
	return _kanji_font


func _ready() -> void:
	flat = true
	focus_mode = Control.FOCUS_ALL
	text = ""
	var empty := StyleBoxEmpty.new()
	for st in ["normal", "hover", "pressed", "focus", "disabled", "hover_pressed", "normal_mirrored", "hover_mirrored",
			"pressed_mirrored", "hover_pressed_mirrored", "disabled_mirrored"]:
		add_theme_stylebox_override(st, empty)
	var sz: Vector2 = look.get("size", Vector2(0, 42) if small else Vector2(240, 42))
	custom_minimum_size = sz
	_holder = Control.new()
	_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_holder)
	_face = ColorRect.new()
	_face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_face.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_face.offset_left = -PAD
	_face.offset_top = -PAD
	_face.offset_right = PAD
	_face.offset_bottom = PAD
	_mat = MenuBannerLook.material(look, small)
	_face.material = _mat
	_holder.add_child(_face)
	_face.resized.connect(func() -> void: _mat.set_shader_parameter("size", _face.size))
	var row: BoxContainer = VBoxContainer.new() if small else HBoxContainer.new()   # small: kanji over the label
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var style: int = int(look.get("style", 0))
	row.offset_left = 4.0 if small else 15.0
	row.offset_right = -4.0 if small else -12.0
	row.offset_top = 4.0 if style == MenuBannerLook.NOREN else 0.0     # noren: under the wooden rod
	row.add_theme_constant_override("separation", -4 if small else 6)
	if small:
		row.alignment = BoxContainer.ALIGNMENT_CENTER
	_holder.add_child(row)
	var dark: bool = style == MenuBannerLook.ANDON                       # lit paper: dark ink
	_text_l = Label.new()
	_text_l.text = label_text.to_upper()
	_text_l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_text_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_text_l.size_flags_vertical = Control.SIZE_FILL
	_text_l.add_theme_font_override("font", UiTheme.heading_font(true, -0.12))
	_text_l.add_theme_font_size_override("font_size", 10 if small else 18)
	_text_l.add_theme_color_override("font_color", Color("#2a1208") if dark else Color("#f6ecd4"))
	_text_l.add_theme_color_override("font_outline_color", Color(1, 0.95, 0.85, 0.35) if dark else Color(0.03, 0.02, 0.05, 0.9))
	_text_l.add_theme_constant_override("outline_size", 3 if dark else 5)
	_text_l.clip_text = true
	if small:
		_text_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_text_l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(_text_l)
	_kanji_l = Label.new()
	_kanji_l.text = kanji
	_kanji_l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_kanji_l.size_flags_vertical = Control.SIZE_FILL
	_kanji_l.add_theme_font_override("font", kanji_font())
	_kanji_l.add_theme_font_size_override("font_size", 15 if small else 25)
	_kanji_l.add_theme_color_override("font_color", Color("#b3122e") if dark else UiTheme.GOLD)
	_kanji_l.add_theme_color_override("font_outline_color", Color(1, 0.97, 0.9, 0.5) if dark else Color(0.18, 0.08, 0.02, 0.95))
	_kanji_l.add_theme_constant_override("outline_size", 3 if dark else 6)
	_kanji_l.pivot_offset = Vector2(0, 20)
	row.add_child(_kanji_l)
	if small:
		_kanji_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_kanji_l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.move_child(_kanji_l, 0)
	mouse_entered.connect(func() -> void:
		if not busy and not has_focus():
			grab_focus())
	focus_entered.connect(_on_focus)
	focus_exited.connect(func() -> void: _target = 0.0)
	pressed.connect(_confirm)
	_holder.pivot_offset = sz * 0.5


func _on_focus() -> void:
	_target = 1.0
	var silent: bool = quiet                    # first focus when the menu opens: no click, no camera move
	quiet = false
	if not silent:
		_play(SFX_FOCUS, -9.0 if small else -7.0, 1.0 if not small else 1.15)
	var tw: Tween = create_tween()
	tw.tween_property(_holder, "position:y", -5.0, 0.07).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(_holder, "position:y", 0.0, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if not silent:
		spotlight.emit(id)


func _confirm() -> void:
	if busy:
		return
	busy = true
	if not has_focus():
		grab_focus()
	_target = 1.0
	_play(SFX_CONFIRM, -6.0, 1.15)
	_flash = 1.0
	var tw: Tween = create_tween().set_parallel(true)
	tw.tween_property(self, "_flash", 0.0, CONFIRM_S).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_kanji_l.pivot_offset = _kanji_l.size * 0.5
	_kanji_l.scale = Vector2(1.35, 1.35)
	tw.tween_property(_kanji_l, "scale", Vector2.ONE, CONFIRM_S * 0.8).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_holder.scale = Vector2(0.96, 0.96)
	tw.tween_property(_holder, "scale", Vector2.ONE, CONFIRM_S).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	await get_tree().create_timer(CONFIRM_S, true, false, true).timeout
	finish_confirm()


## End of the confirm animation: the menu opens the screen (tests call it directly instead of waiting 0.3 s).
func finish_confirm() -> void:
	if not busy:
		return
	busy = false
	confirmed.emit(id)


func _process(delta: float) -> void:
	lit = move_toward(lit, _target, delta / 0.12)
	_mat.set_shader_parameter("lit", lit)
	_mat.set_shader_parameter("flash", _flash)


func _play(sfx: String, db: float, pitch: float) -> void:
	var bus: Node = get_node_or_null("/root/AudioBus")
	if bus != null:
		bus.play_sfx(sfx, db, pitch)
