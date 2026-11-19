class_name ProtagonistPicker
extends HBoxContainer
## T-369: "Escolha o seu piloto": the player picks the protagonist of the Campaign (Kaito or Aiko, the concept images of
## docs/Personagens made in Meshy). It shows once, the first time the Campaign opens (and from Opções > Conta > Trocar
## personagem); the choice is saved in the profile (GameState.set_protagonist) and from then on the dialogues show his/her
## face (DialogueBox) and name. Emits `chosen(id)`.
## T-466: the two cards live inside a DialogoDekotora (`ask`): steel plate, title band, the cards as dark glass windows
## with the portrait on the night light, ESCOLHER as keycaps (two equal choices: no neon). No cancel, as before.
## Texts: i18n protagonist.* and character.<id>.name / .desc (no Japanese script in the UI, T-309).

signal chosen(id: String)

const CARD_W: float = 150.0
const PIC_H: float = 150.0 * 1.25

var picked: String = ""
var buttons: Dictionary = {}


static func make() -> ProtagonistPicker:
	var p := ProtagonistPicker.new()
	p.name = "ProtagonistPicker"
	return p


## The picker in its dialog over `parent` (the screen). Returns the picker (connect `chosen`). `can_cancel` = Esc / Back
## close it without a choice (Opções > Conta); the first choice of the Campaign cannot be skipped.
static func ask(parent: Node = null, can_cancel: bool = false) -> ProtagonistPicker:
	var p: ProtagonistPicker = make()
	var spec: Dictionary = {"nome": "ProtagonistDialog", "titulo": Tr.t("protagonist.title"), "texto": Tr.t("protagonist.sub"),
		"icone": "user", "corpo": p, "botoes": [], "cancelar": "cancel" if can_cancel else "", "largura": 470.0}
	if parent != null:
		spec["pai"] = parent
	Dialogos.mostrar(spec)
	return p


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	alignment = BoxContainer.ALIGNMENT_CENTER
	add_theme_constant_override("separation", 14)
	var list: Array[Button] = []
	for id in CharacterPortrait.PROTAGONISTS:
		add_child(_card(id))
		list.append(buttons[id])
	if list.size() > 1:
		DialogoPartes.link_focus(list, false)
	var first: Button = buttons.get(CharacterPortrait.PROTAGONISTS[0], null) as Button
	if first != null:
		(func() -> void: if first.is_inside_tree(): first.grab_focus()).call_deferred()


func _card(id: String) -> Control:
	var p: PanelContainer = MetalPlate.well(KitPalette.NAVY)          # one material per level: glass inside the steel
	p.name = "Card_" + id
	var cv := VBoxContainer.new()
	cv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cv.add_theme_constant_override("separation", 5)
	p.add_child(cv)
	var pic := TextureRect.new()
	pic.custom_minimum_size = Vector2(CARD_W, PIC_H)
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	pic.texture = CharacterPortrait.texture(id)
	cv.add_child(PortraitBack.make(pic, PortraitBack.Look.NIGHT))      # T-393: portrait without background
	var nm: Label = KitPalette.label(Tr.t("character.%s.name" % id).to_upper(), KitPalette.display(true), 20, KitPalette.GOLD)
	nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cv.add_child(nm)
	var ds: Label = KitPalette.label(Tr.t("character.%s.desc" % id), KitPalette.text(), 13, KitPalette.TEXT_DIM)
	ds.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ds.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ds.custom_minimum_size = Vector2(CARD_W, 0)
	ds.size_flags_vertical = Control.SIZE_EXPAND_FILL           # the two ESCOLHER keys line up at the bottom
	cv.add_child(ds)
	var b: Keycap = Keycap.make(Tr.t("protagonist.pick"), "", Vector2(CARD_W, 42))
	b.name = "Pick_" + id
	b.pressed.connect(func() -> void: pick(id))
	buttons[id] = b
	cv.add_child(b)
	return p


## Chooses `id` (button, or tests): emits `chosen` and goes away (with its dialog).
func pick(id: String) -> void:
	if picked != "" or not CharacterPortrait.PROTAGONISTS.has(id):
		return
	picked = id
	chosen.emit(id)
	var n: Node = get_parent()
	while n != null and not (n is DialogoDekotora):
		n = n.get_parent()
	if n != null:
		(n as DialogoDekotora).choose(id)                # the dialog closes and frees the picker with it
	else:
		queue_free()
