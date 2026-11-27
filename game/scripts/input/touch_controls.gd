class_name TouchControls
extends Control
## On-screen controls of the race (T-362, redone): throttle and brake PEDALS (bottom right), two small arrows (bottom
## left), small round buttons for PASSING, HORN, VOICE, LOOK, CAMERA and PAUSE. Geometry = TouchLayout (pure),
## drawing = TouchDraw (all by code). Writes into a LocalInput.
## Real multitouch: every finger keeps the control it took (`_owner`); lifting one finger never releases another.
##  - a finger on a pedal that slides to the other pedal switches pedal without lifting (same for the two arrows);
##  - a finger that landed on nothing can still slide onto a pedal (thumb resting on the glass);
##  - LOOK (T-241) and VOICE (T-276) keep their finger until it lifts (the slide picks a side / a wheel slot);
##  - CAMERA and PAUSE are taps (signal `tapped`); holding CAMERA = view from the cab (signal `held`).
##  - T-514: the steering wheel above CAMERA is a tap too (`tapped("cockpit")`) = view from the cab on/off; it stays lit
##    (gold) while inside (`set_lit`). Opções > Controles can hide it (Settings.touch_cockpit); holding CAMERA still works.
## Shown only when the last device used was touch (InputDevice), or always / never by Opções > Controles.
## Options: size 70-130%, left-handed (mirrored), safe area (notch), short vibration on press, progressive throttle.
## Auto-throttle (T-465): the throttle pedal is drawn held with an AUTO plate (the brake lifts it); touching it changes nothing.

signal tapped(id: String)
signal held(id: String)

const HIT_MUL: float = TouchLayout.HIT_MUL
const LED_S: float = 0.07                 # the pedal leans and its LED lights in ~70 ms
const HOLD_S: float = 0.45                # CAMERA held this long = view from the cab
const CLICK_MS: int = 15
const KEEP_MARGIN: float = 14.0           # a finger keeps its control this far outside the touch area
const LED_THROTTLE := Color("#3fe07a")
const LED_BRAKE := Color("#ff3b30")
const ACCENT: Dictionary = {"left": Color("#3cff7a"), "right": Color("#3cff7a"), "horn": Color("#f5cc5a"),
	"passing": Color("#21e6ff"), "voice": Color("#21e6ff"), "look": Color("#e3e8f2"), "camera": Color("#e3e8f2"),
	"pause": Color("#ffb347"), "cockpit": Color("#f5cc5a")}

var target: LocalInput
var force: int = -1                       # InputDevice.Overlay forced by the race (--touch / --no-touch); -1 = setting
var active: bool = true                   # on the screen right now (the HUD layout follows it)
var _buttons: Dictionary = {}             # id -> TouchLayout entry
var _owner: Dictionary = {}               # finger index -> control id ("" = finger on the glass, owns nothing)
var _group: Dictionary = {}               # finger index -> "pedal" | "steer" | "" (what it may slide onto)
var _pos: Dictionary = {}                 # finger index -> last position (HUD units)
var _press: Dictionary = {}               # control id -> 0..1 (animated)
var _font: Font
var _look_finger: int = -1                # T-241: finger holding the eye button (it never becomes another button)
var _look_from := Vector2.ZERO
var _look_dir: int = 0                    # RaceLook.Dir chosen by the slide
var _short: Dictionary = {}
var _voice_finger: int = -1               # T-276: finger holding the voice button (sliding picks a wheel slot)
var _voice_from := Vector2.ZERO
var _cam_finger: int = -1
var _cam_t: float = 0.0
var _cam_fired: bool = false
var _throttle_amt: float = 1.0
var _key: String = ""
var _seen_changes: int = -1
var _lit: Dictionary = {}                 # T-514: toggle buttons drawn on (id -> true): the cockpit wheel while inside
static var _args_read: bool = false
static var _scale_override: float = -1.0
static var _safe_override := Rect2(-1, -1, -1, -1)
static var _lefty_override: bool = false     # T-514 screenshots: --touch-lefty (never saved)


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_TOP_LEFT)
	_font = UiTheme.heading_font(true)
	for id in ["back", "left", "right"]:
		_short[id] = Tr.t("look.short_" + id)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--look="):                    # T-241 screenshots: eye button shown held
			_look_dir = RaceLook.dir_from_id(a.substr(7))
			if _look_dir != RaceLook.Dir.NONE:
				_look_finger = 99
				_owner[99] = "look"
		elif a.begins_with("--touch-held="):            # screenshots: controls drawn pushed (ids with commas)
			for id in a.substr(13).split(","):
				_owner[200 + _owner.size()] = id
				_press[id] = 1.0
	get_viewport().size_changed.connect(layout)
	layout()
	_refresh_active()


