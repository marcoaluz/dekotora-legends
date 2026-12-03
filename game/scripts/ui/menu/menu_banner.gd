class_name MenuBanner
extends Button
## T-300: one item of the main menu as a painted banner (noren cloth, wooden/steel workshop plate or lit andon box)
## with its own Japanese pattern, the label (pt-BR / en, i18n) and a gold icon (T-309: no Japanese script in the UI;
## the gold kanji of T-300 became the item's icon; T-311: only the small banners have one, the big ones show the name
## alone). It is a real Button: keyboard,
## controller (ui_up/ui_down/ui_accept) and touch work through Godot's focus system; the mouse hovering it grabs the
## focus, so "hover" and "focus" are the same state. Focus: the banner lights up, jumps a little, plays the relay click
## and emits `spotlight(id)` (the scene moves the camera). Press: 0.3 s confirm animation (flash + icon stamp +
## taiko), then `confirmed(id)`.

signal spotlight(id: String)
signal confirmed(id: String)

const CONFIRM_S: float = 0.3
const PAD: float = 12.0              # outer glow room around the banner shape (px)
const SFX_FOCUS := "menu_relay"
const SFX_CONFIRM := "vs_taiko_hit"
## Brush font: only the Japanese signs INSIDE the 3D world of the menu use it (MenuStopBuild), never the UI (T-309).
const KANJI_FONT := "res://assets/fonts/YujiSyuku-Menu.ttf"

var id: String = ""
var label_text: String = ""
var icon_name: String = ""          # assets/ui/icons/<name>.svg (UiKit.icon); "" = no icon (T-311: big banners)
var look: Dictionary = {}
var small: bool = false
var lit: float = 0.0                 # 0..1 shown light (eases to the target)
var busy: bool = false               # confirm animation running
var quiet: bool = false              # no sound (first focus when the menu opens)
var sub_text: String = ""            # T-313: short line after the name (Campanha = story and bosses; Fretes = career)
var centered: bool = false           # T-550: name in the middle (a lone call-to-action banner, e.g. the title screen)
var font_px: int = 0                 # T-550: name size; 0 = the menu size

var _target: float = 0.0
var _flash: float = 0.0
var _holder: Control
var _face: ColorRect
var _mat: ShaderMaterial
var _icon: TextureRect
var _text_l: Label

static var _kanji_font: Font


func _init(item_id: String = "", text_: String = "", icon_: String = "", look_: Dictionary = {}, small_: bool = false) -> void:
	id = item_id
	label_text = text_
	icon_name = icon_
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
	var row: BoxContainer = VBoxContainer.new() if small else HBoxContainer.new()   # small: icon over the label
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var style: int = int(look.get("style", 0))
	row.offset_left = 4.0 if small else 15.0
	row.offset_right = -4.0 if small else -12.0
	row.offset_top = 4.0 if style == MenuBannerLook.NOREN else 0.0     # noren: under the wooden rod
	row.add_theme_constant_override("separation", 1 if small else 8)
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
	var small_px: int = 12 if UiScale.compact() else 10   # T-586: Opcoes/Diario/Sair legiveis no celular
	_text_l.add_theme_font_size_override("font_size", font_px if font_px > 0 else (small_px if small else 18))
	_text_l.add_theme_color_override("font_color", Color("#2a1208") if dark else Color("#f6ecd4"))
	_text_l.add_theme_color_override("font_outline_color", Color(1, 0.95, 0.85, 0.35) if dark else Color(0.03, 0.02, 0.05, 0.9))
	_text_l.add_theme_constant_override("outline_size", 3 if dark else 5)
	_text_l.clip_text = true
	if centered:
		_text_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		row.offset_right = -row.offset_left           # same room on both sides
	if small:
		_text_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_text_l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(_text_l)
	if sub_text != "" and not small:
		var sub := Label.new()
		sub.name = "Sub"
		sub.text = sub_text
		sub.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		sub.size_flags_vertical = Control.SIZE_FILL
		sub.add_theme_font_override("font", UiTheme.heading_font(false))
		sub.add_theme_font_size_override("font_size", 10)
		sub.add_theme_color_override("font_color", Color("#5a2a12") if dark else Color("#e8d8b0", 0.85))
		sub.add_theme_color_override("font_outline_color", Color(0.03, 0.02, 0.05, 0.0 if dark else 0.8))
		sub.add_theme_constant_override("outline_size", 0 if dark else 3)
		sub.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(sub)
	if icon_name != "":
		_add_icon(row, small, dark)
	mouse_entered.connect(func() -> void:
		if not busy and not has_focus():
			grab_focus())
	focus_entered.connect(_on_focus)
	focus_exited.connect(func() -> void: _target = 0.0)
	pressed.connect(_confirm)
	_holder.pivot_offset = sz * 0.5


## Gold icon where the T-300 kanji was (T-309); small banners: over the name (T-311: big banners have none).
func _add_icon(row: BoxContainer, small_: bool, dark: bool) -> void:
	_icon = TextureRect.new()
	_icon.texture = UiKit.icon(icon_name)
	_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var isz: float = 13.0 if small_ else 22.0
	_icon.custom_minimum_size = Vector2(isz, isz)
	_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_icon.modulate = Color("#b3122e") if dark else UiTheme.GOLD
	_icon.pivot_offset = Vector2(isz, isz) * 0.5
	row.add_child(_icon)
	if small_:
		_icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		row.move_child(_icon, 0)


## True if the banner shows an icon (tests).
func has_icon() -> bool:
	return _icon != null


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
	var stamp: Control = _icon if _icon != null else _text_l            # T-311: big banners stamp their name
	var big: float = 1.35 if _icon != null else 1.12
	stamp.pivot_offset = stamp.size * 0.5
	stamp.scale = Vector2(big, big)
	tw.tween_property(stamp, "scale", Vector2.ONE, CONFIRM_S * 0.8).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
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
