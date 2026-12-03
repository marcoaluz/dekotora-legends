class_name CompanySplash
extends CanvasLayer
## T-595: the company logo screen of the opening. Order when the app opens:
##   1. the boot splash of the engine (assets/ui/splash.png, the game name; project.godot boot_splash);
##   2. THIS screen: the GDM logo fades in, stays, fades out (~2 s; a tap, click, key or gamepad button skips it);
##   3. the loading screen (if the menu is still loading) and the title / age and terms / welcome (login).
## It is only a cover: main.gd opens it together with SceneFader.go(main menu), so the menu loads UNDER it (no extra
## wait for loading; LOAD_T208/LOAD_T473 unchanged). Once per app opening (static flag), never headless, in captures
## of other screens or debug entries. The animation advances by at most MAX_STEP_S per frame, so a long frame of the
## menu build does not make the logo jump or vanish at once. Over the loading screen (layer 101), under nothing.
## Debug: `-- --logo` forces it, `--no-logo` skips it, `--logo-shot=ABS.png` saves the screen in the middle of it,
## `--quit-after-logo` closes the game when it ends (captures: bash tools/capture_t595.sh).

signal finished(skipped: bool)

const LAYER: int = 110
const FADE_IN_S: float = 0.45
const HOLD_S: float = 1.2
const FADE_OUT_S: float = 0.45
const SKIP_FADE_S: float = 0.18
const REDUCED_FADE_S: float = 0.15
const MAX_STEP_S: float = 0.05
const LOGO_W_FRAC: float = 0.46       # of the screen width ...
const LOGO_H_FRAC: float = 0.6        # ... or of the height, whichever is smaller
const GROW: float = 0.03              # the logo grows 3 % while on screen (off with "Reduzir efeitos")
## Debug entries that skip it, besides the ones that skip the title (TitleLayout.SKIP_PREFIXES).
const SKIP_EXTRA: Array[String] = ["--no-logo", "--goto=", "--creator", "--loading-shot=", "--server", "--bot-client"]

enum Phase { IN, HOLD, OUT, DONE }

static var _shown: bool = false

var phase: Phase = Phase.IN
var skipped: bool = false
var reduced: bool = false
var logo: TextureRect
var _root: Control
var _back: ColorRect
var _t: float = 0.0                    # seconds inside the current phase
var _life: float = 0.0                 # seconds of animation shown so far (capped steps, not wall time)
var _out_s: float = FADE_OUT_S
var _opened_ms: int = 0
var _shot: String = ""


## True when the logo must show at this opening (`shown` = it already showed since the app opened).
static func should_show(args: PackedStringArray, headless: bool, shown: bool) -> bool:
	if BrandLogo.texture() == null:
		return false
	if "--logo" in args:
		return true
	if headless or shown:
		return false
	for a in args:
		for p in TitleLayout.SKIP_PREFIXES + SKIP_EXTRA:
			if a.begins_with(p):
				return false
	return true


static func wanted(args: PackedStringArray) -> bool:
	return should_show(args, DisplayServer.get_name() == "headless", _shown)


## Tests only: back to "app just opened".
static func reset_session() -> void:
	_shown = false


## Opens the logo over everything at the root of the tree (survives the scene change). Call it deferred from a _ready.
static func open(tree: SceneTree) -> CompanySplash:
	_shown = true
	var s := CompanySplash.new()
	s.name = "CompanySplash"
	tree.root.add_child(s)
	return s


func _ready() -> void:
	layer = LAYER
	process_mode = Node.PROCESS_MODE_ALWAYS
	reduced = KitPalette.reduced_fx()
	_opened_ms = Time.get_ticks_msec()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--logo-shot="):
			_shot = a.substr(12)
	_root = Control.new()
	_root.name = "SplashRoot"
	_root.mouse_filter = Control.MOUSE_FILTER_STOP          # nothing under it takes a click while it shows
	add_child(_root)
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_back = ColorRect.new()
	_back.name = "Back"
	_back.color = ProjectSettings.get_setting("application/boot_splash/bg_color", Color(0.0235, 0.0353, 0.0784))
	_back.mouse_filter = Control.MOUSE_FILTER_IGNORE       # same colour as the boot splash: no flash between them
	_root.add_child(_back)
	_back.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	logo = BrandLogo.make(100.0)
	logo.name = "CompanyLogo"
	logo.custom_minimum_size = Vector2.ZERO               # sized by _layout (any screen)
	_root.add_child(logo)
	_root.resized.connect(_layout)
	_layout()
	_apply()
	print("LOGO_T595 abriu")


