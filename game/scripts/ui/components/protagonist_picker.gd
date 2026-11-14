class_name ProtagonistPicker
extends Control
## T-369: "Escolha o seu piloto": the player picks the protagonist of the Campaign (Kaito or Aiko, the concept images of
## docs/Personagens made in Meshy). It shows once, the first time the Campaign opens; the choice is saved in the profile
## (GameState.set_protagonist) and from then on the dialogues show his/her face (DialogueBox) and name. Emits `chosen(id)`.
## Texts: i18n protagonist.* and character.<id>.name / .desc (no Japanese script in the UI, T-309).

signal chosen(id: String)

const CARD_W: float = 176.0
const PIC_H: float = 176.0 * 1.25

var picked: String = ""
var buttons: Dictionary = {}


static func make() -> ProtagonistPicker:
	var p := ProtagonistPicker.new()
	p.name = "ProtagonistPicker"
	return p


func _ready() -> void:
	theme = UiTheme.make()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var shade := ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.02, 0.02, 0.05, 0.86)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	center.add_child(v)
	var title: Label = UiKit.heading(Tr.t("protagonist.title"), 26, UiTheme.GOLD)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(title)
	var sub: Label = UiTheme.label(Tr.t("protagonist.sub"), 14, UiTheme.TEXT_DIM)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(sub)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 26)
	v.add_child(row)
	for id in CharacterPortrait.PROTAGONISTS:
		row.add_child(_card(id))
	var first: Button = buttons.get(CharacterPortrait.PROTAGONISTS[0], null) as Button
	if first != null:
		first.grab_focus.call_deferred()


func _card(id: String) -> Control:
	var p := PanelContainer.new()
	p.name = "Card_" + id
	p.custom_minimum_size = Vector2(CARD_W + 28.0, 0)
	p.add_theme_stylebox_override("panel", UiTheme.box(Color(0.06, 0.07, 0.12, 0.97), Color(UiTheme.GOLD, 0.6), 2, 10, 14))
	var cv := VBoxContainer.new()
	cv.add_theme_constant_override("separation", 6)
	p.add_child(cv)
	var pic := TextureRect.new()
	pic.custom_minimum_size = Vector2(CARD_W, PIC_H)
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	pic.texture = CharacterPortrait.texture(id)
	cv.add_child(PortraitBack.make(pic, PortraitBack.Look.NIGHT))      # T-393: portrait without background
	var nm: Label = UiKit.heading(Tr.t("character.%s.name" % id), 20, UiTheme.TEXT)
	nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cv.add_child(nm)
	var ds: Label = UiTheme.label(Tr.t("character.%s.desc" % id), 13, UiTheme.TEXT_DIM)
	ds.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ds.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	cv.add_child(ds)
	var b: Button = UiKit.primary_button(Tr.t("protagonist.pick"), "flag", Vector2(CARD_W, 40))
	b.pressed.connect(func() -> void: pick(id))
	buttons[id] = b
	cv.add_child(b)
	return p


## Chooses `id` (button, or tests): emits `chosen` and goes away.
func pick(id: String) -> void:
	if picked != "" or not CharacterPortrait.PROTAGONISTS.has(id):
		return
	picked = id
	chosen.emit(id)
	queue_free()
