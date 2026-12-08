class_name CoachOverlay
extends CanvasLayer
## T-630: one part of the guided tutorial over a MENU screen (result, garage, mechanics, the menu's Campaign/Freights).
## The screen goes dark except the element Oyassan talks about (CoachShade), his plate (CoachBox) sits on the other half
## of the screen and every line can do something first (`act`, e.g. the garage opens the tab it explains). The player
## goes on with PRÓXIMA (or by touching the lit element), SKIP ends the part; Esc / Android Back / B = SKIP. Focus stays
## on the plate (keyboard, gamepad); keys never reach the screen behind. When it ends the part is written in the profile
## (TutorialProgress) unless it was forced by `--tutorial=` (captures). Voice: plays the line's file when it exists.

signal step_shown(index: int, step: TutorialStepDef)
signal finished(skipped: bool)

const LAYER: int = 70                       # over the screens and the pause (30); under the dialogs (80) and the fader
const EDGE: float = 14.0
const BOX_W: float = 640.0

var part: TutorialPartDef
var steps: Array[TutorialStepDef] = []
var resolve: Callable                       # target id -> Control (null = nothing to light)
var act: Callable                           # action id -> void (the screen shows what is explained)
var write_profile: bool = true
var quiet: bool = false                     # tests: no voice
var index: int = -1
var done: bool = false
var shade: CoachShade
var box: CoachBox
var _voice: AudioStreamPlayer
var _reduced: bool = false


## Opens `part` over `host` (its screen). `resolve(target)` finds the element to light; `act(action)` does the line's
## action. Returns the overlay (already in the tree).
static func open(host: Node, part_: TutorialPartDef, resolve_: Callable, act_: Callable = Callable()) -> CoachOverlay:
	var o := CoachOverlay.new()
	o.part = part_
	o.steps = part_.steps_for(TutorialGate.features())
	o.resolve = resolve_
	o.act = act_
	o.write_profile = not TutorialGate.is_forced()
	host.add_child(o)
	return o


func _ready() -> void:
	name = "CoachOverlay"
	layer = LAYER
	process_mode = Node.PROCESS_MODE_ALWAYS
	_reduced = KitPalette.reduced_fx()
	var root := Control.new()
	root.name = "Root"
	root.theme = GarageKit.theme()
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade = CoachShade.new()
	shade.reduced = _reduced
	root.add_child(shade)
	shade.hole_pressed.connect(_on_hole)
	box = CoachBox.new()
	root.add_child(box)
	box.next_pressed.connect(next)
	box.skip_pressed.connect(skip)
	_voice = AudioStreamPlayer.new()
	_voice.bus = "Voice" if AudioServer.get_bus_index("Voice") >= 0 else "Master"
	add_child(_voice)
	get_viewport().gui_focus_changed.connect(_on_focus_changed)
	if steps.is_empty():
		_finish.call_deferred(false)
		return
	var start: int = clampi(TutorialGate.forced_step(OS.get_cmdline_user_args()), 0, steps.size() - 1) if not write_profile else 0
	for k in start:                                          # captures from line N: the screen as it would be by then
		if steps[k].action != "" and act.is_valid():
			act.call(steps[k].action)
	show_step(start)


func current() -> TutorialStepDef:
	return steps[index] if index >= 0 and index < steps.size() else null


func show_step(i: int) -> void:
	index = i
	var s: TutorialStepDef = steps[i]
	if s.action != "" and act.is_valid():
		act.call(s.action)
	box.show_line(TutorialCatalog.text(s.line), i, steps.size(), TutorialCatalog.duration(s.line),
			_reduced or TutorialGate.is_forced())   # captures: whole line at once
	_play_voice(s.line)
	_place.call_deferred()
	box.next_button.grab_focus.call_deferred()
	step_shown.emit(i, s)


## PRÓXIMA: the rest of the line if it is still typing, else the next line (or the end).
func next() -> void:
	if done:
		return
	if box.typing():
		box.finish_typing()
		return
	if index + 1 >= steps.size():
		_finish(false)
	else:
		show_step(index + 1)


func skip() -> void:
	if not done:
		_finish(true)


