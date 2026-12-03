class_name LoadingScreen
extends CanvasLayer
## T-473: the loading screen (scenes/ui/TelaCarregamento.tscn), opened by SceneFader for every scene change. It only
## SHOWS what the fader tells it (LoadPlan decides): background with the stage rival (LoadingBackdrop), the game name
## small in the corner, tips in gold (LoadingTipReel), the sentence of the moment, the big % (LoadingCounter) and the
## segmented LED bar (LoadingLedStrip). Everything is built up front and later only modulates/positions change, so
## `show_state` also works inside the long _ready of the race (SceneFader draws it with force_draw, T-445).
## Debug / screenshots: run the scene itself, `godot --path game res://scenes/ui/TelaCarregamento.tscn -- --loading-demo=0.42
## [--loading-stage=f05|none] [--loading-kind=race|menu|garage] [--loading-state=N] [--loading-tip=N] [--shot=ABS.png]`
## (LoadingDemo).

const TIPS_PER_SCREEN: int = 8
const FADE_IN_S: float = 0.15
const EDGE: float = 24.0             # margin from the screen edge (base 960x540; the guide asks >= 14) + safe area
const BRAND_LOGO_H: float = 52.0     # T-595: company logo under the game name (top left)

var kind: int = LoadPlan.Kind.OTHER
var revealed: bool = false
var reduced: bool = false
var state: int = 0
var fraction: float = 0.0
var _root: Control
var _back: LoadingBackdrop
var _tips: LoadingTipReel
var _counter: LoadingCounter
var _bar: LoadingLedStrip
var _states: Array[Label] = []
var _rival_box: Control
var _shown_ms: int = -1
var _fade: Tween


func _ready() -> void:
	if get_tree().current_scene == self:                      # opened straight from the command line: demo
		LoadingDemo.run(self)


## Builds everything (call once, right after creating it). `info` = LoadPlan.info_for(...).
func setup(info: Dictionary, tip_seed: int = -1) -> void:
	layer = 101
	reduced = KitPalette.reduced_fx()
	kind = int(info.get("kind", LoadPlan.Kind.OTHER))
	_root = Control.new()
	_root.name = "LoadingRoot"
	_root.mouse_filter = Control.MOUSE_FILTER_STOP             # no click goes through during the change
	_root.modulate.a = 0.0                                     # drawn already, shown by reveal()
	add_child(_root)
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_back = LoadingBackdrop.new()
	_back.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_back.build(info.get("paint", Color(0, 0, 0, 0)), reduced)
	_root.add_child(_back)
	var vp: Vector2 = _view_size()
	var safe: Rect2 = SafeArea.insets(vp)
	var left: float = EDGE + safe.position.x
	var right: float = EDGE + safe.size.x
	var bottom: float = EDGE * 0.75 + safe.size.y
	_root.add_child(_brand(left, EDGE + safe.position.y))
	_rival_box = _rival_caption(String(info.get("rival_name", "")), right, EDGE + safe.position.y)
	_root.add_child(_rival_box)
	var rng := RandomNumberGenerator.new()
	if tip_seed >= 0:
		rng.seed = tip_seed
	else:
		rng.randomize()
	_tips = LoadingTipReel.new()
	_tips.reduced = reduced
	_tips.anchor_left = 0.5
	_tips.anchor_right = 0.5
	_tips.anchor_top = 1.0
	_tips.anchor_bottom = 1.0
	var tip_w: float = minf(vp.x - left - right, 820.0)
	_tips.offset_left = -tip_w * 0.5
	_tips.offset_right = tip_w * 0.5
	_tips.offset_top = -bottom - 128.0
	_tips.offset_bottom = -bottom - 80.0
	_tips.setup(LoadingTips.sequence(TIPS_PER_SCREEN, rng, LoadingTips.last_shown), tip_w)
	_root.add_child(_tips)
	_bar = LoadingLedStrip.new(32)
	_bar.anchor_top = 1.0
	_bar.anchor_bottom = 1.0
	_bar.anchor_right = 1.0
	_bar.offset_left = left
	_bar.offset_right = -right
	_bar.offset_top = -bottom - 16.0
	_bar.offset_bottom = -bottom
	_root.add_child(_bar)
	_counter = LoadingCounter.new(46)
	_counter.anchor_left = 1.0
	_counter.anchor_right = 1.0
	_counter.anchor_top = 1.0
	_counter.anchor_bottom = 1.0
	_counter.offset_left = -right - _counter.custom_minimum_size.x
	_counter.offset_right = -right
	_counter.offset_top = -bottom - 22.0 - _counter.custom_minimum_size.y
	_counter.offset_bottom = -bottom - 22.0
	_root.add_child(_counter)
	for key in LoadPlan.states(kind as LoadPlan.Kind, bool(info.get("rival", false))):
		var l := KitPalette.label(Tr.t(key).to_upper(), KitPalette.display(), 22, KitPalette.TEXT)
		l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.7))
		l.add_theme_constant_override("shadow_offset_y", 2)
		l.modulate.a = 0.0
		l.anchor_top = 1.0
		l.anchor_bottom = 1.0
		l.offset_left = left
		l.offset_top = -bottom - 52.0
		l.offset_bottom = -bottom - 24.0
		_root.add_child(l)
		_states.append(l)
	show_state(0, 0.0)


