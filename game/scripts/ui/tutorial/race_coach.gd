class_name RaceCoach
extends Control
## T-630: the race part of the guided tutorial: Oyassan's small plate in the HUD (his face, the line, the control of
## the device in use as keycaps / gamepad buttons; on a phone a gold ring on the real on-screen button instead) after
## the GO of the player's first race. WHEN = RaceTutorialRun; WHERE = RaceCoachPlace (never over the truck, the lanes
## in front of it, the HUD pieces, the warnings or a touch button). Reads only copies of numbers (`state_fn`), never
## the simulation objects, and swallows only a tap on its own plate (= next line): the race is the same with or
## without it. SKIP is in the pause menu ("PULAR DICAS"). Drawn in HUD units like the ControlsHint (layer scaled 2x).

signal finished(skipped: bool)

const PAD: float = 5.0
const PIC := Vector2(26, 26)                 # square: CharacterPortrait.face_region
const NAME_PX: int = 7
const TEXT_PX: int = 8
const HINT_PX: int = 6
const CHIP_H: float = 11.0
const FADE_S: float = 0.25

var run: RaceTutorialRun
var lay: HudLayout                         # the race HUD's layout (sizes, insets, touch buttons)
var state_fn: Callable                     # () -> {racing: bool, draft: float, hits: int}
var kind: int = InputDevice.Kind.KEYBOARD
var write_profile: bool = true
var quiet: bool = false
var forced_kind: int = -1                  # captures: the device whose controls are drawn
var box: Rect2 = Rect2()
var _alpha: float = 0.0
var _t: float = 0.0
var _font: Font
var _mono: Font
var _face: Texture2D
var _face_src: Rect2
var _voice: AudioStreamPlayer
var _ended: bool = false


## The race part for this race, or null (seen, online, test, capture...). `allowed` = the race scene's own checks.
static func for_race(hud_layer: CanvasLayer, hud: RaceHud, touch: TouchControls, state: Callable, allowed: bool) -> RaceCoach:
	var gs: Node = hud_layer.get_node_or_null("/root/GameState")
	if not allowed or gs == null or not TutorialGate.wants_now("race", gs.profile):
		return null
	var part: TutorialPartDef = TutorialCatalog.part("race")
	var c := RaceCoach.new()
	c.run = RaceTutorialRun.new(part.steps_for(TutorialGate.features()), touch != null and touch.auto_on())
	c.lay = hud.layout
	c.state_fn = state
	c.write_profile = not TutorialGate.is_forced()
	if not c.write_profile:                                  # captures: --tutorial-step=N, --tutorial-device=...
		var args: PackedStringArray = OS.get_cmdline_user_args()
		c.run.index = clampi(TutorialGate.forced_step(args), 0, c.run.steps.size() - 1)
		c.forced_kind = TutorialGate.forced_device(args)
		c.run.first_delay = 1.0
	hud_layer.add_child(c)
	return c


func _ready() -> void:
	name = "RaceCoach"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_TOP_LEFT)
	_font = KitPalette.text()
	_mono = KitPalette.mono()
	if CharacterPortrait.has("mechanic"):
		var p: String = CharacterPortrait.expression_path("mechanic", "talk")
		_face = load(p) as Texture2D
		if _face != null:
			_face_src = CharacterPortrait.face_region(p, _face.get_width(), _face.get_height())
	_voice = AudioStreamPlayer.new()
	_voice.bus = "Voice" if AudioServer.get_bus_index("Voice") >= 0 else "Master"
	add_child(_voice)


func _process(delta: float) -> void:
	if _ended:
		_alpha = move_toward(_alpha, 0.0, delta / FADE_S)
		modulate.a = _alpha
		queue_redraw()
		if _alpha <= 0.0:
			queue_free()
		return
	_t += delta
	kind = forced_kind if forced_kind >= 0 else InputDevice.last
	var st: Dictionary = state_fn.call() if state_fn.is_valid() else {}
	var ev: String = run.tick(delta, bool(st.get("racing", false)), float(st.get("draft", 0.0)), int(st.get("hits", 0)))
	match ev:
		"show":
			_on_show()
		"done":
			_end(false)
			return
	var want: float = 1.0 if run.showing and box.has_area() else 0.0
	_alpha = want if KitPalette.reduced_fx() else move_toward(_alpha, want, delta / FADE_S)
	modulate.a = _alpha
	queue_redraw()


