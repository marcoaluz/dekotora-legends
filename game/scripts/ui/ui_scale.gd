class_name UiScale
extends RefCounted
## T-586: ONE place that makes the menus and the garage bigger on phones. It sets `content_scale_factor` of the root
## window (stretch canvas_items + aspect expand): every 2D thing (fonts, buttons, lists, margins) grows together and the
## layout simply sees a smaller screen (2712x1220 phone at 1.3 = 923x415 units instead of 1200x540).
## The PC keeps 1.0 (Automatico). The race keeps 1.0 too: its HUD and touch buttons have their own physical-size
## scale (HudLayout.scale_for, TouchLayout.dp_scale) and were tuned at 540 units of height.
## Opcoes > Graficos > "Tamanho da interface" (Settings.ui_size) picks Automatico or a fixed size.
## Debug/captures: `-- --ui-scale=1.3` forces a factor without saving (simulates the phone on the PC).

## Scenes that keep factor 1.0 (own HUD scale).
const NATIVE_SCENES: Array[String] = ["res://scenes/race/race3d.tscn", "res://scenes/race/race.tscn"]
## Settings.ui_size: 0 automatic (phone by screen size, PC 1.0), then fixed sizes.
const SIZES: Array[float] = [0.0, 1.0, 1.15, 1.3]
## Automatic on a phone: REF_IN / screen height in inches. 2712x1220 at ~440 dpi (2,77") = 1,3. Tablets stay at 1.0.
const REF_IN: float = 3.6
const AUTO_MAX: float = 1.35
## Below this many units of height the screens no longer fit (they were made for 540; checked down to 400).
const MIN_UNITS_H: float = 400.0

## Screens shorter than this (units) use their compact layout (garage: 4 columns of sub-tabs, smaller thumbnails).
## 540 / 1.15 = 470: the PC (540) never is compact.
const COMPACT_H: float = 465.0

static var _forced: float = -1.0
static var _args_read: bool = false


## Automatic factor: 1.0 off a phone; on a phone it follows the physical height of the screen.
static func auto_factor(mobile: bool, px_h: float, dpi: float) -> float:
	if not mobile or px_h <= 0.0 or dpi <= 0.0:
		return 1.0
	return clampf(REF_IN / (px_h / dpi), 1.0, AUTO_MAX)


## Factor for an option value (Settings.ui_size), never so big that the screen gets shorter than MIN_UNITS_H.
static func factor_for(size_id: int, mobile: bool, px_h: float, dpi: float, base_h: float = 540.0) -> float:
	var f: float = SIZES[size_id] if size_id > 0 and size_id < SIZES.size() else auto_factor(mobile, px_h, dpi)
	return clampf(f, 1.0, maxf(1.0, base_h / MIN_UNITS_H))


## T-586: the screen (in units) is short because of a big UI factor: screens may pack their fixed parts tighter.
static func compact() -> bool:
	var loop: SceneTree = Engine.get_main_loop() as SceneTree
	if loop == null or loop.root == null:
		return false
	return loop.root.get_visible_rect().size.y < COMPACT_H


## Automatic factor of this device (the label of the option shows it).
static func auto_factor_here() -> float:
	var scr: Vector2i = DisplayServer.screen_get_size()
	return factor_for(0, OS.has_feature("mobile"), float(mini(scr.x, scr.y)), float(DisplayServer.screen_get_dpi()))


## Factor wanted for menus/garage right now (option, device, debug flag).
static func menu_factor() -> float:
	_read_args()
	if _forced > 0.0:
		return _forced
	var scr: Vector2i = DisplayServer.screen_get_size()
	var settings: Node = _settings()
	var size_id: int = int(settings.get("ui_size")) if settings != null else 0
	return factor_for(size_id, OS.has_feature("mobile"), float(mini(scr.x, scr.y)), float(DisplayServer.screen_get_dpi()))


static func factor_for_scene(path: String) -> float:
	return 1.0 if path in NATIVE_SCENES else menu_factor()


## Applies the factor for the scene that is about to open (SceneFader, before the change) or is open now.
static func apply(tree: SceneTree, scene_path: String = "") -> void:
	if tree == null or tree.root == null:
		return
	if scene_path == "" and tree.current_scene != null:
		scene_path = tree.current_scene.scene_file_path
	var f: float = factor_for_scene(scene_path)
	if not is_equal_approx(tree.root.content_scale_factor, f):
		if "--ui-scale-log" in OS.get_cmdline_user_args():
			print("UISCALE_T586 %.2f -> %.2f (cena %s)" % [tree.root.content_scale_factor, f, scene_path.get_file()])
		tree.root.content_scale_factor = f


## Called once by the Settings autoload: menus start scaled; every scene change is checked again (scenes opened
## without the SceneFader, like the captures that open a scene directly).
static func watch(tree: SceneTree) -> void:
	apply(tree, "")
	tree.scene_changed.connect(_on_scene_changed.bind(tree))
	(func() -> void: apply(tree, "")).call_deferred()
	if not tree.root.has_node("UiScaleFit"):          # lowers the factor per screen when a screen would not fit
		tree.root.add_child.call_deferred(UiScaleFit.new())


static func _on_scene_changed(tree: SceneTree) -> void:
	apply(tree, "")


static func _settings() -> Node:
	var loop: SceneTree = Engine.get_main_loop() as SceneTree
	return loop.root.get_node_or_null("Settings") if loop != null and loop.root != null else null


static func _read_args() -> void:
	if _args_read:
		return
	_args_read = true
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--ui-scale="):
			_forced = clampf(float(a.substr(11)), 0.5, 2.0)
