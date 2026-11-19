class_name DialogueBox
extends Control
## T-313: dialogue of the Campaign before and after each stage (in the style of the PS1 original, nothing copied): a
## lacquered box at the bottom with the line typing in, the rival's portrait big at the LEFT with 3 expressions
## (taunt / angry / confident: RivalFigure.EXPRESSIONS for the 3D figure, driver_base_<expr>.png for the drawn
## drivers) and his name plate; the player's lines show his drawn driver at the right. Each mood moves the portrait
## (taunt = tilted, bobbing; angry = shakes with a red flash; confident = still with a gold shine). A line can play an
## EXISTING voice line of the rival's voice (VoiceBank) on the Voice bus. T-461: the line is chosen by CampaignVoice
## (the boss's own lines; `group` = intro / outro_win / outro_lose, `context` = rematch / final) and played by
## VoiceOneShot (VoiceCache, logged in test builds). Tap / click / key: completes the line, then
## the next one; SKIP ends everything. Texts from i18n (pt-BR / en; no Japanese script in the UI, T-309).

signal finished

const CHARS_PER_S: float = 46.0
const BUST_BASE := "res://assets/textures/duel/driver_base.png"
const BUST_SHIRT := "res://assets/textures/duel/driver_shirt.png"
const BOX_H: float = 132.0
const PORTRAIT := Vector2(230, 288)
const RED := Color("#ff2a2a")

var rival: RivalDef
var lines: Array[Dictionary] = []
var player_paint: Color = Color("#e9eef5")
## T-369: the protagonist the player chose (CharacterPortrait id); "" = the drawn driver of the bands. Default: the profile's.
var protagonist: String = ""
var index: int = -1
var quiet: bool = false                  # tests: no sound
var group: String = "intro"              # T-461: CampaignVoice group of these lines
var context: String = ""                 # T-461: CampaignVoice.context_of(stage)
var voice_ids: Array[String] = []        # T-461: the audio line of each line ("" = silent), filled in _ready
var _t_line: float = 0.0
var _box: PanelContainer
var _name: Label
var _title: Label
var _text: Label
var _hint: Label
var _portrait: Control
var _pic: TextureRect
var _shirt: TextureRect
var _flash: ColorRect
var _skip: Button
var _voice: AudioStreamPlayer
var _done: bool = false


static func make(rv: RivalDef, dialogue: Array[Dictionary], paint: Color = Color("#e9eef5"), group_: String = "intro",
		context_: String = "") -> DialogueBox:
	var d := DialogueBox.new()
	d.name = "DialogueBox"
	d.rival = rv
	d.lines = dialogue
	d.player_paint = paint
	d.group = group_
	d.context = context_
	d.voice_ids = CampaignVoice.dialogue(rv.voice, dialogue, group_, context_) if rv != null else []
	return d


func _ready() -> void:
	if protagonist == "":
		var gs: Node = get_node_or_null("/root/GameState")
		protagonist = String(gs.call("protagonist")) if gs != null and gs.has_method("protagonist") else ""
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	if voice_ids.size() != lines.size():                # built without make(): resolve here
		voice_ids = CampaignVoice.dialogue(rival.voice, lines, group, context) if rival != null else []
	var shade := ColorRect.new()                       # the screen behind gets darker at the bottom
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0, 0, 0, 0.58)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)
	_flash = ColorRect.new()
	_flash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_flash.color = Color(RED, 0.0)
	_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_flash)
	_portrait = Control.new()
	_portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_portrait.size = PORTRAIT
	_portrait.pivot_offset = Vector2(PORTRAIT.x * 0.5, PORTRAIT.y)
	add_child(_portrait)
	_pic = _rect()
	_portrait.add_child(_pic)
	_shirt = _rect()
	_portrait.add_child(_shirt)
	_box = PanelContainer.new()
	var sb: KitStyle = KitStyle.make(KitStyle.Kind.PLATE, Color(KitPalette.STEEL_DARK, 0.96))   # T-466: kit steel plate
	sb.rivets = 6
	_box.add_theme_stylebox_override("panel", sb)
	_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_box)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_box.add_child(v)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 10)
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(head)
	_name = KitPalette.label("", KitPalette.display(true), 22, KitPalette.GOLD)
	head.add_child(_name)
	_title = KitPalette.label("", KitPalette.text(), 13, KitPalette.TEXT_DIM)
	_title.size_flags_vertical = Control.SIZE_SHRINK_END
	head.add_child(_title)
	_text = KitPalette.label("", KitPalette.text(true), 19, KitPalette.TEXT)
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_text.custom_minimum_size = Vector2(0, 58)
	v.add_child(_text)
	_hint = KitPalette.label(Tr.t("dialog.next"), KitPalette.text(), 11, KitPalette.TEXT_DIM)
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	v.add_child(_hint)
	_skip = Keycap.make(Tr.t("dialog.skip"), "", Vector2(110, 38))
	_skip.add_theme_font_size_override("font_size", 16)
	_skip.focus_mode = Control.FOCUS_NONE
	_skip.pressed.connect(finish)
	add_child(_skip)
	resized.connect(_layout)
	_layout()
	next()


