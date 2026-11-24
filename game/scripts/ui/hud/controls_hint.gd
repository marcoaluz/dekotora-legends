class_name ControlsHint
extends Control
## T-362 fase 2: controls hint. A small strip during the countdown that shows ONLY the scheme of the device in use
## (InputDevice): PC = drawn keycaps, gamepad = drawn buttons, phone = small tags pointing at the real pedals and
## buttons; always the same five words: ACELERA / FREIA / VIRA / BUZINA / CÂMERA (i18n `hint.*`).
## Leaves by itself at the start; any key, button or touch closes it (the event is NOT swallowed: the throttle
## pressed early still works). Shown in the first SHOW_RACES races (Settings.hint_races), afterwards only from
## "Rever controles" (pause and Opções > Controles) = `review` mode: dimmed background, stays until a key/touch and,
## for touch, draws the controls themselves (they are not on the screen there).
## Drawn in HUD units (480x270 on a 16:9 screen) inside a CanvasLayer scaled 2x, like the race HUD. All by code.

signal closed

const SHOW_RACES: int = 3
const FADE_IN_S: float = 0.25
const FADE_OUT_S: float = 0.2
const MIN_SHOWN_S: float = 0.4               # a key already held at the start must not close it at once
const ROWS: Array[String] = ["throttle", "brake", "steer", "horn", "camera"]
const KEY: float = 13.0                      # keycap side
const STRIP_H: float = 24.0
const PAD: float = 8.0
const GAP: float = 9.0                       # between two groups
const LABEL_PX: int = 9
const PLATE_TOP := Color(0.16, 0.19, 0.28, 0.92)
const PLATE_BOTTOM := Color(0.07, 0.08, 0.13, 0.94)
const KEY_FACE := Color(0.89, 0.91, 0.95)
const KEY_SKIRT := Color(0.42, 0.46, 0.55)
const INK := Color(0.07, 0.08, 0.12)
const BTN_COLS: Dictionary = {"A": Color("#3fe07a"), "B": Color("#ff3b30"), "X": Color("#21a6ff"), "Y": Color("#f5cc5a")}

var kind: int = InputDevice.Kind.KEYBOARD
var review: bool = false
var follow_device: bool = true               # race: the scheme changes if the player switches device
var buttons: Dictionary = {}                 # touch: TouchLayout entries in HUD units
var bottom_inset: float = 0.0
var left_inset: float = 0.0
var count_on_close: bool = false             # race: +1 in Settings.hint_races when it leaves (never in captures/tests)
var auto_throttle: bool = false              # T-465: the throttle row says AUTO (auto-throttle on in this race)
var _alpha: float = 0.0
var _closing: bool = false
var _age: float = 0.0
var _font: Font
var _mono: Font


## Should the countdown show the hint? `forced` = --hint=<device> (captures); never in debug races, without a
## window (tests) or after it was seen SHOW_RACES times. Pure (tested).
static func wanted(seen: int, debug_race: bool, headless: bool, forced: bool, off: bool = false) -> bool:
	if off:
		return false
	if forced:
		return true
	return not debug_race and not headless and seen < SHOW_RACES


## Hint for the countdown of a race, or null when it is not wanted. `--hint=keyboard|gamepad|touch` forces it (and
## never counts); `--no-hint` hides it.
static func for_race(hud_layer: CanvasLayer, touch: TouchControls, debug_race: bool) -> ControlsHint:
	var forced: int = -1
	var off: bool = false
	for a in OS.get_cmdline_user_args():
		if a == "--no-hint":
			off = true
		elif a.begins_with("--hint="):
			forced = InputDevice.IDS.find(a.substr(7))
	if not wanted(int(Settings.hint_races), debug_race, DisplayServer.get_name() == "headless", forced >= 0, off):
		return null
	var h := ControlsHint.new()
	h.kind = forced if forced >= 0 else InputDevice.last
	h.follow_device = forced < 0
	h.count_on_close = forced < 0
	h.visible = false
	h.auto_throttle = touch != null and touch.auto_on()
	hud_layer.add_child(h)
	h._take_layout(touch)
	return h