func _on_show() -> void:
	size = lay.size
	box = RaceCoachPlace.place(lay, _height_for)
	var line: String = run.current_line()
	if _voice.playing:
		_voice.stop()
	var vp: String = TutorialCatalog.voice_path(line)
	if vp != "" and not quiet and DisplayServer.get_name() != "headless":
		_voice.stream = load(vp) as AudioStream
		_voice.play()


## SKIP (pause menu): no more lines; the part is written as skipped.
func skip_all() -> void:
	if _ended:
		return
	run.skip_all()
	_end(true)


func _end(skipped: bool) -> void:
	_ended = true
	if _voice.playing:
		_voice.stop()
	if write_profile:
		var gs: Node = get_node_or_null("/root/GameState")
		if gs != null:
			TutorialProgress.mark(gs.profile, "race", "skipped" if skipped else "done")
			gs.save_profile_cache_only()
	finished.emit(skipped)


## A tap on the plate = next line (only there: every other touch goes to the race).
func _input(event: InputEvent) -> void:
	if _ended or not run.showing or not box.has_area():
		return
	var p: Vector2 = Vector2.INF
	if event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed and event.device != InputEvent.DEVICE_ID_EMULATION:
		p = (event as InputEventScreenTouch).position
	elif event is InputEventMouseButton and (event as InputEventMouseButton).pressed and event.device != InputEvent.DEVICE_ID_EMULATION:
		p = (event as InputEventMouseButton).position
	if p == Vector2.INF:
		return
	var local: Vector2 = get_global_transform_with_canvas().affine_inverse() * p
	if box.has_point(local):
		get_viewport().set_input_as_handled()
		if run.next_line() == "done":
			_end(false)


# ---------------------------------------------------------------- drawing

func _text_w(bw: float) -> float:
	return bw - PAD * 2.0 - PIC.x - 5.0


func _chips(step: TutorialStepDef) -> bool:
	return step != null and not _keys(step).is_empty() and kind != InputDevice.Kind.TOUCH


## The step's controls; with auto-throttle on there is nothing to press to accelerate.
func _keys(step: TutorialStepDef) -> PackedStringArray:
	var out := PackedStringArray()
	for act in step.keys:
		if not (act == "throttle" and run != null and run.auto_throttle):
			out.append(act)
	return out


## Box height for width `bw` with the line on the screen.
func _height_for(bw: float) -> float:
	var line: String = run.current_line()
	var f: Font = _font if _font != null else KitPalette.text()
	var th: float = f.get_multiline_string_size(TutorialCatalog.text(line), HORIZONTAL_ALIGNMENT_LEFT, _text_w(bw), TEXT_PX).y
	var h: float = PAD + NAME_PX + 3.0 + th + (CHIP_H + 3.0 if _chips(run.current()) else 0.0) + PAD
	return maxf(h, PAD * 2.0 + PIC.y)


func _draw() -> void:
	var step: TutorialStepDef = run.current()
	if step == null or not box.has_area():
		return
	_rings(step)
	_plate(box)
	var pr := Rect2(box.position + Vector2(PAD, PAD), PIC)
	draw_rect(pr, Color(KitPalette.NIGHT, 0.95))
	if _face != null:
		draw_texture_rect_region(_face, pr, _face_src)
	draw_rect(pr, Color(KitPalette.GOLD, 0.7), false, 1.0)
	var x: float = pr.end.x + 5.0
	var y: float = box.position.y + PAD + NAME_PX
	draw_string(KitPalette.display(), Vector2(x, y), Tr.t("mechanic.name").to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, NAME_PX, KitPalette.LED_AMBER)
	var hint: String = Tr.t("tutorial.race_tap" if kind == InputDevice.Kind.TOUCH else "tutorial.race_pause")
	draw_string(_font, Vector2(x, y), hint, HORIZONTAL_ALIGNMENT_RIGHT, box.end.x - PAD - x, HINT_PX, Color(KitPalette.TEXT_DIM, 0.9))
	var tw: float = _text_w(box.size.x)
	draw_multiline_string(_font, Vector2(x, y + 3.0 + TEXT_PX), TutorialCatalog.text(run.current_line()), HORIZONTAL_ALIGNMENT_LEFT,
			tw, TEXT_PX, -1, KitPalette.TEXT)
	if _chips(step):
		_draw_chips(step, Vector2(x, box.end.y - PAD - CHIP_H))


