class_name DialogoDekotora
extends CanvasLayer
## T-466: the one dialog box of the game (scene scenes/ui/kit/DialogoDekotora.tscn; open it with Dialogos.mostrar /
## aviso / confirmar, never by hand). The screen behind goes dark and a riveted steel plate drops in with a metal clank:
## the title on a lacquer band (optional kanji seal and kamon), the text in the kit fonts, an optional red-lamp warning
## and an optional portrait of who is talking (BossPortrait), then the buttons: the main action as the one neon, the
## others as keycaps, "perigo" as a wine key. Touch, mouse, keyboard and gamepad (focus starts on `foco` and never
## leaves the dialog); Esc / Android Back answer the cancel button. "Reduzir efeitos": no scale, only a short fade.
## Inside the safe area (notch) and the 14 px border, 960x540 base and wide phones. Emits `answered(id)` once.

signal answered(id: String)
signal closed

const LAYER: int = 80                     # over the HUD (5), pause (30) and controls hint (60); under the fader (100)
const WIDTH: float = 500.0
const WIDTH_PORTRAIT: float = 600.0
const CLANK := "steel_plate_clank"

var spec: Dictionary = {}                 # set by Dialogos before it enters the tree
var target: WeakRef                       # where Dialogos puts it (its screen)
var result: String = ""                   # "" while open
var finished: bool = false
var buttons: Dictionary = {}              # id -> Button
var cancel_id: String = ""
var focus_id: String = ""
var reduced: bool = false
var animate: bool = false
var shade: ColorRect                      # modal root: darkens and blocks clicks
var plate: MetalPlate
var band: TitleBand
var title_label: GoldText
var text_label: Label
var alert_label: Label
var speaker_label: Label
var portrait: Control
var kanji_seal: Control
var button_box: BoxContainer
var _margin: MarginContainer
var _prev_focus: Control
var _tween: Tween


func _ready() -> void:
	layer = LAYER
	process_mode = Node.PROCESS_MODE_ALWAYS
	if spec.has("nome"):
		name = String(spec["nome"])
	reduced = bool(spec.get("reduzir", KitPalette.reduced_fx()))
	animate = bool(spec.get("animar", DisplayServer.get_name() != "headless"))
	_prev_focus = get_viewport().gui_get_focus_owner()
	_build()
	_fit()
	get_viewport().size_changed.connect(_fit)
	get_viewport().gui_focus_changed.connect(_on_focus_changed)
	_enter()
	focus_first()


func _build() -> void:
	var danger: bool = String(spec.get("tom", "normal")) == "perigo"
	shade = ColorRect.new()
	shade.name = "Shade"
	shade.color = Color(KitPalette.NIGHT, 0.62)
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_margin = MarginContainer.new()
	_margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shade.add_child(_margin)
	_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_margin.add_child(center)
	portrait = DialogoPartes.portrait(spec)
	plate = MetalPlate.make(Color(KitPalette.STEEL_DARK, 0.97), 6 if portrait != null else 4)
	plate.name = "Plate"
	plate.resized.connect(func() -> void: plate.pivot_offset = plate.size * 0.5)
	center.add_child(plate)
	var col := VBoxContainer.new()
	col.name = "Column"
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_theme_constant_override("separation", 10)
	plate.add_child(col)
	band = TitleBand.make(KitPalette.WINE if danger else KitPalette.NAVY_LIGHT, KitPalette.GOLD)
	band.name = "Band"
	band.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	col.add_child(band)
	var k: String = String(spec.get("kanji", ""))
	if k != "" and Dialogos.kanji_on:
		kanji_seal = DialogoPartes.kanji_seal(k)
		band.row.add_child(kanji_seal)
	var ic: Control = DialogoPartes.icon(String(spec.get("icone", "")))
	if ic != null:
		band.row.add_child(ic)
	title_label = GoldText.make(String(spec.get("titulo", "")).to_upper(), 24, GoldText.Metal.GOLD)
	title_label.name = "Title"
	title_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	band.row.add_child(title_label)
	if danger:
		col.add_child(HudTrim.make("hazard", 5.0, KitPalette.GOLD))      # workshop warning tape, as in the pause menu
	var body := HBoxContainer.new()
	body.name = "Body"
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_theme_constant_override("separation", 14)
	col.add_child(body)
	if portrait != null:
		portrait.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		body.add_child(portrait)
	var right := VBoxContainer.new()
	right.name = "Right"
	right.mouse_filter = Control.MOUSE_FILTER_IGNORE
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.add_theme_constant_override("separation", 8)
	body.add_child(right)
	_texts(right)
	_buttons(col)