## "Rever controles": on top of `host` (pause menu, options), in its own layer, until a key or a touch.
static func open_review(host: Node) -> ControlsHint:
	var layer := CanvasLayer.new()
	layer.layer = 60
	layer.scale = Vector2(2, 2)
	layer.process_mode = Node.PROCESS_MODE_ALWAYS
	host.add_child(layer)
	var h := ControlsHint.new()
	h.review = true
	h.follow_device = false
	h.kind = InputDevice.last
	layer.add_child(h)
	h._take_layout(null)
	h.closed.connect(layer.queue_free)
	return h


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_preset(Control.PRESET_TOP_LEFT)
	_font = KitPalette.display()
	_mono = KitPalette.mono()
	_fit()
	get_viewport().size_changed.connect(_fit)


func _fit() -> void:
	size = get_viewport_rect().size / 2.0
	queue_redraw()


func _take_layout(touch: TouchControls) -> void:
	var hud: Vector2 = get_viewport_rect().size / 2.0 if is_inside_tree() else Vector2(480, 270)
	buttons = touch.buttons() if touch != null else TouchControls.live_layout(hud)
	var ins: Rect2 = SafeArea.insets(hud)
	left_inset = ins.position.x
	bottom_inset = ins.size.y


## Race: called every frame with the countdown and whether the HUD is on the screen.
func tick(countdown: float, hud_visible: bool) -> void:
	if _closing:
		return
	if countdown <= 0.0:
		if visible:
			close()
		else:
			queue_free()                           # the race started before it was ever shown (skipped intro)
		return
	visible = hud_visible


func close() -> void:
	if _closing:
		return
	_closing = true
	if count_on_close and _age >= MIN_SHOWN_S:
		Settings.hint_races = int(Settings.hint_races) + 1
		Settings.save_value("controls", "hint_races", int(Settings.hint_races))


func _process(delta: float) -> void:
	if not visible:
		return
	_age += delta
	if follow_device and kind != InputDevice.last and not _closing:
		kind = InputDevice.last
	var want: float = 0.0 if _closing else 1.0
	_alpha = move_toward(_alpha, want, delta / (FADE_OUT_S if _closing else FADE_IN_S))
	if KitPalette.reduced_fx():
		_alpha = want
	modulate.a = _alpha
	queue_redraw()
	if _closing and _alpha <= 0.0:
		closed.emit()
		queue_free()


func _input(event: InputEvent) -> void:
	if not visible or _closing or _age < MIN_SHOWN_S:
		return
	var press: bool = false
	if event is InputEventKey:
		press = (event as InputEventKey).pressed and not (event as InputEventKey).echo
	elif event is InputEventScreenTouch:
		press = (event as InputEventScreenTouch).pressed
	elif event is InputEventJoypadButton:
		press = (event as InputEventJoypadButton).pressed
	elif event is InputEventMouseButton:
		press = (event as InputEventMouseButton).pressed
	if not press:
		return
	if follow_device and InputDevice.classify(event) >= 0 and InputDevice.classify(event) != kind:
		return                                     # switching device: show the other scheme instead of closing
	close()
	if review:
		get_viewport().set_input_as_handled()      # the key that closes the review does nothing else


# ---------------------------------------------------------------- content (pure, tested)

## Keyboard legends of an action from the Input Map ("W", "UP", "SPACE"...), in map order.
static func key_names(action: String) -> Array[String]:
	var out: Array[String] = []
	if not InputMap.has_action(action):
		return out
	for e in InputMap.action_get_events(action):
		var k: InputEventKey = e as InputEventKey
		if k == null:
			continue
		var code: int = k.physical_keycode if k.physical_keycode != 0 else k.keycode
		match code:
			KEY_UP:
				out.append("UP")
			KEY_DOWN:
				out.append("DOWN")
			KEY_LEFT:
				out.append("LEFT")
			KEY_RIGHT:
				out.append("RIGHT")
			KEY_SPACE:
				out.append("SPACE")
			_:
				out.append(OS.get_keycode_string(code).to_upper())
	return out