func _rect() -> TextureRect:
	var r := TextureRect.new()
	r.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r


func _layout() -> void:
	var w: float = size.x
	var h: float = size.y
	var m: float = 22.0
	_box.position = Vector2(m, h - BOX_H - m)
	_box.size = Vector2(w - m * 2.0, BOX_H)
	# T-320: inside the dialogue box, top right (empty strip above the text); the screen corner covered the
	# "Chapter ..." header of the briefing behind it
	_skip.position = Vector2(_box.position.x + _box.size.x - 110.0 - 14.0, _box.position.y + 12.0)
	_place_portrait()


func _place_portrait() -> void:
	var right: bool = _line().get("who", "rival") == "player"
	var x: float = (size.x - PORTRAIT.x - 34.0) if right else 34.0
	_portrait.position = Vector2(x, size.y - BOX_H - 22.0 - PORTRAIT.y + 26.0)
	var sb: StyleBox = _box.get_theme_stylebox("panel")
	sb.content_margin_left = 14.0 if right else PORTRAIT.x + 36.0
	sb.content_margin_right = PORTRAIT.x + 36.0 if right else 134.0       # T-320: room for SKIP (top right of the box)


func _line() -> Dictionary:
	return lines[index] if index >= 0 and index < lines.size() else {}


func current_expression() -> String:
	return String(_line().get("expr", "confident"))


## Next line (or `finished` after the last one).
func next() -> void:
	index += 1
	if index >= lines.size():
		finish()
		return
	var ln: Dictionary = lines[index]
	var player: bool = String(ln.get("who", "rival")) == "player"
	var expr: String = String(ln.get("expr", "confident"))
	_name.text = (Tr.t("character.%s.name" % protagonist) if protagonist != "" else Tr.t("dialog.you")) if player else RivalDef.shown_name(rival)
	_name.add_theme_color_override("font_color", KitPalette.CYAN if player else (RED if rival != null and rival.boss else KitPalette.GOLD))
	_title.text = "" if player or rival == null or rival.title_key == "" else Tr.t(rival.title_key)
	_text.text = Tr.t(String(ln.get("key", "")))
	_text.visible_characters = 0
	_t_line = 0.0
	_set_picture(player, expr)
	_place_portrait()
	_play_voice(voice_ids[index] if index < voice_ids.size() else "", player)


## Picture for the line: the rival's expression (3D figure portrait or drawn driver) or the player's drawn driver.
func _set_picture(player: bool, expr: String) -> void:
	_shirt.texture = null
	_pic.flip_h = false
	if player and protagonist != "" and CharacterPortrait.has(protagonist):       # T-369: his/her face (talk / win / lose / angry)
		_pic.texture = load(CharacterPortrait.expression_path(protagonist, expr)) as Texture2D
		return
	var fig: String = rival.figure if rival != null and not player else ""
	if fig != "" and RivalFigure.portrait_path(fig) != "":
		_pic.texture = load(RivalFigure.expression_path(fig, expr)) as Texture2D
		return
	var base: String = BUST_BASE.replace(".png", "_%s.png" % expr)
	_pic.texture = load(base if ResourceLoader.exists(base) else BUST_BASE) as Texture2D
	_shirt.texture = load(BUST_SHIRT) as Texture2D if ResourceLoader.exists(BUST_SHIRT) else null
	_shirt.modulate = player_paint if player else (rival.paint if rival != null else Color.WHITE)
	_pic.flip_h = player                                  # the player looks to the left (at the rival)
	_shirt.flip_h = player


