class_name OnboardingFlow
extends Control
## T-456: the sign-up of the first opening (docs/CONTA_LOJA.md telas 3 a 7): name -> character -> cab -> first truck
## -> colours -> "ready for the road?". A steel side plate on the left; the menu's 3D truck on the right shows every
## choice live (`truck_changed`). Every choice is a normal GameState change (same as the garage), so all of it can be
## changed later; the name goes to Settings and to the account server (Account.finish_onboarding).
## Emits `finished` at the end (the menu opens the Campaign = the first race).
## Debug: -- --onboarding=name|character|voice|cab|body|colors|summary opens on that step (demo profile, see AccountGate).
## T-461: step "voice" = the player's voice (VoicePickList, OUVIR + subtitle); NEXT without touching = the default.

signal finished

const STEPS: Array[String] = ["name", "character", "voice", "cab", "body", "colors", "summary"]   # T-461: + voice
const PLATE_W: float = 420.0

var gs: Node
var truck_changed: Callable = Callable()
var step: int = 0
var name_text: String = ""
var rng := RandomNumberGenerator.new()

var plate: PanelContainer
var step_label: Label
var title: Label
var content: VBoxContainer
var message: Label
var back_button: Button
var next_button: Button
var picker: ProtagonistPicker


static func make(gs_: Node, truck_changed_: Callable, start: String = "name") -> OnboardingFlow:
	var f := OnboardingFlow.new()
	f.gs = gs_
	f.truck_changed = truck_changed_
	f.step = maxi(0, STEPS.find(start))
	return f


func _ready() -> void:
	name = "OnboardingFlow"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	theme = GarageKit.theme()
	rng.randomize()
	var settings: Node = get_node_or_null("/root/Settings")
	name_text = String(settings.get("player_name")) if settings != null else ""
	if NameRules.check(name_text) != "" or name_text == Tr.t("lobby.default_name"):
		name_text = ""
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_LEFT_WIDE)
	margin.offset_right = PLATE_W + 24.0
	for side in ["left", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 16)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(margin)
	plate = GarageKit.plate(6)
	plate.name = "OnboardPlate"
	margin.add_child(plate)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	plate.add_child(v)
	step_label = KitPalette.label("", KitPalette.mono(), 13, KitPalette.TEXT_DIM)
	v.add_child(step_label)
	title = KitPalette.label("", GoldText.tight_font(26, false), 26, KitPalette.GOLD)
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(title)
	var sc: ScrollContainer = TouchScroll.new()         # T-461: the voice list is long (drag on the keys scrolls on the phone)
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(sc)
	content = VBoxContainer.new()
	content.name = "Content"
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 8)
	sc.add_child(content)
	message = KitPalette.label("", KitPalette.text(), 15, KitPalette.LED_AMBER)
	message.name = "Message"
	message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(message)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	v.add_child(row)
	back_button = GarageKeys.key(Tr.t("onboard.back"), "chevron-left", false, 48.0, 17, false)
	back_button.name = "Back"
	back_button.custom_minimum_size.x = 140
	back_button.pressed.connect(go_back)
	back_button.add_to_group(BackNav.GROUP)
	row.add_child(back_button)
	row.add_child(UiKit.spacer())
	next_button = GarageKeys.key(Tr.t("onboard.next"), "chevron_right", true, 48.0, 17, true)
	next_button.name = "Next"
	next_button.custom_minimum_size.x = 190
	next_button.pressed.connect(go_next)
	row.add_child(next_button)
	show_step(step)


func step_id() -> String:
	return STEPS[step]


func show_step(i: int) -> void:
	step = clampi(i, 0, STEPS.size() - 1)
	for c in content.get_children():
		c.queue_free()
	message.text = ""
	step_label.text = Tr.t("onboard.step", [step + 1, STEPS.size()])
	title.text = Tr.t("onboard.title." + step_id())
	back_button.disabled = step == 0
	next_button.text = Tr.t("onboard.go" if step_id() == "summary" else "onboard.next")
	plate.visible = step_id() != "character"
	match step_id():
		"name":
			OnboardingSteps.name_step(self, content)
		"character":
			_open_picker()
		"voice":
			OnboardingSteps.voice_step(self, content)
		"cab":
			OnboardingSteps.cab_step(self, content)
		"body":
			OnboardingSteps.body_step(self, content)
		"colors":
			OnboardingSteps.colors_step(self, content)
		"summary":
			OnboardingSteps.summary_step(self, content)
	if step_id() != "character" and step_id() != "name":
		next_button.grab_focus.call_deferred()


func go_next() -> void:
	if step_id() == "name":
		var why: String = AccountTexts.name_problem(name_text)
		if why != "":
			message.text = why
			return
	if step_id() == "summary":
		get_node("/root/Account").call("finish_onboarding", name_text)
		finished.emit()
		queue_free()
		return
	show_step(step + 1)


func go_back() -> void:
	if step > 0:
		show_step(step - 1)


func say(txt: String) -> void:
	message.text = txt


func changed_truck() -> void:
	if truck_changed.is_valid():
		truck_changed.call()


func _open_picker() -> void:
	picker = ProtagonistPicker.make()
	add_child(picker)
	picker.chosen.connect(func(id: String) -> void:
		gs.set_protagonist(id)
		picker = null
		show_step(STEPS.find("voice")))                  # T-461: then the voice of the chosen character
