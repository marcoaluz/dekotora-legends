class_name MechanicTalkBox
extends PanelContainer
## T-368: the box where Oyassan "talks" in the garage: his PICTURE (the concept image, talk / win face, never the 3D
## model), his name and the line typing in. It shows only while he speaks (hidden = takes no room), a tap skips it.
## `say(ctx)` picks the next line of the context and plays the voice if the file exists; signals tell the garage when to
## start/stop the talk animation of the 3D mechanic. Only visual/audio.

signal line_started(duration: float, ctx: String)
signal line_ended

const PIC_W: float = 74.0
const PIC_H: float = 92.0
const TYPE_FRACTION: float = 0.6        # the text finishes typing at 60% of the line's time
const FADE_S: float = 0.25
const COMPACT_PIC: float = 0.75          # T-592: photo size on a short (phone) screen

var _pic: TextureRect
var _name: Label
var _text: Label
var _hint: Label
var _voice: AudioStreamPlayer
var _t: float = 0.0
var _dur: float = 0.0
var _full: String = ""
var _ctx: String = ""
var _alive: bool = false
## Lines spoken in this garage visit (tests).
var spoken: Array[String] = []
var quiet: bool = false                  # tests: no sound


func _ready() -> void:
	name = "MechanicTalkBox"
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size_flags_horizontal = Control.SIZE_FILL
	var sb: StyleBox = GarageKit.glass_box(KitPalette.NIGHT).pad(10, 8, 12, 8)
	add_theme_stylebox_override("panel", sb)
	var hb := HBoxContainer.new()
	hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hb.add_theme_constant_override("separation", 10)
	add_child(hb)
	_pic = TextureRect.new()
	var k: float = COMPACT_PIC if UiScale.compact() else 1.0   # T-592: celular (interface maior) = foto menor, caixa baixa
	_pic.custom_minimum_size = Vector2(PIC_W, PIC_H) * k
	_pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hb.add_child(PortraitBack.make(_pic, PortraitBack.Look.NIGHT))     # T-393: portrait without background
	var vb := VBoxContainer.new()
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_theme_constant_override("separation", 2)
	hb.add_child(vb)
	var top := HBoxContainer.new()                      # T-592: nome e "Toque para pular" na mesma linha (uma linha a menos)
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(top)
	_name = KitPalette.label(Tr.t("mechanic.name"), KitPalette.display(), 15, KitPalette.LED_AMBER)
	_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(_name)
	_hint = KitPalette.label(Tr.t("mechanic.talk_hint"), KitPalette.text(), 10, KitPalette.TEXT_DIM)
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_hint.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top.add_child(_hint)
	_text = KitPalette.label("", KitPalette.text(true), 14, KitPalette.TEXT)
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# T-592: as linhas da fala inteira ja ocupam o lugar desde a 1a letra (antes a caixa crescia enquanto digitava e o
	# print no meio parecia texto cortado)
	_text.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING
	vb.add_child(_text)
	_voice = AudioStreamPlayer.new()
	_voice.bus = "Voice" if AudioServer.get_bus_index("Voice") >= 0 else "Master"
	add_child(_voice)


func busy() -> bool:
	return _alive


func current_text() -> String:
	return _full


## Says the next line of `ctx`. Returns the line id ("" = nothing said: unknown context or still talking and not `force`).
func say(ctx: String, force: bool = false) -> String:
	if _alive and not force:
		return ""
	var id: String = MechanicLines.pick(ctx)
	if id == "":
		return ""
	_full = MechanicLines.text(id)
	_ctx = ctx
	_dur = MechanicLines.duration(id)
	_t = 0.0
	_alive = true
	spoken.append(id)
	_text.text = _full
	_text.visible_characters = 0
	var face: String = MechanicLines.face_of(ctx)
	var tex: Texture2D = CharacterPortrait.texture("mechanic") if face == "" else (load(CharacterPortrait.expression_path("mechanic", face)) as Texture2D)
	_pic.texture = tex
	visible = true
	modulate.a = 1.0
	mouse_filter = Control.MOUSE_FILTER_STOP
	var vp: String = MechanicLines.voice_path(id)
	if vp != "" and not quiet:
		_voice.stream = load(vp) as AudioStream
		_voice.play()
	line_started.emit(_dur, ctx)
	return id


func skip() -> void:
	if _alive:
		_finish()


func _finish() -> void:
	_alive = false
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if _voice != null and _voice.playing:
		_voice.stop()
	line_ended.emit()


func _gui_input(event: InputEvent) -> void:
	if _alive and ((event is InputEventMouseButton and (event as InputEventMouseButton).pressed) or (event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed)):
		accept_event()
		skip()


func _process(delta: float) -> void:
	if not _alive:
		return
	_t += delta
	var n: int = _full.length()
	_text.visible_characters = n if _t >= _dur * TYPE_FRACTION else int(float(n) * _t / (_dur * TYPE_FRACTION))
	if _t > _dur - FADE_S:
		modulate.a = clampf((_dur - _t) / FADE_S, 0.0, 1.0)
	if _t >= _dur:
		_finish()