## Rect of the logo on a screen of `view` units (centred, a bit above the middle).
static func logo_rect(view: Vector2) -> Rect2:
	var w: float = minf(view.x * LOGO_W_FRAC, view.y * LOGO_H_FRAC * BrandLogo.aspect())
	var sz := Vector2(w, w / BrandLogo.aspect())
	return Rect2(Vector2((view.x - sz.x) * 0.5, (view.y - sz.y) * 0.46).round(), sz.round())


func _layout() -> void:
	var view: Vector2 = _root.size if _root.size.x > 0.0 else get_viewport().get_visible_rect().size
	var r: Rect2 = logo_rect(view)
	logo.position = r.position
	logo.size = r.size
	logo.pivot_offset = r.size * 0.5


## Seconds the whole screen takes when nobody skips it.
func total_s() -> float:
	return _in_s() + HOLD_S + (REDUCED_FADE_S if reduced else FADE_OUT_S)


func _in_s() -> float:
	return REDUCED_FADE_S if reduced else FADE_IN_S


func _process(delta: float) -> void:
	advance(delta)


## One step of the animation (`dt` capped: a long frame of the menu build under it does not jump it).
func advance(dt: float) -> void:
	if phase == Phase.DONE:
		return
	var step: float = minf(maxf(dt, 0.0), MAX_STEP_S)
	_t += step
	_life += step
	match phase:
		Phase.IN:
			if _t >= _in_s():
				_t -= _in_s()
				phase = Phase.HOLD
		Phase.HOLD:
			if _shot != "" and _t >= HOLD_S * 0.5:
				_save_shot()
			if _t >= HOLD_S:
				_t -= HOLD_S
				_start_out(REDUCED_FADE_S if reduced else FADE_OUT_S)
		Phase.OUT:
			if _t >= _out_s:
				_finish()
				return
	_apply()


func _start_out(seconds: float) -> void:
	phase = Phase.OUT
	_out_s = seconds
	_t = 0.0


## Logo alpha and size, screen alpha for the current phase.
func _apply() -> void:
	var a_logo: float = 1.0
	var a_all: float = 1.0
	match phase:
		Phase.IN:
			a_logo = ease(clampf(_t / _in_s(), 0.0, 1.0), 0.6)
		Phase.OUT:
			a_all = 1.0 - clampf(_t / _out_s, 0.0, 1.0)
	logo.modulate.a = a_logo
	_root.modulate.a = a_all
	var life: float = clampf(elapsed_s() / total_s(), 0.0, 1.0)
	logo.scale = Vector2.ONE * (1.0 if reduced else 1.0 - GROW + GROW * life)


## Seconds of animation shown so far (capped steps, not wall time).
func elapsed_s() -> float:
	return _life


## A tap, click, key or gamepad button: the logo goes away quickly. Every input is swallowed while it shows (the title
## under it must not take the same press as ENTRAR).
func _input(event: InputEvent) -> void:
	if phase == Phase.DONE:
		return
	var press: bool = false
	if event is InputEventKey:
		press = (event as InputEventKey).pressed and not (event as InputEventKey).echo
	elif event is InputEventMouseButton:
		press = (event as InputEventMouseButton).pressed
	elif event is InputEventScreenTouch:
		press = (event as InputEventScreenTouch).pressed
	elif event is InputEventJoypadButton:
		press = (event as InputEventJoypadButton).pressed
	elif not (event is InputEventMouseMotion or event is InputEventScreenDrag):
		return
	get_viewport().set_input_as_handled()
	if press:
		skip()


func skip() -> void:
	if phase == Phase.IN or phase == Phase.HOLD:
		skipped = true
		_start_out(SKIP_FADE_S)
		_apply()


func _finish() -> void:
	phase = Phase.DONE
	print("LOGO_T595 fechou: %d ms%s" % [Time.get_ticks_msec() - _opened_ms, " (pulou)" if skipped else ""])
	finished.emit(skipped)
	if "--quit-after-logo" in OS.get_cmdline_user_args():   # debug: captures of the logo only
		get_tree().quit()
	queue_free()


func _save_shot() -> void:
	var path: String = _shot
	_shot = ""
	if DisplayServer.get_name() == "headless":
		return
	get_viewport().get_texture().get_image().save_png(path)
	print("CAPTURA: ", path)