## Fades the screen in (`instant` = right now: inside a long _ready no tween runs).
func reveal(instant: bool = false) -> void:
	if not revealed:
		revealed = true
		_shown_ms = Time.get_ticks_msec()
	if instant:
		if _fade != null:
			_fade.kill()
		_root.modulate.a = 1.0
	elif _fade == null and _root.modulate.a < 1.0:
		_fade = create_tween()
		_fade.tween_property(_root, "modulate:a", 1.0, FADE_IN_S)


func shown_s() -> float:
	return float(Time.get_ticks_msec() - _shown_ms) / 1000.0 if _shown_ms >= 0 else 0.0


## The sentence `idx` (LoadPlan.states) and the progress `f` (0..1). Modulate/position only.
func show_state(idx: int, f: float) -> void:
	state = clampi(idx, 0, _states.size() - 1)
	fraction = clampf(f, 0.0, 1.0)
	for i in _states.size():
		_states[i].modulate.a = 1.0 if i == state else 0.0
	var ready: bool = state == _states.size() - 2
	var err: bool = state == _states.size() - 1
	var col: Color = KitPalette.LED_GREEN if ready else (KitPalette.LED_RED if err else KitPalette.LED_AMBER)
	if col != _bar.colour:
		_bar.set_colour(col)
		_counter.set_colour(col)
	_bar.set_fraction(fraction)
	_counter.set_value(floori(fraction * 100.0 + 0.001))
	_tick(Time.get_ticks_msec())


func set_portrait(tex: Texture2D) -> void:
	_back.set_portrait(tex)
	_rival_box.visible = tex != null and _rival_box.get_child_count() > 0


func fade_out(seconds: float) -> Tween:
	if _fade != null:
		_fade.kill()
	_fade = create_tween()
	_fade.tween_property(_root, "modulate:a", 0.0, seconds)
	return _fade


func _process(_delta: float) -> void:
	if revealed:
		_tick(Time.get_ticks_msec())


## Breathing light, fog and tips at the time `now_ms` (also called from force_draw moments).
func _tick(now_ms: int) -> void:
	if not revealed:
		return
	var t: float = float(now_ms - _shown_ms) / 1000.0
	_back.tick(t)
	_tips.tick(t)


func _view_size() -> Vector2:
	var r: Rect2 = get_viewport().get_visible_rect() if is_inside_tree() else Rect2(0, 0, 960, 540)
	return r.size if r.size.x > 0.0 else Vector2(960, 540)


## The game name, small and discreet (top left): chrome display letters + the subtitle; under it the company logo (T-595).
func _brand(x: float, y: float) -> Control:
	var box := VBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.position = Vector2(x, y)
	box.add_theme_constant_override("separation", -4)
	var t := KitPalette.label(Tr.t("game.title"), KitPalette.display(true), 20, Color(KitPalette.CHROME, 0.78))
	box.add_child(t)
	box.add_child(KitPalette.label(Tr.t("game.subtitle").to_upper(), KitPalette.text(true), 11, Color(KitPalette.TEXT_DIM, 0.8)))
	var gap := Control.new()                                   # T-595: the company logo, small, under the game name
	gap.custom_minimum_size.y = 10.0
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(gap)
	box.add_child(BrandLogo.make(BRAND_LOGO_H))
	return box


## "Próximo rival" + the name, top right (above the portrait). Hidden until a portrait arrives.
func _rival_caption(rival_name: String, right: float, y: float) -> Control:
	var box := VBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.visible = false
	box.anchor_left = 1.0
	box.anchor_right = 1.0
	box.offset_left = -right - 320.0
	box.offset_right = -right
	box.offset_top = y
	box.add_theme_constant_override("separation", -2)
	if rival_name == "":
		return box
	var cap := KitPalette.label(Tr.t("loading.rival_label").to_upper(), KitPalette.text(true), 11, KitPalette.TEXT_DIM)
	cap.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	box.add_child(cap)
	var n := KitPalette.label(rival_name, KitPalette.display(true), 26, KitPalette.CHROME)
	n.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	n.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	n.add_theme_constant_override("shadow_offset_y", 3)
	box.add_child(n)
	return box
