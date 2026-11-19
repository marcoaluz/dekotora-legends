class_name MenuMapTip
extends PanelContainer
## T-392: small tag next to the mouse while it is over the route map of the Campaign terrace ("Open the campaign map"),
## with the hand cursor. PC only (a touch has no hover: the tap itself opens the map). `hit` = Callable(screen pos) -> bool.

var hit: Callable
var _label: Label
var _over: bool = false


static func make(hit_fn: Callable) -> MenuMapTip:
	var t := MenuMapTip.new()
	t.hit = hit_fn
	return t


func _ready() -> void:
	name = "MenuMapTip"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	add_theme_stylebox_override("panel", GarageKit.glass_box(KitPalette.NIGHT).pad(10, 5, 10, 5))   # T-466: kit glass tag
	_label = KitPalette.label(Tr.t("menu.map_tip"), KitPalette.text(true), 17, KitPalette.GOLD)
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_label)


func _input(event: InputEvent) -> void:
	if not (event is InputEventMouseMotion) or OS.has_feature("mobile") or not hit.is_valid():
		return
	var p: Vector2 = (event as InputEventMouseMotion).position
	var over: bool = bool(hit.call(p))
	if over != _over:
		_over = over
		visible = over
		Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if over else Input.CURSOR_ARROW)
	if over:
		_label.text = Tr.t("menu.map_tip")
		position = p + Vector2(18, 14)


func _exit_tree() -> void:
	if _over:
		Input.set_default_cursor_shape(Input.CURSOR_ARROW)
