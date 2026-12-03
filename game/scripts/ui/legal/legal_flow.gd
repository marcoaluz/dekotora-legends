class_name LegalFlow
extends ColorRect
## T-541: the age and terms screens (docs/TERMOS_LEGAIS.md 2.3, telas 1, 2a, 2b, 3 and 4.9), one steel plate at a time
## over whatever screen is behind (main menu, lobby, shop, options). Steps:
##   lights   light warning (first opening, once; also from Opções > Gráficos > Conforto)
##   age      month and year of birth, nothing pre-selected (Tela 1); `fix` = the same screen as the one correction
##   rules    what the band may do + (adults) "Ao continuar você aceita os Termos..." with the links (Tela 4)
##   block    under 13 (Tela 2a): FECHAR O JOGO; nothing else is kept
##   guardian 13-17: the guardian's authorization (Tela 2b) or "play without authorization now"
##   pin      the guardian's PIN, then `panel` = Painel do responsável (Tela 3)
## The contents of each step: LegalScreens (lights, age, rules, block) and GuardianScreens (guardian, pin, panel).
## Same structure as the opening screens (Marco, T-541): the 3D yard of the menu behind a dark veil, the riveted steel plate
## of WelcomeScreen with the gold title, keys of OnboardingFlow and the one neon action at the bottom right (as on the title).
## Layout by containers; the body scrolls (TouchScroll) when it does not fit 540 units of height.
## Emits `finished(ok)`: ok = the player may go on (false only when the game is blocked).

signal finished(ok: bool)

const LAYER: int = 75                      # over the shop (65) and the VIP screen (70), under the dialogs (80)
const MARGIN: float = 14.0

var step: String = ""
var only_one: bool = false                 # opened for one step (lobby, shop, options): finishes after it
var forced: bool = false                   # debug capture (-- --legal=...): a demo state, never the real one
var plate: PanelContainer
var title: Label
var scroll: ScrollContainer
var body: VBoxContainer
var message: Label
var foot: HBoxContainer
var brand: TextureRect                     # T-595: company logo, bottom left (hidden when a wide plate would cover it)
var _width: float = 600.0
var _start: String = ""


static func make(start: String = "", only_one_: bool = false) -> LegalFlow:
	var f := LegalFlow.new()
	f._start = start
	f.only_one = only_one_
	return f


## Opens the flow on its own layer over `parent` (freed with it). Returns the flow (connect `finished`).
static func open_over(parent: Node, start: String = "", only_one_: bool = false) -> LegalFlow:
	var layer := CanvasLayer.new()
	layer.name = "LegalLayer"
	layer.layer = LAYER
	parent.add_child(layer)
	var f: LegalFlow = make(start, only_one_)
	layer.add_child(f)
	f.tree_exited.connect(layer.queue_free)
	return f


func _ready() -> void:
	name = "LegalFlow"
	color = Color(KitPalette.NIGHT, 0.55)                  # same veil as the welcome screen (T-456)
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = GarageKit.theme()
	var margin := MarginContainer.new()
	margin.name = "Margin"
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(margin)
	var center := CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(center)
	plate = GarageKit.plate(4)
	plate.name = "LegalPlate"
	center.add_child(plate)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	plate.add_child(v)
	title = KitPalette.label("", GoldText.tight_font(28, false), 28, KitPalette.GOLD)   # = WelcomeScreen title
	title.name = "Title"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(title)
	scroll = TouchScroll.new()
	scroll.name = "Scroll"
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(scroll)
	body = VBoxContainer.new()
	body.name = "Body"
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 8)
	scroll.add_child(body)
	message = KitPalette.label("", KitPalette.text(true), 15, KitPalette.LED_AMBER)
	message.name = "Message"
	message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(message)
	foot = HBoxContainer.new()
	foot.name = "Foot"
	foot.add_theme_constant_override("separation", 10)
	v.add_child(foot)
	resized.connect(_fit)
	brand = BrandLogo.attach_corner(self, BrandLogo.CORNER_H, _brand_room)   # T-595: company logo, bottom left
	_prepare_forced()
	show_step(_start if _start != "" else LegalGate.needed_step())


## -- --legal=<step> (debug captures): a clean demo state; --legal-age=YYYY-MM answers the age first.
func _prepare_forced() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var want: String = LegalGate.forced_step(args)
	if want == "" or _start != "":
		return
	forced = true
	_start = want
	var st: LegalState = LegalGate.state()
	st.clear()
	st.lights_seen = want != "lights"
	for a in args:
		if a.begins_with("--legal-age="):
			var parts: PackedStringArray = a.substr(12).split("-")
			if parts.size() == 2:
				LegalGate.declare(int(parts[1]), int(parts[0]))
	if want in ["guardian", "pin", "panel"] and not st.has_age():
		var ym: Vector2i = LegalGate.year_month()
		LegalGate.declare(ym.y, ym.x - 15)
	if want in ["pin", "panel"]:
		st.authorize("1234", true, false, LegalGate.limit_cents(), LegalLinks.terms_version(), LegalGate.now())
		st.add_play(2400, LegalGate.local_unix())
		st.add_play(5400, LegalGate.local_unix() - 86400)
	LegalGate.save()