## Gamepad legend of an action: "RT" / "LT" (triggers), "LS" (left stick), "A" "B" "X" "Y", "LB" "RB"; "" = none.
static func pad_name(action: String) -> String:
	if not InputMap.has_action(action):
		return ""
	for e in InputMap.action_get_events(action):
		var m: InputEventJoypadMotion = e as InputEventJoypadMotion
		if m != null:
			match m.axis:
				JOY_AXIS_TRIGGER_RIGHT:
					return "RT"
				JOY_AXIS_TRIGGER_LEFT:
					return "LT"
				JOY_AXIS_LEFT_X, JOY_AXIS_LEFT_Y:
					return "LS"
				JOY_AXIS_RIGHT_X, JOY_AXIS_RIGHT_Y:
					return "RS"
		var b: InputEventJoypadButton = e as InputEventJoypadButton
		if b != null:
			match b.button_index:
				JOY_BUTTON_A:
					return "A"
				JOY_BUTTON_B:
					return "B"
				JOY_BUTTON_X:
					return "X"
				JOY_BUTTON_Y:
					return "Y"
				JOY_BUTTON_LEFT_SHOULDER:
					return "LB"
				JOY_BUTTON_RIGHT_SHOULDER:
					return "RB"
	return ""


## What each of the five rows shows for a device: [[row id, [legends...]], ...]. Touch = the control ids pointed at.
static func scheme(kind_: int) -> Array:
	var out: Array = []
	match kind_:
		InputDevice.Kind.GAMEPAD:
			out = [["throttle", [pad_name("throttle")]], ["brake", [pad_name("brake")]], ["steer", [pad_name("steer_left")]],
				["horn", [pad_name("horn")]], ["camera", [pad_name("camera_next")]]]
		InputDevice.Kind.TOUCH:
			out = [["throttle", ["throttle"]], ["brake", ["brake"]], ["steer", ["left", "right"]], ["horn", ["horn"]],
				["camera", ["camera"]]]
		_:
			out = [["throttle", key_names("throttle")], ["brake", key_names("brake")],
				["steer", _pairs(key_names("steer_left"), key_names("steer_right"))], ["horn", key_names("horn")],
				["camera", key_names("camera_next")]]
	return out


## [A, LEFT] + [D, RIGHT] -> [A, D, LEFT, RIGHT] (each pair side by side).
static func _pairs(l: Array[String], r: Array[String]) -> Array[String]:
	var out: Array[String] = []
	for i in maxi(l.size(), r.size()):
		if i < l.size():
			out.append(l[i])
		if i < r.size():
			out.append(r[i])
	return out


static func label(row: String, auto: bool = false) -> String:
	return Tr.t("hint.throttle_auto") if auto and row == "throttle" else Tr.t("hint." + row)


func _label(row: String) -> String:
	return label(row, auto_throttle)


# ---------------------------------------------------------------- drawing

func _draw() -> void:
	if review:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.02, 0.02, 0.04, 0.88))
	if kind == InputDevice.Kind.TOUCH:
		_draw_touch()
	else:
		_draw_strip(scheme(kind))
	if review:
		var txt: String = Tr.t("hint.close")
		var w: float = _font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x
		var ty: float = size.y - bottom_inset - 8.0 if kind == InputDevice.Kind.TOUCH else size.y * 0.5 + STRIP_H * 0.5 + 14.0
		draw_string(_font, Vector2(size.x * 0.5 - w * 0.5, ty), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(0.91, 0.93, 0.96, 0.8))


func _text_w(t: String, px: int, f: Font = null) -> float:
	return (f if f != null else _font).get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x


func _legend_w(kind_: int, legend: String) -> float:
	if kind_ == InputDevice.Kind.GAMEPAD:
		return 20.0 if legend in ["RT", "LT", "RB", "LB"] else 15.0
	return 26.0 if legend == "SPACE" else KEY


func _group_w(kind_: int, row: Array) -> float:
	var w: float = 0.0
	for l in (row[1] as Array):
		w += _legend_w(kind_, String(l)) + 2.0
	return w + 2.0 + _text_w(_label(String(row[0])), LABEL_PX)