## Layout in HUD units (the parent CanvasLayer scales 2x). The width follows the screen (long phone = wider).
func layout() -> void:
	size = get_viewport_rect().size / 2.0 if is_inside_tree() else Vector2(480, 270)
	_buttons = live_layout(size)
	_key = layout_key()
	queue_redraw()


func buttons() -> Dictionary:
	return _buttons


## Geometry for a HUD of `hud_size` units and control scale `s` (the race HUD keeps its pieces away from the thumbs).
static func button_layout(hud_size: Vector2, s: float, insets: Rect2 = Rect2(), lefty: bool = false) -> Dictionary:
	return TouchLayout.build(hud_size, s, insets, lefty)


## The layout in use for a HUD of `hud_size` units: size option x screen size (dp), safe area, left-handed.
## The race HUD calls it too, so both always agree.
static func live_layout(hud_size: Vector2) -> Dictionary:
	return TouchLayout.build(hud_size, live_scale(), live_insets(hud_size), live_lefty(), bool(Settings.touch_cockpit))


## Left-handed layout in use: Opções > Controles > Canhoto, or `--touch-lefty` (screenshots, not saved).
static func live_lefty() -> bool:
	_read_args()
	return _lefty_override or bool(Settings.touch_lefty)


static func _read_args() -> void:
	if _args_read:
		return
	_args_read = true
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--touch-scale="):             # screenshots: control size without the options
			_scale_override = float(a.substr(14))
		elif a == "--touch-lefty":
			_lefty_override = true
		elif a.begins_with("--safe-area="):             # screenshots: notch insets in HUD units "L,T,R,B"
			var p: PackedStringArray = a.substr(12).split(",")
			if p.size() == 4:
				_safe_override = Rect2(float(p[0]), float(p[1]), float(p[2]), float(p[3]))


## Control scale in use: Opções > Controles > Tamanho (70-130%) x the physical size of the screen (dp).
static func live_scale() -> float:
	_read_args()
	if _scale_override > 0.0:
		return _scale_override
	var scr: Vector2i = DisplayServer.screen_get_size()
	return clampf(float(Settings.touch_scale), TouchLayout.SCALE_MIN, TouchLayout.SCALE_MAX) 			* TouchLayout.dp_scale(OS.has_feature("mobile"), float(mini(scr.x, scr.y)), float(DisplayServer.screen_get_dpi()))


## Safe-area insets used by the controls (zero when "Respeitar o entalhe" is off).
static func live_insets(hud_size: Vector2) -> Rect2:
	_read_args()
	if _safe_override.position.x >= 0.0:
		return _safe_override
	return SafeArea.insets(hud_size) if bool(Settings.touch_safe) else Rect2()


## Changes when an option that moves the controls changes (the HUD uses it to redo its own layout).
static func layout_key() -> String:
	return "%.2f|%s|%s|%s" % [float(Settings.touch_scale), bool(Settings.touch_lefty), bool(Settings.touch_safe),
			bool(Settings.touch_cockpit)]


## Overlay wanted now? (race flag > Opções > last device)
func wanted() -> bool:
	return InputDevice.overlay_wanted(force if force >= 0 else int(Settings.touch_overlay), InputDevice.last)


func _refresh_active() -> void:
	var on: bool = wanted()
	if on == active and visible == on:
		return
	active = on
	visible = on
	if not on:
		_release_all()


func _process(delta: float) -> void:
	_refresh_active()
	if not active:
		return
	if _key != layout_key():
		layout()
	if _cam_finger >= 0 and not _cam_fired:
		_cam_t += delta
		if _cam_t >= HOLD_S:
			_cam_fired = true
			held.emit("camera")
	var moving: bool = false
	var step: float = delta / LED_S
	for id in _buttons:
		var want: float = 1.0 if _is_held(id) else 0.0
		var cur: float = float(_press.get(id, 0.0))
		if cur != want:
			_press[id] = move_toward(cur, want, step)
			moving = true
	if moving or (target != null and target.voice_cooldown > 0.0):
		queue_redraw()


