class_name ReactionBox
extends PanelContainer
## T-369: the rival's REACTION when the race ends, on the result screen (bottom left, over the player's truck corner).
## Winning: his ANGRY face first and then a SERIOUS face talking ("we'll meet again"); losing: he smirks. Portrait = the
## concept image of his expression (CharacterPortrait / RivalFigure.expression_path), name and title, the line typing in.
## `play(rival, lines)` with lines = CampaignStageDef.reaction_win / reaction_lose ({expr, key, voice}); each stays until it
## is read (time by text length), then the next; the last stays a few seconds more and fades. Optional voice: an existing
## voice line of the rival (VoiceBank). Only visual/audio. T-461: chosen by CampaignVoice (`group` = reaction_win |
## reaction_lose) and played by VoiceOneShot (VoiceCache, logged in test builds).

signal line_started(index: int, expr: String)
signal finished

const PIC_W: float = 104.0
const PIC_H: float = 130.0
const CHARS_PER_S: float = 42.0
const HOLD_S: float = 1.5
const LAST_HOLD_S: float = 3.5
const FADE_S: float = 0.4
const RED := Color("#ff2a2a")

var rival: RivalDef
var lines: Array[Dictionary] = []
var index: int = -1
var quiet: bool = false                 # tests: no sound
var group: String = "reaction_win"      # T-461: CampaignVoice group of these lines
var voice_ids: Array[String] = []       # T-461: the audio line of each line ("" = silent)
var shown_exprs: Array[String] = []
var _pic: TextureRect
var _name: Label
var _title: Label
var _text: Label
var _voice: AudioStreamPlayer
var _t: float = 0.0
var _line_len: float = 0.0
var _done: bool = false
var _started: bool = false


static func make(rv: RivalDef, reaction: Array[Dictionary], group_: String = "reaction_win") -> ReactionBox:
	var b := ReactionBox.new()
	b.name = "ReactionBox"
	b.rival = rv
	b.lines = reaction
	b.group = group_
	b.voice_ids = CampaignVoice.dialogue(rv.voice, reaction, group_) if rv != null else []
	return b


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_stylebox_override("panel", GarageKit.glass_box(KitPalette.NIGHT).pad(12, 10, 14, 10))   # T-466: kit glass, like Oyassan's box
	var hb := HBoxContainer.new()
	hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hb.add_theme_constant_override("separation", 12)
	add_child(hb)
	_pic = TextureRect.new()
	_pic.custom_minimum_size = Vector2(PIC_W, PIC_H)
	_pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hb.add_child(PortraitBack.make(_pic, PortraitBack.Look.LACQUER))   # T-393: portrait without background
	var vb := VBoxContainer.new()
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_theme_constant_override("separation", 3)
	hb.add_child(vb)
	var head := HBoxContainer.new()
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	head.add_theme_constant_override("separation", 8)
	vb.add_child(head)
	_name = KitPalette.label(RivalDef.shown_name(rival), KitPalette.display(true), 19, RED if rival != null and rival.boss else KitPalette.GOLD)
	head.add_child(_name)
	_title = KitPalette.label("" if rival == null or rival.title_key == "" else Tr.t(rival.title_key), KitPalette.text(), 13, KitPalette.TEXT_DIM)
	_title.size_flags_vertical = Control.SIZE_SHRINK_END
	head.add_child(_title)
	_text = KitPalette.label("", KitPalette.text(true), 17, KitPalette.TEXT)
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(_text)
	visible = false


## Starts the sequence (after the result screen has settled).
func start() -> void:
	if _started or lines.is_empty():
		return
	_started = true
	visible = true
	modulate.a = 1.0
	_next()


func busy() -> bool:
	return _started and not _done


func current_expression() -> String:
	return String(lines[index].get("expr", "confident")) if index >= 0 and index < lines.size() else ""


func _next() -> void:
	index += 1
	if index >= lines.size():
		_done = true
		visible = false
		finished.emit()
		return
	var ln: Dictionary = lines[index]
	var expr: String = String(ln.get("expr", "confident"))
	shown_exprs.append(expr)
	_text.text = Tr.t(String(ln.get("key", "")))
	_text.visible_characters = 0
	_t = 0.0
	_line_len = float(_text.text.length()) / CHARS_PER_S + HOLD_S + (LAST_HOLD_S if index == lines.size() - 1 else 0.0)
	var fig: String = rival.figure if rival != null else ""
	var path: String = RivalFigure.expression_path(fig, expr) if fig != "" else ""
	_pic.texture = load(path) as Texture2D if path != "" else null
	_play_voice(voice_ids[index] if index < voice_ids.size() else "")
	line_started.emit(index, expr)


func _play_voice(line_id: String) -> void:
	if rival == null:
		return
	_voice = VoiceOneShot.play(self, _voice, rival.voice, line_id, "reacao", String(rival.id), quiet)


func _process(delta: float) -> void:
	if not _started or _done:
		return
	_t += delta
	var n: int = _text.text.length()
	_text.visible_characters = n if _t * CHARS_PER_S >= float(n) else int(_t * CHARS_PER_S)
	_pic.modulate = DialogueBox.mood_tint(current_expression())      # the angry face is warmed (same as in the dialogue)
	var last: bool = index == lines.size() - 1
	if last and _t > _line_len - FADE_S:
		modulate.a = clampf((_line_len - _t) / FADE_S, 0.0, 1.0)
	if _t >= _line_len:
		_next()
