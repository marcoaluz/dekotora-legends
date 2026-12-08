class_name CoachBox
extends PanelContainer
## T-630: the plate where Oyassan talks during the tutorial on a menu screen. Same look as the screens of the start
## (sign-up OnboardingFlow): riveted steel plate (GarageKit.plate), step counter in the LED mono font, the name in gold,
## the line in the kit text font, PULAR as a panel key and PRÓXIMA / ENTENDI as the lit key on the right. His picture
## (concept art, talk face) on the left with the studio light behind it (PortraitBack NIGHT), as in the garage box.
## The line types in (60% of its time); "Reduzir efeitos" shows it whole at once.

signal next_pressed
signal skip_pressed

const PIC := Vector2(74, 92)
const COMPACT_PIC: float = 0.75
const TYPE_FRACTION: float = 0.6

var step_label: Label
var name_label: Label
var text_label: Label
var next_button: Button
var skip_button: Button
var pic: TextureRect
var _full: String = ""
var _t: float = 0.0
var _type_s: float = 1.0


func _ready() -> void:
	name = "CoachBox"
	mouse_filter = Control.MOUSE_FILTER_STOP
	var st: GarageKitStyle = GarageKitStyle.of(KitStyle.Kind.PLATE, KitPalette.STEEL_DARK)   # = GarageKit.plate(6)
	st.rivets = 6
	st.shadow = 4.0
	add_theme_stylebox_override("panel", st.pad(15, 15, 15, 15))
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 14)
	add_child(hb)
	pic = TextureRect.new()
	pic.custom_minimum_size = PIC * (COMPACT_PIC if UiScale.compact() else 1.0)
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if CharacterPortrait.has("mechanic"):
		pic.texture = load(CharacterPortrait.expression_path("mechanic", "talk")) as Texture2D
	var back: Control = PortraitBack.make(pic, PortraitBack.Look.NIGHT)
	back.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	hb.add_child(back)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 6)
	hb.add_child(v)
	var top := HBoxContainer.new()
	v.add_child(top)
	name_label = KitPalette.label(Tr.t("mechanic.name"), GoldText.tight_font(22, false), 22, KitPalette.GOLD)
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(name_label)
	step_label = KitPalette.label("", KitPalette.mono(), 13, KitPalette.TEXT_DIM)
	step_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top.add_child(step_label)
	text_label = KitPalette.label("", KitPalette.text(), 16, KitPalette.TEXT)
	text_label.name = "Text"
	text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text_label.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING
	text_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(text_label)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	v.add_child(row)
	skip_button = GarageKeys.key(Tr.t("tutorial.skip"), "", false, 44.0, 15, false)
	skip_button.name = "Skip"
	skip_button.custom_minimum_size.x = 120
	skip_button.pressed.connect(func() -> void: skip_pressed.emit())
	row.add_child(skip_button)
	row.add_child(UiKit.spacer())
	next_button = GarageKeys.key(Tr.t("tutorial.next"), "chevron_right", true, 44.0, 15, true)
	next_button.name = "Next"
	next_button.custom_minimum_size.x = 170
	next_button.pressed.connect(func() -> void: next_pressed.emit())
	row.add_child(next_button)
	skip_button.focus_neighbor_right = skip_button.get_path_to(next_button)
	next_button.focus_neighbor_left = next_button.get_path_to(skip_button)


## Shows line `text` as step `i` of `n`; `secs` = how long the line lasts (the text types in 60% of it).
func show_line(text: String, i: int, n: int, secs: float, reduced: bool) -> void:
	_full = text
	_t = 0.0
	_type_s = 0.0 if reduced else maxf(secs * TYPE_FRACTION, 0.3)
	text_label.text = text
	text_label.visible_characters = -1 if reduced else 0
	step_label.text = Tr.t("tutorial.step", [i + 1, n])
	next_button.text = Tr.t("tutorial.done" if i + 1 >= n else "tutorial.next")


## Still typing? (PRÓXIMA then shows the whole line first.)
func typing() -> bool:
	return text_label.visible_characters >= 0 and text_label.visible_characters < _full.length()


func finish_typing() -> void:
	text_label.visible_characters = -1


func _process(delta: float) -> void:
	if not typing():
		return
	_t += delta
	var n: int = _full.length()
	text_label.visible_characters = n if _t >= _type_s else int(float(n) * _t / _type_s)
	if text_label.visible_characters >= n:
		text_label.visible_characters = -1