func _input(event: InputEvent) -> void:
	if not active:
		return
	if event is InputEventScreenTouch:
		var t: InputEventScreenTouch = make_input_local(event) as InputEventScreenTouch
		if t.pressed:
			_finger_down(t.index, t.position)
		else:
			_finger_up(t.index, t.position)
		_apply()
	elif event is InputEventScreenDrag:
		var d: InputEventScreenDrag = make_input_local(event) as InputEventScreenDrag
		_finger_move(d.index, d.position)


func _finger_down(i: int, p: Vector2) -> void:
	var id: String = TouchLayout.pick(_buttons, p, _buttons.keys())
	_owner[i] = id
	_pos[i] = p
	_group[i] = "pedal" if id in TouchLayout.PEDALS or id == "" else ("steer" if id in TouchLayout.STEER else "")
	match id:
		"":
			return
		"look":
			_look_finger = i
			_look_from = p
			_look_dir = RaceLook.Dir.BACK
		"voice":
			_voice_finger = i
			_voice_from = _buttons["voice"]["center"]
		"camera":
			_cam_finger = i
			_cam_t = 0.0
			_cam_fired = false
	_click()


func _finger_up(i: int, p: Vector2) -> void:
	var id: String = String(_owner.get(i, ""))
	_owner.erase(i)
	_group.erase(i)
	_pos.erase(i)
	if i == _look_finger:
		_look_finger = -1
		_look_dir = RaceLook.Dir.NONE
	if i == _voice_finger:
		_voice_finger = -1
	if i == _cam_finger:
		_cam_finger = -1
		if not _cam_fired and _near(id, p):
			tapped.emit("camera")
	elif (id == "pause" or id == "cockpit") and _near(id, p):
		tapped.emit(id)


func _finger_move(i: int, p: Vector2) -> void:
	if not _owner.has(i):
		return
	_pos[i] = p
	if i == _look_finger:                              # T-241: the slide picks the side; it stays the eye button
		_look_dir = RaceLook.touch_dir(p.x - _look_from.x, float(_buttons["look"]["radius"]), _look_dir)
		_apply()
		return
	if i == _voice_finger:                             # T-276: the slide picks a wheel slot; it stays the voice button
		if target != null:
			target.touch_voice_offset = p - _voice_from
		return
	var grp: String = String(_group.get(i, ""))
	if grp == "":                                      # horn, passing, camera, pause, cockpit: nothing to slide onto
		_apply()                                       # (far from the button = released; back = pressed again)
		return
	var ids: Array = TouchLayout.PEDALS if grp == "pedal" else TouchLayout.STEER
	var cur: String = String(_owner[i])
	var now: String = TouchLayout.pick(_buttons, p, ids)
	if now == "" and cur != "" and _near(cur, p):
		now = cur                                      # a little outside: still the same control
	if now != cur:
		_owner[i] = now
		if now != "":
			_click()
	_apply()


## Is `p` inside the touch area of `id`, with the keep margin?
func _near(id: String, p: Vector2) -> bool:
	if not _buttons.has(id):
		return false
	var b: Dictionary = _buttons[id]
	if String(b["shape"]) == "pedal":
		return (b["hit"] as Rect2).grow(KEEP_MARGIN).has_point(p)
	return p.distance_to(b["center"]) <= float(b["radius"]) * HIT_MUL + KEEP_MARGIN


func _is_held(id: String) -> bool:
	for i in _owner:
		if _owner[i] != id:
			continue
		if id in TouchLayout.HOLD or _group.get(i, "") != "" or not _pos.has(i) or _near(id, _pos[i]):
			return true
	return false


func _click() -> void:
	if bool(Settings.touch_click):
		Input.vibrate_handheld(CLICK_MS)


func _release_all() -> void:
	_owner.clear()
	_group.clear()
	_pos.clear()
	_look_finger = -1
	_look_dir = RaceLook.Dir.NONE
	_voice_finger = -1
	_cam_finger = -1
	for id in _press:
		_press[id] = 0.0
	_apply()


## The pause menu swallows the finger releases: forget every finger so nothing stays pressed (T-241: the look too).
func _notification(what: int) -> void:
	if what == NOTIFICATION_PAUSED:
		_release_all()