func _texts(right: VBoxContainer) -> void:
	if String(spec.get("falante", "")) != "":
		speaker_label = KitPalette.label(String(spec["falante"]).to_upper(), KitPalette.display(), 17, KitPalette.LED_AMBER)
		speaker_label.name = "Speaker"
		right.add_child(speaker_label)
	if String(spec.get("texto", "")) != "":
		text_label = KitPalette.label(String(spec["texto"]), KitPalette.text(), 16, KitPalette.TEXT)
		text_label.name = "Text"
		text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		right.add_child(text_label)
	if String(spec.get("alerta", "")) != "":
		var well: PanelContainer = GarageKit.well(KitPalette.NIGHT)
		well.name = "AlertWell"
		right.add_child(well)
		alert_label = GarageKit.lamp_text(well.get_meta("inner"), String(spec["alerta"]), KitPalette.LED_RED, 15)
		alert_label.name = "Alert"
	var extra: Control = spec.get("corpo", null) as Control
	if extra != null:
		right.add_child(extra)


func _buttons(col: VBoxContainer) -> void:
	var list: Array[Button] = []
	var neon_free: bool = true
	for b in spec.get("botoes", []) as Array:
		var bd: Dictionary = b as Dictionary
		var btn: Button = DialogoPartes.button(bd, neon_free)
		if btn is NeonButton:
			neon_free = false
		var id: String = String(bd.get("id", ""))
		btn.pressed.connect(func() -> void: choose(id))
		buttons[id] = btn
		list.append(btn)
		if String(bd.get("estilo", "")) == "cancelar" and cancel_id == "":
			cancel_id = id
	cancel_id = String(spec.get("cancelar", cancel_id))
	focus_id = String(spec.get("foco", ""))
	if focus_id == "" or not buttons.has(focus_id):
		focus_id = _default_focus(list)
	if list.is_empty():
		return
	var inner: float = DialogoPartes.fit_width(_view(), _wanted()) - 36.0
	var column: bool = bool(spec.get("vertical", DialogoPartes.vertical(list, inner)))
	button_box = VBoxContainer.new() if column else HBoxContainer.new()
	button_box.name = "Buttons"
	button_box.add_theme_constant_override("separation", 8 if column else 10)
	if not column:
		(button_box as HBoxContainer).alignment = BoxContainer.ALIGNMENT_END
	col.add_child(button_box)
	for btn in list:
		if column:
			btn.size_flags_horizontal = Control.SIZE_FILL
		button_box.add_child(btn)
	DialogoPartes.link_focus(list, column)


func _default_focus(list: Array[Button]) -> String:
	for b in list:                                           # the neon first (the action the dialog invites)
		if b is NeonButton and not b.disabled:
			return String(b.get_meta("dlg_id"))
	for b in list:
		if not b.disabled:
			return String(b.get_meta("dlg_id"))
	return ""


func _wanted() -> float:
	return float(spec.get("largura", WIDTH_PORTRAIT if portrait != null else WIDTH))


func _view() -> Vector2:
	return get_viewport().get_visible_rect().size if is_inside_tree() else Vector2(960, 540)