## Width of the whole strip for a scheme (tests: it must fit beside the HUD cluster).
func strip_width(rows: Array, kind_: int) -> float:
	var w: float = PAD * 2.0
	for i in rows.size():
		w += _group_w(kind_, rows[i]) + (GAP if i > 0 else 0.0)
	return w


## Where the strip goes: bottom left (PC: the cluster owns the bottom right); centred in the review.
func strip_rect(rows: Array, kind_: int) -> Rect2:
	var w: float = strip_width(rows, kind_)
	if review:
		return Rect2(size.x * 0.5 - w * 0.5, size.y * 0.5 - STRIP_H * 0.5, w, STRIP_H)
	return Rect2(left_inset + 30.0, size.y - bottom_inset - 8.0 - STRIP_H, w, STRIP_H)


func _draw_strip(rows: Array) -> void:
	var r: Rect2 = strip_rect(rows, kind)
	_plate(r)
	var x: float = r.position.x + PAD
	var cy: float = r.get_center().y
	for i in rows.size():
		if i > 0:
			draw_line(Vector2(x + GAP * 0.5 - 0.5, r.position.y + 5.0), Vector2(x + GAP * 0.5 - 0.5, r.end.y - 5.0), Color(1, 1, 1, 0.12), 1.0)
			x += GAP
		for l in (rows[i][1] as Array):
			var lw: float = _legend_w(kind, String(l))
			if kind == InputDevice.Kind.GAMEPAD:
				_pad_button(Vector2(x + lw * 0.5, cy), String(l))
			else:
				_keycap(Rect2(x, cy - KEY * 0.5 - 0.5, lw, KEY), String(l))
			x += lw + 2.0
		x += 2.0
		var txt: String = _label(String(rows[i][0]))
		draw_string(_font, Vector2(x, cy + LABEL_PX * 0.36), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, LABEL_PX, KitPalette.TEXT)
		x += _text_w(txt, LABEL_PX)


## Small steel plate: gradient, bevel, four brass rivets.
func _plate(r: Rect2) -> void:
	draw_rect(Rect2(r.position + Vector2(0, 1.5), r.size), Color(0, 0, 0, 0.35))
	draw_polygon(PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]),
			PackedColorArray([PLATE_TOP, PLATE_TOP, PLATE_BOTTOM, PLATE_BOTTOM]))
	draw_rect(r, Color(0.54, 0.58, 0.66, 0.55), false, 1.0)
	draw_line(r.position + Vector2(1, 1), Vector2(r.end.x - 1, r.position.y + 1), Color(1, 1, 1, 0.22), 1.0)
	for p in [r.position + Vector2(3, 3), Vector2(r.end.x - 3, r.position.y + 3), r.end - Vector2(3, 3), Vector2(r.position.x + 3, r.end.y - 3)]:
		draw_circle(p, 1.1, Color(KitPalette.GOLD, 0.85))


## Keycap: light face over a darker skirt, legend in ink (arrows are drawn: the fonts have no arrow glyphs).
func _keycap(r: Rect2, legend: String) -> void:
	draw_rect(Rect2(r.position + Vector2(0, 2.0), r.size), Color(0, 0, 0, 0.4))
	draw_rect(Rect2(r.position + Vector2(0, 1.5), r.size), KEY_SKIRT)
	draw_rect(Rect2(r.position, r.size - Vector2(0, 1.0)), KEY_FACE)
	draw_line(r.position + Vector2(0.5, 0.5), Vector2(r.end.x - 0.5, r.position.y + 0.5), Color.WHITE, 1.0)
	var c: Vector2 = r.get_center() - Vector2(0, 0.5)
	match legend:
		"UP", "DOWN", "LEFT", "RIGHT":
			var d: Vector2 = {"UP": Vector2.UP, "DOWN": Vector2.DOWN, "LEFT": Vector2.LEFT, "RIGHT": Vector2.RIGHT}[legend]
			var n := Vector2(-d.y, d.x)
			draw_colored_polygon(PackedVector2Array([c + d * 3.6, c - d * 2.4 + n * 3.2, c - d * 2.4 - n * 3.2]), INK)
		"SPACE":
			draw_line(c + Vector2(-7, 1.5), c + Vector2(7, 1.5), INK, 1.4)
			draw_line(c + Vector2(-7, -0.5), c + Vector2(-7, 1.5), INK, 1.4)
			draw_line(c + Vector2(7, -0.5), c + Vector2(7, 1.5), INK, 1.4)
		_:
			var px: int = 9 if legend.length() <= 1 else 6
			draw_string(_mono, Vector2(c.x - _text_w(legend, px, _mono) * 0.5, c.y + px * 0.36), legend, HORIZONTAL_ALIGNMENT_LEFT, -1, px, INK)