## Touching the lit element = PRÓXIMA; on the LAST line it also presses the element (the garage opens MECÂNICA).
func _on_hole() -> void:
	if done:
		return
	var last: bool = index + 1 >= steps.size()
	var t: Control = _target()
	box.finish_typing()
	next()
	if last and t is BaseButton and is_instance_valid(t) and not (t as BaseButton).disabled:
		(t as BaseButton).pressed.emit()


func _finish(skipped: bool) -> void:
	if done:
		return
	done = true
	if _voice.playing:
		_voice.stop()
	if write_profile and part != null:
		var gs: Node = get_node_or_null("/root/GameState")
		if gs != null:
			TutorialProgress.mark(gs.profile, part.id, "skipped" if skipped else "done")
			gs.save_profile_cache_only()
	finished.emit(skipped)
	queue_free()


func _target() -> Control:
	var s: TutorialStepDef = current()
	if s == null or s.target == "" or not resolve.is_valid():
		return null
	var c: Variant = resolve.call(s.target)
	return c as Control if c is Control and is_instance_valid(c) and (c as Control).is_visible_in_tree() else null


## Screen rect of a control (its canvas layer included).
static func screen_rect(c: Control) -> Rect2:
	var xf: Transform2D = c.get_global_transform_with_canvas()
	return Rect2(xf.origin, c.size * xf.get_scale())


func _process(_delta: float) -> void:
	if done:
		return
	var t: Control = _target()
	shade.set_hole(screen_rect(t) if t != null else Rect2())
	_place()


## The plate on the half of the screen away from the lit element (bottom by default), inside the safe area.
func _place() -> void:
	if box == null or not is_inside_tree():
		return
	var vp: Vector2 = get_viewport().get_visible_rect().size
	var ins: Rect2 = SafeArea.insets(vp)
	shade.position = Vector2.ZERO
	shade.size = vp                                          # (the anchors alone left it 0x0 under the CanvasLayer)
	var w: float = minf(BOX_W, vp.x - ins.position.x - ins.size.x - EDGE * 2.0)
	box.text_label.custom_minimum_size.x = w - box.pic.custom_minimum_size.x - 14.0 - 30.0   # wrapped height is right
	box.size = Vector2(w, 0.0)
	box.reset_size()
	var h: float = box.get_combined_minimum_size().y
	var x: float = clampf((vp.x - w) * 0.5, ins.position.x + EDGE, vp.x - ins.size.x - EDGE - w)
	var top_y: float = ins.position.y + EDGE
	var bottom_y: float = vp.y - ins.size.y - EDGE - h
	var hole: Rect2 = shade.hole
	var y: float = bottom_y
	if hole.has_area():
		var at_bottom := Rect2(x, bottom_y, w, h)
		var at_top := Rect2(x, top_y, w, h)
		if at_bottom.intersects(hole):
			y = top_y if not at_top.intersects(hole) else (top_y if hole.get_center().y > vp.y * 0.5 else bottom_y)
	box.position = Vector2(x, y)
	box.size = Vector2(w, h)


func _play_voice(line: String) -> void:
	if _voice.playing:
		_voice.stop()
	var vp: String = TutorialCatalog.voice_path(line)
	if vp == "" or quiet or DisplayServer.get_name() == "headless":
		return
	_voice.stream = load(vp) as AudioStream
	if _voice.stream != null:
		_voice.play()


func _on_focus_changed(c: Control) -> void:
	if done or c == null or Dialogos.aberto():
		return
	if not box.is_ancestor_of(c):
		box.next_button.grab_focus.call_deferred()


func _input(event: InputEvent) -> void:
	if done or Dialogos.aberto():
		return
	if event.is_action_pressed("ui_cancel") and not event.is_echo():
		get_viewport().set_input_as_handled()
		skip()


func _unhandled_input(event: InputEvent) -> void:
	if done or Dialogos.aberto():
		return
	if event is InputEventKey or event is InputEventJoypadButton or event is InputEventAction:
		get_viewport().set_input_as_handled()        # keys never reach the screen behind (H horn, shortcuts...)