func _play_voice(line_id: String, player: bool) -> void:
	if player or rival == null:
		return
	if _voice != null and is_instance_valid(_voice):
		_voice.stop()                                     # the previous line never runs under the next one
	_voice = VoiceOneShot.play(self, _voice, rival.voice, line_id, "dialogo", String(rival.id), quiet)


## Tap: completes the typing line, else goes to the next.
func advance() -> void:
	if _done:
		return
	if _text.visible_characters >= 0 and _text.visible_characters < _text.text.length():
		_text.visible_characters = -1
	else:
		next()


func finish() -> void:
	if _done:
		return
	_done = true
	if _voice != null:
		_voice.stop()
	finished.emit()
	queue_free()


func _process(delta: float) -> void:
	if _done or index < 0 or index >= lines.size():
		return
	_t_line += delta
	if _text.visible_characters >= 0:
		var n: int = int(_t_line * CHARS_PER_S)
		_text.visible_characters = -1 if n >= _text.text.length() else n
	_hint.modulate.a = 0.45 + 0.4 * sin(_t_line * 4.0) if _text.visible_characters < 0 else 0.0
	var mood: Vector3 = mood_motion(current_expression(), _t_line)   # (dx, dy, rotation)
	var right: bool = _line().get("who", "rival") == "player"
	_portrait.position.x = ((size.x - PORTRAIT.x - 34.0) if right else 34.0) + mood.x
	_portrait.position.y = size.y - BOX_H - 22.0 - PORTRAIT.y + 26.0 + mood.y
	_portrait.rotation = mood.z * (-1.0 if right else 1.0)
	var angry: bool = current_expression() == "angry" and not right
	_flash.color.a = clampf(0.28 - _t_line * 0.6, 0.0, 0.28) if angry else 0.0
	_pic.modulate = mood_tint(current_expression(), right)


## Tint of the portrait for a mood. T-324: never above 1 (the confident one was 1.08 in red and pushed the already
## bright face of the portrait over white); the light of each mood is in the portrait itself, this only warms it.
static func mood_tint(expr: String, player: bool = false) -> Color:
	if player:
		return Color.WHITE
	match expr:
		"angry":
			return Color(1.0, 0.82, 0.8)
		"confident":
			return Color(1.0, 0.95, 0.84)
	return Color.WHITE


## Portrait motion of each mood at `t` s into the line: Vector3(dx, dy, rotation rad). Pure (tests).
static func mood_motion(expr: String, t: float) -> Vector3:
	match expr:
		"angry":
			var k: float = clampf(1.0 - t * 1.6, 0.25, 1.0)       # strong shake at the start, a tremble after
			return Vector3(sin(t * 61.0) * 6.0 * k, cos(t * 47.0) * 3.0 * k, 0.0)
		"taunt":
			return Vector3(0.0, sin(t * 3.2) * 4.0, deg_to_rad(-4.0) + sin(t * 1.6) * deg_to_rad(1.5))
		_:
			return Vector3(0.0, -clampf(t * 40.0, 0.0, 6.0), 0.0)   # confident: rises a little and stays


func _gui_input(event: InputEvent) -> void:
	if (event is InputEventMouseButton and (event as InputEventMouseButton).pressed and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT) \
			or (event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed):
		advance()
		accept_event()


func _unhandled_input(event: InputEvent) -> void:
	if _done:
		return
	if event.is_action_pressed("ui_accept") or (event is InputEventKey and (event as InputEventKey).pressed and not (event as InputEventKey).echo \
			and (event as InputEventKey).keycode in [KEY_SPACE, KEY_ENTER]):
		advance()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_cancel"):
		finish()
		get_viewport().set_input_as_handled()