## Gamepad legend: trigger / bumper = rounded tab, stick = ring with side arrows, face button = coloured disc.
func _pad_button(c: Vector2, legend: String) -> void:
	match legend:
		"RT", "LT", "RB", "LB":
			var r := Rect2(c - Vector2(9, 5.5), Vector2(18, 11))
			draw_rect(Rect2(r.position + Vector2(0, 1.5), r.size), KEY_SKIRT)
			draw_rect(r, KEY_FACE)
			draw_circle(Vector2(r.position.x + 2.0 if legend.begins_with("L") else r.end.x - 2.0, r.position.y + 1.5), 2.6, KEY_FACE)
			draw_string(_mono, Vector2(c.x - _text_w(legend, 7, _mono) * 0.5, c.y + 2.6), legend, HORIZONTAL_ALIGNMENT_LEFT, -1, 7, INK)
		"LS", "RS":
			draw_circle(c, 6.0, Color(0.07, 0.08, 0.12, 0.9))
			draw_arc(c, 6.0, 0.0, TAU, 24, KEY_FACE, 1.2, true)
			draw_circle(c, 3.0, KEY_SKIRT)
			for d in [-1.0, 1.0]:
				draw_colored_polygon(PackedVector2Array([c + Vector2(d * 9.6, 0), c + Vector2(d * 7.2, -2.2), c + Vector2(d * 7.2, 2.2)]), KEY_FACE)
		"":
			draw_arc(c, 5.5, 0.0, TAU, 20, Color(1, 1, 1, 0.3), 1.0, true)
		_:
			draw_circle(c + Vector2(0, 1.0), 6.0, Color(0, 0, 0, 0.4))
			draw_circle(c, 6.0, Color(0.07, 0.08, 0.12))
			draw_arc(c, 6.0, 0.0, TAU, 24, BTN_COLS.get(legend, KEY_FACE), 1.4, true)
			draw_string(_mono, Vector2(c.x - _text_w(legend, 8, _mono) * 0.5, c.y + 2.9), legend, HORIZONTAL_ALIGNMENT_LEFT, -1, 8,
					BTN_COLS.get(legend, KEY_FACE))


