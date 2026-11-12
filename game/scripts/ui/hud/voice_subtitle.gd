class_name VoiceSubtitle
extends Control
## T-276: subtitle of the voice line on air (race HUD, 480x270 units). Who talks + the translation; options
## (Settings.voice_subs, T-309): 0 off, 1 Portuguese, 2 English. The drivers speak Japanese, but the screen never shows
## Japanese script (T-309: no kanji/kana/romaji in the UI). It shows even when the audio file does not exist yet. PC: centre, a bit below the middle; touch: higher (the eye/voice buttons and the gauge are low).

const Y_FRAC: float = 0.76              # T-362: was 0.60, on top of the player's truck
const Y_FRAC_TOUCH: float = 0.37
const PT_PX: int = 11
const SMALL_PX: int = 8
const NAME_PX: int = 7
const PAD := Vector2(8, 4)
const FADE_S: float = 0.25

var mode: int = 1
var y_frac: float = Y_FRAC
var _name: String = ""
var _lines: Array[String] = []           # [subtitle] (one row: pt or en)
var _left: float = 0.0
var _total: float = 1.0
var _own: bool = false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_TOP_LEFT)


## `text` = VoiceBank.text(); `secs` = how long it stays (the line's duration + a little).
func show_line(speaker: String, text: Dictionary, secs: float, own: bool = false) -> void:
	_lines = lines_for(text, mode)
	if _lines.is_empty():
		_left = 0.0
		queue_redraw()
		return
	_name = speaker
	_own = own
	_total = maxf(secs, 1.2)
	_left = _total
	queue_redraw()


func clear() -> void:
	_left = 0.0
	queue_redraw()


func showing() -> bool:
	return _left > 0.0


## Text rows for a subtitle mode (pure; tests): 1 = Portuguese, 2 = English (falls back to Portuguese).
static func lines_for(text: Dictionary, mode_: int) -> Array[String]:
	var out: Array[String] = []
	if mode_ <= 0 or String(text.get("pt", "")) == "":
		return out
	var en: String = String(text.get("en", ""))
	out.append(en if mode_ >= 2 and en != "" else String(text["pt"]))
	return out


func _process(dt: float) -> void:
	if _left > 0.0:
		_left = maxf(_left - dt, 0.0)
		queue_redraw()


func _draw() -> void:
	if _left <= 0.0 or _lines.is_empty():
		return
	var w: float = get_viewport_rect().size.x / 2.0 if is_inside_tree() else 480.0
	var h: float = get_viewport_rect().size.y / 2.0 if is_inside_tree() else 270.0
	var a: float = clampf(minf(_left, _total - _left + FADE_S) / FADE_S, 0.0, 1.0)
	var sizes: Array[int] = []
	var width: float = HudStyle.text_width(_name, NAME_PX, false)
	for i in _lines.size():
		var px: int = PT_PX if i == 0 else SMALL_PX
		sizes.append(px)
		width = maxf(width, HudStyle.text_width(_lines[i], px, false))
	var height: float = NAME_PX + 3.0
	for px in sizes:
		height += px + 3.0
	var r := Rect2(w * 0.5 - width * 0.5 - PAD.x, h * y_frac - PAD.y, width + PAD.x * 2.0, height + PAD.y * 2.0)
	draw_rect(r, Color(0.02, 0.03, 0.07, 0.62 * a))
	var accent: Color = UiTheme.CYAN if _own else UiTheme.PINK
	draw_rect(Rect2(r.position.x, r.position.y + 2, 2, r.size.y - 4), Color(accent, a))
	var y: float = r.position.y + PAD.y + NAME_PX
	HudStyle.lbl(self, Vector2(w * 0.5 - HudStyle.text_width(_name, NAME_PX, false) * 0.5, y), _name, NAME_PX, Color(accent, a))
	for i in _lines.size():
		y += sizes[i] + 3.0
		var tw: float = HudStyle.text_width(_lines[i], sizes[i], false)
		var col: Color = Color(1, 1, 1, a) if i == 0 else Color(0.8, 0.84, 0.95, 0.9 * a)
		HudStyle.lbl(self, Vector2(w * 0.5 - tw * 0.5 + 0.6, y + 0.7), _lines[i], sizes[i], Color(0, 0, 0, 0.6 * a))
		HudStyle.lbl(self, Vector2(w * 0.5 - tw * 0.5, y), _lines[i], sizes[i], col)