func _apply() -> void:
	if target == null:
		queue_redraw()
		return
	target.touch_steer = (1.0 if _is_held("right") else 0.0) - (1.0 if _is_held("left") else 0.0)
	var thr: float = 0.0
	for i in _owner:
		if _owner[i] == "throttle":
			thr = maxf(thr, TouchLayout.throttle_amount(_buttons["throttle"], _pos.get(i, _buttons["throttle"]["center"]),
					bool(Settings.throttle_progressive)))
	_throttle_amt = thr
	target.touch_throttle = thr
	target.touch_brake = 1.0 if _is_held("brake") else 0.0
	target.touch_passing = _is_held("passing")
	target.touch_horn = _is_held("horn")
	target.touch_look = _look_dir if _look_finger >= 0 else RaceLook.Dir.NONE
	target.touch_voice = _voice_finger >= 0
	if _voice_finger < 0:
		target.touch_voice_offset = Vector2.ZERO
	queue_redraw()


func _draw() -> void:
	var prog: bool = bool(Settings.throttle_progressive)
	for id in _buttons:
		var b: Dictionary = _buttons[id]
		var pr: float = float(_press.get(id, 0.0))
		if String(b["shape"]) == "pedal":
			var thr: bool = id == "throttle"
			if thr and auto_on():                      # T-465: the automatic throttle holds the pedal (brake lifts it)
				var held: float = 0.0 if _is_held("brake") else 1.0
				TouchDraw.pedal(self, b["rect"], maxf(pr, held * 0.6), held, LED_THROTTLE)
				_draw_auto_tag(b["rect"], held)
				continue
			TouchDraw.pedal(self, b["rect"], pr, pr, LED_THROTTLE if thr else LED_BRAKE, _throttle_amt if thr and prog else -1.0)
			continue
		var c: Vector2 = b["center"]
		var r: float = b["radius"]
		var lit: bool = bool(_lit.get(id, false))
		TouchDraw.round_base(self, c, r, maxf(pr, 0.8) if lit else pr, ACCENT.get(id, Color.WHITE))
		TouchDraw.icon(self, id, c, r, ACCENT[id] if lit else TouchDraw.ICON)
		if id == "voice" and target != null and target.voice_cooldown > 0.0:   # T-276: recharge ring
			draw_arc(c, r - 2.0, -PI * 0.5, -PI * 0.5 + TAU * (1.0 - target.voice_cooldown), 32, Color("#21e6ff"), 2.0, true)
		if id == "look" and _look_finger >= 0:
			_draw_look(c, r)


## T-514: draws a toggle button on/off (the cockpit wheel lit gold while the camera is inside the cab).
func set_lit(id: String, on: bool) -> void:
	if bool(_lit.get(id, false)) != on:
		_lit[id] = on
		queue_redraw()


func is_lit(id: String) -> bool:
	return bool(_lit.get(id, false))


## T-465: auto-throttle on in this race (the race sets LocalInput.auto_throttle).
func auto_on() -> bool:
	return target != null and target.auto_throttle


## T-465: "AUTO" plate on the throttle pedal (green LED text; dim while the brake lifts the throttle).
func _draw_auto_tag(r: Rect2, lit: float) -> void:
	var text: String = Tr.t("hud.auto_tag")
	var px: int = 8
	var sz: Vector2 = _font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, px)
	var c := Vector2(r.get_center().x, r.position.y + r.size.y * 0.30)
	var box := Rect2(c - Vector2(sz.x * 0.5 + 3.0, 6.0), Vector2(sz.x + 6.0, 11.0))
	var col: Color = Color(LED_THROTTLE, 0.45 + 0.55 * lit)
	draw_rect(box, Color(0.03, 0.05, 0.09, 0.85))
	draw_rect(box, Color(col, 0.8), false, 1.0)
	draw_string(_font, Vector2(box.position.x + 3.0, c.y + 3.0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, px, col)


## T-241: while the eye is held, the three choices around it (left · back above · right), the chosen one lit.
func _draw_look(c: Vector2, r: float) -> void:
	var spots: Dictionary = {"left": c + Vector2(-r - 16.0, 0), "back": c + Vector2(0, -r - 9.0), "right": c + Vector2(r + 16.0, 0)}
	for id in spots:
		var lit: bool = RaceLook.IDS[_look_dir] == id
		var text: String = String(_short.get(id, id))
		var sz: Vector2 = _font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 8)
		var p: Vector2 = spots[id]
		draw_rect(Rect2(p - Vector2(sz.x * 0.5 + 3.0, 6.5), Vector2(sz.x + 6.0, 12.0)), TouchDraw.GLASS_ON if lit else TouchDraw.GLASS)
		draw_string(_font, p + Vector2(-sz.x * 0.5, 3.0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 8,
				Color.WHITE if lit else Color(1, 1, 1, 0.6))