## Tag position for a touch row: Rect2 of the tag + the point it points at (tests: tags stay on the screen and never
## cover a control). Pedals: right above the plate; horn / camera: above the button; steering: under the two arrows.
func touch_tag(row: String) -> Dictionary:
	var txt: String = _label(row)
	var tw: float = _text_w(txt, 8) + 8.0
	var th: float = 11.0
	var ids: Array = []
	for r in scheme(InputDevice.Kind.TOUCH):
		if String(r[0]) == row:
			ids = r[1]
	if ids.is_empty() or not buttons.has(ids[0]):
		return {}
	var b: Dictionary = buttons[ids[0]]
	var c: Vector2 = b["center"]
	var at: Vector2
	var tip: Vector2
	if row == "steer":
		var c2: Vector2 = buttons[ids[1]]["center"]
		var mid: Vector2 = (c + c2) * 0.5
		at = Vector2(mid.x - tw * 0.5, c.y + float(b["radius"]) * 0.2 - th * 0.5)
		tip = mid
	elif String(b["shape"]) == "pedal":
		var pr: Rect2 = b["rect"]
		at = Vector2(pr.get_center().x - tw * 0.5, pr.position.y - 3.0 - th)
		tip = Vector2(pr.get_center().x, pr.position.y)
	else:                                               # round: above, else left, right or below (first free spot)
		var rr: float = float(b["radius"])
		var spots: Array = [[Vector2(c.x - tw * 0.5, c.y - rr - 5.0 - th), Vector2(c.x, c.y - rr)],
			[Vector2(c.x + 4.0 - tw, c.y - rr - 5.0 - th), Vector2(c.x, c.y - rr)],        # above, pushed left
			[Vector2(c.x - 4.0, c.y - rr - 5.0 - th), Vector2(c.x, c.y - rr)],             # above, pushed right
			[Vector2(c.x - rr - 5.0 - tw, c.y - th * 0.5), Vector2(c.x - rr, c.y)],
			[Vector2(c.x + rr + 5.0, c.y - th * 0.5), Vector2(c.x + rr, c.y)],
			[Vector2(c.x - tw * 0.5, c.y + rr + 5.0), Vector2(c.x, c.y + rr)]]
		at = spots[0][0]
		tip = spots[0][1]
		for sp in spots:
			var r: Rect2 = Rect2(sp[0], Vector2(tw, th))
			if r.position.x < 2.0 or r.end.x > size.x - 2.0 or r.position.y < 2.0 or r.end.y > size.y - 2.0:
				continue
			var free: bool = true
			for id in buttons:
				if not id in ids and r.grow(1.0).intersects(buttons[id]["rect"]):
					free = false
			if free:
				at = sp[0]
				tip = sp[1]
				break
		return {"rect": Rect2(at, Vector2(tw, th)), "tip": tip, "text": txt}
	at.x = clampf(at.x, 2.0, size.x - tw - 2.0)
	return {"rect": Rect2(at, Vector2(tw, th)), "tip": tip, "text": txt}


func _draw_touch() -> void:
	if review:                                         # the controls are not on the screen here: draw them
		for id in buttons:
			var b: Dictionary = buttons[id]
			if String(b["shape"]) == "pedal":
				TouchDraw.pedal(self, b["rect"], 0.0, 0.0, TouchControls.LED_THROTTLE if id == "throttle" else TouchControls.LED_BRAKE)
			else:
				TouchDraw.round_base(self, b["center"], float(b["radius"]), 0.0, Color.WHITE)
				TouchDraw.icon(self, id, b["center"], float(b["radius"]))
	for row in ROWS:
		var t: Dictionary = touch_tag(row)
		if t.is_empty():
			continue
		var r: Rect2 = t["rect"]
		var tip: Vector2 = t["tip"]
		draw_rect(r, Color(0.03, 0.04, 0.07, 0.86))
		draw_rect(r, Color(KitPalette.GOLD, 0.8), false, 1.0)
		if row != "steer":
			_pointer(r, tip)
		draw_string(_font, Vector2(r.position.x + 4.0, r.position.y + 8.4), String(t["text"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 8, KitPalette.TEXT)


## Small triangle from the edge of the tag towards the control.
func _pointer(r: Rect2, tip: Vector2) -> void:
	var col := Color(KitPalette.GOLD, 0.9)
	if tip.y >= r.end.y:
		var bx: float = clampf(tip.x, r.position.x + 4.0, r.end.x - 4.0)
		draw_colored_polygon(PackedVector2Array([Vector2(bx - 3.0, r.end.y), Vector2(bx + 3.0, r.end.y), Vector2(bx, r.end.y + 3.0)]), col)
	elif tip.y <= r.position.y:
		var bx2: float = clampf(tip.x, r.position.x + 4.0, r.end.x - 4.0)
		draw_colored_polygon(PackedVector2Array([Vector2(bx2 - 3.0, r.position.y), Vector2(bx2 + 3.0, r.position.y), Vector2(bx2, r.position.y - 3.0)]), col)
	elif tip.x >= r.end.x:
		var cy: float = r.get_center().y
		draw_colored_polygon(PackedVector2Array([Vector2(r.end.x, cy - 3.0), Vector2(r.end.x, cy + 3.0), Vector2(r.end.x + 3.0, cy)]), col)
	else:
		var cy2: float = r.get_center().y
		draw_colored_polygon(PackedVector2Array([Vector2(r.position.x, cy2 - 3.0), Vector2(r.position.x, cy2 + 3.0), Vector2(r.position.x - 3.0, cy2)]), col)