## Builds one step on the plate (clears the previous one).
func show_step(id: String) -> void:
	if id == "":
		finish(true)
		return
	step = id
	for c in body.get_children():
		body.remove_child(c)
		c.queue_free()
	for c in foot.get_children():
		foot.remove_child(c)
		c.queue_free()
	message.text = ""
	_width = 600.0
	match id:
		"lights":
			LegalScreens.lights(self)
		"age", "fix":
			LegalScreens.age(self, id == "fix")
		"rules":
			LegalScreens.rules(self)
		"block":
			LegalScreens.block(self)
		"guardian":
			_width = 860.0
			GuardianScreens.guardian(self)
		"pin":
			GuardianScreens.pin(self)
		"panel":
			_width = 700.0
			GuardianScreens.panel(self)
		_:
			finish(true)
			return
	plate.custom_minimum_size = Vector2(_width, 0)
	scroll.scroll_vertical = 0
	_fit.call_deferred()
	if is_inside_tree() and not get_tree().process_frame.is_connected(_fit):   # wrapped text knows its height a frame later
		get_tree().process_frame.connect(_fit, CONNECT_ONE_SHOT)


## Next screen the opening still needs (or the end).
func advance() -> void:
	if only_one or forced:
		finish(true)
		return
	show_step(LegalGate.needed_step())


func finish(ok: bool) -> void:
	if is_queued_for_deletion():
		return
	finished.emit(ok)
	queue_free()


func set_title(txt: String) -> void:
	title.text = txt


func say(txt: String) -> void:
	message.text = txt


## A paragraph of the body.
func text(txt: String, col: Color = KitPalette.TEXT, px: int = 16, bold: bool = false, box: Control = null) -> Label:
	var l: Label = KitPalette.label(txt, KitPalette.text(bold), px, col)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(120, 0)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	(box if box != null else body).add_child(l)
	return l


## A key of the footer. `primary` = the neon action (one per screen); `back` = Esc / Android Back presses it.
func key(txt: String, icon_name: String, primary: bool, back: bool = false, node_name: String = "") -> Button:
	var b: Button
	if primary:
		b = NeonButton.make(txt, Vector2(230, 48))
	else:
		b = GarageKeys.key(txt, icon_name, false, 48.0, 17, false)   # = OnboardingFlow keys
		b.custom_minimum_size.x = 150
	if node_name != "":
		b.name = node_name
	if back:
		b.add_to_group(BackNav.GROUP)
	foot.add_child(b)
	return b


## Focus for keyboard / gamepad on the next frame (only if the screen is still there).
func focus(c: Control) -> void:
	var go := func() -> void:
		if is_instance_valid(c) and c.is_inside_tree() and c.is_visible_in_tree():
			c.grab_focus()
	go.call_deferred()


func spacer() -> void:
	foot.add_child(UiKit.spacer())


## The body scrolls only when the plate would not fit the screen.
func _fit() -> void:
	if not is_inside_tree() or plate == null:
		return
	var ins: Rect2 = SafeArea.insets(size)
	var m: MarginContainer = get_node("Margin") as MarginContainer
	m.add_theme_constant_override("margin_left", int(MARGIN + ins.position.x))
	m.add_theme_constant_override("margin_right", int(MARGIN + ins.size.x))
	m.add_theme_constant_override("margin_top", int(MARGIN + ins.position.y))
	m.add_theme_constant_override("margin_bottom", int(MARGIN + ins.size.y))
	var avail_w: float = size.x - 2.0 * MARGIN - ins.position.x - ins.size.x
	plate.custom_minimum_size.x = minf(_width, maxf(avail_w, 320.0))
	scroll.custom_minimum_size.y = 0.0
	var need: float = body.get_combined_minimum_size().y
	var fixed: float = plate.get_combined_minimum_size().y
	var avail: float = size.y - 2.0 * MARGIN - ins.position.y - ins.size.y - fixed
	scroll.custom_minimum_size.y = clampf(need, 60.0, maxf(avail, 60.0))
	if brand != null:
		brand.visible = brand.texture != null and _brand_room(Rect2(brand.position, brand.size))


## T-595: the corner logo shows only beside the plate (centred), never under it (the 860-unit guardian plate).
func _brand_room(r: Rect2) -> bool:
	var w: float = maxf(plate.size.x, plate.custom_minimum_size.x) if plate != null else 0.0
	return r.end.x + 8.0 <= (size.x - w) * 0.5