func _draw_chips(step: TutorialStepDef, at: Vector2) -> void:
	var x: float = at.x
	for act in _keys(step):
		for leg in TutorialControls.legends(act, kind):
			var lw: float = maxf(_mono.get_string_size(leg, HORIZONTAL_ALIGNMENT_LEFT, -1, 6).x + 5.0, CHIP_H)
			var r := Rect2(x, at.y, lw, CHIP_H - 1.0)
			if kind == InputDevice.Kind.GAMEPAD:
				draw_rect(r, Color(0.07, 0.08, 0.12), true)
				draw_rect(r, Color(KitPalette.GOLD, 0.8), false, 1.0)
				draw_string(_mono, Vector2(r.position.x + 2.5, r.end.y - 2.5), leg, HORIZONTAL_ALIGNMENT_LEFT, -1, 6, KitPalette.GOLD)
			else:
				draw_rect(Rect2(r.position + Vector2(0, 1.0), r.size), ControlsHint.KEY_SKIRT)
				draw_rect(r, ControlsHint.KEY_FACE)
				draw_string(_mono, Vector2(r.position.x + 2.5, r.end.y - 2.5), leg, HORIZONTAL_ALIGNMENT_LEFT, -1, 6, ControlsHint.INK)
			x += lw + 2.0
		var lb: String = TutorialControls.label(act)
		draw_string(KitPalette.display(), Vector2(x + 1.0, at.y + CHIP_H - 3.0), lb, HORIZONTAL_ALIGNMENT_LEFT, -1, 7, KitPalette.TEXT)
		x += KitPalette.display().get_string_size(lb, HORIZONTAL_ALIGNMENT_LEFT, -1, 7).x + 8.0


## Gold rings: on the phone, the on-screen buttons of the line; "hud:damage", the five status segments.
func _rings(step: TutorialStepDef) -> void:
	var k: float = 1.0 if KitPalette.reduced_fx() else 0.6 + 0.4 * sin(_t * 5.0)
	var col := Color(KitPalette.GOLD, 0.95 * k)
	if kind == InputDevice.Kind.TOUCH:
		var ids: Array = []
		for act in _keys(step):
			ids.append_array(TutorialControls.touch_ids(act))
		if step.target.begins_with("touch:"):
			var t: String = step.target.substr(6)
			ids.append_array(TutorialControls.touch_ids("brake" if t == "throttle" and run.auto_throttle else t))
		for id in ids:
			if lay.buttons.has(id):
				var b: Dictionary = lay.buttons[id]
				if String(b.get("shape", "round")) == "pedal":
					draw_rect((b["rect"] as Rect2).grow(3.0), col, false, 2.0)
				else:
					draw_arc(b["center"], float(b["radius"]) + 3.0, 0.0, TAU, 32, col, 2.0, true)
	if step.target == "hud:damage":
		draw_rect(lay.seg_rect().grow(2.0), col, false, 1.5)


## Small steel plate (same as the controls hint): gradient, bevel, four brass rivets.
func _plate(r: Rect2) -> void:
	draw_rect(Rect2(r.position + Vector2(0, 1.5), r.size), Color(0, 0, 0, 0.35))
	draw_polygon(PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]),
			PackedColorArray([ControlsHint.PLATE_TOP, ControlsHint.PLATE_TOP, ControlsHint.PLATE_BOTTOM, ControlsHint.PLATE_BOTTOM]))
	draw_rect(r, Color(0.54, 0.58, 0.66, 0.55), false, 1.0)
	draw_line(r.position + Vector2(1, 1), Vector2(r.end.x - 1, r.position.y + 1), Color(1, 1, 1, 0.22), 1.0)
	for p in [r.position + Vector2(3, 3), Vector2(r.end.x - 3, r.position.y + 3), r.end - Vector2(3, 3), Vector2(r.position.x + 3, r.end.y - 3)]:
		draw_circle(p, 1.1, Color(KitPalette.GOLD, 0.85))