## Width, title size and safe area for the current window (also when the phone turns or the window changes).
func _fit() -> void:
	var vp: Vector2 = _view()
	var ins: Rect2 = SafeArea.insets(vp)
	_margin.add_theme_constant_override("margin_left", int(DialogoPartes.EDGE + ins.position.x))
	_margin.add_theme_constant_override("margin_top", int(DialogoPartes.EDGE + ins.position.y))
	_margin.add_theme_constant_override("margin_right", int(DialogoPartes.EDGE + ins.size.x))
	_margin.add_theme_constant_override("margin_bottom", int(DialogoPartes.EDGE + ins.size.y))
	var w: float = DialogoPartes.fit_width(vp, _wanted(), ins)
	plate.custom_minimum_size.x = w
	var inner: float = w - 36.0
	var text_w: float = inner - (portrait.custom_minimum_size.x + 14.0 if portrait != null else 0.0)
	for l in [text_label, alert_label]:
		if l != null:
			(l as Label).custom_minimum_size.x = text_w - (24.0 if l == alert_label else 0.0)
	var band_room: float = inner - 56.0 - (30.0 if kanji_seal != null else 0.0) - (32.0 if band.row.get_child_count() > 1 else 0.0)
	var px: int = DialogoPartes.title_px(title_label.text, band_room)
	if px != title_label.px:
		title_label.px = px
		title_label.add_theme_font_override("font", GoldText.tight_font(px))
		title_label.add_theme_font_size_override("font_size", px)


func _enter() -> void:
	if not animate:
		return
	var plan: Dictionary = DialogoPartes.entry_plan(reduced)
	shade.modulate.a = 0.0
	plate.scale = Vector2.ONE * float(plan["scale_from"])
	_tween = create_tween().set_parallel()
	_tween.tween_property(shade, "modulate:a", 1.0, float(plan["fade_s"]))
	if float(plan["scale_s"]) > 0.0:
		_tween.tween_property(plate, "scale", Vector2.ONE, float(plan["scale_s"])).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var ab: Node = get_node_or_null("/root/AudioBus")
	if ab != null and bool(spec.get("som", true)) and DisplayServer.get_name() != "headless":
		ab.call("play_sfx", CLANK, -10.0, 1.08)


## Focus on `foco` (or the neon / the first live button). Also called when the focus tries to leave the dialog.
func focus_first() -> void:
	var b: Button = buttons.get(focus_id, null) as Button
	if finished or not is_inside_tree():
		return
	if b == null and shade != null:                  # no buttons of its own (a picker in `corpo`): its first live button
		for c in shade.find_children("*", "Button", true, false):
			if not (c as Button).disabled and (c as Button).focus_mode != Control.FOCUS_NONE:
				b = c as Button
				break
	if b != null and b.is_inside_tree() and b.is_visible_in_tree() and not b.disabled:
		b.grab_focus()


func _on_focus_changed(c: Control) -> void:
	if finished or result != "" or c == null:
		return
	if not is_ancestor_of(c):
		focus_first.call_deferred()


## The answer: emits `answered(id)` once, then the plate goes away (a short fade) and the next dialog in line opens.
func choose(id: String) -> void:
	if result != "" or finished:
		return
	result = id
	answered.emit(id)
	if not animate or not is_inside_tree():
		_finish()
		return
	if _tween != null:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(shade, "modulate:a", 0.0, DialogoPartes.LEAVE_S)
	_tween.tween_callback(_finish)


## Closes without an answer (Dialogos.fechar_todos).
func dismiss() -> void:
	_finish()


func _finish() -> void:
	if finished:
		return
	finished = true
	visible = false
	var vp: Viewport = get_viewport() if is_inside_tree() else null
	if vp != null:
		var owner_now: Control = vp.gui_get_focus_owner()
		if (owner_now == null or is_ancestor_of(owner_now)) and _prev_focus != null and is_instance_valid(_prev_focus) \
				and _prev_focus.is_visible_in_tree():
			_prev_focus.grab_focus()
	closed.emit()
	Dialogos._closed(self)
	if is_inside_tree():
		get_parent().remove_child(self)
	queue_free()


func _exit_tree() -> void:
	if not finished:                                  # its screen went away with it open
		finished = true
		closed.emit()
		Dialogos._closed(self)


func _input(event: InputEvent) -> void:
	if finished or result != "":
		return
	if event.is_action_pressed("ui_cancel") and not event.is_echo():
		get_viewport().set_input_as_handled()
		if cancel_id != "":
			choose(cancel_id)


func _unhandled_input(event: InputEvent) -> void:
	if finished:
		return
	if event is InputEventKey or event is InputEventJoypadButton or event is InputEventAction:
		get_viewport().set_input_as_handled()        # keys never reach the screen behind (H horn, shortcuts...)
